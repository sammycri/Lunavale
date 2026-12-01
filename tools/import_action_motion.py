"""Copy the observed PixelLab action frames unchanged, keeping their native canvas.

This imports completed jobs from a saved tool receipt; it never generates pixels,
normalizes frame bounds or infers hand tracks. Sockets are reviewed separately.
"""
import concurrent.futures
import json
from pathlib import Path
import re
import urllib.request

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'assets/art/motion_v3/action_receipt.json'
DEST = ROOT / 'assets/art/motion_v3/hero/swing_v3'
receipt = json.loads(SOURCE.read_text(encoding='utf-8'))
text = '\n'.join(block.get('text','') for block in receipt['content'])
names = {'south':'down','south-east':'down_right','east':'right','north-east':'up_right','north':'up','north-west':'up_left','west':'left','south-west':'down_left'}
groups = {}
group = None
for line in text.splitlines():
    if line.startswith('  ') and not line.startswith('    ') and ' — ' in line:
        group = 'east_retry' if 'modular_swing_east_retry' in line else 'empty_se' if 'modular_swing_se_empty' in line else 'closed' if 'modular_swing_east_closed' in line else 'initial' if 'modular_tool_swing' in line else None
    if group and line.startswith('    '):
        side, _, urls = line.strip().partition(': ')
        if side in names:
            found = re.findall(r'https://[^\s,]+\.png\?t=\d+', urls)
            if found: groups.setdefault(group,{})[names[side]] = found
directions = groups.get('initial',{}).copy()
directions.update(groups.get('closed',{}))
directions.update(groups.get('empty_se',{}))
directions.update(groups.get('east_retry',{}))
requests = []
for direction, urls in directions.items():
    folder = DEST/direction
    folder.mkdir(parents=True,exist_ok=True)
    for index,url in enumerate(urls): requests.append((folder/f'{index:02d}.png',url))
def download(entry):
    path,url=entry
    record=path.with_suffix('.source.txt')
    if path.exists() and record.exists() and record.read_text()==url: return
    req=urllib.request.Request(url,headers={'User-Agent':'Mozilla/5.0'})
    path.write_bytes(urllib.request.urlopen(req,timeout=90).read())
    record.write_text(url,encoding='utf-8')
with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool: list(pool.map(download,requests))
print('Imported native action frames: '+repr({side:len(urls) for side,urls in directions.items()}))
