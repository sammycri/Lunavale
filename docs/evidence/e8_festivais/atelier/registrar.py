"""Collect the complete seasonal art trial from an imported project.

Run in Windows or a Linux Xvfb session with an editor build of Godot.
All visits use private data directories. Existing evidence is replaced only
after every visit has finished and the inputs pass reunir.py's checks.
"""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
BASE = HERE.parent / 'base'
ROOT = HERE.parents[3]
SCENES = HERE.relative_to(ROOT).as_posix()
EVENTS = ['post', 'linen', 'boats', 'stones', 'broth']


def visit(godot, target, script, params=(), window=True):
    print('Percorrendo', target.name, flush=True)
    path = 'res://' + script
    target.mkdir(parents=True, exist_ok=True)
    log = target / 'godot.log'
    if window and os.name == 'nt':
        subprocess.run([sys.executable, '-X', 'utf8', BASE / 'capturar_windows.py',
                        '--timeout', '240', godot, path, target, *params], cwd=ROOT, check=True)
    else:
        if window:
            # Keep every graphical run outside the current desktop session.
            command = ['xvfb-run','-a','-s','-screen 0 1600x960x24',str(godot),
                       '--display-driver','x11','--rendering-method','gl_compatibility',
                       '--disable-vsync']
        else:
            command = [str(godot), '--headless']
        with tempfile.TemporaryDirectory(prefix='vale_perfil_') as profile:
            env = dict(os.environ, APPDATA=profile, XDG_DATA_HOME=profile,
                       XDG_CONFIG_HOME=profile, XDG_CACHE_HOME=profile, HOME=profile,
                       LUNAVALE_E8_PROFILE=profile, LUNAVALE_E8_OUTPUT=str(target))
            subprocess.run([*command, '--log-file', str(log), '--path', str(ROOT),
                            '--audio-driver','Dummy','--script', path, '--', *params],
                           check=True, cwd=ROOT, env=env, timeout=400)
    result = log.read_text(encoding='utf8', errors='replace')
    if 'ERROR:' in result:
        raise RuntimeError(result)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('engine', help='Godot 4.7.2')
    parser.add_argument('destination', type=Path, help='Diretório novo para as provas')
    parser.add_argument('--preview', action='store_true',
                        help='Permitir apenas neste processo as festas ainda em desenvolvimento')
    opt=parser.parse_args()
    exe = Path(shutil.which(opt.engine) or opt.engine).resolve(strict=True)
    dest = opt.destination.resolve()
    if dest.exists():
        raise ValueError('Escolha um diretório novo para preservar a rodada anterior.')
    flags = ['--try='+','.join(EVENTS)] if opt.preview else []
    with tempfile.TemporaryDirectory(prefix='vale_passeio_') as tmp:
        t = Path(tmp)
        areas = [t/name for name in ('street','pages','own','sites','walk','wares')]
        street, pages, own, sites, walk, wares = areas
        visit(exe, sites, 'tests/test_festival_sites.gd', ['--seeds',*flags], False)
        visit(exe, street, SCENES+'/visita.gd', flags)
        visit(exe, pages, 'tests/test_festival_pages.gd', flags)
        visit(exe, own, 'tests/test_festival_authorship.gd', flags)
        visit(exe, wares, 'tests/test_festival_wares.gd', ['--photos',*flags])
        for key in EVENTS:
            visit(exe, walk/key, SCENES+'/percorrer.gd', [key, *flags])
        subprocess.run([sys.executable, '-X','utf8', HERE/'reunir.py', *areas,
                        '--destination', dest], cwd=ROOT, check=True)


if __name__=='__main__': main()
