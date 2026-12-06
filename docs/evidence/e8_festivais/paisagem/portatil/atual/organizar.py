"""Assemble the final paired release proofs after a successful run.
Usage: python organizar.py <Windows-Chrome folder> <Android folder> <output>
Stored plates are reduced contact sheets; JSON retains capture dimensions.
"""
from pathlib import Path
from PIL import Image
import hashlib,json,re,shutil,sys

GROUPS={
  "superficie":("market","table","lamp","wharf","forest","winter_court"),
  "chegada":("farm","tea_day","tea_evening"),
  "quintal":("yard_spring","yard_summer","yard_autumn","yard_winter"),
  "santuarios":("water_shrine","leaves_shrine","echo_shrine"),
  "minas":("aurora_1","aurora_7","aurora_12","abyss_1"),
}
LEVELS={
  "farm":"Fazenda", "walk":"Caminhada na praça", "wharf":"Cais",
  "forest":"Bosque", "tea_evening":"Casa de chá à noite","tea_day":"Casa de chá de dia",
  "water_shrine":"Santuário das Águas", "leaves_shrine":"Santuário das Folhas",
  "echo_shrine":"Santuário dos Ecos",
  "aurora_1":"Aurora, andar 1","aurora_7":"Aurora, andar 7","aurora_12":"Aurora, andar 12",
  "abyss_1":"Abismo, andar 1","winter_court":"Noite dos Caldos",
}
def fmt(f,d=1):
    return f'{f:,.{d}f}'.replace(',','@').replace('.',',').replace('@','.')
