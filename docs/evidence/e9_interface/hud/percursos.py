"""Executa os percursos publicados sobre uma cópia descartável com a HUD E9."""
from argparse import ArgumentParser
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys


SOURCES = {
    "test_e7_lake_pier": [
        "E7_PIER_PROFILE",
        "E7_PIER_OUTPUT"
    ],
    "test_e7_loot_origin": [
        "E2_TEST_APPDATA",
        "E7_LOOT_PHOTOS"
    ],
    "test_e7_aurora_duel": [
        "E7_DUEL_QA",
        "E7_DUEL_CAPTURE"
    ],
    "test_e7_tool_pointer_mining": [
        "TOOL_PROFILE",
        "TOOL_PHOTOS"
    ],
    "test_e7_aurora_pool": [
        "AURORA_POOL_PROFILE",
        "AURORA_POOL_OUTPUT"
    ],
    "test_e7_plaza_signs": [
        "E7_PLAZA_PROFILE",
        "E7_PLAZA_OUTPUT"
    ],
    "test_e7_regional_signs": [
        "E7_PLAZA_PROFILE",
        "E7_PLAZA_OUTPUT"
    ],
    "test_e5_controls": [
        "E5_CONTROLS_APPDATA",
        "E5_CONTROLS_PHOTOS"
    ],
    "test_e7_vale_atlas": ["ATLAS_PROFILE", "ATLAS_CAPTURE"],
    "test_e7_dungeon_navigation": ["E7_DUNGEON_QA", "E7_DUNGEON_CAPTURE"],
    "test_e2_vale_interface": [
        "E2_TEST_APPDATA",
        "E2_PHOTOS"
    ]
}
HERE = Path("docs/evidence/e9_interface/hud")
ARCHIVE = Path("docs/evidence/e7_comparativo_20_dias/lunavale/partida-validada.zip")
RUNNER = Path("docs/evidence/e8_festivais/base/capturar_windows.py")


def bridge(folder, name):
    profile, out = SOURCES[name]
    src = f'''extends "res://tests/{name}.gd"

func _initialize() -> void:
\tOS.set_environment("LUNAVALE_{profile}", OS.get_environment("LUNAVALE_E8_PROFILE"))
\tOS.set_environment("LUNAVALE_{out}", OS.get_environment("LUNAVALE_E8_OUTPUT"))
\tsuper._initialize()
'''
    dst = HERE / f"ponte_{name}.gd"
    (folder / dst).write_text(src, encoding="utf-8")
    return "res://" + dst.as_posix()


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("engine", type=Path)
    parser.add_argument("work", type=Path, help="Diretório novo de trabalho fora do projeto.")
    parser.add_argument("names", nargs="*", help="Testes específicos. Vazio executa a série inteira.")
    parser.add_argument("--normal", action="store_true", help="Preserva a escolha da interface da campanha, sem forçar a candidata.")
    options = parser.parse_args()
    names = options.names or list(SOURCES)
    if not set(names) <= set(SOURCES):
        raise ValueError("Teste fora da lista de percursos da HUD.")
    origin = Path.cwd()
    engine = options.engine.resolve()
    temp = options.work.resolve()
    if temp.is_relative_to(origin) or not (origin / RUNNER).exists():
        raise ValueError("Execute na pasta canônica e escolha um destino separado.")
    temp.mkdir(parents=True, exist_ok=False)
    clone = temp / "copia"
    subprocess.run([sys.executable, str(HERE / "copia.py"), str(clone)], check=True)
    view = clone / "scripts/main.gd"
    content = view.read_text(encoding="utf-8")
    opt_in = "ui.crafted_ui = uses_crafted_interface()"
    if content.count(opt_in) != 1:
        raise RuntimeError("A seleção de interface da campanha mudou. Confira a cena antes do ensaio.")
    if not options.normal:
        view.write_text(content.replace(opt_in, "ui.crafted_ui = true"), encoding="utf-8", newline="\n")
    if "test_e7_aurora_pool" in names:
        (clone / ARCHIVE).parent.mkdir(parents=True,exist_ok=True)
        shutil.copy(origin / ARCHIVE, clone / ARCHIVE)
    spec = importlib.util.spec_from_file_location("sessao_privada", origin / RUNNER)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    os.chdir(clone)
    results = {}
    for name in names:
        destination = temp / name
        source = bridge(clone,name)
        extras = ["--e3-preview"] if name == "test_e5_controls" else []
        code = mod.run(engine,source,destination,extras,240)
        lines = (destination/"godot.log").read_text(encoding="utf-8").splitlines()
        proof = [s for s in lines if s.startswith("PASS")]
        if not proof:
            code = code or 1
        results[name] = {"status":code,"prova":proof[-1] if proof else ""}
    (temp/"percursos.json").write_text(json.dumps(results,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    return int(any(out["status"] for out in results.values()))


if __name__ == "__main__":
    sys.exit(main())
