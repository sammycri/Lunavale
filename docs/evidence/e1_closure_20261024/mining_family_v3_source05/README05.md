# FULL32 negative envelope revision05

Root executed revision04 against the real32-pair profile:34 cases,36 checks,one failure. `wrong_direction_contact_clock` expected `literal_body_clock_mismatch:right` but encountered `authority_data_mismatch` first. The original script and root report are pinned in source_handoff05.json; the failed output remains unchanged.

The old envelope compared an in-memory mutated float to the authority after JSON serialization/parsing. Revision05 reads the actual written authority back before validation, retaining its clock mutation and binding the TEST_ONLY gate to those same bytes. This removes the incidental envelope mismatch without changing reader equality, tolerance, phase oracle, expected reason codes, or any real authority/gate.

Only `_wrap_negative` changes. All34 cases and their exact expected reasons remain literal. TEST_ONLY gates still prohibit complete-family publication. Reader, positive suite, realprofile and production sources are untouched. No engine was run by this agent; root must repeat the negatives in a fresh output directory.
