"""Run a Godot QA script on the GPU via a private Win32 desktop.

Requires Python on Windows with pywin32. Run from the Lunavale project root.
The child uses a disposable profile and silent audio. The regular interactive
desktop is never switched. No desktop-wide input is synthesized.
"""
import argparse
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import uuid

import win32con
import win32event
import win32process
import win32service


def run(engine, script, output, extra, timeout, movie=0, avi=False):
    project = Path.cwd()
    engine = engine.resolve()
    output = output.resolve()
    if not (project / "project.godot").is_file():
        raise ValueError("Execute na pasta do projeto Lunavale.")
    if engine.stem.endswith("_console"):
        engine = engine.with_name(engine.stem.removesuffix("_console")+engine.suffix)
    if not engine.is_file():
        raise ValueError("Informe o caminho do executável do Godot.")
    if not (script.startswith("res://") and (project / script[6:]).is_file()):
        raise ValueError("Informe um script da pasta do projeto.")
    output.mkdir(parents=True, exist_ok=True)
    log = output / "godot.log"
    args = [str(engine), "--log-file", str(log), "--path", str(project),
            "--display-driver", "windows", "--rendering-method", "gl_compatibility",
            "--audio-driver", "Dummy", "--disable-vsync", "--script", script, "--", *extra]
    if movie:
        frames = output / "frames"
        frames.mkdir(exist_ok=False)
        args[1:1] = ["--write-movie", str(frames / ("frame.avi" if avi else "frame.png")), "--fixed-fps", str(movie)]
    name = "LunavaleQA" + uuid.uuid4().hex
    access = win32con.DESKTOP_CREATEWINDOW | win32con.DESKTOP_READOBJECTS | win32con.DESKTOP_WRITEOBJECTS
    desktop = win32service.CreateDesktop(name,0,access,None)
    try:
        startup = win32process.STARTUPINFO()
        startup.lpDesktop = name
        with tempfile.TemporaryDirectory(prefix="lunavale-qa-") as profile:
            env = dict(os.environ, APPDATA=profile, LUNAVALE_E8_PROFILE=profile,
                       LUNAVALE_E8_OUTPUT=str(output), LUNAVALE_E3_TEST_APPDATA=profile,
                       LUNAVALE_E3_PHOTOS=str(output))
            proc, thread, _, _ = win32process.CreateProcess(
                str(engine),subprocess.list2cmdline(args),None,None,False,
                win32con.CREATE_NO_WINDOW | win32con.CREATE_UNICODE_ENVIRONMENT,
                env,str(project),startup)
            thread.Close()
            try:
                if win32event.WaitForSingleObject(proc, timeout * 1000) == win32event.WAIT_TIMEOUT:
                    raise TimeoutError(f"Godot excedeu {timeout} s. Consulte {log}.")
                status = win32process.GetExitCodeProcess(proc)
            finally:
                if win32event.WaitForSingleObject(proc,0) == win32event.WAIT_TIMEOUT:
                    win32process.TerminateProcess(proc,124)
                    win32event.WaitForSingleObject(proc,5000)
                proc.Close()
    finally:
        desktop.CloseDesktop()
    if log.exists():
        content=log.read_text(encoding="utf8",errors="replace")
        print(content)
        if "SCRIPT ERROR:" in content or "\nERROR:" in content:
            status = status or 1
    return status


if __name__ == "__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--timeout", type=int, default=600)
    parser.add_argument("--movie", type=int, default=0, help="Capture lossless PNG/WAV movies at this FPS.")
    parser.add_argument("--avi",action="store_true",help="Capture PCM audio with an MJPEG proxy. Requires --movie.")
    parser.add_argument("engine",type=Path)
    parser.add_argument("script")
    parser.add_argument("output",type=Path)
    parser.add_argument("extra",nargs=argparse.REMAINDER)
    sys.exit(run(**vars(parser.parse_args())))
