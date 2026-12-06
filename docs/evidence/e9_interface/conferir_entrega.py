"""Check the source and cross-references of the published E9 evidence.
Run in a checkout containing the E9 records. A subsequent change to a
verified file requires renewed evidence or examination of the difference.
This does not substitute for running the tests themselves.
"""
from pathlib import Path
from urllib.parse import urlsplit, unquote
import hashlib
import json
import re

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
def digest(p):
    with p.open('rb') as f:
        return hashlib.file_digest(f,'sha256').hexdigest()
def read(name):
    return json.loads((HERE/name).read_text(encoding='utf8'))
def sources(mapping, base=ROOT):
    changed=[]
    for name,value in mapping.items():
        p=base/name.removeprefix('res://')
        if not p.is_file() or digest(p)!=value:
            changed.append(name)
    if changed: raise ValueError(changed)
    return len(mapping)
def local_links():
    guide=ROOT/'docs/27_direcao_permanente.md'
    count=0
    broken=[]
    for p in [*HERE.rglob('*.md'),guide,ROOT/'AGENTS.md']:
        for ref in re.findall(r'\]\(([^)]+)\)',p.read_text(encoding='utf8')):
            u=urlsplit(ref)
            if u.scheme or not u.path:continue
            if not (p.parent/unquote(u.path)).exists():
                broken.append((p.relative_to(ROOT).as_posix(),ref))
            count+=1
    if broken:raise ValueError(broken)
    return count
def main():
    proj=(ROOT/'project.godot').read_text(encoding='utf8')
    assert 'run/main_scene="res://scenes/release.tscn"' in proj
    assert 'run/main_scene.lunavale_release="res://scenes/release.tscn"' in proj
    core=read('resultado.json')
    assert core['success'] and not core['study'] and not core['changed']
    inventory=read('mochila/registro/uso.json')
    assert inventory['completed'] and not inventory['candidate'] and not inventory['issues']
    pages=read('levantamento/galeria.json')
    assert pages['selected_in_chromium']==pages['files_decoded']==186 and pages['focused_in_viewport']==90
    assert pages['html_sha256']==digest(HERE/'levantamento/galeria.html')
    film=read('filme/verificacao.json')
    assert film['sha256']==digest(HERE/'filme/cinco_para_a_praca.mp4')
    route=read('estabilidade/registro/integrada.json')
    assert route['result']['done']==route['result']['loops'] and not route['result']['errors']
    reg=read('regressoes/final.json')
    assert reg['aprovados']==65
    hud=read('hud/registro/normal.json')
    assert hud['versao']=='normal' and all(path['status']==0 for path in hud['percursos'].values())
    maps=read('cartografia/registro/folhas.json')
    assert maps['versao']=='normal'
    narrative=read('escrita/publica/resumo.json')
    assert not narrative['study'] and set(narrative['ready'])==set(narrative['ran'])
    annual=read('longevidade/registro/resumo.json')
    assert annual['anterior']['signature']==annual['atual']['signature']
    assert all(a['passing'] and a['days']==112 and a['visits']==111 for a in annual.values())
    origin=read('longevidade/registro/origem.json')
    assert not origin['differences']
    sources_ok={'core':sources(core['sources']),
                'inventory':sources(inventory['final_sha256']),
                'maps':sources(maps['implementacao'],ROOT/'scripts/interface/cartografia'),
                'stability':sources(route['hashes']),
                'story':sources(narrative['scope'])}
    entry=read('inicio/registro/resultado.json')
    assert entry['verificacoes']==54
    portability=read('portatil/integrado/pacotes.json')
    post=portability['verified_after_tests']
    assert not post['candidate'] and not post['changed']
    portable={}
    for name in ('android','web','linux','windows'):
        sessions=read('portatil/integrado/'+name+'.json')
        assert len(sessions)==2 and all(s['crafted'] and not s['failures'] for s in sessions)
        portable[name]=sum(s['checks'] for s in sessions)
    assert sum(portable.values())==781
    results=dict(source_checks=sources_ok,markdown_links=local_links(),snapshot=origin['content'],
                 files_in_snapshot=origin['files'],gallery=pages['images'],film=film['sha256'],
                 packages=portable,launch=entry["verificacoes"],regressions=reg['aprovados'],route_loops=route['result']['done'],
                 calendar=annual['atual']['signature'])
    (HERE/'conferencia.json').write_text(json.dumps(results,indent=2)+'\n',encoding='utf8')
    print(results)

if __name__=='__main__':main()
