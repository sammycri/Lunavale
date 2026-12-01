"""Guarded decisions only. Working PNGs are authored by PixelLab Workbench.

No drawing is written locally here. Row stamps encode deliberate pixel choices;
the service applies them, returns immutable derivatives, and remains the authoring
path. C1/D2 are two static bodies, not frames of an approved animation.
"""
from pathlib import Path
from PIL import Image
import hashlib, json

ROOT = Path(__file__).resolve().parent
PAL = {
 '.':'#00000000', 'o':'#060303ff', 'n':'#0c1418ff',
 'd':'#143337ff', 'm':'#1c4949ff', 't':'#255650ff',
 'b':'#132b31ff', 'v':'#1e5151ff',
 'h':'#331b15ff', 'H':'#3d1e17ff',
 'e':'#e37a40ff', 's':'#df8950ff', 'k':'#fdb77dff',
 'l':'#fac891ff', 'r':'#f39050ff', 'j':'#ffa36cff',
 'c':'#edcfa4ff', 'C':'#fae9c6ff', 'a':'#c59567ff',
 'g':'#ab8644ff', 'G':'#9a773fff', 'w':'#7e572eff',
 'q':'#d9a876ff', 'u':'#d5b363ff',
}

def rgba(s): return tuple(bytes.fromhex(s[1:]))
def hx(c): return '#'+bytes(c).hex()
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def stamp(dst, x, y, rows):
    """Explicit row decisions; space is not selected, dot erases."""
    for j,row in enumerate(rows):
        for i,c in enumerate(row):
            if c != ' ': dst[(x+i,y+j)] = PAL[c]

def base_c():
    p={}
    # Remove the raised fist below the literal ear. Rebuild its obscured ear
    # contour, short neck and jacket collar; never copy a shifted head block.
    stamp(p,28,25,[
        'oskers', # 25: ear/shadow remains under the literal hair edge
        '.oeklr', # 26
        '..oHse', # 27: tapered jaw/neck silhouette, not a second fist
        '..ohhs', # 28
        'nddheskq',#29
        'ddmdbwcc',#30
        'dmtdbgcc',#31
        'mttmdmtd',#32
    ])
    # Restore shirt underneath the removed upper-arm roll. The existing belt,
    # strap, torso silhouette and all pixels below y40 remain literal.
    stamp(p,29,33,['mttmddd','mmttmdd','dmmttmd','ddmmttd','dddmmmd','ddddmdd','ddddddd'])
    return p

def base_d():
    p={}
    # Remove only the previous two high arms. The head above y27 is untouched;
    # the hidden lower jaw is redrawn within the old near-palm footprint.
    stamp(p,38,27,[
        'llkeo..........',
        'ekro...........',
        'seo............',
        'ao.............',
        'uGo............',
        'wno............',
        'mno............',
        'dno............',
        'dn.............',
    ])
    # Isolated old sleeve pixels at 44..48/26 and 45..47/24..25 are not head.
    stamp(p,45,24,['no.','do.'])
    stamp(p,44,26,['dn...'])
    # Shirt hidden by the old near cuff. Keep the chest and lean, authored in
    # its own existing teal ramp, without moving or stretching the torso.
    stamp(p,34,31,['ddmtd','dmttd','mtttd','mttmd','tttmd'])
    return p

def arms_c():
    a={}
    # Far upper arm: shoulder34,32 -> elbow42,37 -> palm38,35.
    stamp(a,34,31,[
        '  nn',
        ' ndmn',
        'ndmttn',
        'dmttttn',
        ' nttttmn',
        '  nmtttmn',
        '   ntttmn',
        '    nmmdn',
        '     nnn',
    ])
    # Far cuff and fist: near skin uses separate exact front subset below.
    stamp(a,36,33,[
        ' ookoo',
        'okllacn',
        'okllqcn',
        ' okeaGn',
        '  ooGn',
    ])
    # Near sleeve bends on the left of the body; the forearm wraps across it.
    # It is an articulated redraw, not a translated old sleeve rectangle.
    stamp(a,25,31,[
        '   nnn',
        '  ndmmn',
        ' ndmttn',
        ' ndttmn',
        'ndttmdn',
        'ndttmdn',
        'ndttmnn',
        'ndttmcCn',
        ' ndmcccGn',
        '  nccann',
        '   nnn',
    ])
    stamp(a,29,35,[
        ' ooo',
        'oklkn',
        'sllkn',
        'okren',
        ' ooo',
    ])
    return a

