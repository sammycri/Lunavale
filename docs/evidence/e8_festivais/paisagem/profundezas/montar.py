"""Rebuild shippable visual sources for shrine interiors, outside game startup."""
import argparse,sys
from palcos import material,NAMES,build,Path,json
from perfil import build_final
from embaixar import reduce
from mecanismos import devices,sheet
def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--study',action='store_true')
    ap.add_argument('dest',type=Path)
    ap.add_argument('locations',nargs='*',choices=list(NAMES))
    flags=ap.parse_args()
    dst=flags.dest;dst.mkdir(parents=True,exist_ok=True)
    for tag in flags.locations or NAMES:
        bank=material(tag)
        art=(build if flags.study else build_final)(tag,bank)
        indexed,paints,preview=reduce(art)
        indexed.save(dst/(tag+'.png'))
        paints.save(dst/(tag+'_paints.png'))
        # Viewing the composited RGB at scale independent of its control map.
        palette_art=art.convert('RGB') if flags.study else preview
        palette_art.crop((64,64,1088,768)).save(dst/(tag+'_vista.png'))
        book,locations=sheet(devices(tag,bank))
        book.save(dst/(tag+'_sheet.png'))
        (dst/(tag+'.json')).write_text(json.dumps(locations),encoding='utf8')
if __name__=='__main__':main()
