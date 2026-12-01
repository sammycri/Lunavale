"""Normalize transparent semantic margins using ONE fixed metadata crop.

Read-only: never paints, resamples, writes or replaces an image. The caller owns
JSON publication. ``normalize_clip`` returns ``(new_clip, receipt)`` or raises
CanvasNormalizationError. All frame/layer alpha outside the fixed crop must be
zero. Vector translations begin with the IEEE binary32 values Godot Vector2
actually decodes; origin/contact/hand minus pivot must retain identical F32 bits.
"""
from __future__ import annotations

import copy
import hashlib
import io
import json
import math
from pathlib import Path, PurePosixPath
import re
import struct
from PIL import Image


class CanvasNormalizationError(ValueError):
    def __init__(self, reason_code, **details):
        self.reason_code = reason_code
        self.details = details
        super().__init__(reason_code + ": " + json.dumps(details, sort_keys=True))


def _require(condition, reason, **details):
    if not condition:
        raise CanvasNormalizationError(reason, **details)


def _number(value, label):
    _require(type(value) in (int, float) and math.isfinite(value),
             "invalid_finite_number", label=label)
    return float(value)


def _f32(value):
    try:
        result = struct.unpack("<f", struct.pack("<f", value))[0]
    except (OverflowError, struct.error):
        raise CanvasNormalizationError("not_representable_as_f32", value=value)
    _require(math.isfinite(result), "not_finite_as_f32", value=value)
    return result


def _bits(value):
    return struct.pack("<f", value).hex()


def _vector(value, label):
    _require(isinstance(value, (list, tuple)) and len(value) == 2,
             "invalid_vector", label=label)
    return [_f32(_number(v, label + "." + str(i))) for i, v in enumerate(value)]


def _integer(value, label):
    number = _number(value, label)
    _require(number == int(number), "noninteger_pixel_geometry", label=label)
    return int(number)


def _pixel_vector(value, label):
    _require(isinstance(value, (list, tuple)) and len(value) == 2,
             "invalid_pixel_vector", label=label)
    return [_integer(v, label + "." + str(i)) for i, v in enumerate(value)]


def _translated(value, old_pivot, new_pivot, offset, label):
    old = _vector(value, label)
    result, proof = [], []
    for axis in range(2):
        old_relative = _f32(old[axis] - old_pivot[axis])
        moved = _f32(old[axis] - _f32(float(offset[axis])))
        method = "f32_offset_translation"
        if _bits(_f32(moved - new_pivot[axis])) != _bits(old_relative):
            # Algebraic inverse of the original decoded relative transform.
            # Accept only an exact binary32 equality; never a distance tolerance.
            moved = _f32(old_relative + new_pivot[axis])
            method = "f32_relative_preserving_rebase"
        new_relative = _f32(moved - new_pivot[axis])
        _require(_bits(old_relative) == _bits(new_relative),
                 "f32_relative_not_representable", label=label, axis=axis,
                 old_relative=old_relative, new_relative=new_relative)
        result.append(moved)
        proof.append({"axis":axis, "decoded_before":old[axis],
                      "decoded_before_f32_bits":_bits(old[axis]),
                      "decoded_after":moved, "decoded_after_f32_bits":_bits(moved),
                      "relative_before":old_relative, "relative_after":new_relative,
                      "relative_before_f32_bits":_bits(old_relative),
                      "relative_after_f32_bits":_bits(new_relative), "method":method})
    return result, {"field":label, "axes":proof}


