"""Assemble the WebP frames rendered by Godot, without external image libraries."""
import struct
import sys
from pathlib import Path
from montar_titulo import chunk, chunks, u24


def write_animation(paths, destination, duration):
    frames = []
    payloads = set()
    for path in sorted(paths):
        content = path.read_bytes()
        payload = next(data for tag, data in chunks(content) if tag == b"VP8L")
        assert payload[0] == 0x2f
        dimensions = struct.unpack_from("<I",payload,1)[0]
        width,height = (dimensions & 0x3fff)+1, ((dimensions>>14) & 0x3fff)+1
        if not frames:
            frames.extend([chunk(b"VP8X",bytes([0x12,0,0,0])+u24(width-1)+u24(height-1)),
                           chunk(b"ANIM",bytes(6))])
        header = bytes(6)+u24(width-1)+u24(height-1)+u24(duration)+bytes(1)
        frames.append(chunk(b"ANMF",header+chunk(b"VP8L",payload)))
        payloads.add(payload)
    if len(payloads)<len(paths)-1:
        raise ValueError(f"Repeated frames in {destination}")
    destination.write_bytes(chunk(b"RIFF",b"WEBP"+b"".join(frames)))


if __name__ == "__main__":
    if sys.argv[1] == "--modem":
        source,target = map(Path,sys.argv[2:4])
        frames = list(source.glob("wire-*.webp"))
        assert len(frames) == 15
        write_animation(frames,target/"modem-cabo-unico.webp",240)
        sys.exit(0)
    source,target = map(Path,sys.argv[1:3])
    groups = sorted({int(path.stem.split("-")[1]) for path in source.glob("group-*-*.webp")})
    assert groups and groups == list(range(len(groups)))
    for i in groups:
        paths=list(source.glob(f"group-{i}-*.webp"))
        assert len(paths)==10
        write_animation(paths,target/f"movimento-{i+1}.webp",315)
    paths=list(source.glob("fixed-*.webp"))
    assert len(paths)==20
    write_animation(paths,target/"seis-cenas-camera-fixa.webp",330)
    paths=list(source.glob("walk-*.webp"))
    assert len(paths)==36
    write_animation(paths,target/"passada-ponte.webp",110)
