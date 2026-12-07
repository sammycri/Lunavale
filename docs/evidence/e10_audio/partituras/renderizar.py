"""Generate the campaign scores with the verified E8 studio notes.

The game receives only the finished OGG files. A work directory contains
the WAVs and measurements. No network access is used during rendering.
"""
from __future__ import annotations

import argparse
import importlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
STUDIO = HERE.parents[1] / "e8_festivais" / "som"
sys.path.insert(0, str(STUDIO))

from ensaio import export, SR
from tessitura import Ensemble

PIECES = {
    'fazenda': ('fazenda_do_recomeco', 'Fazenda do Recomeço'),
    'praca': ('praca_de_lunavale', 'Praça de Lunavale'),
    'aurora': ('mina_da_aurora', 'Mina da Aurora'),
    'margens': ('margens_serenas', 'Margens serenas'),
    'folhas': ('entre_folhas', 'Entre folhas'),
    'pedra': ('pedra_clara', 'Pedra Clara'),
    'abismo': ('sob_a_aurora', 'Sob a Aurora'),
    'noite': ('luzes_acesas', 'Luzes acesas'),
    'casa': ('sob_o_mesmo_teto', 'Sob o mesmo teto'),
}

def render(notes: Path, work: Path, pieces: list[str]) -> None:
    work.mkdir(parents=True, exist_ok=True)
    reports = {}
    manifest = {}
    libraries = None
    for name in pieces:
        part = importlib.import_module(name)
        bank = Ensemble(notes)
        song = part.compose(bank)
        slug, title = PIECES[name]
        measured = export(song, work, slug)
        if measured["channels"] != 2 or measured["sample_rate"] != SR:
            raise ValueError(f"Formato inesperado em {title}")
        if not -25.2 <= measured["lufs"] <= -24.2 or measured["true_peak"] >= -2:
            raise ValueError(f"Faixa dinâmica fora da referência em {title}")
        if not measured["peak_jump_seam"] <= min(.003, measured["p95_diff"]):
            raise ValueError(f"Degrau na repetição de {title}: {measured['peak_jump_seam']}")
        used = bank.receipt()["notes"]
        manifest.update({note["local"]: note for note in used})
        libraries = bank.meta["libraries"]
        reports[name] = dict(file=slug + ".ogg", title=title,
                             downbeat_offset_s=round(song.rotate / SR, 5),
                             sections=song.sections, usage=bank.usage,
                             sources=[note['local'] for note in used],
                             **measured)
        print(f"{title} | {measured['seconds']} s | {measured['lufs']} LUFS | pico {measured['true_peak']} dBTP", flush=True)
        bank.wave.cache_clear()
        bank.prepare.cache_clear()
    for filename, data in (
        ("partituras.json", reports),
        ("origens.json", dict(libraries=libraries, notes=[manifest[k] for k in sorted(manifest)])),
    ):
        (work / filename).write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("notes", type=Path)
    parser.add_argument("work", type=Path)
    parser.add_argument("pieces", nargs="*", choices=list(PIECES))
    args = parser.parse_args()
    render(args.notes, args.work, args.pieces or list(PIECES))
