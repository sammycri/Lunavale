"""Exercise the older household and campaign tests against a selected room assembly."""
from pathlib import Path
import argparse, subprocess, tempfile, sys, os, json, time, hashlib
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "desempenho"))
from laboratorio import setup, link, PROJECT
CASES = {
    "test_interiors": "",
    "test_homestead_flow": "",
    "test_e7_inhabited_houses": "LUNAVALE_E7_HOUSES_QA",
    "test_e7_opening": "LUNAVALE_OPENING_PROFILE",
    "test_e3_exteriors": "LUNAVALE_E3_TEST_APPDATA",
    "test_house_furniture_route": "",
    "test_landscape_furniture": "",
    "test_festival_calendar_run": "",
}
BASES = {"pilot":"landscape/rooms", "before":"landscape/light"}


def supplement(original, copy):
    for src in original.iterdir():
        out = copy / src.name
        if out.exists():
            if src.is_dir():
                supplement(src, out)
            continue
        if src.is_dir():
            link(src, out)
        elif src.suffix not in (".png", ".gif", ".mp4"):
            from shutil import copy2
            copy2(src, out)


def main():
    p = argparse.ArgumentParser()
    p.add_argument("exe")
    p.add_argument("output", type=Path)
    p.add_argument("--mode", choices=[*BASES, "release"], default="release")
    p.add_argument("--tests", default=",".join(CASES))
    args = p.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    entries={}
    with tempfile.TemporaryDirectory(prefix="ValeRooms") as work:
        root = Path(work) / "rooms"
        setup(root, True)
        link(PROJECT / "tools", root / "tools")
        supplement(PROJECT / "docs", root / "docs")
        file = root / "scripts/release_campaign.gd"
        if args.mode != "release":
            source = file.read_text(encoding="utf8").split("\n", 1)[1]
            file.write_text(f'extends "res://scripts/{BASES[args.mode]}/campaign.gd"\n'+source, encoding="utf8", newline="\n")
        for name in args.tests.split(","):
            if name not in CASES:raise ValueError(name)
            folder = args.output / name
            folder.mkdir(exist_ok=True)
            profile = str(Path(work)/name)
            Path(profile).mkdir()
            env = dict(os.environ,APPDATA=profile,XDG_DATA_HOME=profile,XDG_CONFIG_HOME=profile,XDG_CACHE_HOME=profile,LUNAVALE_E8_PROFILE=profile,LUNAVALE_E8_OUTPUT=str(folder))
            if CASES[name]:
                env[CASES[name]] = profile
            cmd=[args.exe, "--headless", "--fixed-fps", "60", "--path", str(root), "--script", "res://tests/"+name+".gd"]
            if name=="test_e3_exteriors":cmd+=["--","--e3-preview"]
            t0=time.perf_counter()
            try:
                pr=subprocess.run(cmd,cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=1800,env=env)
                output=pr.stdout
                failed=bool(pr.returncode or b"ERROR:" in output)
            except subprocess.TimeoutExpired as exc:
                output=exc.stdout or b""
                failed=True
            (folder/"godot.log").write_bytes(output)
            result=output.decode("utf8","replace").splitlines()
            entries[name]={"pass":not failed,"seconds":round(time.perf_counter()-t0,2),
               "last":result[-3:],"log_sha256":hashlib.sha256(output).hexdigest()}
            print(name,"failed" if failed else "passed",flush=True)
    (args.output/"regressao.json").write_text(json.dumps({"mode":args.mode,"tests":entries},indent=2,ensure_ascii=False)+"\n",encoding="utf8")
    return 1 if any(not row["pass"] for row in entries.values()) else 0

if __name__=="__main__":
    sys.exit(main())
