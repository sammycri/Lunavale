"""X11 input adapter for Linux packages on an isolated Xvfb display."""

import ctypes
import os
import subprocess
import time


class ClientMessage(ctypes.Structure):
    _fields_ = [
        ("type", ctypes.c_int), ("serial", ctypes.c_ulong), ("send_event", ctypes.c_int),
        ("display", ctypes.c_void_p), ("window", ctypes.c_ulong),
        ("message_type", ctypes.c_ulong), ("format", ctypes.c_int), ("data", ctypes.c_long * 5),
    ]


class XEvent(ctypes.Union):
    _fields_ = [("client", ClientMessage), ("pad", ctypes.c_long * 24)]


def request_close(window):
    x11 = ctypes.CDLL("libX11.so.6")
    x11.XOpenDisplay.argtypes = [ctypes.c_char_p]
    x11.XOpenDisplay.restype = ctypes.c_void_p
    x11.XInternAtom.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_int]
    x11.XInternAtom.restype = ctypes.c_ulong
    x11.XSendEvent.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.c_int,
                              ctypes.c_long, ctypes.POINTER(XEvent)]
    x11.XCloseDisplay.argtypes = [ctypes.c_void_p]
    display = x11.XOpenDisplay(None)
    if display:
        event = XEvent()
        event.client = ClientMessage(type=33, display=display, window=int(window), format=32)
        event.client.message_type = x11.XInternAtom(display, b"WM_PROTOCOLS", 0)
        event.client.data[0] = x11.XInternAtom(display, b"WM_DELETE_WINDOW", 0)
        x11.XSendEvent(display, int(window), 0, 0, ctypes.byref(event))
        x11.XCloseDisplay(display)


class Window:
    def __init__(self, executable, options, environment):
        display = os.environ.get("DISPLAY", "")
        if not display or display in (":0", ":0.0", ":1", ":1.0"):
            raise RuntimeError("Reserve um display Xvfb próprio antes da bancada Linux.")
        self.window = ""
        self.process = subprocess.Popen(
            [str(executable), "--display-driver", "x11", *options], cwd=executable.parent, env=environment
        )
        try:
            self._find_window()
        except BaseException:
            self.close()
            raise

    def _find_window(self):
        until = time.monotonic() + 30.0
        while time.monotonic() < until and self.process.poll() is None:
            search = subprocess.run(
                ["xdotool", "search", "--onlyvisible", "--pid", str(self.process.pid)],
                capture_output=True, text=True,
            )
            if search.returncode == 0 and search.stdout.strip():
                self.window = search.stdout.splitlines()[0]
                self._send("windowfocus", self.window)
                return
            time.sleep(0.15)
        raise RuntimeError("Janela do jogo indisponível no display X11 de teste.")

    @staticmethod
    def _send(*arguments):
        return subprocess.run(["xdotool", *arguments], check=True, capture_output=True, text=True).stdout

    def title(self):
        return self._send("getwindowname", self.window).strip()

    def size(self):
        geometry = self._send("getwindowgeometry", "--shell", self.window)
        values = dict(line.split("=", 1) for line in geometry.strip().splitlines())
        return int(values["WIDTH"]), int(values["HEIGHT"])

    def resize(self, width, height):
        self._send("windowsize", self.window, str(width), str(height))

    def click(self, x, y):
        self._send("mousemove", "--window", self.window, str(x), str(y), "mousedown", "1")
        time.sleep(0.06)
        self._send("mouseup", "1")

    def key_state(self, name, pressed):
        self._send("keydown" if pressed else "keyup", name)

    def close(self):
        if self.process.poll() is not None:
            return
        if self.window:
            request_close(self.window)
        try:
            self.process.wait(timeout=4.0)
        except subprocess.TimeoutExpired:
            self.process.terminate()
            try:
                self.process.wait(timeout=3.0)
            except subprocess.TimeoutExpired:
                self.process.kill()
                self.process.wait(timeout=3.0)
