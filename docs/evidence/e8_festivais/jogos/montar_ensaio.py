"""Encode the raw viewport frames. Optionally audition timed production cues.

With no clip/ directory, reuse ensaio.mp4 and its accompanying cenas.json.
An audio reconstruction is a timing check, not a recording of the game mixer.
"""
import argparse
import array
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import wave

RATE = 48000


def decode(path):
    if not path.is_file():
        raise FileNotFoundError(path)
    data = subprocess.check_output([
        "ffmpeg", "-loglevel", "error", "-i", str(path), "-ac", "1",
        "-ar", str(RATE), "-f", "s16le", "-"
    ])
    samples = array.array("h", data)
    if sys.byteorder != "little":
        samples.byteswap()
    return samples


def soundtrack(markers, samples_path, dest):
    frames, fps = markers["frames"], markers["fps"]
    size = round(RATE * frames / fps)
    mixed = array.array("i", [0]) * size
    cache = {}
    for frame, key in markers["cues"]:
        if not 0 <= frame < frames:
            continue  # stills of the compact mode follow the main clip
        if not re.fullmatch("[a-z0-9_]+", key):
            raise ValueError(key)
        if key not in cache:
            cache[key] = decode(samples_path / f"{key}.wav")
        origin = round(RATE * frame / fps)
        for offset, value in enumerate(cache[key][:size-origin]):
            mixed[origin+offset] += value
    scale = min(1.0, 32000/max(1, -min(mixed), max(mixed)))
    pcm = array.array("h", (round(s*scale) for s in mixed))
    if sys.byteorder != "little":
        pcm.byteswap()
    with wave.open(str(dest), "wb") as output:
        output.setparams((1, 2, RATE, len(pcm), "NONE", ""))
        output.writeframes(pcm.tobytes())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--samples", type=Path)
    args = parser.parse_args()
    marks = json.loads((args.source / "cenas.json").read_text(encoding="utf8"))
    if marks["failed"] or marks["frames"] < 1 or not marks["result"]:
        raise ValueError("Capture does not contain a complete trial")
    encoder = ["ffmpeg", "-loglevel", "error", "-n"]
    frames = args.source / "clip"
    if frames.is_dir():
        for i in range(marks["frames"]):
            if not (frames / f"{i:04}.png").is_file():
                raise FileNotFoundError(i)
        encoder += ["-framerate", str(marks["fps"]), "-i", str(frames / "%04d.png")]
        codec = ["-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "17", "-preset", "fast"]
    else:
        encoder += ["-i", str(args.source / "ensaio.mp4")]
        codec = ["-c:v", "copy"]
    with tempfile.TemporaryDirectory() as tmp:
        if args.samples:
            track = Path(tmp) / "cues.wav"
            soundtrack(marks, args.samples, track)
            encoder += ["-i", str(track), "-map", "0:v", "-map", "1:a", "-c:a", "aac"]
        else:
            encoder += ["-an"]
        subprocess.run(encoder + codec + [
            "-frames:v", str(marks["frames"]), "-movflags", "+faststart", str(args.output)
        ], check=True)


if __name__ == "__main__":
    main()
