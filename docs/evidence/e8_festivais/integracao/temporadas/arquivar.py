"""Conferir e arquivar uma jornada completa de duas edições. Dados de ensaio."""
import argparse
import hashlib
import json
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parent
FESTIVALS = {
    "linen": (13, "Varal das Estampas", "grove"),
    "boats": (19, "Barquinhos do Remanso", "lake"),
    "stones": (33, "Cantoria da Pedreira", "stone"),
    "broth": (46, "Noite dos Caldos", "marsh"),
}
TAKES = ((1,"banca"), (1,"escolha-2"), (1,"na-mochila"), (1,"reencontro"), (2,"recibo-3"), (2,"obra"))


def ensure(ok, message):
    if not ok:
        raise ValueError(message)


def save(data, path):
    path.write_text(json.dumps(data, ensure_ascii=False, sort_keys=True, indent=2)+"\n",encoding="utf8")


def review(result, event):
    date, title, place = FESTIVALS[event]
    ensure(result['id'] == event and not result['failures'], "Incorrect event or failed run")
    flags = result['flags']
    ensure("--photos" in flags and '--days-fixture' not in flags and '--first' not in flags, "Use both years with nights in bed")
    ensure(result['nights'] == date + 56, "Missing nights")
    ensure(len(result['growth']) == 2, "Need both years")
    ensure(len(set(result['people'])) >= 3 and all(result['people'].count(person)==2 for person in set(result['people'])), "Roster incomplete or duplicated")
    rows = {(r['year'],r['step']):r for r in result['steps']}
    ensure(len(rows)==len(result['steps']), "Repeated frame name")
    purse = result['initial_funds']
    for year in (1,2):
        day = date+(year-1)*56
        lookup = lambda key: rows[year,key]
        ensure(lookup('convite')['day'] == day-1 and lookup('convite')['panel']['words']['title']==title, "Invitation")
        ensure(lookup('preparo')['day'] == day and lookup('preparo')['region'] == place, "Approach")
        ensure(lookup('largada')['time'] > lookup('preparo')['time'], "Did not wait for opening")
        work = lookup(f"recibo-{year+1}")["memory"]["current_work"]
        ensure(bool(work), "Missing work")
        if year == 1:
            kept = lookup('recibo-0')['memory']['current_work']
            ensure(kept == lookup('recibo-1')['memory']['current_work'] and kept != work, "Did not preserve and then replace")
        ensure(lookup('banca')['purse'] == purse and lookup('banca')['memory']['food_left']==3, "Unexpected stock or funds")
        purse -= 72 if year==1 else 24
        ensure(lookup('na-mochila')['purse']==purse and lookup('na-mochila')['food']==1, "Sale or bag")
        ensure(lookup('na-estante')['food']==0 and lookup('na-estante')['memory']['piece'], "Snack not used or permanent piece missing")
        ensure(lookup('na-estante')['panel']['work']==work==lookup('na-festa')['panel']['work'], "Exhibit mismatch")
        ensure(lookup('reencontro')['day']==day+1 and len(lookup('reencontro').get('voice',[]))>=2, "No next-day dialogue")
        ensure(lookup(f'eco-guardado-{day+1}')['memory']['current_work']==work, "Final reload")
        if year==2:
            ensure(rows[1,'recibo-2']['memory']['current_work']==lookup('na-estante')['memory']['previous_work'], "Previous edition lost")
    return rows


def validate_frame(data):
    ensure(data.startswith(b'\x89PNG\r\n\x1a\n'),"Invalid PNG")
    w,h = struct.unpack('>II',data[16:24])
    ensure((w,h)==(960,540), f"Expected full scene, got {w}x{h}")
    return {"width":w, "height":h, "sha256":hashlib.sha256(data).hexdigest()}


def verify_saved(folder,event):
    result = json.loads((folder/'jornada.json').read_text(encoding='utf8'))
    review(result,event)
    frames = json.loads((folder/'quadros.json').read_text(encoding='utf8'))
    ensure(len(frames)==len(TAKES),"Wrong frame count")
    for name, meta in frames.items():
        ensure(meta==validate_frame((folder/name).read_bytes()),name)


def archive(event,path):
    result = json.loads((path/(event+'-route.json')).read_text(encoding='utf8'))
    log = (path/'godot.log').read_text(encoding='utf8')
    ensure('OpenGL' in log and 'ERROR:' not in log,"Unsuccessful rendering")
    rows = review(result,event)
    ensure(all((path / row['image']).is_file() for row in result['steps']),"Incomplete capture set")
    images = {str(y)+'-'+tag+'.png': (path/rows[y,tag]['image']).read_bytes() for y,tag in TAKES}
    meta = {k:validate_frame(data) for k,data in images.items()}
    dest = ROOT/event
    dest.mkdir(exist_ok=True)
    for name,data in images.items():
        (dest/name).write_bytes(data)
    save(meta,dest/'quadros.json')
    save(result,dest/'jornada.json')
    verify_saved(dest,event)
    print(f"OK {event}. {result['checks']} verificações, {result['inputs']} entradas, {len(rows)} momentos.")


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('event', choices=FESTIVALS, nargs='?')
    parser.add_argument('output', type=Path, nargs='?')
    args=parser.parse_args()
    if args.output:
        ensure(args.event,"Event required")
        archive(args.event,args.output)
    else:
        for key in [args.event] if args.event else FESTIVALS:
            verify_saved(ROOT/key,key)
            print(f"OK {key}.")
