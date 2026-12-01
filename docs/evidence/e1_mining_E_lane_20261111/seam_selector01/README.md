# Mineração nas emendas leste e oeste

A seleção da célula inteira continua separada do contato visível. Esta revisão pergunta se os desencontros remanescentes cabem numa correção da mira que depende só dos pés e do golpe autorado. Foram reconstituídos 782 passos nativos a 60 Hz. A posição projetada, o tile e a admissão originais conferem em todos os passos. Cinco rotas leste permaneceram bloqueadas e ficam fora da inferência. [Dados e hashes](seam_selector01.json)

| Amostra | Regra atual, vão / pré-toque | Ponto de aço mais avançado e linha dos pés | Arredondamento da origem desenhada |
| --- | ---: | ---: | ---: |
| Leste, 126 controles | 0 / 1 | 16 / 0 | 1 / 0 |
| Leste, 465 holdouts | 9 / 14 | 67 / 0 | 5 / 21 |
| Oeste, 126 passos 2×2 | 0 / 1 | 11 / 0 | 0 / 1 |
| Oeste, 65 passos 1×1 | 0 / 1 | 3 / 0 | 0 / 2 |

Os 71 pontos de aço leste não oferecem um ponto único melhor nos holdouts, mesmo se usados para ajustar o candidato. O ponto atual também é o melhor pelo critério declarado nos controles separados. No oeste, o ajuste nos 126 passos 2×2 preserva o ponto atual e o pré-toque do 1×1 fica no controle separado. Permitir qualquer XY fixo por pose, até fora da lâmina, mantém pelo menos quatro desencontros no leste central, dez no alto, quatro no baixo e dois no oeste. A busca parte as regiões possíveis pelos limites exatos das células. O PNG, o alcance atual e o efeito de golpe permanecem como nos originais. [Recomposição reproduzível](review_seam_selector01.py)

Uma função arbitrária do Y pode escolher um valor por fase representada e separar estes dados. A amostra ainda carece de um par exatamente equivalente. Uma curva suave encontra limites mesmo quando permitimos offsets fora do aço. A até 4 px de mudança por 1 px de fase Y, conservar todos os toques força pelo menos 2, 9 e 3 admissões no vazio para as poses leste central, alta e baixa. No oeste, a até 2 px por px, dois vãos continuam forçados. A função pode pagar por esse resultado recusando toques verdadeiros. Se depende de X e Y normalizados, a 0,5 px por px ainda há três contradições no leste central, uma no alto e uma no oeste. O teste mais permissivo a 1 px por px não encontrou contradições desse tipo e não prova que uma curva válida exista. A tabela e os limites descrevem só os casos medidos. [Envelopes, intervalos e testemunhos](seam_selector01.json)

No leste alto, o passo 16 do 1×1 tem 2,83 px de vão a fase −10,3091 e a 16,681 px da face. O passo 16 do 2×2 inferior toca a fase −10,3864 a 18,272 px da face. A trajetória começa por pressionar a direção e conserva os tiles, o pivô e a configuração de cada minério. No oeste, o 1×1 toca a 21,818 px da face, na fase +5,8366. O 2×2 superior tem 1,41 px de vão mesmo a 20 px da face, na fase +6,6665. Esses pares sugerem que mudar o contorno da face pode resolver uma divergência que um deslocamento de âncora por fase recriaria no outro tamanho. A precisão atual dessas amostras permite propor o teste abaixo, e o teste nativo ainda é necessário para confirmar o caso exato.

## Ensaio pareado no controlador

Os [dois testes preparados](paired_stance_sources01.json) reaproveitam o mapa gerado, o perfil inicial e os observadores de aço e rocha dos ensaios anteriores. Leste mede 16,75, 17,50 e 18,25 px da face, com Y a −10,35 do centro da fileira. Oeste mede 20,25, 21,00 e 21,75 px da face, a Y +5,84. A aproximação usa teclas e passos a 60 Hz, com ajuste fracionário no fim de cada eixo, dentro da tolerância de 0,02 px. O par só tem força de evidência quando as transformações do corpo e do aço no quadro K2 também coincidem após remover a tradução entre tiles.

O relatório registra a célula atual, a cardinal e a linha dos pés sob o mesmo golpe, antes de comparar o cobre 2×2 atual com o raster anterior no mesmo retângulo. Se um tamanho toca e o outro deixa um vão, o comparador verifica todas as células que poderiam separar as duas ocupações. Se a pedra pequena toca e sua célula também pertence ao 2×2 com vão, qualquer seleção cega de uma única célula terá de admitir os dois ou recusar o contato verdadeiro. Um único ponto que faça essa demonstração prioriza o contorno óptico ou a compatibilidade da apresentação com a célula já escolhida. Se a comparação não reproduzir as diferenças, as amostras anteriores continuam válidas apenas nos pés registrados. Nenhuma rota foi marcada como bem-sucedida com base no replay.

| Saída | `VIEW` | `FOOTPRINT` | Variáveis adicionais |
| --- | --- | --- | --- |
| `east_small` | `right` | `1x1` | `EAST_ROW=bottom`, `EAST_HOLDOUT=critical` |
| `east_large` | `right` | `2x2` | `EAST_ROW=bottom`, `EAST_HOLDOUT=critical` |
| `west_small` | `left` | `1x1` | `WEST_ROW=single` |
| `west_large` | `left` | `2x2` | `WEST_ROW=top` |

1. Execute `python -B docs/evidence/e1_mining_E_lane_20261111/seam_selector01/build_paired_stance01.py` e verifique o manifesto. Os `.gd.txt` correspondem aos nomes a materializar em `tests/`. Os testes pinam o Main normal com vara, rede03 e toque publicado. Aguarde o fim de qualquer transação reversível que esteja usando um Main candidato.
2. Para cada rota, aplique o prefixo `LUNAVALE_MINING_REVIEW_` às variáveis e passe o teste correspondente ao `tools/run_scoped_candidate.py` em `--mode headless`. Use `--output res://test-results/<raiz>/<saída>` novo e `-- --only-60`.
3. Execute `python -B docs/evidence/e1_mining_E_lane_20261111/seam_selector01/compare_paired_stance01.py test-results/<raiz>` com os quatro relatórios restaurados. Registre diferenças de desenho, discrepâncias de raster e as células possíveis como resultados distintos. O ensaio permanece em revisão privada.

## Execução pareada no motor

As quatro rotas passaram a 60 Hz, com três posições por tamanho e direção. As poses e os pés relativos coincidiram nos seis pares. No leste, o 2×2 tocou em todos e o 1×1 manteve 2,83 a 3,61 px de vão. No oeste, a pedra pequena tocou e o 2×2 manteve 2 a 2,83 px de vão nas três posições, com ocupação pequena contida na grande. Os mesmos resultados do 2×2 ocorreram com a máscara antiga nessas posições. Os pares oeste demonstram que uma seleção cega de uma única célula não consegue separar os dois contatos com essas silhuetas. [Comparação](paired_native01.json) · [Originais](paired_native01.zip)

O [piloto oeste de contorno e registro](west_contact_pilot01/README.md) reproduziu os 794 vãos e separou um conflito de máscara idêntica com os PNGs privados e um deslocamento visual de 1 px no K2. O replay fecha os 197 passos e pares oeste. O leste e a fluência do ciclo seguem em revisão.
