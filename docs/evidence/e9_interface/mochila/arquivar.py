"""Archive representative unchanged frames and machine-readable observations."""
import argparse
from pathlib import Path
import json
import shutil

HERE=Path(__file__).resolve().parent
PAIRS=[
    "normal-mochila","pequena-bau","pequena-cozinha","normal-colecao",
    "normal-enxada","ampliada-reserva","normal-venda","ampliada-loja","ampliada-confirma",
]
OTHER=[
    "ampliada-mochila","normal-oficio","ampliada-opala","normal-vitral","normal-pistas",
    "normal-vazia","normal-saldo","normal-reserva","ampliada-isca","normal-ferraria",
    "normal-contrato","normal-movendo",
]
REPORTS={
    "entradas/acoes.json":"acoes.json",
    "comercio/balcao.json":"balcao.json",
    "janelas/tamanhos.json":"tamanhos.json",
    "custo/custo.json":"custo.json",
    "antes/registro.json":"antes.json",
    "depois/registro.json":"depois.json",
    "icones-antes/catalogo.json":"catalogo-antes.json",
    "icones-depois/catalogo.json":"catalogo-depois.json",
}


def main():
    p=argparse.ArgumentParser()
    p.add_argument("output",type=Path,help="Output of executar.py")
    p.add_argument("--series",choices=["regular","soak","smoke"],default="regular")
    p.add_argument("--to",type=Path,default=HERE/"registro")
    args=p.parse_args()
    report=f"execucao-{args.series}.json"
    execution=json.loads((args.output/report).read_text(encoding="utf8"))
    if not execution["runs"] or any(item["exit"] for item in execution["runs"]):
        raise SystemExit("A série registrou falhas. Consulte os arquivos no diretório da execução.")
    folder=args.to
    manifest={report:report}
    if args.series!="regular":
        outcome=json.loads((args.output/"uso/uso.json").read_text(encoding="utf8"))
        if not outcome["completed"] or outcome["issues"] or outcome["elapsed_s"]<outcome["target_s"]:
            raise SystemExit("Ensaio interrompido ou incompleto.")
        manifest["uso/uso.json"]="uso.json" if args.series=="soak" else "ensaio-curto.json"
    else:
        manifest.update(REPORTS)
        for tag in ("antes","depois"):
            for image in PAIRS+(OTHER if tag=="depois" else []):
                file=f"{tag}/{image}.png"
                manifest[file]=file
            manifest[f"icones-{tag}/catalogo.png"]=f"{tag}/catalogo.png"
        for file in (args.output/"comercio").glob("*.png"):
            manifest[f"comercio/{file.name}"]=f"comercio/{file.name}"
    missing=[name for name in manifest if not (args.output/name).is_file()]
    if missing:
        raise SystemExit(f"A série deixou de produzir {missing}")
    folder.mkdir(parents=True,exist_ok=True)
    (folder/".gdignore").touch()
    for file,out in manifest.items():
        target=folder/out
        target.parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(args.output/file,target)
    if folder.resolve() == (HERE/"registro").resolve() and (folder/"execucao-regular.json").exists():
        import relatorio
        relatorio.main()
    print(f"{len(manifest)} registros em {folder}")


if __name__=="__main__":
    main()
