"""Build a small frozen test project, linking assets read-only for runtime use.

Each call refreshes only source code of the new mine environment and the
QA harness. Other departments can continue their work in the main project.
"""
import argparse,sys,shutil,tempfile,re
from pathlib import Path
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parents[2]/'desempenho'))
from laboratorio import setup,PROJECT,BASE
REL=HERE.relative_to(PROJECT)
ART=Path('scripts/landscape/depths/mines')
def change(where,path,original,replacement):
    f=where/path
    s=f.read_text('utf8')
    if replacement in s:return
    if s.count(original)!=1:raise ValueError(f'Expected one copy in {path} of '+original)
    f.write_text(s.replace(original,replacement),encoding='utf8',newline='\n')
def hooks(dst):
    change(dst,'scripts/vertical_slice_world.gd','if not MineTerrain.install(self):','if not _install_aurora_terrain():')
    change(dst,'scripts/vertical_slice_world.gd','func _uses_expansion_terrain()',
        'func _install_aurora_terrain() -> bool:\n\treturn MineTerrain.install(self)\n\nfunc _uses_expansion_terrain()')
    change(dst,'scripts/world_expansion.gd','if not AbyssVisuals.install(self, data.biome):','if not _install_abyss_terrain():')
    change(dst,'scripts/world_expansion.gd','func _install_leaf_shrine()',
        'func _install_abyss_terrain() -> bool:\n\treturn AbyssVisuals.install(self, data.biome)\n\nfunc _install_leaf_shrine()')
    draw='AbyssVisuals.draw_final_landmark(self, marker.pos, world.data.biome, _abyss_final_secured())'
    change(dst,'scripts/vertical_slice_main.gd','\t\t\t\t'+draw,'\t\t\t\t_draw_abyss_last(marker)')
    change(dst,'scripts/vertical_slice_main.gd','func draw_dungeon_stair(',
        'func _draw_abyss_last(marker: Dictionary) -> void:\n\t'+draw+'\n\nfunc draw_dungeon_stair(')
    hazard='AuroraHazard.draw(self, world.aurora_hazard, elapsed)'
    main='scripts/vertical_slice_main.gd'
    change(dst,main,'\t\t'+hazard,'\t\t_draw_mine_hazard()')
    point='func _draw_abyss_last(marker: Dictionary) -> void:'
    change(dst,main,point,'func _draw_mine_hazard() -> void:\n\t'+hazard+'\n\n'+point)
    exp='scripts/world_expansion.gd'
    s=(dst/exp).read_text('utf8')
    old='\tif region == "mine" and not guardian_arena.is_empty() and visual_terrain_renderer.is_valid():'
    if old in s:
        start=s.index(old)
        end=s.index('\n\tif region == "lake":',start)
        change(dst,exp,s[start:end],"\tif region == \"mine\" and visual_terrain_renderer.is_valid() and (\n\t\tnot guardian_arena.is_empty() or not blue_chamber.is_empty() or not core_layout.is_empty()\n\t):\n\t\tvar mine_surface := visual_terrain_renderer\n\t\tset_visual_terrain(func(canvas: Node2D) -> void:\n\t\t\tmine_surface.call(canvas)\n\t\t\t_draw_mine_platform(canvas), visual_terrain_water)\n")
    before='func _install_abyss_terrain()'
    change(dst,exp,before,"func _draw_mine_platform(canvas: Node2D) -> void:\n\tif not guardian_arena.is_empty():\n\t\tAuroraArena.draw_room(canvas, guardian_arena)\n\tif not blue_chamber.is_empty():\n\t\tBlueChamber.draw_trail(canvas, blue_chamber.trail)\n\telif not core_layout.is_empty():\n\t\tAuroraCore.draw_approach(canvas, core_layout, Game.core_channels())\n\n"+before)
def activate(dst):
    hooks(dst)
    for file in ['scripts/landscape/rooms/world.gd','scripts/landscape/rooms/light/campaign.gd']:
        role=file.rsplit('/',1)[1]
        change(dst,file,'extends "res://scripts/landscape/depths/'+role+'"',
                        'extends "res://scripts/landscape/depths/mines/'+role+'"')
def freeze(dst,original=False):
    if not dst.is_relative_to(Path(tempfile.gettempdir()).resolve()):
        raise ValueError('Use an isolated folder in the system temp directory')
    token=dst/'.study'
    label='base-v1' if original else 'mine-v1'
    if not dst.exists():
        setup(dst,True)
        if original:
            for file in ['scripts/landscape/rooms/world.gd','scripts/landscape/rooms/light/campaign.gd']:
                p=dst/file
                s=p.read_text('utf8').replace('extends "res://scripts/landscape/depths/mines/','extends "res://scripts/landscape/depths/')
                p.write_text(s,encoding='utf8',newline='\n')
        else:activate(dst)
        token.write_text(label,encoding='utf8')
    if not token.is_file() or token.read_text('utf8')!=label:raise ValueError('Invalid study directory')
    if not original:activate(dst)
    for path in [REL.parent,REL,ART]:
        target=dst/path
        target.mkdir(parents=True,exist_ok=True)
        for f in (PROJECT/path).iterdir():
            if f.is_file() and f.suffix in ('.gd','.gdshader','.gdshaderinc'):
                shutil.copy2(f,target/f.name)
    for f in (PROJECT/BASE).glob('*.py'):shutil.copy2(f,dst/BASE/f.name)
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('folder',type=Path)
    p.add_argument('--base',action='store_true')
    x=p.parse_args()
    freeze(x.folder.resolve(),x.base)
if __name__=='__main__':main()
