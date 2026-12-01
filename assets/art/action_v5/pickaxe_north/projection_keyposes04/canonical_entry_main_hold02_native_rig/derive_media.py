"""Arrange exact captured crops; nearest-neighbour enlargement only."""
from pathlib import Path
import hashlib
import json
import subprocess
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
GPU = HERE / 'evidence/gpu01/main'
OUT = HERE / 'evidence/gpu01'
names = ['clean', 'ore_front', 'ore_behind']
board = Image.new('RGB', (3 * 124 + 12, 144), '#19232a')
draw = ImageDraw.Draw(board)
for index, name in enumerate(names):
    image = Image.open(GPU / 'stills' / ('D_' + name + '_1x.png')).convert('RGB')
    assert image.size == (112, 112)
    board.paste(image, (12 + index * 124, 26))
    draw.text((12 + index * 124, 8), name, fill='white')
board.save(OUT / 'D_Main_contexts_1x.png')
board.resize((board.width * 4, board.height * 4), Image.Resampling.NEAREST).save(OUT / 'D_Main_contexts_4x.png')
command = [r'C:\ffmpeg\bin\ffmpeg.exe', '-hide_banner', '-loglevel', 'error', '-framerate', '30', '-i', str(GPU / 'frames/%04d.png'), '-c:v', 'libx264', '-crf', '17', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', str(OUT / 'review.mp4')]
with (OUT / 'ffmpeg.log').open('wb') as log:
    subprocess.run(command, stdout=log, stderr=subprocess.STDOUT, check=True)
sources = list((GPU / 'frames').glob('*.png')) + list((GPU / 'stills').glob('*.png'))
outputs = [OUT / 'D_Main_contexts_1x.png', OUT / 'D_Main_contexts_4x.png', OUT / 'review.mp4']
audit = {'scope': 'Exact 112x112 captured crops arranged with labels; 4x nearest neighbour. Video is 45 static frames at30fps, not an animation/cadence test.',
         'frames': 45, 'dimensions': [960, 540], 'fps': 30,
         'captured_sources': {p.relative_to(OUT).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest() for p in sources},
         'outputs': {p.name: hashlib.sha256(p.read_bytes()).hexdigest() for p in outputs}}
(OUT / 'media_audit.json').write_text(json.dumps(audit, indent=2) + '\n')
print(json.dumps({'outputs': audit['outputs'], 'source_count': len(sources)}))
