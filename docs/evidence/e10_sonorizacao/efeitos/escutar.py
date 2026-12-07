"""Audit rendered takes and arrange a short, explicitly isolated listen."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import subprocess
import wave

import numpy as np

from estudio import OUT, RATE

HERE = Path(__file__).resolve().parent
# Three short phrases for comparing textures. These aren't gameplay recordings.
AUDITION = [
    (.15, "foot_wood", 0), (.43, "foot_wood", 1), (.76, "foot_earth", 0),
    (1.19, "field_till", 0), (1.79, "field_seed", 0), (2.26, "field_water", 1),
    (2.91, "field_harvest", 0), (3.53, "storage", 0),
    (4.43, "fishing_line", 0), (4.91, "fishing_float", 1), (5.84, "fishing_small", 0),
    (6.71, "fishing_hook", 0), (7.05, "fishing_success", 1),
    (8.08, "foot_stone", 0), (8.50, "mine_strike_stone", 0), (8.99, "mine_strike_copper", 1),
    (9.47, "mine_break_copper", 2), (10.15, "pick_item", 0),
    (10.98, "foe_ready", 0), (11.48, "blade_air", 1), (11.69, "blade_hit", 1),
    (12.12, "foe_fall", 0),
]


def read_clip(take):
    path = OUT / take["file"]
    assert sha256(path.read_bytes()).hexdigest() == take["sha256"]
    with wave.open(str(path)) as audio:
        assert audio.getnchannels() == 1 and audio.getsampwidth() == 2 and audio.getframerate() == RATE
        assert audio.getnframes() == take["samples"]
        data = np.frombuffer(audio.readframes(audio.getnframes()), dtype="<i2").astype(float) / 32767
    assert abs(take["peak"] - float(np.max(np.abs(data)))) < .0001
    assert .016 < np.max(np.abs(data)) < .66 and data[-1] == 0.
    return data


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--playlist", action="store_true", help="Write the 13-second audition as Ogg")
    args = parser.parse_args()
    bank = json.loads((HERE / "tomadas.json").read_text(encoding="utf8"))
    signatures = set()
    n = 0
    samples = 0
    for family in bank.values():
        for take in family["takes"]:
            assert take["sha256"] not in signatures
            signatures.add(take["sha256"])
            samples += len(read_clip(take))
            n += 1
    if args.playlist:
        track = np.zeros(RATE * 13)
        for at, kind, variation in AUDITION:
            take = read_clip(bank[kind]["takes"][variation])
            mark = round(at * RATE)
            track[mark:mark+len(take)] += take * .76
        assert float(np.max(np.abs(track))) < .9
        data = (track * 32767).astype("<i2").tobytes()
        output = HERE / "materiais.ogg"
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(RATE), "-ac", "1",
                        "-i", "pipe:0", "-c:a", "libvorbis", "-q:a", "5", str(output)], input=data, check=True)
    print(f"{n} different takes with checked format, peak and hash; {samples:,} samples.")


if __name__ == "__main__":
    main()
