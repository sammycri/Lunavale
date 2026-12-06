"""Fetch the exact acoustic CC0 notes used for the original score. Offline game."""
import argparse
import concurrent.futures
import hashlib
import json
from pathlib import Path
from urllib.parse import quote
from urllib.request import urlopen

def get(row,manifest,folder):
    path=folder/row['local']
    if path.parent!=folder or not path.name.endswith('.wav'):
        raise ValueError(path)
    url='https://raw.githubusercontent.com/'+manifest['repo']+'/'+manifest['commit']+'/'+quote(row['path'])
    blob=path.read_bytes() if path.exists() else urlopen(url,timeout=30).read()
    if blob[:4]!=b'RIFF' or hashlib.sha256(blob).hexdigest()!=row['sha256']:
        raise ValueError('Arquivo inesperado em '+str(path))
    if not path.exists():
        path.write_bytes(blob)

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('folder',type=Path)
    parser.add_argument('--estacoes',action='store_true',help='Rebuild the four newer scores.')
    args=parser.parse_args()
    manifest=json.loads(Path(__file__).with_name('origens_estacoes.json' if args.estacoes else 'origens.json').read_text(encoding='utf8'))
    args.folder.mkdir(exist_ok=True,parents=True)
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(lambda r:get(r,manifest['libraries'][r['lib']] if args.estacoes else manifest,args.folder),manifest['notes']))
    (args.folder/'notes.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf8')

if __name__=='__main__':
    main()
