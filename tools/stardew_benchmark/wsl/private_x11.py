#!/usr/bin/env python3
"""Capture the isolated Lunavale Xvfb display or exchange one SMAPI command."""

import argparse
from contextlib import contextmanager
import csv
import ctypes as c
import json
import os
from pathlib import Path
import socket
import stat
import struct
import sys
import time
import zlib


DISPLAY_NAME = ":42"
BENCH_ROOT = Path("/var/tmp/lunavale-stardew-bench")
PIPE_DIR = BENCH_ROOT / "Pipe"
REQUEST_LIMIT = 8192
REPLY_LIMIT = 256 * 1024


class XImage(c.Structure):
    _fields_ = [
        ("width", c.c_int),
        ("height", c.c_int),
        ("xoffset", c.c_int),
        ("format", c.c_int),
        ("data", c.c_void_p),
        ("byte_order", c.c_int),
        ("bitmap_unit", c.c_int),
        ("bitmap_bit_order", c.c_int),
        ("bitmap_pad", c.c_int),
        ("depth", c.c_int),
        ("bytes_per_line", c.c_int),
        ("bits_per_pixel", c.c_int),
        ("red_mask", c.c_ulong),
        ("green_mask", c.c_ulong),
        ("blue_mask", c.c_ulong),
    ]


def require_private_environment():
    if sys.platform != "linux" or os.environ.get("LUNAVALE_PRIVATE_X") != "1" or os.environ.get("DISPLAY") != DISPLAY_NAME:
        raise RuntimeError("Requires the Linux benchmark namespace with LUNAVALE_PRIVATE_X=1 and DISPLAY=:42.")


def require_private_display():
    endpoint = Path("/tmp/.X11-unix/X42")
    lock = Path("/tmp/.X42-lock")
    if not stat.S_ISSOCK(endpoint.lstat().st_mode) or not stat.S_ISREG(lock.lstat().st_mode):
        raise RuntimeError("The expected Xvfb socket and lock are missing.")
    pid = int(lock.read_text(encoding="ascii").strip())
    process = Path("/proc") / str(pid)
    if pid < 1 or Path(os.readlink(process / "exe")).name != "Xvfb":
        raise RuntimeError("Display :42 does not belong to Xvfb.")
    arguments = (process / "cmdline").read_bytes().split(b"\0")
    if DISPLAY_NAME.encode("ascii") not in arguments:
        raise RuntimeError("Xvfb is not configured for the expected display.")


def x11_api():
    library = c.CDLL("libX11.so.6")
    bindings = {
        "XOpenDisplay": (c.c_void_p, [c.c_char_p]),
        "XDefaultScreen": (c.c_int, [c.c_void_p]),
        "XRootWindow": (c.c_ulong, [c.c_void_p, c.c_int]),
        "XDisplayWidth": (c.c_int, [c.c_void_p, c.c_int]),
        "XDisplayHeight": (c.c_int, [c.c_void_p, c.c_int]),
        "XGetImage": (c.POINTER(XImage), [c.c_void_p, c.c_ulong, c.c_int, c.c_int,
                                         c.c_uint, c.c_uint, c.c_ulong, c.c_int]),
        "XDestroyImage": (c.c_int, [c.POINTER(XImage)]),
        "XCloseDisplay": (c.c_int, [c.c_void_p]),
    }
    for name, (result, arguments) in bindings.items():
        function = getattr(library, name)
        function.restype = result
        function.argtypes = arguments
    return library