def _image(reference, root, embedded_pins):
    _require(isinstance(reference, str) and reference.startswith("res://") and
             "\\" not in reference and ".." not in PurePosixPath(reference[6:]).parts,
             "invalid_source_reference", path=str(reference))
    relative = PurePosixPath(reference[6:])
    _require(not relative.is_absolute() and relative.parts and relative.suffix == ".png",
             "invalid_png_reference", path=reference)
    path = root.joinpath(*relative.parts).resolve()
    _require(path.is_relative_to(root) and path.is_file(),
             "source_outside_root_or_missing", path=reference)
    data = path.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if embedded_pins is not None:
        _require(embedded_pins.get(reference) == digest,
                 "source_pin_mismatch", path=reference,
                 expected=embedded_pins.get(reference), observed=digest)
    _require(len(data) >= 33 and data[:8] == b"\x89PNG\r\n\x1a\n" and
             data[12:16] == b"IHDR" and data[24] == 8 and data[25] == 6,
             "source_not_rgba8_png", path=reference)
    width, height = struct.unpack(">II", data[16:24])
    _require(0 < width <= 16384 and 0 < height <= 16384 and width * height <= 33554432,
             "unsupported_png_dimensions", path=reference, size=[width,height])
    with Image.open(io.BytesIO(data)) as image:
        image.load()
        _require(image.format == "PNG" and image.mode == "RGBA" and image.size == (width,height),
                 "decoded_image_contract_mismatch", path=reference)
        rgba = image.tobytes()
        alpha = image.getchannel("A").tobytes()
    return {"file":path, "sha256":digest, "bytes":len(data),
            "size":[width,height], "rgba":rgba, "alpha":alpha}


