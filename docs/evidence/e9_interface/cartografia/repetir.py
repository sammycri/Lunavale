"""Repete as provas da carta do vale em uma área de trabalho privada no Windows."""
from argparse import ArgumentParser
import importlib.util
import json
from pathlib import Path

RUNNER = Path("docs/evidence/e8_festivais/base/capturar_windows.py")
CURRENT = Path("docs/evidence/e9_interface/cartografia")
FUNCTIONAL = ["validar", "trilhas", "abismo", "jornada", "escala"]
STILLS = ["vistas", "arredores"]


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("engine", type=Path)
    parser.add_argument("saida", type=Path)
    parser.add_argument("--candidate", action="store_true")
    parser.add_argument("--sem-fotos", action="store_true")
    parser.add_argument("--script", choices=FUNCTIONAL+STILLS, action="append")
    args = parser.parse_args()
    work = args.saida.resolve()
    if work.is_relative_to(Path.cwd()) or not RUNNER.exists():
        raise ValueError("Rode na pasta do projeto com destino em uma pasta externa.")
    work.mkdir(parents=True, exist_ok=False)
    spec = importlib.util.spec_from_file_location("sessao_privada", RUNNER)
    runner = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(runner)
    results = {"cena": "candidata" if args.candidate else "normal", "lotes": {}}
    names = args.script or (FUNCTIONAL if args.sem_fotos else FUNCTIONAL + STILLS)
    for name in names:
        target = work/name
        code = runner.run(args.engine.resolve(), f"res://{CURRENT.as_posix()}/{name}.gd",
                          target, ["--candidate"] if args.candidate else [], 300)
        log = (target/"godot.log").read_text(encoding="utf-8")
        ok = code == 0 and "0 falhas." in log and "ERROR:" not in log and "leaked" not in log
        results["lotes"][name] = ok
        (work/"lotes.json").write_text(json.dumps(results, indent=2)+"\n", encoding="utf-8")
        print(name, "aprovado" if ok else "rever", flush=True)
    return int(not all(results["lotes"].values()))


if __name__ == "__main__":
    raise SystemExit(main())
