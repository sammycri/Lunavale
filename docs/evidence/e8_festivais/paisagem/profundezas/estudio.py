"""Prepare a small disposable project with a landscape layer for review."""
import argparse,sys,subprocess,shutil,tempfile,re,os
from pathlib import Path
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parents[1]/'desempenho'))
from laboratorio import setup,PROJECT,BASE
REL=HERE.relative_to(PROJECT)
def prepare(where,paint=True):
    setup(where,True)
    dst=where/REL;dst.mkdir(parents=True,exist_ok=True)
    for f in HERE.glob('*.gd'):shutil.copy2(f,dst/f.name)
def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('exe',type=Path)
    parser.add_argument('out',type=Path)
    parser.add_argument('flags',nargs=argparse.REMAINDER)
    args=parser.parse_args()
    with tempfile.TemporaryDirectory(prefix='ValeLandscape') as tmp:
        src=Path(tmp)/'estudo'
        layer='landscape/light' if '--original' in args.flags else 'landscape/depths'
        prepare(src,paint=layer=='festivals' and '--original' not in args.flags)
        p=src/'scripts/release_campaign.gd'
        text=re.sub(r'^extends "[^"]+"','extends "res://scripts/'+layer+'/campaign.gd"',p.read_text('utf8'),count=1)
        p.write_text(text,encoding='utf8',newline='\n')
        script='mapas'
        for flag in args.flags:
            if flag.startswith('--ensaio='):
                script=flag.partition('=')[2]
        if script not in ('mapas','pulsos','caminhar','tempos','verificar','visita','inventario'):
            raise ValueError('Unknown lab scene')
        if '--sem-janela' in args.flags:
            output=args.out.resolve()
            output.mkdir(parents=True,exist_ok=True)
            where=str(Path(tmp).resolve()/'profile')
            env=dict(os.environ,APPDATA=where,XDG_DATA_HOME=where,HOME=where,
                     LUNAVALE_E8_PROFILE=where,LUNAVALE_E8_OUTPUT=str(output))
            cmd=[str(args.exe.resolve()),'--headless','--fixed-fps','60',
                 '--script','res://'+REL.as_posix()+'/'+script+'.gd','--',*args.flags]
            out=subprocess.run(cmd,cwd=src,check=True,env=env,stdout=subprocess.PIPE,
                               stderr=subprocess.STDOUT,text=True,encoding='utf8',errors='replace',timeout=160)
            if 'ERROR:' in out.stdout:
                (output/'godot.log').write_text(out.stdout,encoding='utf8')
                raise RuntimeError(out.stdout[:1100])
            return
        cmd=[sys.executable,'-X','utf8',str(PROJECT/BASE/'capturar_windows.py'),str(args.exe.resolve()),'res://'+REL.as_posix()+'/'+script+'.gd',str(args.out.resolve()),*args.flags]
        subprocess.run(cmd,cwd=src,check=True)
if __name__=='__main__':main()
