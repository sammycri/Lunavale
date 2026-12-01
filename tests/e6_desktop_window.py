"""Private-desktop Win32 adapter for the packaged Lunavale smoke test."""

import ctypes
import subprocess
import time
import uuid
from ctypes import wintypes

user32 = ctypes.WinDLL("user32", use_last_error=True)
kernel32 = ctypes.WinDLL("kernel32", use_last_error=True)
HANDLE = wintypes.HANDLE


def bind(library, name, result, *arguments):
    function = getattr(library, name)
    function.restype = result
    function.argtypes = arguments
    return function


class StartupInfo(ctypes.Structure):
    _fields_ = [
        ("cb", wintypes.DWORD),
        ("reserved", wintypes.LPWSTR),
        ("desktop", wintypes.LPWSTR),
        ("title", wintypes.LPWSTR),
        ("x", wintypes.DWORD),
        ("y", wintypes.DWORD),
        ("width", wintypes.DWORD),
        ("height", wintypes.DWORD),
        ("x_count", wintypes.DWORD),
        ("y_count", wintypes.DWORD),
        ("fill", wintypes.DWORD),
        ("flags", wintypes.DWORD),
        ("show", wintypes.WORD),
        ("reserved_count", wintypes.WORD),
        ("reserved_data", ctypes.c_void_p),
        ("stdin", HANDLE),
        ("stdout", HANDLE),
        ("stderr", HANDLE),
    ]


class ProcessInfo(ctypes.Structure):
    _fields_ = [
        ("handle", HANDLE),
        ("thread", HANDLE),
        ("pid", wintypes.DWORD),
        ("thread_id", wintypes.DWORD),
    ]


enum_proc = ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HWND, wintypes.LPARAM)
create_desktop = bind(user32, "CreateDesktopW", HANDLE, wintypes.LPCWSTR, ctypes.c_void_p,
                      ctypes.c_void_p, wintypes.DWORD, wintypes.DWORD, ctypes.c_void_p)
close_desktop = bind(user32, "CloseDesktop", wintypes.BOOL, HANDLE)
enum_windows = bind(user32, "EnumDesktopWindows", wintypes.BOOL, HANDLE, enum_proc, wintypes.LPARAM)
window_pid = bind(user32, "GetWindowThreadProcessId", wintypes.DWORD,
                  wintypes.HWND, ctypes.POINTER(wintypes.DWORD))
visible = bind(user32, "IsWindowVisible", wintypes.BOOL, wintypes.HWND)
window_title = bind(user32, "GetWindowTextW", ctypes.c_int, wintypes.HWND, wintypes.LPWSTR,
                    ctypes.c_int)
get_rect = bind(user32, "GetClientRect", wintypes.BOOL, wintypes.HWND, ctypes.POINTER(wintypes.RECT))
move_window = bind(user32, "MoveWindow", wintypes.BOOL, wintypes.HWND, ctypes.c_int, ctypes.c_int,
                   ctypes.c_int, ctypes.c_int, wintypes.BOOL)
post_message = bind(user32, "PostMessageW", wintypes.BOOL, wintypes.HWND, wintypes.UINT,
                    wintypes.WPARAM, wintypes.LPARAM)
map_vk = bind(user32, "MapVirtualKeyW", wintypes.UINT, wintypes.UINT, wintypes.UINT)
create_process = bind(
    kernel32, "CreateProcessW", wintypes.BOOL, wintypes.LPCWSTR, wintypes.LPWSTR, ctypes.c_void_p,
    ctypes.c_void_p, wintypes.BOOL, wintypes.DWORD, ctypes.c_void_p, wintypes.LPCWSTR,
    ctypes.POINTER(StartupInfo), ctypes.POINTER(ProcessInfo),
)
close_handle = bind(kernel32, "CloseHandle", wintypes.BOOL, HANDLE)
wait = bind(kernel32, "WaitForSingleObject", wintypes.DWORD, HANDLE, wintypes.DWORD)
terminate = bind(kernel32, "TerminateProcess", wintypes.BOOL, HANDLE, wintypes.UINT)


class Window:
    """Sends window messages only to the game in its inactive private desktop."""

    def __init__(self, executable, options, environment):
        name = "Lunavale-QA-" + uuid.uuid4().hex
        self.desktop = create_desktop(name, None, None, 0, 0x1FF, None)
        if not self.desktop:
            raise ctypes.WinError(ctypes.get_last_error())
        self.process = ProcessInfo()
        self.window = None
        startup = StartupInfo(cb=ctypes.sizeof(StartupInfo), desktop=name)
        command = ctypes.create_unicode_buffer(subprocess.list2cmdline([str(executable), *options]))
        pairs = sorted(environment.items(), key=lambda pair: pair[0].upper())
        environment_block = ctypes.create_unicode_buffer(
            "\0".join(f"{key}={value}" for key, value in pairs) + "\0\0"
        )
        try:
            if not create_process(
                str(executable), command, None, None, False, 0x08000400,
                ctypes.cast(environment_block, ctypes.c_void_p), str(executable.parent),
                ctypes.byref(startup), ctypes.byref(self.process),
            ):
                raise ctypes.WinError(ctypes.get_last_error())
            self._find_window()
        except BaseException:
            self.close()
            raise

    def _find_window(self):
        @enum_proc
        def collect(handle, _):
            pid = wintypes.DWORD()
            window_pid(handle, ctypes.byref(pid))
            if pid.value == self.process.pid and visible(handle):
                self.window = handle
            return 1

        until = time.monotonic() + 25.0
        while time.monotonic() < until and wait(self.process.handle, 0) != 0:
            enum_windows(self.desktop, collect, 0)
            if self.window:
                return
            time.sleep(0.1)
        raise RuntimeError("Janela do jogo indisponível no desktop privado.")

    def title(self):
        result = ctypes.create_unicode_buffer(260)
        window_title(self.window, result, len(result))
        return result.value

    def size(self):
        rect = wintypes.RECT()
        if not get_rect(self.window, ctypes.byref(rect)):
            raise ctypes.WinError(ctypes.get_last_error())
        return rect.right, rect.bottom

    def resize(self, width, height):
        if not move_window(self.window, 32, 32, width, height, True):
            raise ctypes.WinError(ctypes.get_last_error())

    def click(self, x, y):
        point = x | (y << 16)
        post_message(self.window, 0x0200, 0, point)
        post_message(self.window, 0x0201, 1, point)
        time.sleep(0.06)
        post_message(self.window, 0x0202, 0, point)

    def key_state(self, name, pressed):
        keys = {"Escape": 0x1B, "Return": 0x0D, "Down": 0x28, "Up": 0x26, "F11": 0x7A,
                "Tab": 0x09, "space": 0x20}
        vk = keys[name] if name in keys else ord(name.upper())
        data = 1 | (map_vk(vk, 0) << 16)
        if name in ("Down", "Up"):
            data |= 1 << 24
        message = 0x0100 if pressed else 0x0101
        if not pressed:
            data |= 0xC0000000
        if not post_message(self.window, message, vk, data):
            raise ctypes.WinError(ctypes.get_last_error())

    def close(self):
        if self.window:
            post_message(self.window, 0x0010, 0, 0)
            self.window = None
        if self.process.handle:
            if wait(self.process.handle, 6000) == 0x102:
                terminate(self.process.handle, 1)
                wait(self.process.handle, 3000)
            close_handle(self.process.thread)
            close_handle(self.process.handle)
            self.process.handle = None
        if self.desktop:
            close_desktop(self.desktop)
            self.desktop = None
