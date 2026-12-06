"""Instrument high-level GDScript scopes in a private scratch project only."""
from pathlib import Path
import re
import shutil
import sys
import tempfile

HERE=Path(__file__).resolve().parent
PATTERN = re.compile(
    r'^(?:_?(?:configure|install|prepare|load|generate|populate|build|materialize|rebuild|spawn|place|sync|reset|refresh|activate)(?:_|$)'
    r'|set_region$|route$|_process$|find_nearest$|update_npcs$|_update_optional_art$'
    r'|_draw$|_bake_|map_tiles$|motion_texture$|nearest_walkable$|texture_for$|set_visual_terrain$|_resident_goal$)'
)
FUNC = re.compile(r'^(?:static )?func (\w+)\(')

def instrument(root: Path):
    root=root.resolve()
    parent=Path(tempfile.gettempdir()).resolve()
    if not root.is_relative_to(parent) or not any(p.name.startswith('LunavaleFiveFairLab') for p in root.parents):
        raise ValueError('O projeto deve pertencer a um laboratório temporário de festas.')
    shutil.copy2(HERE/'intervalo.gd',root/'intervalo.gd')
    count=0
    for src in (root/'scripts').rglob('*.gd'):
        if not src.resolve().is_relative_to(root):
            raise ValueError(f'Link externo em {src}')
        text=src.read_text(encoding='utf8')
        if 'res://intervalo.gd' in text:
            raise ValueError('Projeto já instrumentado.')
        lines=[]
        current=None
        nesting=0
        for line in text.splitlines(True):
            lines.append(line)
            found=FUNC.match(line)
            if found and PATTERN.match(found[1]):
                current=found[1]
            if current:
                nesting+=line.count('(')-line.count(')')
                if nesting<=0:
                    if line.rstrip().endswith(':'):
                        count+=1
                        lines.append(f'\tvar _scope_timer:=preload("res://intervalo.gd").new("{src.stem}.{current}")\n')
                    current=None
                    nesting=0
        changed=''.join(lines)
        changed=re.sub(r'(?<![.a-zA-Z_])load\(',r'preload("res://intervalo.gd").asset(',changed) if not re.search(r'func load\(',changed) else changed
        if text!=changed:src.write_text(changed,encoding='utf8',newline='\n')
    print(f'{count} funções instrumentadas em {root}.')


if __name__=='__main__':
    instrument(Path(sys.argv[1]))
