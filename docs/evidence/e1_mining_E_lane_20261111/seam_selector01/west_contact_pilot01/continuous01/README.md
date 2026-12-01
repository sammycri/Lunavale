# Ciclo oeste na emenda de registro

A [prova oeste](../native_west_contact01.json) passou em 197 posições a 60 Hz. O único deslocamento de registro ocorreu no passo 15 de `west_single_1x1_60_y+5`. O [oráculo](continuous_sources01.json) recupera os pés originais `(467,950836; 213,836594)`, refaz a projeção usando a picareta e compara os pontos um pixel mais perto e mais longe. As três posições usam a mesma faixa, minério e versão candidata do contorno.

| Posição | Célula | Translação do K2 | Resultado esperado |
| --- | --- | --- | --- |
| X−1 | `(13,6)` | 0 px | Um contato, 4 de energia, HP 2→1 |
| Centro | `(13,6)` | −1 px em X | Um contato, 4 de energia, HP 2→1 |
| X+1 | `(14,6)` | 0 px | Gesto livre, sem contato, custo ou efeito |

Cada caso abre uma nova história isolada e seleciona o gerador V2 com o mesmo piso 1 do ensaio anterior. O ponto perto do minério vem de eventos reais de movimento, com um último passo fracionário. O personagem usa o slot 4 e Espaço. O roteiro não reposiciona o personagem depois do spawn, não altera minérios e não muda HP, pegas, temporizador ou intensidade do golpe para obtê-lo. A prova conserva o layout, a ocupação e os vizinhos.

## Conferências do ciclo

O relógio original registra 31 poses por caso. A primeira é repouso, depois vêm as poses a cada atualização de 60 Hz, incluindo o retorno após 475 ms. O consumo ocorre na atualização 9, quando o relógio atravessa os 140 ms. O K2 ocupa as atualizações 9 e 10. K0, K1, K3 e K4 precisam coincidir com os comandos do perfil normal. O K2 mede as duas palmas e a projeção da sola nas camadas reais, com a mesma rotação e o mesmo registro relativo da ferramenta. Verifica a oclusão por contato na resolução real e guarda as imagens brutas com hashes para a revisão visual.

A variação horizontal da sola no centro é esperada no modelo atual. As fontes mostram os mesmos pixels opacos X28–33 na última linha de apoio de K1, K2 e K3 antes da translação. No centro, o K2 desloca esses pixels um à esquerda e o K3 os traz de volta. Os pés lógicos ficam fixos. A captura deve dizer se isso parece um deslizamento ou quebra de apoio. Um PASS de geometria apenas demonstra que o deslocamento observado corresponde ao previsto.

## Execução privada

A [preparação](prepare_west_continuous01.py) valida a linha de base publicada com espada `a40672cf`, o ponteiro da espada, o toque e o encaminhador de testes. O carregador preserva os freezes anteriores do oeste e revalida os demais arquivos. O [manifesto](continuous_sources01.json) guarda os hashes completos. Executar quando o Main ativo voltar aos bytes de produção e sem outro ensaio escrevendo fontes. Usar os scripts de que depende a bancada oeste anterior, já materializados nos cinco ensaios do recibo nativo.

```powershell
$work = 'docs/evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/continuous01'
python -B "$work/prepare_west_continuous01.py"
$name = 'test_mining_west_lattice_continuous01.gd'
Copy-Item -LiteralPath "$work/$name.txt" -Destination "tests/$name"
$env:LUNAVALE_MINING_REVIEW_VIEW = 'left'
$env:LUNAVALE_MINING_REVIEW_WEST_ROW = 'single'
$env:LUNAVALE_MINING_REVIEW_FOOTPRINT = '1x1'
python -B tools/run_scoped_candidate.py --godot $godot --script "res://tests/$name" --output res://test-results/e1_west_lattice_continuous01/headless --mode headless --timeout 180 -- --only-60
python -B tools/run_scoped_candidate.py --godot $godot --script "res://tests/$name" --output res://test-results/e1_west_lattice_continuous01/gpu --mode gpu --timeout 180 -- --only-60
python -B "$work/review_continuous_frames01.py" test-results/e1_west_lattice_continuous01/gpu/native/report01.json test-results/e1_west_lattice_continuous01/review
```

A [revisão de imagens](review_continuous_frames01.py) confere os 93 PNGs originais e prepara um filme lento, a 2× sem suavização, e uma prancha K1/K2/K3. Rever a captura original a 1×, a prancha e o filme para julgar continuidade, apoio, leitura do aço e oclusão. Se o reposicionamento K2 tornar o apoio instável, corrigir a origem antes de ampliar. A prova do ciclo e a revisão visual ainda aguardam execução.

O controlador oeste atual limita o K2 à picareta inicial. Após aceitar o ciclo, verificar se os atlas de cobre, ferro e lunar mantêm pivô, pegas, máscara metálica e a mesma projeção visível de contato. Cada material deve usar a troca normal e repetir os mesmos pontos com o contexto capturado; usar o [ensaio norte de tiers](../../../../e1_mining_N_lean_20261111/tiers01/README.md) como referência de upgrade e revalidação. A amostra oeste aqui usa apenas o tier inicial e nenhum arquivo de produção foi ativado.

As duas variantes passaram sem janela e em 186 capturas nativas, com os mesmos três pontos. A [variante com apoio fixo](planted01/README.md) conservou o pixel de apoio entre preparação, impacto e recuperação, mantendo os dois acertos e o gesto livre. No ponto livre, a separação no instante de impacto aparece no quadro ampliado. A recuperação aproxima o aço do contorno. Os outros tiers ainda aguardam prova com a troca normal. [Prancha](apoio_plantado_2x.png) · [Animação](gesto_plantado_2x.gif) · [Recibo](native_west_cycles01.json) · [Originais](native_west_cycles01.zip)
