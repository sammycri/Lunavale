# Stone 2×2 — native source review 01

**Retained before Main.** I inspected the original 80×80 PNG at 1× and the literal comparison with the existing small stone and hero at 1×/4×. The palette, pixel density, lighting direction and single connected mass belong to the same material family. Those strengths do not resolve the shape problem.

The light central shape around **x25–49, y32–48** closes around a darker inset (**x32–45, y35–45**). Beneath it, the nested front planes around **x32–58, y51–68**, including the smaller inset **x34–51, y56–65**, converge into a repeated V. Together with the nearly circular perimeter, these read as a carved medallion/panel rather than an irregular natural boulder at native size. This is a visual judgment; opaque samples and a valid polygon cannot establish natural rock volume.

The next sibling should open and offset these planes, remove the enclosed central motif, break the repeated front V, and give the silhouette unequal shoulders/fractures. Preserve a coherent oblique crown and a broad grounded mass. Do not solve this by covering the motif with a crack texture or changing the hero/tool/target to fit it. Preserve take01 unchanged, then remeasure all geometry against the new source before integration.

Read-only integrity checks passed: all 14 references in the frozen handoff match their hashes; all four NPZ layers composite to the exact original RGBA; the native comparison preserves every visible source pixel and alpha value. The documented 2,878 differences affect hidden RGB only under alpha zero in the copied hero. The retained source itself is unchanged. Source SHA256: `5d8413019d575185e55a6fec897d68e37f6d5266a1f49e801ccdb7cef6995b29`; handoff SHA256: `29f4e12e626c771b0b4b397c147793f4f5b0b7c068e309c08ac56ea30a7a238a`. The independent integrity receipt is `qa_stone_2x2_source01_integrity.json` (`b1d3d9c602cb445c8004e845a8918324a4729bf7256ecb0ed6f4c3dfd437cc8b`).

No Godot, asset edits or publication were performed. The analytical SVG and source geometry are not a Main contact/depth/spark test. This review does not approve the 2×2 source for integration or complete BL-012.03.