def arms_d():
    a={}
    # Far upper arm reaches right from the preserved, leaning shoulder. The
    # elbow at46,33 turns down toward S44.710,39.925 rather than face height.
    stamp(a,37,31,[
        '  nnnnnnn',
        ' ndmttttmn',
        'ndmttttttn',
        'dmtttmmmtn',
        ' nmmnnmttn',
        '      ntmn',
        '      nmcCn',
        '      ncccGn',
        '       naGn',
        '        nn',
    ])
    stamp(a,43,38,[
        ' ooo',
        'oklkn',
        'sllkn',
        'okren',
        ' ooo',
    ])
    # Near shoulder31,34 -> elbow29,43 -> P36.983,41.996. Clear teal masses
    # and a cream cuff distinguish the bent forearm from the jacket abdomen.
    stamp(a,27,33,[
        '    nnn',
        '   ndmmn',
        '  ndmttn',
        '  ndttmn',
        ' ndttmdn',
        ' ndttmdn',
        ' ndttmdn',
        'ndmttmdnnn',
        'ndtttttccCn',
        'ndtttttcccGn',
        ' nmmmmmaccGn',
        '  nnnnnnnn',
    ])
    stamp(a,35,40,[
        ' ooo',
        'oklkn',
        'sllkn',
        'okren',
        ' ooo',
    ])
    return a

def write_request(name,raw,sourceid,restoration,arms,front_regions):
    folder=ROOT/name;folder.mkdir(exist_ok=True)
    im=Image.open(raw).convert('RGBA'); px=im.load()
    restoration={k:v for k,v in restoration.items() if hx(px[k])!=v}
    # Every explicit arm pixel belongs to the redraw, even when identical to
    # the underlying shirt. The masks keep that provenance for exact layers.
    final={**restoration,**arms}
    changes=[]
    for k,v in final.items():
        if hx(px[k])!=v: changes.append([*k,hx(px[k]),v])
    op=[{'operation':'select_mask','layer':'image','frames':[1],'name':'full',
         'selector':{'kind':'rectangle','region':[0,0,63,63]},
         'reason':'Only the explicit guarded pixel coordinates below are mutated. Raw head/spine/legs outside the old-arm and new-arm masks are protected by a byte audit.'},
        {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'full','pixels':changes,
         'reason':f'{name} authorized free static arm redraw; restore cloth/head occluded by old arms, connect sleeves, render two real palms below the jaw; no tool embedded, no body registration change.'}]
    packet={'name':name,'source_id':sourceid,'source_path':str(raw.relative_to(ROOT)),
            'source_sha256':sha(raw),'included_cost':0,'usd_cost':0,
            'restoration_pixels':[[*k,v]for k,v in sorted(restoration.items(),key=lambda k:(k[0][1],k[0][0]))],
            'arm_pixels':[[*k,v]for k,v in sorted(arms.items(),key=lambda k:(k[0][1],k[0][0]))],
            'front_regions':front_regions,'changed_pixels':len(changes),
            'changes':op,'status':'request_saved_before_free_workbench_edit',
            'scope':'single static contact, no temporal/collision/curve acceptance'}
    (folder/'request.json').write_text(json.dumps(packet,indent=2),encoding='utf8')
    (folder/'changes.json').write_text(json.dumps(op,separators=(',',':')),encoding='utf8')
    print(name, 'guarded changed pixels',len(changes),'arm explicit pixels',len(arms))

write_request('C1',ROOT/'source_frames/01.png','f888772d-4b4c-4fb9-8473-d85958d01e01',base_c(),arms_c(),[[29,35,33,39],[36,33,42,37],[27,37,31,40]])
write_request('D2',ROOT/'source_frames/02.png','3941eefc-254e-4e20-aa7b-d115bef24afa',base_d(),arms_d(),[[35,40,39,44],[43,38,47,42],[33,40,36,43],[44,36,47,39]])
