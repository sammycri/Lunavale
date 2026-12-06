"""Prepare two temporary projects and compare routes, interactions and frames."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import platform
import shutil
import subprocess
import sys
import tempfile


HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[3]
REL = HERE.relative_to(PROJECT)
BASE = REL.parent / "base"
PATCH = HERE / "proposta.diff"


def link(target, link_path):
    if os.name == "nt":
        def quote(value):
            return "'" + str(value).replace("'", "''") + "'"
        statement = ("$ErrorActionPreference='Stop'; $null=New-Item -ItemType Junction -Path "
                     + quote(link_path) + " -Target " + quote(target))
        subprocess.run(["powershell","-NoProfile","-NonInteractive","-Command",statement],check=True)
    else:
        link_path.symlink_to(target, target_is_directory=True)


def setup(folder, changed):
    folder.mkdir()
    shutil.copy2(PROJECT / "project.godot", folder)
    for name in ("scenes", "scripts"):
        shutil.copytree(PROJECT / name, folder / name)
    (folder / ".godot").mkdir()
    for name in ("uid_cache.bin","global_script_class_cache.cfg","scene_groups_cache.cfg"):
        f=PROJECT / ".godot" / name
        if f.exists():
            shutil.copy2(f,folder / ".godot")
    # Read-only use. Runtime commands never invoke editor import on the links.
    for name in ("assets","tests","addons",".godot/imported"):
        target=PROJECT/name
        if not target.is_dir():
            raise ValueError(f"Falta {target}. Importe antes os recursos no projeto.")
        link(target,folder/name)
    for branch in (BASE,REL):
        (folder/branch).mkdir(parents=True)
        for f in (PROJECT/branch).iterdir():
            if f.suffix in (".gd",".py"):
                shutil.copy2(f,folder/branch)
    (folder/"docs"/".gdignore").write_text("")
    # Reconstruct the other side whether the candidate is already integrated
    # or still a proposal. Conflicting sources stop the run before evaluation.
    have_change=(folder/"scripts"/"route_clearance.gd").exists()
    if changed!=have_change:
        cmd=["git","apply"]
        if have_change: cmd+=["--reverse"]
        subprocess.run([*cmd,"--check",str(PATCH)],cwd=folder,check=True)
        subprocess.run([*cmd,str(PATCH)],cwd=folder,check=True)
    snapshot={}
    for f in json.loads((HERE/"manifesto.json").read_text("utf8")):
        path=folder/f
        if path.exists():
            snapshot[f]=hashlib.sha256(path.read_text("utf8").encode()).hexdigest()
    (folder/"fontes.json").write_text(json.dumps(snapshot,indent=2)+"\n",encoding="utf8")


def invoke(project, executable, script, destination, env=None, arguments=(), gpu=False):
    destination.mkdir(parents=True,exist_ok=True)
    script = 'res://' + script.as_posix()
    with tempfile.TemporaryDirectory(prefix="LunavaleRouteProfile") as profile:
        effective = dict(os.environ, APPDATA=profile, XDG_DATA_HOME=profile,
                         XDG_CONFIG_HOME=profile, XDG_CACHE_HOME=profile,
                         LUNAVALE_E8_PROFILE=profile,LUNAVALE_E8_OUTPUT=str(destination))
        if env: effective.update(env)
        if gpu:
            cmd=[sys.executable,"-X","utf8",str(project/BASE/"capturar_windows.py"),
                 str(executable),script,str(destination),*arguments]
        else:
            cmd=[str(executable),"--headless","--path",".","--script",script,"--",*arguments]
        proc=subprocess.run(cmd,env=effective,text=True,encoding="utf8",errors="replace",
                            timeout=900,cwd=project,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        log=destination/(script.rsplit("/",1)[-1]+".log")
        log.write_text(proc.stdout,encoding="utf8")
        if proc.returncode or "SCRIPT ERROR:" in proc.stdout or "\nERROR:" in proc.stdout:
            raise RuntimeError(f"Falha no diagnóstico. Consulte {log}\n{proc.stdout[-500:]}")
        print(f"{project.name} · {destination.name} · {script.rsplit('/',1)[-1]}",flush=True)


def verify(a,b):
    def read(where,name):
        return json.loads((where/name).read_text(encoding="utf8"))
    lhs=read(a,"rotas.json")
    rhs=read(b,"rotas.json")
    def paths(d):
        return [tuple(row[k] for k in ("view","step","npc","region","from","target","route"))
                for row in d["samples"]]
    if lhs['traces']!=rhs['traces'] or paths(lhs)!=paths(rhs):
        raise ValueError("Mudança em trajetórias ou na simulação.")
    def interactions(d):
        return [(row['view'],row['cases'],row['sha256']) for row in d]
    if interactions(read(a,"alcance.json"))!=interactions(read(b,"alcance.json")):
        raise ValueError("A seleção do alvo mudou.")
    if read(a,"replay.json")["mismatch"] or read(b,"replay.json")["mismatch"]:
        raise ValueError("O replay de caminhos divergiu.")
    ga,gb=read(a,"grupo.json"),read(b,"grupo.json")
    if ga['starts']!=gb['starts'] or ga['failures'] or gb['failures']:
        raise ValueError("Ausência ou origem incorreta na chegada de grupo.")
    for leg in ('arrive','return'):
        if (ga[leg]['sha256']!=gb[leg]['sha256'] or ga[leg]['arrivals']!=gb[leg]['arrivals']
                or len(ga[leg]['arrivals'])!=6):
            raise ValueError("Divergência na chegada em grupo.")
    if paths({'samples':ga['paths']})!=paths({'samples':gb['paths']}):
        raise ValueError("A rota de um visitante mudou.")
    d=read(b,"diferencial.json")
    if d["differences"] or not d["routes"] or not d["positions"]:
        raise ValueError("Falha no ensaio diferencial.")
    print(f"PASS · {len(lhs['samples'])} caminhos reais, {d['positions']} posições, "
          f"{d['routes']} caminhos adicionais.",flush=True)


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("godot",type=Path)
    ap.add_argument("--gpu",type=int,default=0,help="pares de medições, Windows + pywin32")
    ap.add_argument("--gpu-only",action="store_true")
    ap.add_argument("--loops",type=int,default=5)
    ap.add_argument("--output",type=Path,help="pasta de resultados, deve ser nova")
    args=ap.parse_args()
    executable=args.godot.resolve()
    if not executable.is_file():
        ap.error("Informe o executável do Godot.")
    if args.gpu_only and args.gpu<1:
        ap.error("--gpu-only exige --gpu positivo.")
    if args.gpu and platform.system()!="Windows":
        ap.error("--gpu usa uma área de trabalho isolada do Windows.")
    temp=Path(tempfile.mkdtemp(prefix="LunavaleRouteLab")).resolve()
    output=args.output.resolve() if args.output else temp/"resultados"
    output.mkdir()
    print(f"Laboratório em {temp}, resultados em {output}",flush=True)
    old,new=temp/"anterior",temp/"proposta"
    for folder,changed in ((old,False),(new,True)):
        setup(folder,changed)
        (output/folder.name).mkdir()
        shutil.copy2(folder/"fontes.json",output/folder.name)
    router=(old/"scripts"/"npc_routine.gd").read_text("utf8")
    (new/"unmodified_router.gd").write_text(router.replace("class_name NPCRoutine",""),
                                             encoding="utf8",newline="\n")
    def run(f,script,env=None):
        invoke(f,executable,REL/script,output/f.name,env)
    if not args.gpu_only:
        for f in (old,new):
            run(f,'capturar_rotas.gd')
            run(f,'alcance.gd')
            run(f,'grupo.gd')
            run(f,'repetir.gd',{'LUNAVALE_E8_REQUESTS':str(output/old.name/'rotas.json'),
                                'LUNAVALE_E8_LOOPS':str(args.loops)})
        run(new,'equivalencia.gd')
        verify(output/old.name,output/new.name)
    for round_index in range(args.gpu):
        for f in ((old,new) if round_index%2==0 else (new,old)):
            invoke(f,executable,BASE/'paisagem.gd',output/f.name/f'gpu-{round_index+1}',
                   arguments=('--longo','--medir'),gpu=True)
    print(f"Concluído em {output}",flush=True)


if __name__=="__main__":
    main()

