"""Derive only the new attempt/provenance; preserve original wrappers/evidence."""
from pathlib import Path
import difflib
import hashlib
import json

HERE=Path(__file__).resolve().parent
old=(HERE/'run_import.py').read_text(encoding='utf-8')
new=old.replace("attempt=HERE/'evidence/import01'","attempt=HERE/'evidence/import02'").replace("HERE/'run_import.py'","HERE/'run_import02.py'")
(HERE/'run_import02.py').write_text(new,encoding='utf-8')
hold=(HERE/'run_hold.py').read_text(encoding='utf-8')
(HERE/'run_hold02.py').write_text(hold.replace("HERE/'evidence/import01/audit.json'","HERE/'evidence/import02/audit.json'"),encoding='utf-8')
(HERE/'import02_wrapper_diff.patch').write_text(''.join(difflib.unified_diff(old.splitlines(True),new.splitlines(True),fromfile='run_import.py_preserved',tofile='run_import02.py')),encoding='utf-8')
authorization={'scope':'Root released NEW import02 after isolating old evidence. Strict warning/error guard unchanged; old wrapper/import01 preserved.',
               'root_preservation_evidence':'docs/evidence/e1_import_evidence_isolation_20261021/preservation.json',
               'old_wrapper_sha256':hashlib.sha256((HERE/'run_import.py').read_bytes()).hexdigest(),
               'earlier54_scope':'54 earlier suites PASS, but old runner did not expose editor import console. New console guard is not retroactive.',
               'preparation_note':'An initial shell-quoted one-liner failed at Python syntax before any filesystem/engine operation; this saved script replaces it.',
               'Godot02_executed':False}
(HERE/'import02_authorization.json').write_text(json.dumps(authorization,indent=2)+'\n')
print('New import02 and hold02 wrappers prepared; originals preserved')
