"""Recover the authorized result by its original ID, never submit a generation."""
from pathlib import Path
from urllib.request import urlopen
from concurrent.futures import ThreadPoolExecutor
import hashlib, json
HERE = Path(__file__).resolve().parent
JOB = 'e42921fe-c1a0-4903-a28a-42b4018fd823'
raw = HERE / 'raw_frames'
raw.mkdir(exist_ok=True)
def recover(index):
    url = f'https://api.pixellab.ai/mcp/images/{JOB}/download?index={index}'
    path = raw / f'{index:02}.png'
    if not path.exists():
        with urlopen(url, timeout=45) as response:
            path.write_bytes(response.read())
    return {'index': index, 'path': str(path.relative_to(HERE)).replace('\\', '/'),
            'url': url, 'sha256': hashlib.sha256(path.read_bytes()).hexdigest(),
            'bytes': path.stat().st_size}
with ThreadPoolExecutor(max_workers=3) as pool:
    files = list(pool.map(recover, range(3)))
(HERE / 'raw_download_manifest.json').write_text(json.dumps({'job_id': JOB, 'files': files,
    'source_bytes_untouched': True, 'generation_submissions': 1}, indent=2) + '\n')
print(json.dumps({'job_id': JOB, 'recovered': len(files), 'new_generations': 0}))
