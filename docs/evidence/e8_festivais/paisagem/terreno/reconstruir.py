"""Reconstruct seven indexed terrain packs from the editable sources.

Default action only checks. Supply --write to replace the assets with a
new build, e.g. after editing a path. Raw plates, compilation intermediates
and isolated Godot settings are cleaned automatically.
"""
import argparse,os,subprocess,sys,shutil,json,tempfile
from pathlib import Path
import pedreira

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
TARGET=ROOT/'assets/art/landscape/terrain'
PROFILE=ROOT/'scripts/landscape/terrain/quarry_profile.gd'
REGIONS=['farm','town','forest','grove','lake','marsh','stone']
PARTS=REGIONS+['ripples','markers','seasons']

def run_godot(exe,script,args,where):
    profile=str(where/'appdata')
    env=dict(os.environ,APPDATA=profile,XDG_DATA_HOME=profile,HOME=profile,
             LUNAVALE_E8_PROFILE=profile,LUNAVALE_E8_OUTPUT=str(where))
    cmd=[str(exe),'--headless','--path',str(ROOT),'--quit-after','500',
         '--script','res://'+(HERE/script).relative_to(ROOT).as_posix(),'--']+args
    out=subprocess.run(cmd,cwd=ROOT,env=env,encoding='utf8',errors='replace',
                       stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=90)
    print(out.stdout,end='',flush=True)
    if out.returncode or 'ERROR:' in out.stdout:raise SystemExit(1)

def replace(src,dst):
    dst.parent.mkdir(exist_ok=True,parents=True)
    # Temp target on the destination filesystem for atomic replace.
    temp=dst.with_suffix(dst.suffix+'.writing')
    shutil.copyfile(src,temp)
    temp.replace(dst)

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('godot')
    ap.add_argument('--write',action='store_true')
    ap.add_argument('--transcode',action='store_true',help='replace only after verifying the same decoded contents')
    ap.add_argument('--report',type=Path,help='optional checksum record')
    args=ap.parse_args()
    exe=Path(shutil.which(args.godot) or args.godot).resolve(strict=True)
    with tempfile.TemporaryDirectory(prefix='vale-surface-') as tmp:
        output=Path(tmp).resolve()
        cmd=[sys.executable,'-X','utf8',str(HERE/'pintar.py'),'all',str(output)]
        subprocess.run(cmd,check=True,timeout=360)
        pedreira.write_profile(output/PROFILE.name)
        run_godot(exe,'empacotar.gd',REGIONS,output)
        files=[(output/(key+'.res'),TARGET/(key+'.res')) for key in PARTS]
        files.append((output/PROFILE.name,PROFILE))
        if args.transcode:run_godot(exe,'confrontar.gd',PARTS,output)
        if args.write or args.transcode:
            for src,dst in files:replace(src,dst)
        if PROFILE.read_bytes()!=(output/PROFILE.name).read_bytes():
            raise RuntimeError('Compiled cliff profile differs from the painting')
        run_godot(exe,'confrontar.gd',PARTS,output)
        summary=json.loads((output/'payloads.json').read_text())
        if len(summary['records'])!=4*len(REGIONS)+3 or summary['failures']:
            raise RuntimeError('Mismatched or incomplete payload check')
        summary['stored_bytes']={p.name:p.stat().st_size for _,p in files if p.suffix=='.res'}
        if args.report:
            args.report.parent.mkdir(parents=True,exist_ok=True)
            args.report.write_text(json.dumps(summary,indent=2)+'\n',encoding='utf8',newline='\n')
        print('Packaged resource bytes',sum(summary['stored_bytes'].values()))

if __name__=='__main__':main()