def rgb_rows(image):
    masks = (image.red_mask, image.green_mask, image.blue_mask)
    if (image.byte_order not in (0, 1) or image.bits_per_pixel not in (16, 24, 32)
            or not all(masks) or not image.data):
        raise RuntimeError("Unsupported X11 image format.")
    width = image.width
    stride = image.bytes_per_line
    pixel_bytes = image.bits_per_pixel // 8
    if stride < width * pixel_bytes or stride > 4 * width + 64 or not 1 <= image.height <= 4096:
        raise RuntimeError("Unexpected X11 row size.")
    source = c.string_at(image.data, stride * image.height)
    for y in range(image.height):
        row = source[y * stride:y * stride + width * pixel_bytes]
        result = bytearray(width * 3)
        if image.byte_order == 0 and masks == (0xFF0000, 0xFF00, 0xFF):
            result[0::3] = row[2::pixel_bytes]
            result[1::3] = row[1::pixel_bytes]
            result[2::3] = row[0::pixel_bytes]
        else:
            endian = "little" if image.byte_order == 0 else "big"
            shifts = tuple((mask & -mask).bit_length() - 1 for mask in masks)
            maxima = tuple(mask >> shift for mask, shift in zip(masks, shifts))
            for x in range(width):
                pixel = int.from_bytes(row[x * pixel_bytes:(x + 1) * pixel_bytes], endian)
                for channel, (mask, shift, maximum) in enumerate(zip(masks, shifts, maxima)):
                    result[x * 3 + channel] = ((pixel & mask) >> shift) * 255 // maximum
        yield b"\0" + result


def png_chunk(name, data):
    return struct.pack(">I", len(data)) + name + data + struct.pack(">I", zlib.crc32(name + data))


@contextmanager
def private_frames():
    require_private_display()
    library = x11_api()
    display = library.XOpenDisplay(b"unix/:42")
    if not display:
        raise RuntimeError("Could not open private Xvfb display :42.")
    try:
        screen = library.XDefaultScreen(display)
        width = library.XDisplayWidth(display, screen)
        height = library.XDisplayHeight(display, screen)
        if not (1 <= width <= 4096 and 1 <= height <= 4096):
            raise RuntimeError("Unexpected Xvfb dimensions.")
        root = library.XRootWindow(display, screen)
        yield library, display, root, width, height
    finally:
        library.XCloseDisplay(display)


def read_frame(source):
    library, display, root, width, height = source
    before = time.monotonic_ns()
    image = library.XGetImage(display, root, 0, 0, width, height, c.c_ulong(-1).value, 2)
    after = time.monotonic_ns()
    if not image:
        raise RuntimeError("XGetImage failed on private Xvfb.")
    try:
        if (image.contents.width, image.contents.height) != (width, height):
            raise RuntimeError("X11 image dimensions changed.")
        data = zlib.compress(b"".join(rgb_rows(image.contents)), level=1)
    finally:
        library.XDestroyImage(image)
    header = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + png_chunk(b"IHDR", header) + png_chunk(b"IDAT", data) + png_chunk(b"IEND", b"")
    return png, before, after


def capture(path):
    target = Path(path).resolve()
    if BENCH_ROOT not in target.parents or target.suffix.lower() != ".png":
        raise RuntimeError("Capture output must be a PNG inside the disposable benchmark directory.")
    with private_frames() as source:
        png, _, _ = read_frame(source)
    _, _, _, width, height = source
    target.write_bytes(png)
    print(f"{target} ({width}×{height})")


