"""Instrument a disposable copy only. Read annotations in measured timings."""
from pathlib import Path
import re
import tempfile

HERE = Path.cwd().resolve()
if not HERE.is_relative_to(Path(tempfile.gettempdir()).resolve()) or not HERE.name.startswith('LunavaleRouteLab'):
    raise SystemExit('Instrumente somente a cópia temporária LunavaleRouteLab.')

def add(name, markers, lead=''):
 p=HERE/'scripts'/name
 if p.is_symlink() or not p.resolve().is_relative_to(HERE):
    raise SystemExit(f'Arquivo externo {p}')
 s=p.read_text('utf8')
 fn='func _process(delta: float) -> void:\n'
 before,tail=s.split(fn)
 body,after=tail.split('\nfunc ',1)
 for token,label in markers:
    span=re.search(r'(?m)^(\t+)'+re.escape(token)+r'.*$',body)
    if not span: raise ValueError((name,token))
    mark=span.group(1)+'stamp("'+label+'")\n'
    body=body[:span.start()]+mark+body[span.start():]
 if lead:
    before+=lead
    body='\t_breakdown.clear()\n\t_mark_us = Time.get_ticks_usec()\n\t_part = "entry"\n'+body
 s=before+fn+body+'\nfunc '+after
 p.write_text(s,encoding='utf8',newline='\n')

add('main.gd',[
 ('var prior_motion','motion'),('Game.tick','clock'),('var direction','input'),('var previous := hero','hero'),
 ('check_map_transition','edges'),('if world.has_method("woodland_tree_at")','wildlife'),
 ('_update_ground_loot','loot'),('update_npcs','npc'),('update_occlusion','occlusion'),
 ('update_enemies','enemy'),('find_nearest','nearest'),('_save_periodically','autosave'),
 ('var touch_active','hints'),('var shortcuts','shortcuts'),('ui.update_hud','hud'),
 ('if overlay','overlay'),('queue_redraw','schedule')
],'''var _breakdown:Dictionary = {}
var _part := ""
var _mark_us := 0

func stamp(next: String) -> void:
	var now := Time.get_ticks_usec()
	_breakdown[_part] = now - _mark_us
	_part = next
	_mark_us = now

''')
add('vertical_slice_main.gd',[('ui.set_combat','combat'),('var completed','story'),('if music','audio')])
add('e3_resident_campaign.gd',[('_update_festival','observation'),('resident_work.update','working')])

