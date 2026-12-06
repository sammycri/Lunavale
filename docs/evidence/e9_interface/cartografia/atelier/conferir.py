"""Verifica dois levantamentos e a recompilação dos recursos publicados."""
from argparse import ArgumentParser
from hashlib import sha256
import json
from pathlib import Path
import re

RID = re.compile(rb"PortableCompressedTexture2D_[0-9A-Za-z]+(?=\x00)")


def compare(a, b, pattern, count, packed=False):
    pairs = {}
    for file in sorted(a.glob(pattern)):
        x = file.read_bytes()
        y = (b/file.name).read_bytes()
        sx = RID.sub(b"PortableCompressedTexture2D_ID", x) if packed else x
        sy = RID.sub(b"PortableCompressedTexture2D_ID", y) if packed else y
        if sx != sy:
            raise ValueError(f"Conteúdo diferente em {file.name}.")
        entry = {"sha256":sha256(x).hexdigest()}
        if packed and x != y:
            entry["recompilado"] = sha256(y).hexdigest()
            entry["motivo"] = "identificador local gerado pelo Godot"
        pairs[file.name] = entry
    if len(pairs) != count:
        raise ValueError(f"Esperados {count} arquivos {pattern} em {a}.")
    return pairs


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("original", type=Path)
    parser.add_argument("levantamento", type=Path)
    parser.add_argument("recompilado", type=Path)
    parser.add_argument("saida", type=Path)
    args = parser.parse_args()
    assets = Path("assets/art/interface/cartografia")
    info = {
        "imagens":compare(args.original,args.levantamento,"*.png",7),
        "malhas":compare(args.original,args.levantamento,"*.walk",7),
        "recursos":compare(assets,args.recompilado,"*.res",10,packed=True),
    }
    args.saida.write_text(json.dumps(info,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")


if __name__ == "__main__":
    main()
