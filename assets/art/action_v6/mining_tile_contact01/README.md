# South tile-contact body prototype01

22 October2026. **Body hypotheses only, pending independent visual gate. No runtime release.** The correctly aligned1x1 target exposed that the existing southern contact key swings above the stone. This package does not move the actor/target, extend the equipment, change source density, fit a pose at runtime, relax grip tolerance, or retime190ms/475ms.

`source_profile_approved04.json` is a byte-exact snapshot of the previous approved profile. `profile_base_pending01.json` is a **design snapshot**, still referencing the old runtime layers; it is not the corrected Main profile and must not be used as a finished candidate. A corrected profile/layer partition follows only if these bodies and their fixed rig pass review. The normal pointer and all old files remain unchanged.

## Cinematic and rigid-geometry proposal

Start from the own south follow-through `mining_family01/body/down/raw01/03.png`. At contact2, the unchanged identity head moves down5px, shoulders/neck down6px, and source palms/cuffs down9px. The chest foreshortens, garment stitches connect complete extended upper/forearms, and explicit source-palette neck/hem/hip joins attach the bow to the unchanged lower support. Settle3 compresses those authored parts one further pixel. These are source sprite edits, not a runtime warp or an arm-only translation. No face or hair pixels are repainted or recolored.

| Candidate | Primary skin | Secondary skin | Head offset | Hand/cuff offset | Fixed tool angle |
|---|---|---|---|---|---|
| contact2 |28,49|33,56|0,+5|0,+9|2.521343167607rad|
| settle3 |28,50|33,57|0,+6|0,+10|2.521343167607rad|

The same40x56 own east pickaxe uses P14,32, S14,24 and edge24,9. Relative edge offset at that rigid angle is approximately(+5.231,+24.528) native. The proposed contact grip gives edge33.231,73.528, or(+1.033,+11.354) logical from pivot32,60 at47/56. Settle is one native pixel lower, reaching(+1.033,+12.193) logical. This supports the stone face near12logical below the foot plane; the old contact reached above it. Fixed actual palm pixels still need composition/precision review; this geometry is not proof of anatomy or a contact-frame acceptance.

## Source-pixel protections and risks

`prepare_south.py` lists every copied region, integer garment stitch, palette-only connection, changed RGBA value and overlap. Pillow reads/compares only. The two new PNGs were created exclusively by free exact PixelLab Workbench edits, with guarded before/after pixels in each `patch.json`; no generated AI job or Python raster paint was used.

Both source boot silhouettes remain literal: left support rows53..59 and the lifted right boot rows50..54. The cropped/clipped hand/cuff/forearm borders against these original pixels are **19contact/31settle**, enumerated with coordinates, previous part and color in each plan. Both chosen palm centers remain source-exact `#fdb77dff`, visibly present. No hidden palm is certified.

The occlusion hypothesis is a forward left support and raised right foot, with the far arm reaching through the channel between knees. **It is a visual risk**, especially in a frontal view: a front-reaching arm must not appear amputated or pass behind its own boot without a coherent spatial path. If the actual pixels do not explain that path, reject the candidate even though the guards and palette pass. Torso compression, collar/hip continuity and the400ms recovery transition likewise require actual sequence reading after body approval.

`comparison_native.png` and `comparison_6x.png` show oldS03 | newcontact2 | newsettle3, using literal Workbench joins/inspection. The source0/1/4 poses, old source files, approved metadata, equipment/materials and all hoe inputs are unchanged. No SE/SW production is authorized by this prototype.

## Gates and cost

Current: independent body reading. Next, only if favorable: real-palm observations and complementary layers, fixed rigid composition, precision at fractional origins, then Main/input capture of190ms contact plus K1->2->3->4 and idle. The root agent alone runs Godot. This authoring agent has not run the engine.

`ledger.json` records two free exact edits and one free comparison join,0included/US$0, no AI generation allowance and no paid fallback. All old mining ledgers remain untouched. `source_freeze.json` records the old profile, pointer, source PNGs and runtime sources; edits here do not publish them.

## Fixed rigid assembly01, still pending

`profile_pending01.json` is now the complete8-view/4-tier **review candidate**, based on the exact approved04 snapshot. Only south contact2 and settle3 use new body layers and observed fixed palms. Other seven direction dictionaries, all equipment definitions, and south frames0/1/4 are byte-equivalent JSON values to the base. Equipment includes64 view definitions for32 direction/tier combinations; multiple projections exist in some clips. No equipment pixel or anchor changes.

Observed inner palm centers selected for the rig are S2P28,50/S33,56 and S3P28,51/S33,57, all source-exact visible `#fdb77dff`. The near center is one pixel below the initial proposal, within the same real palm. The unchanged angle2.521343 gives secondary native residual0.6185px; no target, actor origin, per-frame registration or runtime state participates in this selection. The working edge is(+1.033,+12.193) logical from feet in contact2 and(+1.033,+13.033) in settle3.

`prepare_rig.py` records exact visible hand/cuff masks in `body/down/palm_observations01.json`. Four free Workbench partitions yield S2body783+front107 and S3body774+front101, with zero overlap or RGBA-union loss. Source boot occlusions remain exactly visible as authored; they were not hidden or explained away by the hand partition. `partition_rig_audit01.json` distinguishes these pixel/metadata checks from unresolved artistic and world-contact gates.

`native_preview/` contains fixed source-native rigid assemblies with the starter equipment, tail/body/tool/hands ordered separately. `*_rigid_native.png` are224x112 originals; `*_rigid_fixedcrop4x.png` are read-only Workbench inspections of the same fixed24,24..80,104 region. These previews use source density56 and nearest rotation, **not Godot's47px rounded raster**, and do not include a stone or claim a successful hit. Both visible palms meet the shaft and metal is clear of the face; the far cuff/boot path remains a risk for independent47px composition reading.

The first two native drawing recipes were refused before rendering because the full192px joined source packet exceeded a96px output canvas. Recipe02 only widens transparent output space to224px; sprite position, rigid transforms and scale remain identical. Both refusal receipts are retained with zero cost and no AI job. The ledger now records11 successful free authoring/partition/preview operations and those two validation refusals separately.

Root may run the explicitly scoped south starter30/60/144 current-tile review after the body/composition gate. SE/SW retain their known old contact gaps in this candidate; there is no authorization to publish this profile or claim those directions corrected.
