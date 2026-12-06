"""Instrument a separate frozen runtime. Leaves the live project untouched."""
import re,sys,tempfile
from pathlib import Path
from estudio import PROJECT,REL,freeze
TIMER=(REL/'cronometro.gd').as_posix()
pattern=r'^(?:static )?func ([a-zA-Z0-9_]+)\((?:[^()]|\([^()]*\))*\)(?:\s*->\s*[\w\[\],. ]+)?\s*:\s*\n(?=\t)'
methods=('run','prepare','backdrop','_draw','_process','draw_ground','stage','cast','install','load','configure','place','field','design','mount','generate','set_cave')
parts=('mine','dungeon','roster','region','floor','abyss','arena','music','router','route','records','npc','prepare','actor','fishing','guardian','hazard','threat','startup','preload','schedule','build','setup','migrate','dungeon','load','update','configure')
def main():
    dst=Path(sys.argv[1]).resolve()
    freeze(dst)
    for path in (dst/'scripts').rglob('*.gd'):
        if 'review/' in path.as_posix():continue
        text=path.read_text('utf8')
        if TIMER in text:continue
        label=path.relative_to(dst/'scripts').with_suffix('').as_posix()
        def inject(m):
            name=m.group(1)
            if name not in methods and not any(x in name for x in parts):return m.group()
            if name=='_static_init':return m.group()
            return m.group()+f'\tvar _section_duration := preload("res://{TIMER}").new("{label}:{name}")\n'
        out=re.sub(pattern,inject,text,flags=re.MULTILINE)
        if out!=text:path.write_text(out,encoding='utf8',newline='\n')
    arg=dst/REL/'primeira.gd'
    text=arg.read_text('utf8').replace('var tick:=Time.get_ticks_usec()',f'var probe := preload("res://{TIMER}").new("baseline")\n\t\tprobe.begin()\n\t\tvar tick:=Time.get_ticks_usec()')
    text=text.replace('var spikes:Array=[]','var sections:=probe.finish()\n\t\tvar spikes:Array=[]')
    text=text.replace('tick=Time.get_ticks_usec()','probe.begin()\n\t\t\ttick=Time.get_ticks_usec()')
    text=text.replace('if i>0 and','marks=probe.finish()\n\t\t\tif i>0 and')
    text=text.replace('"spikes":spikes','"spikes":spikes,"sections":sections').replace('print(stage," ",loading," ",spikes[0])','print(stage," ",loading)')
    arg.write_text(text,encoding='utf8',newline='\n')
if __name__=='__main__':main()

