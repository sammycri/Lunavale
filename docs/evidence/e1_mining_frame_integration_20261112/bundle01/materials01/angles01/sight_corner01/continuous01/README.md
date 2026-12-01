# BL-007.08 — visada contínua entre o herói e a célula de mineração

Piloto executado em uma cópia privada do jogo com o pacote de mineração candidato. A posição da mira, o alcance e a geometria dos pés vêm do controlador atual. A consulta mantém as amostras de terreno de até 8 px e percorre continuamente o segmento até o centro da célula contra os footprints minerais expandidos pela extensão dos pés de 9 × 5 px. O alvo e os depósitos removidos são excluídos da lista. A visada das outras ferramentas, inimigos e animações históricas de ensaio continua pela função compartilhada.

O único ponto de chamada a substituir no fluxo por células é a consulta de `mining_preview` em `scripts/main.gd` e no controlador que deriva dele. `resolve_tool_contact` já reconsulta `mining_preview(contact.intent)` para o slot da picareta no instante do golpe. O gesto continua disponível com visada obstruída, sem dano nem custo.

## Comparação das caminhadas

A matriz reaproveita os mesmos depósitos, faixas, caminhos e pontos iniciais de `material-corridors-e1-e`. São 384 caminhadas locais e 7.696 passos observados, em oito direções, três faixas e quatro níveis, com a seed 81427. Os pontos iniciais vêm do ensaio. O movimento a partir deles usa as teclas e colisão do jogo. A prova inclui a seleção ao entrar, sair ou deslizar no limite do depósito.

| Superfície 1×1 | Amostras autorizadas antes → depois | Contatos antes → depois | Vãos visuais antes → depois |
| --- | ---: | ---: | ---: |
| Pedra | 1.036 → 1.036 | 948 → 948 | 88 → 88 |
| Cobre | 1.036 → 1.036 | 956 → 956 | 80 → 80 |
| Ferro | 1.036 → 1.036 | 904 → 904 | 132 → 132 |
| Cristal | 1.032 → 1.024 | 920 → 916 | 112 → 108 |

As únicas mudanças de admissão são os passos 11 e 13 da faixa nordeste −7 do cristal no piso 8, nos quatro níveis. O passo 12 já era obstruído na consulta anterior. Outras 12 consultas diagnósticas ao mesmo centro passaram a refletir a interseção com o mesmo ferro nos passos 6, 9 e 10. Nessas posições, a mira alcançava (14, 17), fora do cristal de (15, 17), e o preview real estava vazio em ambas as versões. Todos os 4.132 registros ópticos retidos são idênticos. Permanecem 408 vãos de apresentação em posições autorizadas. A matriz não inclui cobre 2×2 nem uma cobertura exaustiva de seeds ou caminhos.

## Pressionamento da picareta na quina

A célula selecionada permanece (15, 17) nos passos 11 a 14. Nos 12 gestos livres concluídos nos passos 11, 12 e 13, nenhuma alteração no HP dos dois depósitos, na energia, nos itens, no XP ou nas marcas. Cada nível autorizou no passo 14 um único golpe com custo 4 e uma marca no cristal, sem alterar o ferro vizinho.

| Nível | HP do cristal no passo 14 | Recompensa |
| --- | --- | --- |
| Inicial | 3 → 2 | Sem quebra |
| Cobre | 3 → 1 | Sem quebra |
| Ferro | 3 → 0 | +1 cristal, +8 XP |
| Lunar | 3 → 0 | +1 cristal, +8 XP |

## Campanha

A campanha candidata concluiu 18 capítulos, os 12 pisos e o primeiro combate do modo infinito. As 69 transações de mineração conservaram andar, alvo, célula, nível, HP, força, custo, itens, XP e contagem de callbacks. Os pés nas 69 ações, as três melhorias e o resultado de recarga do save também permaneceram iguais. Todas as ações tiveram marca de contato. As quatro matrizes locais e essa campanha não apontaram outra mudança de admissão que exija revisar o alcance.

[Recibo da comparação](receipt01.json) · [Laudos brutos e pinos](native01.zip)

## Reprodução

Prepare uma cópia independente do projeto sob `test-results`, incluindo os recursos importados e as fontes da bancada. O executor gera as cenas e modifica apenas os scripts na cópia. A execução arquivada usou Godot 4.7.2 em modo sem janela.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/sight_corner01/continuous01'
python -B "$work/run_mining_sight_pilot01.py" --project $copia --godot $godot --run-name continuous01
python -B "$work/compare_mining_sight01.py" "$copia/test-results/continuous01"
~~~

A comparação usa a matriz anterior em `test-results/material-corridors-e1-e` e o pacote arquivado `candidate_five_surfaces01` para comparar as transações da campanha.
