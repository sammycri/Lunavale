"""Build the portable test project in an empty directory. The only game
sources are the audible valley bank, its loader, and the synthesis baseline.
Use --baseline to estimate the packaging overhead alone (not for timings).
"""
import argparse, re, shutil
from pathlib import Path

here = Path(__file__).resolve().parent
root = here.parents[3]
parser = argparse.ArgumentParser()
parser.add_argument("directory", type=Path)
parser.add_argument("--baseline", action="store_true")
args = parser.parse_args()
project = args.directory.resolve()
project.mkdir(parents=True, exist_ok=False)

def copy(src, name):
    dst = project / name
    dst.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, dst)

for name in ("scripts/soundscape.gd","scripts/vertical_slice_sound.gd"):
    copy(root/name, name)
    copy(root/(name+".uid"), name+".uid")
copy(root/"assets/icon.svg","icon.svg")
copy(here/"suite.tscn", "suite.tscn")
copy(here/"fixture.cfg", "project.godot")
copy(root/"tests/fixtures/audio_bank.gd","suite.gd")
if args.baseline:
    script = project/"suite.gd"
    script.write_text(script.read_text(encoding="utf8").replace("audio/prepared_vale.gd","vertical_slice_sound.gd"),encoding="utf8")
else:
    for name in ("scripts/audio/vale_bank.gd","scripts/audio/prepared_vale.gd"):
        copy(root/name,name)
        copy(root/(name+".uid"), name+".uid")
    name = "assets/audio/vale/sons_do_vale.res"
    copy(root/name,name)
    (project/"tools").mkdir()
    copy(here/"gerar.gd","tools/gerar.gd")

config = (root/"export_presets.cfg").read_text(encoding="utf8")
sections = re.findall(r"\[preset\.([0-9]+)\]\n(.*?)(?=\n\[preset\.[0-9]+\]|\Z)",config,re.S)
result=[]
for i,part in sections:
    if not re.search(r'^name="(Web|Android)"$',part,re.M):
        continue
    n=str(len(result))
    part=part.replace("[preset."+i+".options]","[preset."+n+".options]")
    part=part.replace("com.lunavale.game","org.lunavale.qa.valesound")
    part=part.replace('package/name="Lunavale"','package/name="Lunavale Sound Bench"')
    result.append("[preset."+n+"]\n"+part)
assert len(result)==2 and any("org.lunavale.qa.valesound" in p for p in result)
(project/"export_presets.cfg").write_text("\n".join(result),encoding="utf8")
print(project)
