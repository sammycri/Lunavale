"""Sizes and origins of a Lunavale fixture package. Run from its build root.
python3 peso.py output_dir
Expected inputs: game/scripts/probe_paths.gd, web/index.*, mobile/landscape.apk
"""
import hashlib
import json
import re
import sys
import zipfile
from collections import Counter
from pathlib import Path

def sha(path):
    h=hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda:handle.read(524288),b''):
            h.update(chunk)
    return h.hexdigest()

def group(p):
    if p.startswith('art/landscape/'):
        return ('landscape/rooms/yard' if p.startswith('art/landscape/rooms/yard/') else
                '/'.join(p.split('/')[1:3]))
    if 'festival' in p:
        return 'festivals'
    if p.startswith(('art/','audio/')):
        parts=p.split('/')
        return parts[0] if len(parts)<3 else '/'.join(parts[:2])
    return p.split('/')[0] if '/' in p else 'game'

def report():
    root=Path(sys.argv[1])
    root.mkdir(exist_ok=True,parents=True)
    names=['web/index.pck','web/index.wasm','mobile/landscape.apk',
           'game/scripts/probe_paths.gd','game/scripts/medir_portatil.gd',
           'game/scripts/release_campaign.gd','game/scripts/landscape/light/winter_table.gd',
           'game/scripts/landscape/rooms/library.gd','game/addons/lunavale_export/release_inventory.gd']
    base=Path('game')
    names.extend(str(p) for p in sorted((base/'scripts/landscape/').rglob('*.gdshader')))
    (root/'arquivos.sha256').write_text(''.join(f'{sha(Path(n))}  {n}\n' for n in names),encoding='utf8')
    paths=set(json.loads(Path('game/scripts/probe_paths.gd').read_text(encoding='utf8').split(':= ',1)[1]))
    families=Counter()
    assets=Counter()
    suffixes=Counter()
    imported={}
    gd_files=[]
    extras=[]
    unassigned=Counter()
    with zipfile.ZipFile(names[2]) as ap:
        # Reverse the import map written into the package. One logical asset
        # can have multiple entries: import map, texture and raw fallback.
        for i in ap.infolist():
            if not i.filename.startswith('assets/assets/') or not i.filename.endswith('.import'):
                continue
            label=i.filename[14:-7]
            for path in re.findall(rb'path(?:\.\w+)?="res://(\.godot/imported/[^"]+)"',ap.read(i)):
                imported['assets/'+path.decode()]=label
        for i in ap.infolist():
            p=i.filename
            label=imported.get(p)
            if p.startswith('assets/assets/'):
                label=p[14:].removesuffix('.import').removesuffix('.remap')
                if label.endswith('.gdc'):
                    gd_files.append(label)
                    label=label[:-1]
            if label:
                assets[label]+=i.compress_size
                families[group(label)]+=i.compress_size
                suffixes[p.rsplit('.',1)[-1]]+=i.compress_size
            else:
                unassigned[p.split('/')[0]]+=i.compress_size
    extras=[p for p in assets.keys() if p not in paths]
    required_absent=sorted(paths.difference(assets.keys()))
    result={
        'input_count':len(paths),
        'archive_sizes':{n:Path(n).stat().st_size for n in names[:3]},
        'android_compressed_bytes_by_family':dict(families.most_common()),
        'asset_stream_bytes':sum(assets.values()),
        'entries_by_extension_bytes':dict(suffixes.most_common()),
        'other_android_streams_bytes':dict(unassigned.most_common()),
        'apk_alignment_signature_headers_bytes':Path(names[2]).stat().st_size-sum(assets.values())-sum(unassigned.values()),
        'required_without_recognized_apk_mapping':required_absent,
        'extra_logical_file_count':len(extras),
        'extra_logical_file_examples':extras[:2],
        'extra_logical_file_bytes':sum(assets[p] for p in extras),
        'extra_logical_file_suffixes':dict(Counter(Path(p).suffix for p in extras)),
        'largest_by_logical_file':dict(assets.most_common(20)),
    }
    (root/'peso.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    print('assets',len(assets),'required',len(paths),'extra',len(extras),'unmapped',len(required_absent))
if __name__=='__main__':
    report()
