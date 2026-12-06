"""Build small original texture strips for the six underground materials."""
import json,argparse
from artefatos import mount
from pedra import paint,Path,SPLITS
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('dir',type=Path)
    dst=p.parse_args().dir
    dst.mkdir(parents=True,exist_ok=True)
    for key in SPLITS:
        for img,end in zip(paint(key),('', '_codes','_inks')):
            img.save(dst/(key+end+'.png'))
    im,cuts=mount()
    im.save(dst/'machines.png')
    (dst/'cuts.json').write_text(json.dumps(cuts),encoding='utf8')
if __name__=='__main__':main()
