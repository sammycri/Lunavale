"""Read historical evidence; does not run the controller or paint game assets."""
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[6]
SOURCE = ROOT / 'docs/evidence/e1_mineral_family_e_input_20261021/attempt01/result.json'
OUT = Path(__file__).with_name('historical_positions.json')
assert not OUT.exists(), 'Preserve previous fixtures; choose a new folder instead.'
raw = SOURCE.read_bytes()
report = json.loads(raw)
cases = []
for item in report['observations']:
    if item['event'] != 'strike':
        continue
    # Vector2 JSON serialization prints a rounded string, not full precision.
    origin = [float(v.strip()) for v in item['actual_origin'].strip('()').split(',')]
    cases.append({k: item[k] for k in ('kind', 'rate', 'lane', 'case', 'expected_hit')} | {'origin': origin})
assert len(cases) == 144
OUT.write_text(json.dumps({'provenance': {'source': SOURCE.relative_to(ROOT).as_posix(), 'sha256': hashlib.sha256(raw).hexdigest(), 'position_precision': 'Historical Vector2 string serialization only; this does not recover unrounded actor coordinates or prove a new walk.'}, 'cases': cases}, indent=2) + '\n', encoding='utf-8')
print('Preserved', len(cases), 'historical serialized positions as geometry fixtures.')
