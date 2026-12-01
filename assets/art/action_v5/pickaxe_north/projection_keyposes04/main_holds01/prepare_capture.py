"""Reuse the reviewed E static hold harness structure, only in new N files."""
from pathlib import Path
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[5]
source=ROOT/'assets/art/action_v5/pickaxe_east/body_keyposes02/main_holds01/capture.gd'
s=source.read_text()
def change(old,new):
    global s
    assert old in s,old
    s=s.replace(old,new)
change('res://assets/art/action_v5/pickaxe_east/body_keyposes02/main_holds01/','res://assets/art/action_v5/pickaxe_north/projection_keyposes04/main_holds01/')
change('const BODIES="res://assets/art/action_v5/pickaxe_east/body_keyposes02/"','const BODIES="res://assets/art/action_v5/pickaxe_north/projection_keyposes04/layered_keyposes01/"')
change('const KEYS=["A","B","C1","D2"]','const KEYS=["A_load","B_bridge_inert","C_drive"]')
change('float(key)/4.0','float(key)/3.0')
change('Vector2(23,6 if context=="ore_front" else -3)','Vector2(0,6 if context=="ore_front" else -8)')
change('"E / "+KEYS[key]','"N / "+KEYS[key]')
change('Vector2.RIGHT,"pickaxe"','Vector2.UP,"pickaxe"')
change('secondary_active==(key>=2)','secondary_active==(key>=1)')
change('Only C1/D2 assert a real secondary palm','Only B/C assert real secondary palms; A left palm remains free')
change('A/B use declared inert S=P, not another palm','A uses declared inactive S=P, not the real free left-palm position')
change('var expected_split: bool=context=="ore_front" and key>=2','var expected_split: bool=false # All N tool/arms/core depths <=0; native ordering must not promote them over ore.')
change('Native world queue splits only foreground two-hand keys in front context','Native N queue retains full rear tool/arms on actor plane; no foreground promotion')
change('user://qa_pickaxe_keyposes_static_%d_%d','user://qa_pickaxe_N_keyposes_static_%d_%d')
change('range(4)','range(3)')
change('Four static Main._draw holds only.','Three N static Main._draw holds only.')
change('HERE+"fixture.json",HERE+"prepare_fixture.py",HERE+"probe_main.gd",HERE+"capture.gd"','HERE+"fixture.json",HERE+"prepare_fixture.py",HERE+"prepare_capture.py",HERE+"probe_main.gd",HERE+"capture.gd"')
# Observe each candidate import metadata too; no import operation happens here.
change('for path: String in Semantic.paths("hero"):source_paths.append(path)',
       'for path: String in Semantic.paths("hero"):\n\t\tsource_paths.append(path)\n\t\tif FileAccess.file_exists(path+".import"):source_paths.append(path+".import")')
change('"No fabricated trajectory/bind for static hold"','"No fabricated trajectory/bind for static hold"')
change('"canvas":pose.sample.canvas,"pivot":pose.sample.pivot,"registration":pose.sample.registration_offset,"scale":prepared.scale,',
       '"canvas":pose.sample.canvas,"pivot":pose.sample.pivot,"registration":pose.sample.registration_offset,"scale":prepared.scale,\n\t\t"tool_view":pose.sample.tool.view_id,"contact_error_reference_only":prepared.contact_error,')
change('"All imported layers resolve atomically"','"All imported layers resolve atomically"')
# Reuse full clean shutdown, source snapshots, no fallback, no gameplay side effects.
(HERE/'capture.gd').write_text(s)
print('N capture harness prepared from reviewed E structure, no inherited runtime draw override.')
