"""Run the E9 satchel series on independent Win32 desktops and save drives."""
import argparse
from datetime import datetime, timezone
from pathlib import Path
import re
import json
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[4]
HERE = Path(__file__).resolve().parent.relative_to(ROOT).as_posix()
SPAWN = ROOT / "docs/evidence/e8_festivais/base/capturar_windows.py"
TESTS = [
    ("entradas", "tests/test_e9_mochila.gd", []),
    ("comercio", "tests/test_e9_balcao.gd", []),
    ("janelas", "tests/test_e9_janelas_mochila.gd", []),
    ("custo", f"{HERE}/custo.gd", []),
]
PHOTOS = [
    ("antes", f"{HERE}/registrar.gd", ["--old"]),
    ("depois", f"{HERE}/registrar.gd", []),
    ("icones-antes", f"{HERE}/catalogo.gd", ["--old"]),
    ("icones-depois", f"{HERE}/catalogo.gd", ["--atlas-novo"]),
]


def main():
    p = argparse.ArgumentParser()
    p.add_argument("engine", type=Path)
    p.add_argument("output", type=Path, help="Directory for generated records and snapshots")
    p.add_argument("--series", choices=("tests","photos","regular","soak","smoke"), default="regular")
    p.add_argument("--candidate", action="store_true", help="Opt into the review scene")
    p.add_argument("--seconds", type=int, default=5400)
    args=p.parse_args()
    start = time.perf_counter()
    seconds = 1 if args.series == "smoke" else max(1, args.seconds)
    soak=[("uso","tests/test_e9_mochila_prolongado.gd",[f"--seconds={seconds}"])]
    series={"tests": TESTS, "photos": PHOTOS, "regular":TESTS+PHOTOS,
            "soak":soak, "smoke":soak}[args.series]
    output=args.output.absolute()
    output.mkdir(parents=True,exist_ok=True)
    report={"utc_start":datetime.now(timezone.utc).isoformat(),"series":args.series,
            "candidate":args.candidate,"runs":[]}
    target=output / f"execucao-{args.series}.json"
    for label, script, extra in series:
        then=time.perf_counter()
        plus=["--candidate"] if args.candidate and "--old" not in extra else []
        timeout=seconds+300 if label=="uso" else 500
        command=[sys.executable,"-X","utf8",str(SPAWN),"--timeout",str(timeout),
                 str(args.engine.absolute()), "res://"+script, str(output/label), *plus, *extra]
        print(label, flush=True)
        status=subprocess.run(command,cwd=ROOT).returncode
        log=output/label/"godot.log"
        event=report["runs"]
        raw=log.read_text(encoding="utf8",errors="replace") if log.exists() else ""
        problems=len(re.findall(r"^(?:SCRIPT ERROR|ERROR|WARNING):",raw,flags=re.M))
        event.append({"folder":label,"script":script,"elapsed_s":round(time.perf_counter()-then,3),
                      "arguments":plus+extra,"exit":status,"engine_messages":problems})
        report["elapsed_s"]=round(time.perf_counter()-start,3)
        target.write_text(json.dumps(report,indent=2,ensure_ascii=False)+"\n",encoding="utf8")
    return int(any(t["exit"] for t in report["runs"]))


if __name__ == "__main__":
    raise SystemExit(main())
