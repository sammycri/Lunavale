"""Recreate the mural studies / final packed game assets in a disposable profile."""
from pathlib import Path
import argparse,subprocess,shutil,tempfile,os,sys
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
DART=ROOT/'assets/art/landscape/depths'
PLACES=['water_shrine','leaves_shrine','echo_shrine']
def build(exe,out,study=False):
    args=[sys.executable,'-X','utf8',str(HERE/'montar.py'),str(out),*PLACES]
    if study:args.append('--study')
    subprocess.run(args,cwd=ROOT,check=True)
    env=dict(os.environ,LUNAVALE_E8_OUTPUT=str(out))
    with tempfile.TemporaryDirectory(prefix='Gallery-') as tmp:
        env.update(APPDATA=tmp,HOME=tmp,XDG_DATA_HOME=tmp)
        cmd=[str(exe.resolve()),'--headless','--script','res://'+(HERE/'empacotar.gd').relative_to(ROOT).as_posix()]
        run=subprocess.run(cmd,cwd=ROOT,check=True,timeout=80,env=env,capture_output=True)
        raw=run.stdout+run.stderr
        if b'ERROR:' in raw:raise RuntimeError(raw.decode('utf8','replace'))
        print(raw.decode('utf8','replace'))
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('engine',type=Path)
    p.add_argument('--study',action='store_true')
    p.add_argument('--out',type=Path,required=True)
    p.add_argument('--apply',action='store_true',help='install the final version into game data')
    args=p.parse_args()
    out=args.out.resolve()
    if out.is_relative_to(DART):p.error('The working folder must be separate from runtime assets')
    if args.apply and args.study:p.error('Early studies are not for production')
    build(args.engine,out,args.study)
    if args.apply:
        DART.mkdir(parents=True,exist_ok=True)
        for tag in PLACES:shutil.copy2(out/(tag+'.res'),DART)
if __name__=='__main__':main()

