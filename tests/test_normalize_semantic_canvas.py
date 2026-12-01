"""Metadata-only regression contract; reads existing own PNGs, writes no art."""
import copy
import hashlib
import importlib.util
import json
from pathlib import Path
import struct
import unittest

ROOT = Path(__file__).resolve().parent.parent
spec = importlib.util.spec_from_file_location("lv_fixed_canvas",ROOT/"tools/normalize_semantic_canvas.py")
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class FixedCanvasTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.fixture = json.loads((ROOT/"assets/art/action_v6/watering_east_pose01/rig_cycle02/fixture.json").read_text(encoding="utf-8"))
        cls.original = cls.fixture["actors"]["hero"]["families"]["watering"]["directions"]["right"]
        cls.new,cls.receipt = module.normalize_clip(cls.original,ROOT)

    def test_fixed_crop_keeps_every_nonzero_alpha_on_all36_layers(self):
        self.assertEqual(len(self.receipt["layers"]),36)
        self.assertEqual(self.new["canvas"],[64,64])
        self.assertEqual(self.new["pivot"],[32.0,60.0])
        for row in self.receipt["layers"]:
            self.assertEqual(row["nonzero_alpha_outside"],0)
            self.assertEqual(row["nonzero_alpha_before"],row["nonzero_alpha_retained"])
            self.assertEqual(row["new_rect"],[row["old_rect"][0]+8,row["old_rect"][1],64,64])

    def test_only_authorized_geometry_fields_change(self):
        restored = copy.deepcopy(self.new)
        for key in ["canvas","pivot","contact_native"]:restored[key]=copy.deepcopy(self.original[key])
        for i,frame in enumerate(restored["frames"]):
            old = self.original["frames"][i]
            for j,layer in enumerate(frame["layers"]):layer["rect"]=copy.deepcopy(old["layers"][j]["rect"])
            frame["sockets"]=copy.deepcopy(old["sockets"])
            frame["tool"]["origin"]=copy.deepcopy(old["tool"]["origin"])
        self.assertEqual(restored,self.original)

    def test_input_and_returned_receipt_are_independent(self):
        source=copy.deepcopy(self.original);before=copy.deepcopy(source)
        result,receipt=module.normalize_clip(source,ROOT)
        self.assertEqual(source,before)
        result["canvas"][0]=99
        self.assertEqual(receipt["target_canvas"],[64,64])
        receipt["target_pivot_f32"][0]=999
        self.assertEqual(result["pivot"],[32.0,60.0])

    def test_f32_relative_bits_and_world_tool_contact_are_exact(self):
        self.assertEqual(len(self.receipt["relative_f32_proofs"]),37)
        for proof in self.receipt["relative_f32_proofs"]:
            for axis in proof["axes"]:
                self.assertEqual(axis["relative_before_f32_bits"],axis["relative_after_f32_bits"])
        # Dense origins/fractions in a pure IEEE32 model, not claimed as engine
        # output: identical local bits imply the same old/new world transform.
        f=lambda x:struct.unpack("<f",struct.pack("<f",x))[0]
        def world(point,pivot,feet):
            return [f(f(feet[i])+f(f(f(point[i])-f(pivot[i]))*f(47/56)))for i in range(2)]
        fields=[(self.original["contact_native"],self.new["contact_native"])]
        fields += [(a["tool"]["origin"],b["tool"]["origin"])for a,b in zip(self.original["frames"],self.new["frames"])]
        for x in [-16,0,623,624]:
            for y in [89,688]:
                for fraction in [0,.125,.25,.375,.4375,.5,.75,.875]:
                    feet=[x+fraction,y+fraction]
                    for old,new in fields:self.assertEqual(world(old,self.original["pivot"],feet),world(new,self.new["pivot"],feet))

    def test_source_sha_stays_exact_and_embedded_pins_are_checked(self):
        pinned=copy.deepcopy(self.original);pinned["source_hashes"]=self.receipt["source_pins"].copy()
        _,receipt=module.normalize_clip(pinned,ROOT)
        self.assertTrue(all(row["embedded_pin_verified"]for row in receipt["sources"].values()))
        for path,row in receipt["sources"].items():
            self.assertEqual(row["sha256_before"],row["sha256_after"])
            self.assertEqual(hashlib.sha256((ROOT/path[6:]).read_bytes()).hexdigest(),row["sha256_before"])
        path=next(iter(pinned["source_hashes"]));pinned["source_hashes"][path]="0"*64
        with self.assertRaisesRegex(module.CanvasNormalizationError,"source_pin_mismatch"):
            module.normalize_clip(pinned,ROOT)

    def test_contact_can_remain_outside_body_canvas(self):
        changed=copy.deepcopy(self.original);changed["contact_native"]=[70.125,95.25]
        result,_=module.normalize_clip(changed,ROOT)
        self.assertGreater(result["contact_native"][1],64)

    def test_opaque_margin_is_refused_without_automatic_fitting(self):
        with self.assertRaises(module.CanvasNormalizationError)as caught:
            module.normalize_clip(self.original,ROOT,offset=(30,0))
        self.assertEqual(caught.exception.reason_code,"opaque_pixel_outside_fixed_crop")
        self.assertGreater(caught.exception.details["outside_nonzero_alpha_pixels"],0)
        self.assertEqual(caught.exception.details["fixed_crop"],[30,0,64,64])

    def test_invalid_shapes_numbers_paths_and_crop_are_refused(self):
        mutations=[("canvas",[True,84]),("pivot",[float("nan"),60]),("contact_native",[float("inf"),60])]
        for key,value in mutations:
            changed=copy.deepcopy(self.original);changed[key]=value
            with self.assertRaises(module.CanvasNormalizationError):module.normalize_clip(changed,ROOT)
        changed=copy.deepcopy(self.original);changed["frames"][0]["layers"][0]["rect"][2]=95
        with self.assertRaisesRegex(module.CanvasNormalizationError,"layer_canvas_mismatch"):module.normalize_clip(changed,ROOT)
        changed=copy.deepcopy(self.original);changed["frames"][0]["layers"][0]["path"]="res://../outside.png"
        with self.assertRaisesRegex(module.CanvasNormalizationError,"invalid_source_reference"):module.normalize_clip(changed,ROOT)
        changed=copy.deepcopy(self.original);changed["frames"][0]["layers"][0]["path"]=[]
        with self.assertRaisesRegex(module.CanvasNormalizationError,"invalid_layer_source_path"):module.normalize_clip(changed,ROOT)
        with self.assertRaisesRegex(module.CanvasNormalizationError,"fixed_crop_outside_canvas"):
            module.normalize_clip(self.new,ROOT)


if __name__=="__main__":unittest.main(verbosity=2)
