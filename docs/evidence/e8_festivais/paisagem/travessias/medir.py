"""Profile load stages in a disposable LunavaleFiveFairLab workspace only."""
import importlib.util,sys
from pathlib import Path
root=Path(__file__).resolve().parents[2]
p=root/'desempenho/cinco/temporizar.py'
spec=importlib.util.spec_from_file_location('timer',p)
module=importlib.util.module_from_spec(spec)
code=p.read_text(encoding='utf8')
code=code.replace('{src.stem}.{current}','{src.relative_to(root).as_posix()}.{current}')
code=code.replace('set_region$|route$', 'set_region$|_?save.*$|add_visual_prop$|check_map_transition$|.*_forage$|.*_woodlands$|.*outdoor.*$|route$')
exec(code,module.__dict__)
module.instrument(Path(sys.argv[1]))
