"""Recover exact existing Workbench exports by the recorded ID, no draw calls."""
from pathlib import Path
import hashlib
import json
import urllib.request
HERE=Path(__file__).resolve().parent
ID="b00aab99-9418-42b9-bc41-e5b6daae8c57"
base=f"https://api.pixellab.ai/mcp/pixel-tools/{ID}/"
exports=[]
for name in ("core","near-arm","far-arm","arms","body","primary-front","free-palm"):
    for remote,local in (("full.png",name.replace("-","_")+".png"),("layers.npz",name.replace("-","_")+"_layers_original.npz")):
        url=base+f"assets/l-late-inert-{name}/{remote}"
        path=HERE/local
        if not path.exists(): path.write_bytes(urllib.request.urlopen(url).read())
        exports.append({"url":url,"path":local,"sha256":hashlib.sha256(path.read_bytes()).hexdigest(),"bytes":path.stat().st_size})
path=HERE/"recipe_server_original.json"
if not path.exists(): path.write_bytes(urllib.request.urlopen(base+"recipe.json").read())
exports.append({"url":base+"recipe.json","path":path.name,"sha256":hashlib.sha256(path.read_bytes()).hexdigest(),"bytes":path.stat().st_size})
(HERE/"original_exports.json").write_text(json.dumps({"drawing_id":ID,"files":exports},indent=2)+"\n",encoding="utf-8")
print(json.dumps({"recovered":len(exports),"drawing_id":ID}))
