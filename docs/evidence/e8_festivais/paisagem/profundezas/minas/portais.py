"""Place the actual frames immediately before/after each surface crossing together."""
from PIL import Image,ImageDraw
from io import BytesIO
from galeria import OUT,txt,INK,BG
import subprocess,json
def screen(mine,n):
    cmd=['ffmpeg','-loglevel','error','-i',str(OUT/(mine+'.mp4')),'-vf',f'select=eq(n\\,{n})','-frames:v','1','-f','image2pipe','-c:v','png','-']
    return Image.open(BytesIO(subprocess.check_output(cmd))).resize((480,270),Image.Resampling.LANCZOS)
def main():
    trace=json.loads((OUT/'percurso.json').read_bytes())
    panel=Image.new('RGB',(976,610),BG)
    draw=ImageDraw.Draw(panel)
    for i,mine in enumerate(('aurora','abismo')):
        entry=next(int(r['film_frame']) for r in trace if r.get('event')==mine+'-entrada')
        y=i*303+3
        for j,label in enumerate(('Pedra Clara','Subsolo')):
            x=j*487+4
            draw.text((x+6,y+3),mine.capitalize()+' · '+label,font=txt(),fill=INK)
            panel.paste(screen(mine,entry-5 if not j else entry+3),(x,y+28))
    panel.save(OUT/'portais.webp',quality=95)
if __name__=='__main__':main()

