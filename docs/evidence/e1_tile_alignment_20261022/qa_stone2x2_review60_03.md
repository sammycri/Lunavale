# Real stone 2×2 take02 — Main review 03

**Retained: east_top and west_top strike in the air at K2.** I read all 12 native full-target boards / 180 unique cells representing 1,056 original frames, two cycles per pair and their idle intervals. The native boulder appearance is still coherent, and the original source01 medallion defect is absent. Actual composition with the reusable gesture reveals a separate incompatibility at the upper side edges; numerical source/marker/HP checks do not approve it.

In `east_top` and `west_top`, **sequence21/22, cycle0**, the low end of the visible metal sits above the inclined crown, with clear ground between metal and stone, while the actual contact burst is on the stone below it. The same K2 samples repeat at **sequence56/57, cycle1**. These are the first sampled contact poses (150/166.67 ms for a nominal 140 ms contact), not windup. The subsequent K3 descent does not fix an already-triggered hit. Literal 6× nearest-neighbor diagnostic crops are under `qa_stone2x2_contact_inspection03/`; their original/crop/hash provenance is pinned in `qa_stone2x2_archives03_verified.json`.

| Case | Independent visual finding |
| --- | --- |
| south_left | Visible K2 metal reaches the crown; grip/follow-through/idle remain connected. |
| south_right | Contact grazes the inclined rim; no equally clear new gap found. Revalidate after any volume change. |
| north_left | Authored hidden tool at K2/K3/K4; no certification of invisible blade/palm contact. Visible body/return remain coherent. |
| north_right | Same hidden-tool limit; no new body/return defect observed. |
| east_top | **Retained: clear K2 air strike above the crown; burst is lower on the rock.** |
| east_bottom | Visible metal reaches the side/front surface; no same gap. |
| west_top | **Retained: clear K2 air strike above the crown; burst is lower on the rock.** |
| west_bottom | Visible metal reaches the side/front surface; no same gap. |
| southeast_corner | Visible K2 metal/crown contact and two grips remain coherent. |
| southwest_corner | Visible K2 metal/crown contact, repaired bag and low wrists remain coherent. |
| northeast_corner | Metal meets the visible front plane with coherent partial body occlusion. |
| northwest_corner | Metal meets the visible front plane; no same air gap. |

Selection remains a floor-cell indicator rather than an outline of the raised volume. The crops include the complete 64×64 reservation and the actual 67×67 draw canvas, once per case, together with actor/tool bounds. There is no camera tracking, target fitting, scale change or retiming in these analytical recrops. Continued authoring should reconcile the boulder's coherent volume/crown with accessible cell contacts; do not reposition the actor/target, stretch the short shaft, relax grip tolerance or let a decorative burst stand in for metal contact. After a new source, remeasure its geometry and repeat all 12 pairs because a contour/face change can affect previously plausible views.

Technical integrity passed separately: all **1,056 original PNGs** decode to their immutable pre-encoder pixel hashes; all 180 expanded cells and 1,056 mappings are exact, and 144 adjacent pairs are accounted for. The literal integer/rate clock audit passed **5,281 checks / 12 cases / 0 failures**. The separate source/geometry/transaction audit passed **18,386 checks**, including current hashes for 73 frozen sources in each native report, independently reconstructed per-cell face projections, 24 contact events and 96 hypothetical queries kept distinct from input evidence. GPU capture records 33,723 native checks / 12 cases; logical run03 records 27,387 / 12. These pass despite the visual defect.

The separate mine study summarizes opposite-cell HP2→1→0, four-cell navigation/collision release, one entity reward (+2 stone / +8 mining XP), untouched neighbor, and a subsequent empty Space with zero cost after accounting for regeneration. Its frozen harness also checks actual walking through all four released cells and unchanged generated terrain. Mine traversal per-tick traces are not serialized; the external receipt can verify source guards, native success and summarized rows, rather than claim an independent replay of every mine update. These study IDs are not generated ore ordinals and no save/migration or larger-generator distribution is implemented by this test.

All ten archive10 gzip records match their raw current files. **Logic02 stays rejected**: its log contains 13 `No loader found for resource` errors despite a numerical PASS. Explicit import and run03 have clean accepted technical logs; no runtime/source change was used to suppress the errors. The first QA archive classifier expected prose “not imported” rather than the actual native loader text; its diagnostic is preserved, and the sibling verified classifier uses that exact loader line. No native evidence was edited.

This is starter / 60 Hz / stone2×2 / twelve declared perimeter pairs only. No visual 30/144 Hz, other tiers/materials/sizes, death animation/drops/pickup, device/export/performance, human real-time playback, normal publication or E1 completion is accepted. No Godot was run by QA and no runtime/art/test/history source was edited. The final JSON pins technical receipts and the retained-case evidence.
