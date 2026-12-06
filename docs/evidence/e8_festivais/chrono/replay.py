"""Replays a captured SNES controller trace in isolation; verifies rendered RGB frames.

Requires Python 3.10+, Pillow, the recorded Snes9x libretro core and a lawful
local copy of the game matching the manifest. No downloads or save/game edits.
"""
import argparse
import ctypes as c
from collections import Counter
from contextlib import contextmanager
import hashlib
import json
from pathlib import Path
import re
from tempfile import TemporaryDirectory

from PIL import Image


V, U, B, T, S, I = c.c_void_p, c.c_uint, c.c_bool, c.c_char_p, c.c_size_t, c.c_int16
BUTTONS = {"u": 4, "d": 5, "l": 6, "r": 7, "a": 8, "b": 0,
           "y": 1, "x": 9, "t": 3, "z": 2, "h": 10, "j": 11}


class GameInfo(c.Structure):
    _fields_ = [("path", T), ("data", V), ("size", S), ("meta", T)]


class Adapter:
    def __init__(self, core, folder):
        self.core = c.CDLL(str(core))
        self.folder = folder.encode()
        self.buttons = 0
        self.fmt = 0
        self.raw = None
        self.frames = 0
        cf = c.CFUNCTYPE
        self.callbacks = {
            "environment": cf(B, U, V)(self.environment),
            "video_refresh": cf(None, V, U, U, S)(self.video),
            "audio_sample": cf(None, I, I)(lambda left, right: None),
            "audio_sample_batch": cf(S, V, S)(lambda buf, count: count),
            "input_poll": cf(None)(lambda: None),
            "input_state": cf(I, U, U, U, U)(self.key),
        }
        for name, fn in self.callbacks.items():
            getattr(self.core, "retro_set_" + name)(fn)
        self.core.retro_serialize_size.restype = S
        self.core.retro_load_game.restype = B
        for name in ("retro_serialize", "retro_unserialize"):
            fn = getattr(self.core, name)
            fn.argtypes = [V, S]
            fn.restype = B

    def environment(self, command, data):
        if command in (9, 31):  # System and save paths.
            c.cast(data, c.POINTER(T))[0] = self.folder
            return True
        if command == 10:
            self.fmt = c.cast(data, c.POINTER(U))[0]
            return self.fmt in (0, 1, 2)
        if command in (3, 17):  # Frame duplication, variable update.
            c.cast(data, c.POINTER(B))[0] = False
            return True
        return command in (1, 8, 11, 16, 18, 35, 36, 37, 65536 | 51)

    def key(self, port, device, index, button):
        if port:
            return 0
        return self.buttons if button == 256 else (self.buttons >> button) & 1

    def video(self, ptr, width, height, pitch):
        if ptr:
            self.raw = ((width, height), pitch, c.string_at(ptr, pitch * height))

    def image(self):
        size, pitch, buf = self.raw
        order = ("BGR;15", "BGRX", "BGR;16")[self.fmt]
        return Image.frombytes("RGB", size, buf, "raw", order, pitch, 1)

    def play(self, sequence):
        for part in sequence.split():
            m = re.fullmatch(r"([a-z.]+)(\d+)?(?:\*(\d+))?", part)
            if not m:
                raise ValueError(part)
            letters, count, repeats = m.groups()
            mask = sum(1 << BUTTONS[x] for x in letters if x != ".")
            for _ in range(int(repeats or 1)):
                self.advance(mask, int(count or 3))
                if repeats:
                    self.advance(0, 4)

    def advance(self, mask, frames):
        self.buttons = mask
        for _ in range(frames):
            self.core.retro_run()
        self.frames += frames

    def save(self):
        buf = c.create_string_buffer(self.core.retro_serialize_size())
        if not self.core.retro_serialize(buf, len(buf)):
            raise RuntimeError("Could not save checkpoint")
        return buf

    def restore(self, buf):
        self.buttons = 0
        if not self.core.retro_unserialize(buf, len(buf)):
            raise RuntimeError("Could not restore checkpoint")


@contextmanager
def machine(library, game):
    with TemporaryDirectory(prefix="luna-fair-") as folder:
        adapter = Adapter(library, folder)
        adapter.core.retro_init()
        try:
            info = GameInfo(b"chrono.smc", c.cast(game, V), len(game), None)
            if not adapter.core.retro_load_game(c.byref(info)):
                raise RuntimeError("The core rejected the game")
            adapter.core.retro_set_controller_port_device(0, 1)
            try:
                yield adapter
            finally:
                adapter.core.retro_unload_game()
        finally:
            adapter.core.retro_deinit()


def selected(nodes, wanted):
    if not wanted:
        return sorted(nodes)
    remaining = set(wanted)
    result = set()
    for i, node in nodes.items():
        matched = remaining.intersection(node.get("rgb256x224_sha256", {}))
        if matched:
            remaining.difference_update(matched)
            while i and i not in result:
                result.add(i)
                i = nodes[i]["parent"]
    if remaining:
        raise ValueError(f"Unknown scene(s) {sorted(remaining)}")
    return sorted(result)


def replay(adapter, trace, scenes, dest):
    nodes = dict(enumerate(trace, start=1))
    route = selected(nodes, scenes)
    pending = Counter(nodes[i]["parent"] for i in route)
    states = {}
    checks = 0
    prev = 0
    for i in route:
        row = nodes[i]
        par = row["parent"]
        if par != prev or row["reset"]:
            adapter.restore(states[par])
        pending[par] -= 1
        if not pending[par]:
            states.pop(par, None)
        adapter.play(row["buttons"])
        for name, expected in row.get("rgb256x224_sha256", {}).items():
            pic = adapter.image()
            found = hashlib.sha256(pic.tobytes()).hexdigest()
            if found != expected or pic.size != (256, 224):
                raise RuntimeError(f"Node {i}, scene {name}: RGB mismatch {found} != {expected}")
            checks += 1
            if dest and (not scenes or name in scenes):
                if not re.fullmatch(r"[A-Za-z0-9]+", name):
                    raise ValueError(name)
                pic.save(dest / (name + ".png"))
        if pending[i]:
            states[i] = adapter.save()
        prev = i
    print(f"Validated {checks} images in {len(route)} steps, {adapter.frames} frames.")


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--core", type=Path, required=True, help="Trusted local Snes9x core")
    ap.add_argument("--game", type=Path, required=True, help="Local game file")
    ap.add_argument("--scene", action="append", help="Restrict to one or more named frames")
    ap.add_argument("--images", type=Path, help="Optional new local directory for screenshots")
    args = ap.parse_args()
    manifest = json.loads(Path(__file__).with_name("percurso.json").read_text())
    data = args.game.read_bytes()
    for role, blob in (("source", data), ("core", args.core.read_bytes())):
        digest = hashlib.sha256(blob).hexdigest()
        if digest != manifest[role + "_sha256"]:
            ap.error(f"{role} version differs from the captured session ({digest})")
    if args.images:
        args.images.mkdir(exist_ok=False, parents=True)
    with machine(args.core.resolve(), data) as game:
        replay(game, manifest["nodes"], args.scene, args.images)


if __name__ == "__main__":
    main()