def capture_stream(path, fps, seconds):
    if not 8 <= fps <= 12 or not 0 < seconds <= 6:
        raise ValueError("Use 8 to 12 fps and a duration greater than zero and at most 6 seconds.")
    target = Path(path).resolve()
    if BENCH_ROOT not in target.parents:
        raise RuntimeError("Stream output must be a new directory inside the disposable benchmark directory.")
    index = 0
    slot = 0
    with private_frames() as source:
        target.mkdir()
        with (target / "frames.csv").open("x", encoding="utf-8", newline="") as table:
            rows = csv.writer(table)
            rows.writerow(["frame", "file", "scheduled_slot", "pts_ns", "request_start_monotonic_ns",
                           "request_end_monotonic_ns"])
            start = time.monotonic_ns()
            deadline = start + round(seconds * 1_000_000_000)
            while (scheduled := start + slot * 1_000_000_000 // fps) < deadline:
                now = time.monotonic_ns()
                if scheduled > now:
                    time.sleep((scheduled - now) / 1_000_000_000)
                    now = time.monotonic_ns()
                if now >= deadline:
                    break
                # Drop expired slots rather than requesting several images back to back.
                slot = max(slot, (now - start) * fps // 1_000_000_000)
                png, before, after = read_frame(source)
                name = f"{index:03d}.png"
                (target / name).write_bytes(png)
                rows.writerow([index, name, slot, (before + after) // 2 - start, before, after])
                index += 1
                slot += 1
    print(f"{target} ({index} frames, target {fps} fps, {seconds:g}s)")


def roundtrip(pid, request):
    pipe_dir = PIPE_DIR.resolve(strict=True)
    if pipe_dir != PIPE_DIR or pipe_dir.stat().st_uid != os.geteuid():
        raise RuntimeError("The pipe directory must belong to the Linux benchmark user.")
    if not 1 <= pid <= 2147483647:
        raise ValueError("Expected a valid Linux process ID.")
    path = PIPE_DIR / f"CoreFxPipe_lunavale-stardew-bench-{pid}"
    request_wire = json.dumps(request, ensure_ascii=True, separators=(",", ":")).encode("ascii")
    if len(request_wire) > REQUEST_LIMIT:
        raise ValueError("The request exceeds 8192 bytes.")
    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as stream:
        stream.settimeout(4.5)
        deadline = time.monotonic() + 2
        while True:
            try:
                endpoint = path.lstat()
                if not stat.S_ISSOCK(endpoint.st_mode) or endpoint.st_uid != os.geteuid():
                    raise RuntimeError("The endpoint is not the local user's pipe socket.")
                stream.connect(str(path))
                break
            except (FileNotFoundError, ConnectionRefusedError):
                if time.monotonic() >= deadline:
                    raise
                time.sleep(0.04)
        stream.sendall(request_wire + b"\n")
        with stream.makefile("rb") as reader:
            response = reader.readline(REPLY_LIMIT + 1)
    if len(response) > REPLY_LIMIT or not response.endswith(b"\n"):
        raise RuntimeError("No complete reply was received.")
    answer = json.loads(response)
    if not isinstance(answer, dict) or type(answer.get("ok")) is not bool:
        raise RuntimeError("Unexpected benchmark reply.")
    return answer


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    modes = parser.add_subparsers(dest="mode", required=True)
    capture_mode = modes.add_parser("capture")
    capture_mode.add_argument("png")
    stream_mode = modes.add_parser("stream")
    stream_mode.add_argument("directory")
    stream_mode.add_argument("--fps", type=int, choices=range(8, 13), default=10)
    stream_mode.add_argument("--seconds", type=float, default=6)
    for mode in ("status", "request"):
        modes.add_parser(mode).add_argument("pid", type=int)
    arguments = parser.parse_args()
    try:
        require_private_environment()
        if arguments.mode == "capture":
            capture(arguments.png)
            return 0
        if arguments.mode == "stream":
            capture_stream(arguments.directory, arguments.fps, arguments.seconds)
            return 0
        payload = {"operation": "status"}
        if arguments.mode == "request":
            source = sys.stdin.buffer.read(REQUEST_LIMIT + 1)
            if len(source) > REQUEST_LIMIT:
                raise ValueError("The request exceeds 8192 bytes.")
            payload = json.loads(source)
            if not isinstance(payload, dict) or not isinstance(payload.get("operation"), str):
                raise ValueError("Expected one JSON object with an operation.")
        reply = roundtrip(arguments.pid, payload)
        print(json.dumps(reply, ensure_ascii=False, indent=2))
        return 0 if reply["ok"] else 1
    except (OSError, ValueError, RuntimeError) as error:
        print(f"Private benchmark: {error}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
