# BL-011.02: free hoe support E / S / N

22 October 2026. **Pending current Main tile/free-use validation.** This is a support package for three of eight directions, not a complete family or a normal catalog publication. No AI generation or paid fallback was authorized or used for this stage. The existing mining family is outside scope.

The source drawings are the previously accepted own hoe pilots: east `50baadab-159b-4292-924f-d212c3065d84`, south `c287ea38-ffbb-4e07-b38f-14d80169810f` and north `212f1769-c5f6-4c39-adef-c595444a0bab`, including their accepted local derivations. Historical sequence acceptance does not establish compliance with the newer tile/free-use controller. Original fixtures, PNGs, receipts and rejected generations were left intact.

## Root handoff

`profile_pending01.json` uses the established fixture schema `{schema_version, actors, equipment, source_hashes}`. The three standalone clips are `body/right/clip.json`, `body/down/clip.json`, and `body/up/clip.json`. There are 15 poses per clip, the original starts and contact frame7/phase0.5, duration420ms and contact210ms. Their sources and equipment have review_status `pending`; this is deliberate transfer gating.

| Direction | Body pivot | Native crop inside each source | New atlas | Own tool view_id |
|---|---|---|---|---|
| E/right |32,60|64x64 native cell|320x192,5columns|right_east|
| S/down |32,60|16,12,64,64 in96x112|384x448,4columns|down_south|
| N/up |32,58|16,14,64,64 in96x112|384x448,4columns|up_north|

Every socket, tool transform, depth, secondary_active flag, pose phase, source crop and pivot was transferred literally. N retains one body layer and the original authored tool occlusion; no hand or visible grip was invented. The S/N first and last poses use the accepted reference_native source rather than the rejected generated extremes.

E and S historically drew full body plus duplicated front-hand pixels. This package makes those layers complementary: the same hand/cuff PNG is copied byte-for-byte, and only its opaque pixels are removed from the new body_base. Their union is the original exact RGBA image, with zero loss, recolor or overlap. S/N joins retain full96x112 input canvases without scaling or moving pixels within a frame; the clip rectangles preserve the original64x64 selected regions.

There are three rigid equipment projections and four materials: starter, copper, iron and lunar. Starter PNGs are exact copies. The other nine PNGs change only the three existing lighter metal colors using `canonical_ramps.json`, copied from the approved own mining equipment material receipts. The dark contour and three wood colors are unchanged. Dimensions, alpha, grips, working edge, polygon, rect and segment depths are identical for all four tiers of a projection.

`equipment/equipment_review_native.png` is an inspection sheet only: each item is padded to48x80 by the Workbench, without rescaling. It is not a runtime atlas and does not define any registration. Read each PNG and its own metadata for gameplay.

## Required next gate

Root should load this profile in the existing opt-in/in-memory review flow, with the normal catalog unchanged, and verify E/S/N at47 and56 pixels, all four materials, real free use with and without a valid ground entity, tile selection, diagonal pointer selection where relevant to controller behavior, commitment of direction/slot/tier, contact210ms, depth and idle return. This package does not claim those checks ran; this agent did not run Godot.

The preserved `contact_native` endpoints historically describe the presentation point25 logical pixels from the actor at47/56 scale. They do not create a second radial target gate or override `Grid.target_cell`. Current `WorkIntent`/tile behavior must be judged in Main before producing the five missing body views. No tool scale, actor shift, target shift, per-frame registration fitting, tolerance relaxation or fallback animation was introduced here.

After root validates the transfer, scope the five missing own directions W/NE/NW/SE/SW with their real identity/camera and anatomically legible palms. Do not mirror the east body, repurpose mining bodies, or force hidden hands to a mathematical socket. New generation requests and costs need a separate explicit root scope; this stage has an AI limit of zero. Full-family publication remains atomic after the eight directions and four tiers pass review.

## Provenance and reproduction

- `source_freeze.json`:37 immutable old source files and SHA-256 values.
- `partition_audit.json`:45poses; E946/S1016 front pixels; zero overlap, loss or recolor; literal sockets/transforms/pivots.
- `equipment/manifest_pending01.json`:12 runtime equipment files, hashes and material-only checks.
- `downloads.json`:13 initial free Workbench operations with IDs, URLs and receipts. The separate review-sheet receipt/download adds one free inspection join.
- `ledger.json`:new, zero included generations/US$0; old action_v5 budget21/24 is referenced only and is not carried forward. No unused mining allowance is borrowed.
- `prepare_support.py`:read/copy own sources and prepare guarded pixel changes. It creates no PNG raster.
- `workbench_payload.py`:provide own PNG bytes to the free exact Workbench. All derivative raster joins/edits come from that service, never Python raster painting.
- `fetch_verify_support.py`:download returned PNGs and inspect RGBA/metadata only. It does not render or write raster pixels.

The local-source rules in `assets/art/PROVENANCE.md`, `docs/05_direcao_de_arte.md` and `docs/23_direcao_e_piloto.md` were read. These inputs are Lunavale's own approved sources; no Stardew/Miaupocalipse bitmap or code was inserted. No alternate generation service, API/CLI generation or paid fallback was attempted. Exact free Workbench IDs and source guards remain beside every derivative.

## Sibling02: north pose2 gray remnant

Independent QA identified twelve uniform `#818080ff` pixels outside the wrist/forearm in the historical north source pose2. They are absent from its other fourteen frames and from the intended empty-hand/clothing description. Native and10x reading supports an externally baked artifact, rather than an anatomical reflection; the exact AI-intended object is unknown. Historical acceptance did not eliminate this source defect.

Root authorized a free sibling correction, recorded in `body/up/north_pose02_cleanup_proposal.json`, `north_pose02_repair_receipt.json` and `north_pose02_repair_audit.json`. Workbench `c73be000-c769-426d-b765-a369706698f6` removes precisely those twelve gray pixels into `body/up/layers02/body_base.png`; zero other RGBA values change. The already continuous dark wrist/forearm outline, skin, cuff, sockets, crop, pivot, phases and tool transform remain literal. No hand or hidden anatomy was painted. `review_repair01/` contains the actual Workbench native/10x before-and-after inspection PNGs and receipts.

`profile_pending02.json` references the new north atlas; `body/up/clip_repair01.json` carries that sibling clip. E/S and all twelve tools remain identical. Profile01, old layers01 and original source PNGs remain frozen. Profile02 is still pending independent visual and current Main integration gates. Use `tests/test_hoe_family_current.gd --profile=res://assets/art/action_v6/hoe_family01/profile_pending02.json` for the root-run transfer gate. This authoring agent did not run the engine.
