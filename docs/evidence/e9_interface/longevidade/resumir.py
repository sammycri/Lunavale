"""Human-readable comparison of the two traversals."""
from pathlib import Path
import json
HERE=Path(__file__).resolve().parent
reports=json.loads((HERE/'registro/resumo.json').read_text(encoding='utf8'))
origin=json.loads((HERE/'registro/origem.json').read_text(encoding='utf8'))
previous,current=reports['anterior'],reports['atual']
assert previous['signature']==current['signature']
assert not origin['differences']
def number(v):return f'{v:,}'.replace(',','.')
items=[
    ('Dias','days'),('Noites','nights'),('Visitas a eventos','calendar_entries'),
    ('Mudanças de lugar','positions'),('Locais distintos','regions'),
    ('Consultas matinais completas','visits'),('Transições de tela','transitions'),
    ('Entradas do roteiro','inputs'),('Verificações','checks'),
    ('Moedas ao iniciar','initial'),('Moedas ao concluir','final')
]
rows=['# O que permaneceu depois da viagem','',
    'As duas partidas terminaram no dia 112. A mudança de interface conservou os resultados das 18 visitas, as obras, as decisões, os gastos e as receitas. Os testes conferem os registros de cada encontro e o estado final. [Resumo das medições](registro/resumo.json) · [Método e limites](README.md) · [Referência](registro/anterior/) · [Campanha atual](registro/atual/)','',
    '| Observação | Anterior | Atual |','| --- | ---: | ---: |']
for label,key in items:
    rows.append(f'| {label} | {number(previous[key])} | {number(current[key])} |')
v=current['methods_by_day']
rows+=['',f"Nas consultas matinais da versão atual, foram {v['pad']} dias com o direcional e {v['touch']} com toque. A referência usa teclado. Os comandos são simulados. A versão atual também alterna tamanho, área segura e leitura ampliada. As duas partidas foram aceleradas, com imagem renderizada. O roteiro guarda os comandos adicionais de direcional e toque separadamente. Veja o [lote de distribuição](../portatil/README.md) para as provas com o sistema operacional.",'',
       '## Memória ao devolver a tela ao mundo','']
y=current['yearly_return']
t=y['steady_texture_delta_mib']
rows += [f"No mesmo dia e estação dos dois anos, {y['same_node_count']} das {y['paired']} manhãs comparáveis apresentaram a mesma quantidade de nós de cena depois de fechar a pausa. No recorte que exclui a primeira primavera, a diferença mediana do uso de texturas do segundo para o primeiro ano foi de {str(t['median']).replace('.',',')} MiB em {t['n']} manhãs. O estado da paisagem, os recursos em cache e as dimensões variam. Essa comparação observa retenção na situação repetida. Não demonstra ausência de toda forma de vazamento.",'',
         f"A [cópia de execução](registro/origem.json) coincide com os {number(origin['files'])} arquivos verificados do jogo na pasta de desenvolvimento. As medições dos contadores do Godot são locais. As sessões tiveram outras provas em andamento, e as janelas das variantes têm tamanhos diferentes. Para comparar o custo de abrir a mesma página, use as medições pareadas da [distribuição](../portatil/README.md)."]
(HERE/'RESULTADOS.md').write_text('\n'.join(rows)+'\n',encoding='utf8')
