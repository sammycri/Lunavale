"""Testa a escolha da cena pela Godot em um desktop e um perfil separados."""
from argparse import ArgumentParser
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import uuid
import win32con
import win32event
import win32process
import win32service

HERE = Path("docs/evidence/e9_interface/inicio")
RELEASE = "res://scenes/release.tscn"
LEGACY = "res://scenes/main.tscn"
SCRIPT = f"res://{HERE.as_posix()}/perfis.gd"


def launch(command, env):
    # Same isolated desktop strategy as the E8 capture driver.
    surface = "LunavaleBoot" + uuid.uuid4().hex
    permissions = (win32con.DESKTOP_CREATEWINDOW |
                   win32con.DESKTOP_READOBJECTS | win32con.DESKTOP_WRITEOBJECTS)
    desktop = win32service.CreateDesktop(surface, 0, permissions, None)
    try:
        startup=win32process.STARTUPINFO()
        startup.lpDesktop=surface
        proc, thread, _, _ = win32process.CreateProcess(
            command[0],subprocess.list2cmdline(command),None,None,False,
            win32con.CREATE_NO_WINDOW | win32con.CREATE_UNICODE_ENVIRONMENT,
            env,str(Path.cwd()),startup)
        thread.Close()
        try:
            if win32event.WaitForSingleObject(proc,160_000)==win32event.WAIT_TIMEOUT:
                raise TimeoutError("A instância não encerrou após a tomada.")
            status=win32process.GetExitCodeProcess(proc)
            if status:
                raise RuntimeError(f"A instância encerrou com código {status}.")
        finally:
            if win32event.WaitForSingleObject(proc,0)==win32event.WAIT_TIMEOUT:
                win32process.TerminateProcess(proc,124)
                win32event.WaitForSingleObject(proc,5000)
            proc.Close()
    finally:
        desktop.CloseDesktop()


def digest(p):
    return sha256(p.read_bytes()).hexdigest()


