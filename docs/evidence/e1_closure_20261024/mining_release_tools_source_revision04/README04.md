# Canonical test command stage04

Not installed. Active tools/test.ps1 remains original96e394 and active worker remains03/b7519495. Original test.ps1 is cached verbatim in tools/fixtures/test_manifest70_v1.ps1.txt with the same96e394SHA.

Candidate wrapper and worker are .txt files in this folder. Inventory04 differs from03 only in the historical manifest path. Twelve worker auxiliary functions are AST-identical; main reads the pinned cached manifest and freezes both it and the future canonical wrapper. No historic oracle, flag, transaction or output mode changes.

Python/source checks100/0; PowerShell AST0errors; six actual native-process checks using only Python passed. Initial draft failed because command lookup produced multiple executables; its source and receipt are preserved, and the current resolver explicitly selectsFirst1. No editor, Godot or historical suite ran in this staging task.

After independent QA/root installation, the standard command is ./tools/test.ps1, retaining-GodotPath/GODOT_BIN and adding optional-EvidenceRoot. It requests one headless editor import into fresh outer logs before worker70 at outer/suites, refuses warnings and records complete stdout/stderr. Final acceptance requires that real canonical command, not these source checks. source_handoff04.json gives exact copy targets/hashes for root; author did not install.
