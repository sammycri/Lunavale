"""Fetch literal completed PixelLab frames; never redraw or transform the PNGs."""
import hashlib
import io
import json
import argparse
from pathlib import Path
from urllib.request import urlopen
from PIL import Image

ROOT = Path(__file__).resolve().parent
parser = argparse.ArgumentParser()
parser.add_argument('--take', choices=['01', '02'], default='01')
take = parser.parse_args().take
receipt = json.loads((ROOT / f'completion{take}.json').read_text(encoding='utf-8'))
result = receipt['structuredContent']
assert result['status'] == 'completed' and result['frames'] == 5
urls = result['download_urls']
assert len(urls) == 5
target = ROOT / f'raw{take}'
target.mkdir(exist_ok=True)
records = []
for index, url in enumerate(urls):
    with urlopen(url, timeout=60) as response:
        data = response.read()
    path = target / f'{index:02}.png'
    if path.exists():
        assert path.read_bytes() == data, 'Refuse to overwrite a different source'
    else:
        path.write_bytes(data)
    with Image.open(io.BytesIO(data)) as image:
        assert image.size == (64, 64) and image.format == 'PNG'
        rgba = image.convert('RGBA')
        colors = rgba.getcolors(4096)
        records.append({'index': index, 'path': path.relative_to(ROOT).as_posix(),
                        'url': url, 'bytes': len(data),
                        'sha256': hashlib.sha256(data).hexdigest(),
                        'canvas': list(image.size), 'alpha_bbox': rgba.getbbox(),
                        'opaque_colors': sum(c[3] > 0 for _, c in colors),
                        'alpha_values': sorted(set(rgba.getchannel('A').tobytes())),
                        'raw_unmodified': True})
manifest = {'job_id': result['job_id'],
            'charged_included': result.get('charged_generations'),
            'usd': 0, 'frames': records,
            'scope': 'Raw original body candidates only. No artistic or grip acceptance.'}
(target / 'downloads.json').write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8')
print(json.dumps(manifest, indent=2))
