"""Register each resident's dialogue drawings to a fixed portrait canvas."""

import json
from pathlib import Path

from PIL import Image

from compose_bento_preview import digest, normalize_alpha

ART = Path("assets/art")
TILE = (84, 92)
PACKS = (
    ("e3_bento_review", 1, (17, 28, 704, 707), (82, 85),
     {"greet": ((0, 0.27), (1, 0.36), (2, 0.0))},
     (0, 0, 6)),
    ("e3_rui_sol_baltazar", 3, (54, 1, 425, 338), (78, 72),
     {"freight": ((0, 0.28), (1, 0.33), (2, 0.0)),
      "chart": ((3, 0.29), (4, 0.34), (5, 0.0)),
      "seal": ((6, 0.29), (7, 0.35), (8, 0.0))},
     (38, 8, -40, 49, 17, -16, 33, 1, -31)),
    ("e3_otavio_mara", 2, (5, 11, 500, 492), (83, 86),
     {"survey": ((0, 0.30), (1, 0.36), (2, 0.0)),
      "facet": ((3, 0.30), (4, 0.34), (5, 0.0))},
     (18, -12, -42, 8, -12, -30)),
    ("e3_gaspar_sora", 2, (19, 11, 473, 493), (80, 86),
     {"knots": ((0, 0.30), (1, 0.36), (2, 0.0)),
      "waves": ((3, 0.28), (4, 0.34), (5, 0.0))},
     (9, 14, -11, 10, -4, -4)),
    ("e3_davi_ema", 2, (18, 3, 452, 507), (76, 88),
     {"joinery": ((0, 0.33), (1, 0.31), (2, 0.0)),
      "linen": ((3, 0.29), (4, 0.32), (5, 0.0))},
     (28, -14, -18, 53, 29, 0)),
    ("e3_joana_amelia", 2, (56, 22, 463, 506), (73, 87),
     {"herbs": ((0, 0.28), (1, 0.32), (2, 0.0)),
      "records": ((3, 0.28), (4, 0.33), (5, 0.0))}),
    ("e3_apiary", 2, (1, 4, 507, 510), (83, 83),
     {"comb": ((0, 0.24), (1, 0.31), (2, 0.0)),
      "sorting": ((3, 0.29), (4, 0.34), (5, 0.0))}),
    ("e3_dora_teo", 2, (72, 7, 446, 507), (65, 87),
     {"ladle": ((0, 0.28), (1, 0.29), (2, 0.0)),
      "observation": ((3, 0.26), (4, 0.34), (5, 0.0))}),
    ("e3_flora", 1, (177, 30, 567, 715), (50, 88),
     {"flower": ((0, 0.27), (1, 0.28), (2, 0.0))}),
    ("e3_iara", 2, (55, 10, 469, 448), (82, 87),
     {"greet": ((0, 0.26), (1, 0.26), (2, 0.0)),
      "listen": ((2, 0.0),), "lend": ((3, 0.26), (4, 0.30), (5, 0.0))}),
    ("e3_lia", 2, (25, 7, 477, 503), (79, 87),
     {"net": ((0, 0.23), (1, 0.30), (2, 0.0)),
      "notebook": ((3, 0.30), (4, 0.30), (5, 0.0))}),
    ("e3_nara", 2, (47, 2, 475, 502), (74, 86),
     {"fray": ((0, 0.26), (1, 0.33), (2, 0.0)),
      "knot": ((3, 0.26), (4, 0.35), (5, 0.0))}),
    ("e3_nilo", 1, (66, 11, 654, 714), (73, 87),
     {"seeds": ((0, 0.25), (1, 0.29), (2, 0.0))}),
    ("e3_resident_dialogue/rony", 1, (8, 140, 596, 634), (82, 69),
     {"warning": ((0, 0.26), (1, 0.38), (2, 0.0))}),
    ("e3_resident_dialogue/clovis", 1, (46, 64, 635, 632), (82, 79),
     {"awakening": ((0, 0.26), (1, 0.44), (2, 0.0))}),
)


def build_pack(folder, rows, crop, size, cues, x_alignment=()):
    destination = ART / folder
    source = destination / "dialogue_source.png"
    original = Image.open(source).convert("RGBA")
    columns = 3
    width, height = TILE
    step_x, step_y = original.width // columns, original.height // rows
    atlas = Image.new("RGBA", (width * columns, height * rows))
    cells = []
    for row in range(rows):
        for column in range(columns):
            sx, sy = column * step_x, row * step_y
            left, top, right, bottom = crop
            # Keep a common scale and register the horizontal head position
            # when the original drawing drifts inside the source grid.
            alignment = x_alignment[row * columns + column] if x_alignment else 0
            panel, _ = normalize_alpha(original.crop((sx + left + alignment, sy + top,
                                                      sx + right + alignment, sy + bottom)))
            dx, dy = column * width, row * height
            atlas.alpha_composite(panel.resize(size, Image.Resampling.NEAREST),
                                  (dx + (width - size[0]) // 2, dy + 89 - size[1]))
            cells.append([dx, dy, width, height])
    sheet = destination / "dialogue.png"
    atlas.save(sheet)
    clips = {cue: [dict(rect=cells[index], seconds=seconds) for index, seconds in frames]
             for cue, frames in cues.items()}
    manifest = {"clips": clips, "source_sha256": digest(source), "atlas_sha256": digest(sheet)}
    (destination / "dialogue.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    for spec in PACKS:
        build_pack(*spec)
