"""Film either edition of Lunavale on a private Windows desktop."""
from pathlib import Path
import argparse
import hashlib
import json
import shutil
import subprocess
import sys
import tempfile

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[3]
DRIVER=ROOT/"docs/evidence/e8_festivais/base/capturar_windows.py"
KEYS=[
    "project.godot",
    "scenes/release.tscn",
    "scripts/release_campaign.gd",
    "scripts/main.gd",
    "scripts/vertical_slice_main.gd",
    "scripts/interface.gd",
    "scripts/inventory_view.gd",
    "scripts/e3_town_square.gd",
    "tests/real_input_driver.gd",
    "tests/test_e2_opening_story.gd",
    "tests/test_e3_community_garden.gd",
]


def digest(path):
    with Path(path).open("rb") as file:
        return hashlib.file_digest(file,"sha256").hexdigest()


def identify(project,output):
    """Identify a subset of the game sources and the exact filming script."""
    paths=[project/path for path in KEYS]
    paths+=sorted((project/"scripts/interface/cartografia").glob("*.gd"))
    sums={p.relative_to(project).as_posix():digest(p) for p in paths}
    record=dict(sha256=sums,camera=digest(HERE/"filmar.gd"),desktop=digest(DRIVER))
    (output/"fontes.json").write_text(json.dumps(record,indent=2)+"\n",encoding="utf8",newline="\n")


def run(engine,output,antes=None):
    project=antes.resolve() if antes else ROOT
    output=output.resolve()
    engine=engine.resolve()
    if not (project/"project.godot").is_file() or not engine.is_file():
        raise ValueError("Confira os caminhos do projeto e do executável do Godot.")
    output.mkdir(parents=True,exist_ok=True)
    if (output/"frames").exists():
        raise ValueError("A filmadora precisa de uma pasta de saída sem outra gravação.")
    identify(project,output)
    def start(file,*args):
        subprocess.run([sys.executable,"-X","utf8",str(DRIVER),"--timeout","1500","--movie","30","--avi",
            str(engine),"res://"+file.relative_to(project).as_posix(),str(output),*args],check=True,cwd=project)
    if antes:
        with tempfile.TemporaryDirectory(prefix="lunavale-filme-",dir=project) as workspace:
            target=Path(workspace)/"filmar.gd"
            shutil.copyfile(HERE/"filmar.gd",target)
            start(target,"--before")
    else:
        start(HERE/"filmar.gd")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("engine",type=Path)
    p.add_argument("output",type=Path)
    p.add_argument("--antes",type=Path,help="Cópia do projeto anterior à troca da interface.")
    run(**vars(p.parse_args()))
