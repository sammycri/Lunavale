"""Copy the closed normalization adapter literally; no new origin calculation."""
from pathlib import Path
import hashlib
import json

HERE = Path(__file__).resolve().parent
SOURCE = HERE.parent / 'canonical_entry_main_hold01/diagnostic_local_vector32_adapter03/fixture_normalized_N.json'
EXPECTED = '7d36542d4ab431a79f3c6ec15a12944ba6c353449b82001af061451608bc1b2b'
content = SOURCE.read_bytes()
assert hashlib.sha256(content).hexdigest() == EXPECTED
fixture = json.loads(content)
provenance = fixture['diagnostic_normalization']
assert provenance['delta_ULP_positive_float32'] == [0, 1]
assert provenance['normalized_tool_origin_Vector2_fixed'] == [32.03748321533203, 24.960193634033203]
output = HERE / 'fixture.json'
assert not output.exists(), 'Preserve existing retake input; do not overwrite'
output.write_bytes(content)
print(json.dumps({'new_fixture_byte_exact': output.read_bytes() == content, 'sha256': EXPECTED, 'delta_ULP_preserved': [0, 1], 'old_raster_destinations_different': 15, 'new_pixels': 0, 'Godot_executed': False}))