def report(path, data):
    path.write_text(json.dumps(data,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")


def log(path):
    text=path.read_text(encoding="utf-8")
    if re.search(r"SCRIPT ERROR:|^ERROR:|^WARNING:|leaked",text,flags=re.M):
        raise RuntimeError(f"Examine as mensagens de {path.name}.")
    return text


def state(profile):
    values={}
    for f in list(profile.rglob("*.json"))+list(profile.rglob("preferences.cfg")):
        if f.name=="preferences.cfg":
            name=("campaign/" if f.parent.name=="campaign" else "")+f.name
            values[name]=digest(f)
        if f.name=="state.json" and f.parent.name=="campaign":
            values["campaign/state.json"]=digest(f)
        if f.name=="lunavale_v1.json":
            values[f.name]=digest(f)
    return values


def capture(engine, output, profile, name, style, data):
    target=output/name
    target.mkdir()
    path=target/"godot.log"
    fixed=["--display-driver","windows","--rendering-method","gl_compatibility",
           "--audio-driver","Dummy","--disable-vsync","--verbose",
           "--log-file",str(path),"--quit-after","20","--fixed-fps","30",
           "--write-movie",str(target/"quadro.png")]
    env=dict(os.environ, APPDATA=str(profile))
    expected=LEGACY if style=="historico" else RELEASE
    args=["--path","."]
    entry="godot --path ."
    if style=="direto":
        launch([str(engine),*args,*fixed],env)
    else:
        exe=shutil.which("pwsh.exe") or shutil.which("powershell.exe")
        if not exe:
            raise RuntimeError("O teste dos atalhos requer PowerShell.")
        forwarded = target/"parametros.json"
        env.update(LUNAVALE_BOOT_ENGINE=str(engine),LUNAVALE_BOOT_ARGS=json.dumps(fixed),
                   LUNAVALE_BOOT_OUTPUT=str(forwarded))
        options=["-LegacyE1"] if style=="historico" else []
        entry=" ".join(["tools/play.ps1",*options])
        launch([exe,"-NoProfile","-NonInteractive","-File","tools/play.ps1",
                "-GodotPath",str((HERE/"captura.ps1").resolve()),*options],env)
        raw=json.loads(forwarded.read_text(encoding="utf-8-sig"))
        if raw!=["--path",str(Path.cwd()),expected]:
            raise ValueError("O atalho encaminhou outra pasta ou cena.")
        args.append(expected)
    output_log=log(path)
    names=re.findall(r"Loading resource: (res://scenes/(?:main|release)\.tscn)",output_log)
    if names != [expected]:
        raise ValueError(f"Cenas da tomada {name} {names}")
    frames=sorted(target.glob("quadro*.png"))
    if len(frames)<10:
        raise ValueError(f"Poucos quadros na tomada {name}.")
    final=output/(name+".png")
    shutil.copyfile(frames[-1],final)
    data[name]={"inicio":entry,"argumentos_de_selecao":args,"cena_carregada":names[0],
                "quadros":len(frames),"imagem":digest(final),"saves":state(profile)}


def prepare(engine, output, profile, tag, mode, data):
    dest=output/(tag+".json")
    path=output/(tag+".log")
    env=dict(os.environ, APPDATA=str(profile), LUNAVALE_BOOT_PROFILE=str(profile),
             LUNAVALE_BOOT_RECORD=str(dest))
    launch([str(engine), "--headless", "--audio-driver", "Dummy", "--path",".",
            "--log-file",str(path), "--script",SCRIPT, "--",mode],env)
    log(path)
    data[tag]=json.loads(dest.read_text(encoding="utf-8"))
    if data[tag]["falhas"]:
        raise ValueError("Prova de perfil reprovada.")


def verify(engine,out,profile,data):
    prepare(engine,out,profile,"criar_historico","historico",data)
    legacy = state(profile)
    if set(legacy) != {"lunavale_v1.json","preferences.cfg"}:
        raise ValueError(f"Progresso histórico inesperado {legacy.keys()}")
    capture(engine,out,profile,"somente_historico","direto",data)
    if any(state(profile).get(k)!=v for k,v in legacy.items()):
        raise ValueError("O início padrão modificou o perfil histórico.")
    prepare(engine,out,profile,"criar_campanha","normal",data)
    combined=state(profile)
    if any(combined.get(k)!=v for k,v in legacy.items()):
        raise ValueError("A criação da campanha modificou o perfil histórico.")
    if set(combined) != set(legacy) | {"campaign/state.json","campaign/preferences.cfg"}:
        raise ValueError("A campanha gravou os dados em outra pasta.")
    capture(engine,out,profile,"continuar","direto",data)
    if state(profile)!=combined:
        raise ValueError("O início padrão modificou progresso ou preferências.")
    prepare(engine,out,profile,"retomar_historico","historico",data)
    after_old=state(profile)
    if any(after_old.get(k)!=v for k,v in combined.items() if k not in legacy):
        raise ValueError("A retomada histórica modificou a campanha.")
    prepare(engine,out,profile,"retomar_campanha","normal",data)
    if any(state(profile).get(k)!=after_old[k] for k in legacy):
        raise ValueError("A retomada da campanha modificou o progresso histórico.")


def run():
    parser=ArgumentParser(description=__doc__)
    parser.add_argument("engine",type=Path)
    parser.add_argument("destino",type=Path)
    parser.add_argument("--breve",action="store_true")
    parser.add_argument("--perfis",action="store_true")
    opts=parser.parse_args()
    engine=opts.engine.resolve()
    out=opts.destino.resolve()
    if not Path("project.godot").is_file() or out.is_relative_to(Path.cwd()):
        parser.error("Execute na pasta do projeto com destino externo.")
    if not engine.stem.endswith("_console"):
        engine=engine.with_name(engine.stem+"_console.exe")
    out.mkdir(parents=True,exist_ok=False)
    data={}
    with tempfile.TemporaryDirectory(prefix="perfil-inicio-",dir=out) as temp:
        profile=Path(temp)
        if not opts.perfis:
            capture(engine,out,profile,"nova","direto",data)
            capture(engine,out,profile,"atalho","atalho",data)
            capture(engine,out,profile,"historico","historico",data)
        if not opts.breve:
            verify(engine,out,profile,data)
    report(out/"inicio.json",{"godot":subprocess.check_output([engine,"--version"],encoding="ascii").strip(),
                             "ensaios":data})


if __name__=="__main__":
    run()
