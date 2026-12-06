"""Run existing regressions on a temporary copy with the proposed scene as release."""
from pathlib import Path
import argparse,subprocess,tempfile,sys,os
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parents[1]/"desempenho"))
from laboratorio import setup
CASES={"test_e7_woodland":"LUNAVALE_WOODLAND_QA","test_e7_tree_occlusion":"LUNAVALE_E7_OCCLUSION_PROFILE"}
MODES={"light":"landscape/light","plants":"landscape/vegetation","before":"festivals"}

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("exe")
    parser.add_argument("folder",type=Path)
    parser.add_argument("--mode",choices=[*MODES,"release"],default="plants")
    args=parser.parse_args()
    args.folder.mkdir(exist_ok=True,parents=True)
    status=0
    with tempfile.TemporaryDirectory(prefix="ValeGarden") as name:
        root=Path(name)/"garden"
        setup(root,True)
        file=root/"scripts/release_campaign.gd"
        if args.mode!="release":
            source=file.read_text(encoding="utf8").split("\n",1)[1]
            file.write_text(f'extends "res://scripts/{MODES[args.mode]}/campaign.gd"\n'+source,encoding="utf8",newline="\n")
        for test,env_name in CASES.items():
            profile=str(Path(name)/test)
            Path(profile).mkdir()
            env=dict(os.environ,APPDATA=profile,XDG_DATA_HOME=profile,XDG_CONFIG_HOME=profile,XDG_CACHE_HOME=profile,LUNAVALE_E8_PROFILE=profile)
            env[env_name]=profile
            cmd=[args.exe,"--headless","--fixed-fps","60","--path",str(root),"--script","res://tests/"+test+".gd"]
            p=subprocess.run(cmd,cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=240,env=env)
            (args.folder/(test+".log")).write_bytes(p.stdout)
            failed=p.returncode or b"ERROR:" in p.stdout
            print(test, "failed" if failed else "passed")
            if failed: status=1
    return status

if __name__=='__main__':sys.exit(main())
