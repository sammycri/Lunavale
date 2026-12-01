"""Schema-only correction after deterministic rejection, no rendered art existed."""
from pathlib import Path
import json
HERE=Path(__file__).resolve().parent
old=HERE/'recipe_refused_uppercase_node.json'
if not old.exists():old.write_bytes((HERE/'recipe.json').read_bytes())
recipe=json.loads((HERE/'recipe.json').read_text())
for view in recipe['scene']['views'].values():
    if 'literal_B_core' in view['nodes']:
        view['nodes']['literal_b_core']=view['nodes'].pop('literal_B_core')
(HERE/'recipe.json').write_text(json.dumps(recipe,indent=2)+'\n')
script=HERE/'prepare_recipe.py'
script.write_text(script.read_text().replace("nodes['literal_B_core']","nodes['literal_b_core']"))
state=json.loads((HERE/'submission_state.json').read_text())
state.update(status='schema_rejection_corrected_before_any_drawing_id',
    first_receipt='receipt.json',initial_request='recipe_refused_uppercase_node.json',
    correction='Node identifier lowercase only; no pixel commands/positions/masks changed.',
    failed_local_correction='First shell-quoted utility had SyntaxError and performed no writes; this saved utility replaces it.')
(HERE/'submission_state.json').write_text(json.dumps(state,indent=2)+'\n')
assert all('literal_B_core' not in v['nodes'] for v in recipe['scene']['views'].values())
print('Schema-only correction persisted, no rendered art existed.')
