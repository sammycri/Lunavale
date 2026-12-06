"""Compare the Correio with original and compiled stride loading in isolated projects."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
from statistics import median
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1]))
from laboratorio import PROJECT, REL, BASE, setup, invoke

ATELIER = REL.parent / 'atelier'
STUDY = HERE.relative_to(PROJECT)
SOURCE = Path('scripts/e3_resident_stride.gd')
ARCHIVE = Path('scripts/resident_stride_archive.gd')
VERIFY = Path('tools/build_resident_strides.gd')
SIMULATE = Path('tests/test_resident_stride_archives.gd')
DRAW = Path('tests/render_resident_stride_archives.gd')


def copy(project: Path, path: Path) -> None:
    dest = project / path
    dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(PROJECT / path, dest)


def lab(project: Path, historical: bool) -> None:
    setup(project, True)
    if historical:
        subprocess.run(
            ['git', 'apply', '--reverse', str(HERE/'implantacao.diff')],
            cwd=project, check=True
        )
    for path in (ATELIER/'controle.gd', ATELIER/'medicoes.gd', STUDY/'sonda.gd', VERIFY):
        copy(project, path)
    # Keep the original cases when future festivals enter the calendar.
    timing = project / ATELIER / 'medicoes.gd'
    body = timing.read_text('utf8').replace('in Catalog.ids():', 'in ["post"]:')
    # The prepared fixture bypasses starting a story from the title.
    # Enable the same soundscape that the normal campaign starts there.
    body = body.replace('scene.started=true', 'scene.started=true\n\tscene.start_audio()')
    timing.write_text(body, encoding='utf8')
    profile = body.replace('res://tests/fixtures/festival_campaign.gd',
                           'res://' + (STUDY/'sonda.gd').as_posix())
    (project/STUDY/'medicoes.gd').write_text(profile, encoding='utf8')
    reader = project / BASE / 'paisagem.gd'
    # Only the instrumented pass keeps additional samples, including both
    # residents crossing the threshold and the next route calculation.
    src = reader.read_text('utf8')
    src = src.replace('if detail and step > 8000:',
                      'if detail and (step > 8000 or (key == "post-festa" and i-warmup >= 40 and i-warmup <= 100)):')
    src = src.replace('slow.slice(0,8)', 'slow.slice(0,80)')
    reader.write_text(src, encoding='utf8')


def validate(original: Path, current: Path, engine: Path, output: Path, graphics: bool) -> None:
    invoke(current, engine, VERIFY, output, arguments=('--check',))
    # Run the differential test with the exact earlier controller. Only
    # ordinary copies in the lab are rewritten, no linked test or asset.
    shutil.copy2(original/SOURCE, current/'old_stride.gd')
    for path in (SIMULATE, DRAW):
        src = (current/path).read_text('utf8')
        src = src.replace('res://tests/fixtures/stride_source.gd', 'res://old_stride.gd')
        src = src.replace('var clip: Dictionary=gaits._clip(id,HEADINGS[i])',
                          'var clip: Dictionary=gaits._clip(id,HEADINGS[i]) if gaits.has_method("_clip") else gaits.actors[id][HEADINGS[i]]')
        (current/path.name).write_text(src, encoding='utf8')
    invoke(current, engine, Path(SIMULATE.name), output/'simulacao')
    if graphics:
        invoke(current, engine, Path(SIMULATE.name), output/'composicao', gpu=True)
        invoke(current, engine, Path(DRAW.name), output/'desenho', gpu=True)


def view(folder: Path, name: str) -> dict:
    data = json.loads((folder/'tempos.json').read_text('utf8'))
    return next(v for v in data['views'] if v['view'] == name)


def summarize(output: Path, sides: tuple[Path,...]) -> None:
    summary = {}
    for side in sides:
        branch = output / side.name
        stats = {}
        probe = branch/'sonda'
        if probe.exists():
            data = view(probe,'post-festa')
            frames = sorted(data['largest_updates'],key=lambda x:x['sample'])
            at = [f for f in frames if f['sample'] in (94,95)]
            if len(at)!=2 or any(not f.get('music_playing') for f in at):
                raise ValueError('A música da festa não tocava na janela de chegada.')
            stats['arrival']=at
        for key in ('post-normal','post-festa','post-saída'):
            passes = [view(f,key) for f in sorted(branch.glob('rodada-*'))]
            if passes:
                clock = ('frame_ms','update_ms','render_cpu_ms','render_gpu_ms','draw_calls')
                stats[key] = {metric:{quantile:median(s[metric][quantile] for s in passes)
                                      for quantile in ('p50','p95','p99','max')} for metric in clock}
                stats[key]['absolute_max'] = max(s['frame_ms']['max'] for s in passes)
        stats['source_sha256'] = hashlib.sha256((side/SOURCE).read_bytes()).hexdigest()
        summary[side.name]=stats
    (output/'resumo.json').write_text(json.dumps(summary, indent=2, ensure_ascii=False)+'\n',encoding='utf8')


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('godot', type=Path)
    ap.add_argument('--output', type=Path)
    ap.add_argument('--gpu', type=int, default=0, help='pares de medições, Windows com pywin32')
    ap.add_argument('--sonda', action='store_true', help='medir processos e pixels com a GPU')
    args=ap.parse_args()
    if args.gpu < 0: ap.error('Quantidade negativa de rodadas')
    exe=args.godot.resolve()
    if not exe.is_file(): ap.error('Informe o executável do Godot')
    temp=Path(tempfile.mkdtemp(prefix='LunavaleFestivalLab')).resolve()
    output=args.output.resolve() if args.output else temp/'resultados'
    output.mkdir()
    print(f'Laboratório em {temp}, resultados em {output}',flush=True)
    old,new = temp/'anterior',temp/'atual'
    lab(old,True)
    lab(new,False)
    validate(old,new,exe,output/'equivalencia',args.sonda or args.gpu>0)
    if args.sonda or args.gpu:
        for project in (old,new):
            invoke(project,exe,STUDY/'medicoes.gd',output/project.name/'sonda',
                   arguments=('festa','--detalhe'),gpu=True)
    for i in range(args.gpu):
        order = (old,new) if i % 2 == 0 else (new,old)
        for project in order:
            invoke(project,exe,ATELIER/'medicoes.gd',output/project.name/f'rodada-{i+1}',
                   arguments=('festa',),gpu=True)
    summarize(output,(old,new))


if __name__ == '__main__':
    main()
