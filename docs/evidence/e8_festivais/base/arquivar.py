"""Pack an unchanged Godot photo session for permanent before/after review."""
import argparse
import hashlib
import json
from pathlib import Path
from PIL import Image


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('input', type=Path)
    ap.add_argument('output', type=Path)
    args = ap.parse_args()
    source, output = args.input.resolve(), args.output.resolve()
    paths = sorted(source.rglob('*.png'))
    if not paths:
        ap.error('Nenhum quadro de entrada encontrado.')
    rows = []
    for path in paths:
        name = path.relative_to(source).with_suffix('.webp')
        target = output / name
        target.parent.mkdir(parents=True, exist_ok=True)
        with Image.open(path) as frame:
            rgba = frame.convert('RGBA')
        rgba.save(target, lossless=True, exact=True, method=3)
        with Image.open(target) as copy:
            if copy.convert('RGBA').tobytes() != rgba.tobytes():
                raise RuntimeError(f'Pixels alterados em {name}')
        rows.append(dict(file=name.as_posix(), size=rgba.size,
                         rgba_sha256=hashlib.sha256(rgba.tobytes()).hexdigest()))
    (output / 'quadros.json').write_text(json.dumps(rows, indent=2) + '\n', encoding='utf8')
    print(f'{len(rows)} quadros com os mesmos pixels da captura.')


if __name__ == '__main__':
    main()
