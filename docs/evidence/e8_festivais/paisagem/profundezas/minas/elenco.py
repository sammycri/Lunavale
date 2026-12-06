"""Optional paired variant of the actor preparation used during investigation."""
from pathlib import Path
import sys,tempfile
from estudio import change
main='scripts/main.gd'
episode='scripts/vertical_slice_main.gd'
art='scripts/art_library.gd'
def choices():
    original='func _prepare_region_actors() -> void:\n\tvar actor_ids: Array = []'
    current=('func _prepare_enemy_sheet(_enemy: Dictionary, _sheets: Dictionary) -> bool:\n\treturn false\n\n'
             +original+'\n\tvar sheets := {}')
    yield main,original,current
    original='\tfor enemy in enemies:\n\t\tvar id: String = "crystal_crab" if enemy.kind=="machine" else str(enemy.kind)\n\t\tif id not in actor_ids: actor_ids.append(id)\n\tart.prepare_actors(actor_ids)'
    current=original.replace('in enemies:\n','in enemies:\n\t\tif _prepare_enemy_sheet(enemy, sheets): continue\n').replace('prepare_actors(actor_ids)','prepare_actors(actor_ids, sheets)')
    yield main,original,current
    original='\tsuper.set_region(region,arrival,save,floor_index,endless)\n\tif world.is_abyss_expedition():'
    current=original.replace('\n\tif', '\n\nfunc _prepare_region_actors() -> void:\n\t# Choose the species before the art library prepares the local sheets.\n\tif')
    yield episode,original,current
    original='enemy.aurora_species = species[enemy.id]\n\nfunc before_map_transition'
    current='''enemy.aurora_species = species[enemy.id]
	super()

func _prepare_enemy_sheet(enemy: Dictionary, sheets: Dictionary) -> bool:
	if not enemy_has_custom_attack(enemy):
		return super(enemy, sheets)
	# The base slime is drawn directly from Slime.TEXTURE.
	if enemy.kind != "slime" or enemy.has("aurora_species"):
		var kind: String = AuroraFoe.variant(enemy, world.floor_index)
		sheets[AuroraFoeArt.path(kind)] = true
	return true

func before_map_transition'''
    yield episode,original,current
    old='func prepare_actors(ids: Array) -> void:'
    new='func prepare_actors(ids: Array, active_sheets: Dictionary = {}) -> void:'
    yield art,old,new
    yield art,'var keep_paths: Dictionary = {}','var keep_paths: Dictionary = active_sheets.duplicate()'
    test='tests/benchmark_e5_instrumentation.gd'
    # Test directory is linked read-only in isolated projects.
    yield test,old,new
    yield test,'super.prepare_actors(ids)','super.prepare_actors(ids, active_sheets)'
def apply(dst,current=True,live=False):
    for fname,old,new in choices():
        if fname.startswith('tests/') and not live:continue
        name=dst/fname
        s=name.read_text('utf8')
        if current:
            change(dst,fname,old,new)
        elif new in s:
            name.write_text(s.replace(new,old),encoding='utf8',newline='\n')
if __name__=='__main__':
    directory=Path(sys.argv[1]).resolve()
    if not directory.is_relative_to(Path(tempfile.gettempdir()).resolve()) or not (directory/'.study').is_file():
        raise ValueError('Expected a prepared, isolated test project')
    apply(directory,'--old' not in sys.argv)