def normalize_clip(clip, root, offset=(8, 0), size=(64, 64)):
    """Return a new clip and JSON receipt; leave inputs/files untouched.

    Only canvas/pivot, layer source rectangles, sockets, tool origins and native
    contact translate. Registration, clocks, frame order, equipment references,
    rotations, dataset and every other field remain literal. An optional clip
    ``source_hashes`` map authenticates all referenced PNGs; otherwise the receipt
    records computed SHA pins and verifies them again after inspection. External
    profile/provenance pins remain the caller's responsibility in that latter case.
    """
    _require(isinstance(clip, dict), "clip_not_dictionary")
    root = Path(root).resolve()
    _require(root.is_dir(), "invalid_project_root")
    crop = _pixel_vector(offset, "offset")
    target = _pixel_vector(size, "size")
    canvas = _pixel_vector(clip.get("canvas"), "canvas")
    _require(all(v >= 0 for v in crop) and all(v > 0 for v in target + canvas),
             "invalid_crop_dimensions", offset=crop, size=target, canvas=canvas)
    _require(all(crop[i] + target[i] <= canvas[i] for i in range(2)),
             "fixed_crop_outside_canvas", offset=crop, size=target, canvas=canvas)
    pivot = _vector(clip.get("pivot"), "pivot")
    new_pivot = [_f32(pivot[i] - float(crop[i])) for i in range(2)]
    _require(all(0 <= new_pivot[i] <= target[i] for i in range(2)),
             "pivot_outside_normalized_canvas", pivot=new_pivot)
    registration = _vector(clip.get("registration_offset", [0,0]), "registration_offset")
    _require(isinstance(clip.get("frames"), list) and clip["frames"], "missing_frames")
    pins = clip.get("source_hashes")
    if pins is not None:
        _require(isinstance(pins, dict) and all(isinstance(k,str) and isinstance(v,str) and
                 re.fullmatch(r"[0-9a-f]{64}",v) for k,v in pins.items()), "invalid_embedded_pins")
    output = copy.deepcopy(clip)
    output["canvas"], output["pivot"] = target, new_pivot
    proofs, layers, images = [], [], {}
    output["contact_native"], proof = _translated(clip.get("contact_native"),pivot,new_pivot,crop,"contact_native")
    proofs.append(proof)
    for index, frame in enumerate(clip["frames"]):
        _require(isinstance(frame,dict) and isinstance(frame.get("layers"),list) and frame["layers"],
                 "invalid_frame_layers", frame=index)
        sockets, tool = frame.get("sockets"), frame.get("tool")
        _require(isinstance(sockets,dict) and type(sockets.get("secondary_active")) is bool and
                 isinstance(tool,dict) and type(tool.get("visible")) is bool,
                 "invalid_frame_rig", frame=index)
        for field in ("primary_hand","secondary_hand"):
            point, proof = _translated(sockets.get(field),pivot,new_pivot,crop,f"frames[{index}].sockets.{field}")
            _require(all(0 <= point[i] <= target[i] for i in range(2)),
                     "socket_outside_normalized_canvas", frame=index, field=field, point=point)
            output["frames"][index]["sockets"][field] = point
            proofs.append(proof)
        point, proof = _translated(tool.get("origin"),pivot,new_pivot,crop,f"frames[{index}].tool.origin")
        output["frames"][index]["tool"]["origin"] = point
        proofs.append(proof)
        for layer_index, layer in enumerate(frame["layers"]):
            _require(isinstance(layer,dict), "invalid_layer", frame=index, layer=layer_index)
            rect = layer.get("rect")
            _require(isinstance(rect,list) and len(rect)==4, "invalid_layer_rect", frame=index, layer=layer_index)
            x,y,w,h = [_integer(v,"rect") for v in rect]
            _require([w,h] == canvas and x >= 0 and y >= 0,
                     "layer_canvas_mismatch", frame=index, layer=layer_index, rect=rect)
            reference = layer.get("path")
            _require(isinstance(reference,str), "invalid_layer_source_path", frame=index, layer=layer_index)
            if reference not in images: images[reference] = _image(reference,root,pins)
            image = images[reference];iw,ih = image["size"]
            _require(x+w <= iw and y+h <= ih, "layer_rect_outside_source", frame=index, layer=layer_index, path=reference)
            count, inside, outside, first = 0,0,0,None
            for row in range(h):
                alpha = image["alpha"][(y+row)*iw+x:(y+row)*iw+x+w]
                for column, a in enumerate(alpha):
                    if not a:continue
                    count += 1
                    if crop[0] <= column < crop[0]+target[0] and crop[1] <= row < crop[1]+target[1]:inside += 1
                    else:
                        outside += 1
                        if first is None:first=[column,row,int(a)]
            _require(outside == 0, "opaque_pixel_outside_fixed_crop", frame=index, layer=layer_index,
                     path=reference, outside_nonzero_alpha_pixels=outside, first_outside_local_xy_alpha=first,
                     fixed_crop=[*crop,*target])
            new_rect = [x+crop[0],y+crop[1],*target]
            kept = b"".join(image["rgba"][((y+crop[1]+row)*iw+x+crop[0])*4:((y+crop[1]+row)*iw+x+crop[0]+target[0])*4] for row in range(target[1]))
            output["frames"][index]["layers"][layer_index]["rect"] = new_rect
            layers.append({"frame":index,"layer":layer_index,"path":reference,"old_rect":[x,y,w,h],
                           "new_rect":new_rect,"nonzero_alpha_before":count,"nonzero_alpha_retained":inside,
                           "nonzero_alpha_outside":outside,"retained_RGBA_sha256":hashlib.sha256(kept).hexdigest()})
    sources = {}
    for reference, image in images.items():
        after = image["file"].read_bytes()
        _require(len(after)==image["bytes"] and hashlib.sha256(after).hexdigest()==image["sha256"],
                 "source_changed_during_normalization", path=reference)
        sources[reference]={"sha256_before":image["sha256"],"sha256_after":hashlib.sha256(after).hexdigest(),
                            "bytes":image["bytes"],"PNG_size":image["size"],"mode":"RGBA8",
                            "embedded_pin_verified":pins is not None}
    receipt={"schema":"semantic_fixed_canvas_normalization01","pixels_written":False,"images_resampled":False,
             "source_canvas":canvas,"target_canvas":target,"fixed_offset":crop,"source_pivot_f32":pivot,
             "target_pivot_f32":new_pivot,"registration_offset_f32_unchanged":registration,
             "frame_count":len(clip["frames"]),"layer_count":len(layers),"all_nonzero_alpha_retained":True,
             "all_relative_vector2_f32_bits_exact":True,"relative_f32_proofs":proofs,"layers":layers,
             "sources":sources,"source_pins":{k:v["sha256_before"] for k,v in sources.items()},
             "pins_authority":"embedded source_hashes" if pins is not None else "computed read pins verified before/after; external provenance belongs to caller",
             "contact_outside_body_canvas_allowed":True,
             "changed_fields_only":["canvas","pivot","contact_native","frames[].layers[].rect","frames[].sockets.primary_hand","frames[].sockets.secondary_hand","frames[].tool.origin"]}
    return output, copy.deepcopy(receipt)
