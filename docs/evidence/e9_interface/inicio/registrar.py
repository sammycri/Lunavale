"""Verifica as tomadas de início e guarda as provas sem os perfis temporários."""
from argparse import ArgumentParser
from hashlib import sha256
import json
from pathlib import Path
import re
import shutil

RELEASE = "res://scenes/release.tscn"
LEGACY = "res://scenes/main.tscn"
FRAMES = ["nova", "atalho", "historico", "somente_historico", "continuar"]
CASES = ["criar_historico", "criar_campanha", "retomar_historico", "retomar_campanha"]


def digest(p):
    return sha256(p.read_bytes()).hexdigest()


def check(condition, reason):
    if not condition:
        raise ValueError(reason)


def main():
    p = ArgumentParser(description=__doc__)
    p.add_argument("destino", type=Path)
    p.add_argument("lotes",type=Path,nargs="+")
    opts=p.parse_args()
    from_run={}
    where={}
    versions=set()
    for folder in opts.lotes:
        trial=json.loads((folder/"inicio.json").read_text(encoding="utf-8"))
        versions.add(trial["godot"])
        for name,res in trial["ensaios"].items():
            check(name not in where, "Ensaio duplicado")
            where[name]=folder
            from_run[name]=res
    check(len(versions)==1 and set(from_run)==set(FRAMES+CASES),"Conjunto incompleto")
    for name in FRAMES:
        image=from_run[name]
        target=LEGACY if name=="historico" else RELEASE
        log=(where[name]/name/"godot.log").read_text(encoding="utf-8")
        lines=[x for x in log.splitlines() if x.startswith("Loading resource: "+target)]
        check(len(lines)==1,"Cena ausente na saída da Godot")
        image["carregamento"]=lines[0]
        check(image["cena_carregada"]==target and image["quadros"]==20,"Tomada inválida")
        args=["--path","."]
        if name in ("atalho","historico"):
            args.append(target)
        check(image["argumentos_de_selecao"]==args,"Seleção de cena alterada")
        check(image["imagem"]==digest(where[name]/(name+".png")),"Tomada divergente")
    for name in CASES:
        check(not from_run[name]["falhas"],"Verificação reprovada "+name)
    solo=from_run["somente_historico"]["saves"]
    both=from_run["continuar"]["saves"]
    check(len(solo)==2 and len(both)==4 and all(both[k]==v for k,v in solo.items()),"Perfis incompletos")
    cfg=Path("project.godot")
    info=cfg.read_text(encoding="utf-8")
    keys={k:re.search(r"^"+re.escape(k)+r'="([^"]+)"',info,re.M)[1] for k in ("run/main_scene","run/main_scene.lunavale_release")}
    check(all(v==RELEASE for v in keys.values()),"Cena inicial divergente")
    scans={}
    reads=[]
    for loc in ["scripts","tests","tools","addons"]:
        refs=0
        for file in Path(loc).rglob("*"):
            if file.suffix.lower() not in {".gd",".py",".ps1",".sh"}:
                continue
            t=file.read_text(encoding="utf-8",errors="replace")
            refs+=int(LEGACY in t)
            if "run/main_scene" in t:
                reads.append(file.as_posix())
        scans[loc]=refs
    payload={
        "godot":next(iter(versions)),"chaves":keys,
        "arquivos_com_referencia_explicita_a_e1":scans,"leitura_da_chave":sorted(reads),
        "arquivos":{key:digest(Path(key)) for key in ("project.godot","tools/play.ps1","scenes/release.tscn","scenes/main.tscn")},
        "tomadas":len(FRAMES),"verificacoes":sum(len(from_run[k]["verificacoes"]) for k in CASES),
        "ensaios":from_run,
    }
    record=json.dumps(payload,ensure_ascii=False,indent=2)+"\n"
    check(not re.search(r"\b[A-Za-z]:[\\/]|/Users/|/home/",record,re.I),"Dados locais no registro")
    opts.destino.mkdir(parents=True,exist_ok=True)
    (opts.destino/"resultado.json").write_text(record,encoding="utf-8")
    for name in ("nova","continuar"):
        shutil.copyfile(where[name]/(name+".png"),opts.destino/(name+".png"))
    print("Seleção de cena, perfis e tomadas conferidos.")


if __name__=="__main__":
    main()
