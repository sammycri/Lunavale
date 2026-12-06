"""Re-run the E9 paired calendar checks with isolated profiles.
Requires separate prepared 'base' (prior UI) and 'integrada' (shipping UI)
snapshots. Texture loading fix must be included in both.
"""
import argparse
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
PREVIOUS = ROOT / "docs/evidence/e8_festivais"
CAPTURE = PREVIOUS / "base/capturar_windows.py"
CHECK = PREVIOUS / "longevidade/conferir.py"

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("godot", type=Path)
    parser.add_argument("base", type=Path)
    parser.add_argument("integrada", type=Path)
    parser.add_argument("saida", type=Path)
    parser.add_argument("--cadence",action="store_true",help="One simulation step per drawn frame")
    args = parser.parse_args()
    dest=args.saida.resolve()
    base=args.base.resolve()
    final=args.integrada.resolve()
    godot=args.godot.resolve()
    if not godot.is_file() or base==final:
        parser.error("Informe o executável e duas versões distintas.")
    for folder in (base,final):
        if not (folder/"longevidade-fixture.json").is_file():
            parser.error("Prepare as duas versões primeiro.")
    if any(dest.is_relative_to(p) for p in (ROOT,base,final)):
        parser.error("Escolha uma pasta de saída separada.")
    dest.mkdir(parents=True,exist_ok=False)
    result=dest/"registro"
    def run(command,cwd=ROOT):
        subprocess.run([sys.executable,"-X","utf8",*map(str,command)],cwd=cwd,check=True)
    run([CHECK,final,result/"origem-inicial.json"])
    paths=[]
    for tag,script,snapshot in (("anterior","circuito.gd",base),("atual","dispositivos.gd",final)):
        path=(HERE/script).relative_to(ROOT)
        missing=[f for f in {"circuito.gd",script} if (snapshot/path.parent/f).read_bytes()!=(HERE/f).read_bytes()]
        if missing:raise RuntimeError(missing)
        output=dest/tag
        extra=["--cadence"] if args.cadence else []
        run([CAPTURE,"--timeout","18000",godot,"res://"+path.as_posix(),output,"--photos",*extra],snapshot)
        paths.append(tag+"="+str(output))
    run([HERE/"apurar.py",result,*paths])
    run([CHECK,final,result/"origem-final.json"])

if __name__=="__main__":
    main()
