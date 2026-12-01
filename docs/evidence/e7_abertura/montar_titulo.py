"""Package lossless frames encoded by Godot as an animated WebP, using RIFF chunks."""
import struct
import sys
from pathlib import Path


def u24(n):
    return int(n).to_bytes(3, "little")


def chunk(tag, payload):
    return tag + struct.pack("<I", len(payload)) + payload + bytes(len(payload) % 2)


def chunks(webp):
    assert webp[:4] == b"RIFF" and webp[8:12] == b"WEBP"
    cursor = 12
    while cursor + 8 <= len(webp):
        tag = webp[cursor:cursor+4]
        size = struct.unpack_from("<I", webp, cursor+4)[0]
        yield tag, webp[cursor+8:cursor+8+size]
        cursor += 8 + size + size % 2


def main():
    paths = sorted(Path(sys.argv[1]).glob("*.webp"))
    assert len(paths) == 90
    animation = []
    for path in paths:
        payload = next(data for tag, data in chunks(path.read_bytes()) if tag == b"VP8L")
        assert payload[0] == 0x2f
        dims = struct.unpack_from("<I", payload, 1)[0]
        width, height = (dims & 0x3fff)+1, ((dims >> 14) & 0x3fff)+1
        if not animation:
            animation.extend([chunk(b"VP8X", bytes([0x12, 0, 0, 0]) + u24(width-1) + u24(height-1)),
                              chunk(b"ANIM", bytes(4) + struct.pack("<H", 1))])
        header = bytes(6) + u24(width-1) + u24(height-1) + u24(100) + bytes(1)
        animation.append(chunk(b"ANMF", header + chunk(b"VP8L", payload)))
    Path(sys.argv[2]).write_bytes(chunk(b"RIFF", b"WEBP" + b"".join(animation)))
    print(f"Título animado: {len(paths)} quadros a 10 fps.")


if __name__ == "__main__":
    main()
