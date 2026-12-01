# FULL32 negative envelope revision06

Root revision05 run produced34 invalid_v3_context refusals. After the JSON authority payload was reread, authority/family_gate were absent keys; dot insertion created StringName keys. The reader correctly requires String keys. Revision06 uses explicit String bracket insertion for these two keys.

Before invoking each intended negative guard, a separate context check now requires plain JSON values and exact equivalence between the stripped wrapper and its actual serialized authority. A failed context check skips that reader call and records failure, preventing envelope failures from being mistaken for targeted refusals. All34 case mutations and exact expected reasons remain unchanged; the additional34 checks make70 expected checks in a clean run.

Revision05 source and root failed report02 are preserved and pinned. Reader, positive test, actual profile, production bytes, gates and normal pointer remain untouched. No engine was run by this agent. Root must repeat in a fresh output directory.