def hash_(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()
def deliver(web,android,out):
    out.mkdir(exist_ok=True,parents=True)
    statuses={}
    shots={}
    for os,src in [('web',web),('android',android)]:
        d=json.loads((src/'benchmark.json').read_text(encoding='utf8'))
        assert d['status']=='ok' and d['release'] and not d['failures'] and not d['differences'] and not d['startup']['assets']['missing']
        assert len(d['photos'])==20 and len(d['fields'])>=10
        p=out/(os+'.json')
        statuses[os]=d
        signatures={}
        for shot in d['photos']:
            f=src/(shot+'.png')
            im=Image.open(f)
            assert list(im.size)==d['photos'][shot]['size'] and f.stat().st_size==d['photos'][shot]['bytes']
            signatures[shot]=hash_(f)
        shutil.copyfile(src/'benchmark.json',p)
        shots[os]=signatures
    (out/'telas.json').write_text(json.dumps(shots,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    W,H=480,270
    for name,images in GROUPS.items():
        panel=Image.new('RGB',(W*2,H*len(images)),(21,29,37))
        for n,scene in enumerate(images):
            for j,platform in enumerate([web,android]):
                im=Image.open(platform/(scene+'.png')).convert('RGB')
                im.thumbnail((W,H),Image.Resampling.LANCZOS)
                panel.paste(im,(j*W+(W-im.width)//2,n*H+(H-im.height)//2))
        panel.save(out/(name+'.webp'),quality=91,method=4)
    if (android/'memory.txt').exists():
        content=(android/'memory.txt').read_text(encoding='utf8',errors='replace')
        (out/'memoria-android.txt').write_text(content,encoding='utf8')
    a=statuses['web'];b=statuses['android']
    rows=[]
    for key,n in LEVELS.items():
        if key not in a['runs']:continue
        x,y=(v['runs'][key] for v in (a,b))
        rows.append(f"| {n} | {x['frames']} | {fmt(x['frame_ms']['p50'])} / {fmt(x['frame_ms']['p95'])} | {fmt(y['frame_ms']['p50'])} / {fmt(y['frame_ms']['p95'])} | {fmt(x['texture']/1048576)} / {fmt(y['texture']/1048576)} |")
    assert a['startup']['assets']==b['startup']['assets']
    assert a['checks']==b['checks']
    return a,b,'\n'.join(rows)

def sizes(out):
    info=out/'peso.json'
    if not info.is_file():
        return ""
    d=json.loads(info.read_text(encoding='utf8'))
    assert not d['required_without_recognized_apk_mapping']
    def mib(n):
        return fmt(n/1048576,2)
    f=d['android_compressed_bytes_by_family']
    package=d['archive_sizes']
    return f"""
## Espaço ocupado

| Conteúdo medido | MiB |
| --- | ---: |
| Pacote de recursos do navegador | {mib(package['web/index.pck'])} |
| Módulo WebAssembly do motor | {mib(package['web/index.wasm'])} |
| APK com o motor e o roteiro de medição | {mib(package['mobile/landscape.apk'])} |
| Pranchas antigas de moradores dentro do APK | {mib(f['art/npcs'])} |
| Quintais sazonais dentro do APK | {mib(f['landscape/rooms/yard'])} |
| Artes e sons na família de festivais dentro do APK | {mib(f['festivals'])} |
| Materiais de santuários e minas dentro do APK | {mib(f['landscape/depths'])} |
| Materiais da família de luz dentro do APK | {mib(f['landscape/light'])} |

O [inventário de tamanhos](peso.json) associa cada caminho lógico do catálogo aos arquivos de que precisa dentro do APK, incluindo sua textura importada. Examina também os dados brutos presentes no pacote. Todos os caminhos previstos foram encontrados por esse segundo método. Há ainda {d['extra_logical_file_count']} scripts compilados dentro da pasta de arte que ficam fora da lista mínima, incluindo roteiros de captura antigos. Ocupam {mib(d['extra_logical_file_bytes'])} MiB. A instalação medida usa a configuração de depuração. A versão de loja requer sua própria medição.

A maior família de imagens do APK pertence aos moradores antigos. Os retratos de conversa recortam essas pranchas e há poses que as usam quando falta um quadro de movimento próprio. Uma eventual redução precisa preservar os recortes de rosto e todas as poses ainda visíveis. O tamanho no arquivo, a transferência real pelo navegador e a memória em uso representam custos diferentes. A medição do pacote é anterior à compressão de rede.
"""

def memory(out):
    p=out/'memoria-android.txt'
    if not p.exists():
        return ""
    match=re.search(r'TOTAL PSS:\s*(\d+)\s+TOTAL RSS:\s*(\d+)',p.read_text())
    if not match:return ""
    pss,rss=(fmt(int(k)/1024,1) for k in match.groups())
    return f"Ao final da visita, o processo do jogo no dispositivo virtual ocupava {pss} MiB de memória proporcional (PSS) e {rss} MiB de memória residente (RSS). A diferença inclui páginas compartilhadas com outros processos."

def variation(out,web):
    p=out/'variacao.json'
    if not p.exists():return ""
    d=json.loads(p.read_text(encoding='utf8'))
    prev=d['first']['chrome']['timings']['walk']['frame_ms']
    warm=d['second']['chrome']['timings']['walk']['frame_ms']
    now=web['runs']['walk']['frame_ms']
    return f"""Nas [duas visitas exploratórias à mesma praça](variacao.json), com a mesma revisão dos scripts de produção, o Chrome mediu medianas de {fmt(prev['p50'])} ms e {fmt(warm['p50'])} ms em 45 quadros. Os percentis 95 foram {fmt(prev['p95'])} ms e {fmt(warm['p95'])} ms. Na visita final, a mediana foi {fmt(now['p50'])} ms e o percentil 95 foi {fmt(now['p95'])} ms. Houve quadros acima de 33,3 ms, o orçamento de tempo de 30 quadros por segundo. A variação entre execuções limita as conclusões sobre a fluidez. As cópias exploratórias ainda continham 28 imagens de quintal desativadas. Elas ficaram fora dos pacotes finais. A primeira versão do roteiro mudava a data do quintal diretamente e depois acabava com o calendário de exploração inválido ao salvar. A praça foi medida antes desse ponto. As telas posteriores foram descartadas. O novo roteiro passa as noites pelo calendário do jogo, valida os salvamentos e verifica o resultado antes de cada foto."""

def main():
    web,android,out=map(Path,sys.argv[1:4])
    a,b,rows=deliver(web,android,out)
    mem=a['startup']['assets']['count']
    revision=json.loads((out/'revisao.json').read_text(encoding="utf8"))
    assert revision['assets']['files']==mem
    if (out/'peso.json').exists():
        assert json.loads((out/'peso.json').read_text(encoding='utf8'))['input_count']==mem
    def dimensions(d):
        return " × ".join(str(x) for x in d['photos']['farm']['size'])
    story=f"""# Festas, casas e subsolo no Chrome e no Android emulado

A mesma revisão da campanha foi instalada nos dois ambientes em 5 de dezembro de 2026, depois da revisão da ocupação das células do mapa e da iluminação da mesa de inverno. O percurso reuniu **{a['checks']} verificações e {len(a['photos'])} telas em cada ambiente**. Os dois localizaram os {fmt(mem,0)} recursos esperados pelo inventário da versão distribuída. O navegador usou o pacote Web de distribuição. O Android usou um APK de depuração com a cena de distribuição do jogo.

[Identificação dos pacotes](arquivos.sha256) · [Dados do Chrome](web.json) · [Dados do Android](android.json) · [Assinaturas das telas originais](telas.json) · [Provas de toque e controle nas cinco festas](../festas/README.md) · [Prova das ferramentas](../ferramentas/README.md)

A [identificação dos arquivos de entrada](revisao.json) confere a cópia com o projeto de desenvolvimento. As assinaturas conjuntas dos {revision['scripts']['files']} arquivos de cena, scripts e shaders coincidiram nos dois diretórios, assim como as de todos os {fmt(mem,0)} recursos. A coleta exclui os dois scripts do roteiro e a cena inicial alterada para chamá-lo. Essa comparação identificou 28 imagens antigas numa cópia temporária anterior. O pacote usado nesta página foi refeito após retirar as sobras e sua lista foi conferida novamente.

## O percurso

Na primeira parte, a partida chega à praça para o Correio de Volta, compra o papel da banca, separa as seis cartas e recebe o postal. O arquivo de progresso é salvo. Na visita seguinte, o viajante caminha pela praça à noite e entra na casa de chá pela porta. As imagens do cais e do bosque conferem a luz ao sair da casa. A instalação da luminária de cobre na fazenda e o desenho do quintal são conferidos nas quatro estações. As áreas seguintes têm provas próprias de interação e de desenho.

| Área | O que a partida conferiu |
| --- | --- |
| Os três santuários | Os comandos ativaram os mecanismos, o mural de cada sala apareceu no material correto e a passagem abriu. Houve retorno à superfície. |
| Aurora e Abismo | Nos andares 1, 7 e 12 da Aurora e no primeiro do Abismo, o relevo da parede chegou à placa gráfica com seu mapa de cores. O desenho da escada veio do conjunto de peças da mina. |
| A mesa de inverno | São seis fontes acesas em 4 de inverno. No dia seguinte, ainda no mesmo mapa, todas se retiram. A [comparação dos rostos e da neve](../../luz/caldos.md) está disponível em tamanho maior. |

As quatro estações são alcançadas pela passagem das noites, com a luminária instalada a partir de uma peça fornecida à mochila. Nos santuários, o roteiro começa com o reparo de Clóvis registrado. Na Aurora, começa com a conversa com Rony registrada. Para visitar o Abismo, fornece o marco final da história e solicita uma expedição ao jogo. O arquivo de progresso é validado em cada quintal, santuário e andar visitado. A entrada direta nas camadas permite examinar o desenho e a memória. A descoberta da entrada a partir da história fica fora do escopo desta prova. Os trechos do quintal, santuários, minas e mesa de inverno usam partidas próprias. O filme [Um ano de festas](../../../entrega/filme/README.md) acompanha um mesmo arquivo de progresso até a estante.

## Comparar os desenhos

Cada prancha traz o navegador à esquerda e o Android emulado à direita. As telas de origem medem {dimensions(a)} e {dimensions(b)} pixels, respectivamente. O roteiro recolhe as notificações e os indicadores do personagem para a foto, preservando as telas da banca e do minijogo. O Android também mostra os controles de toque. Os originais foram reduzidos mantendo a proporção. Os pequenos movimentos de água, neve e personagens pertencem ao instante de cada captura.

| Prancha | Ordem das cenas |
| --- | --- |
| [Fazenda e casa de chá](chegada.webp) | Fazenda, casa de chá de manhã e à noite. |
| [Festividades e paisagem](superficie.webp) | Banca, mesa do Correio, luminária, cais, bosque e Noite dos Caldos. |
| [Quintal da casa](quintal.webp) | Primavera, verão, outono e inverno. |
| [Paredes dos santuários](santuarios.webp) | Águas, Folhas e Ecos. |
| [Camadas das minas](minas.webp) | Aurora 1, 7 e 12, depois Abismo 1. |

## Tempo dos quadros e memória

O jogo rodou em Godot {a['engine']} com o renderizador {a['renderer']}. O Chrome identificou `{a['gpu']}`. O Android emulado é um dispositivo virtual AOSP, API 35, x86_64 e quatro núcleos, com `{b['gpu']}`. A memória do aparelho virtual é 2 GiB. Houve uma campanha de longa duração em execução no computador durante a medição. As duas plataformas desta prova foram executadas em sequência. O tempo da inicialização de uma nova partida até seu primeiro desenho no roteiro foi {fmt(a['startup']['new_game_draw_us']/1e6,2)} s no navegador e {fmt(b['startup']['new_game_draw_us']/1e6,2)} s no Android emulado. Esse intervalo começa com o jogo já carregado. O tempo de transferir e instalar o pacote fica fora dele.

A tabela usa milissegundos entre atualizações completas do cenário. As três salas dos santuários foram examinadas pela montagem do material e pela interação, sem medição de uma série de tempos. O primeiro valor é a mediana e o segundo é o percentil 95. Cada série simula o movimento com passos de 1/30 s e descarta cinco quadros de aquecimento. As séries curtas avaliam o carregamento da cena e podem refletir a compilação dos primeiros efeitos. Em séries de 18 quadros o percentil 95 coincide com o maior tempo medido. A última coluna informa a memória das texturas em MiB segundo o próprio Godot, no fim da série. Há um [retrato separado do uso de memória do processo Android](memoria-android.txt). Os tempos de GPU apresentados nos JSONs podem vir zerados ou ultrapassar muito a duração do quadro quando o dispositivo virtual ou a API Web não disponibilizam essa consulta. A tabela usa o relógio real de cada cenário. {memory(out)}

| Cena | Quadros | Chrome p50 / p95 | AOSP p50 / p95 | Texturas Chrome / AOSP |
| --- | ---: | ---: | ---: | ---: |
{rows}

{variation(out,a)}

O processamento gráfico do Android acontece por software no emulador. O tempo de cada quadro também depende da carga do computador. Essa prova confirma carregamento, funcionamento dos materiais e os gestos descritos acima. Fluidez, autonomia de bateria, calor, toque real e desempenho de um telefone físico precisam ser medidos no aparelho. Os tempos do navegador foram observados em uma GPU de desktop. Os [dados anteriores](../README.md) incluem uma comparação com renderização por software no navegador.

{sizes(out)}
## Repetir

O [roteiro de execução](../medir.gd) usa a herança normal de `release_campaign.gd`. Os comandos do [ensaio inicial](../README.md) preparam a cópia descartável, a lista de recursos e as duas exportações. Para comparar os arquivos do projeto e da cópia, execute o [verificador de revisão](revisao.py) duas vezes com `python revisao.py PASTA_DO_PROJETO LISTA_GD SAIDA_JSON`. Use a mesma lista `probe_paths.gd` nas duas chamadas e compare os arquivos gerados. O preparador agora registra quais arquivos ele mesmo copiou para retirar os que deixarem de existir na origem. O [teste do preparador](test_preparacao.py) confere três execuções na mesma cópia, preservando o arquivo local e arquivando a imagem obsoleta com seus dados de importação. Se usar uma edição anterior com um marcador vazio, a preparação em pasta nova evita manter esses arquivos antigos. Use `--gpu` em `navegador.py` para utilizar o adaptador gráfico no Windows. Defina `LUNAVALE_EMULATOR_CORES=4` antes de executar `android.sh`. Crie um diretório vazio e portas exclusivas para cada execução. A janela e o áudio do emulador ficam desativados. A rotina encerra sua própria instância ao terminar.

Para conferir o peso e as assinaturas, organize a cópia do projeto em `game`, os arquivos Web em `web` e o APK em `mobile/landscape.apk`. Execute `python peso.py PASTA_SAIDA` a partir da pasta que contém essas três pastas. Use o caminho completo do [script de inventário](peso.py).

Para remontar estas pranchas, mantenha os diretórios resultantes com `benchmark.json` e os PNGs. Use `python organizar.py PASTA_WEB PASTA_ANDROID PASTA_SAIDA` com Pillow instalado. O programa confere a dimensão e o número de bytes de cada imagem, registra a assinatura SHA-256, verifica as duas listas de recursos e reúne as medições. Os pacotes de teste e o progresso descartável permanecem fora do projeto.
"""
    (out/'README.md').write_text(story,encoding='utf8')
if __name__=='__main__':main()

