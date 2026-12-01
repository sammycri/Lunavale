# Piloto leste de contorno e empunhadura

O [replay de 794 posições](east_contact_pilot01.json) preserva os 197 contatos e recusas oeste já medidos. Nos 597 pontos leste, a arte bilateral de partida deixava oito vãos e 16 pré-toques. A posição revisada da ferramenta e das palmas, combinada ao contorno abaixo, fecha os 24 desencontros no replay. A célula indicada, o registro do cenário, a física e a posição do personagem permanecem iguais.

As duas [texturas privadas](preview01.png) partem do cobre oeste. O 1×1 perde três texels do contorno. No 2×2, retiramos 25 texels necessários e sete para suavizar os degraus; 17 pixels adjacentes recebem o tom de borda já presente. A largura opaca do 2×2 passa de 69 para 68 px. As imagens preservam o cobre visível, as âncoras, a base e a metade direita. Cada perfil tem `fixture=true` e `pending`.

O [protótipo K2](../east_grip_presentation01.gd.txt) lê a posição contínua que a seleção existente já calculou. Nos primeiros três pixels de uma coluna, a ferramenta avança visualmente 2 px. Quando a ponta cai a menos de 2 px da emenda horizontal, as palmas e a ferramenta movem 2 px para dentro da mesma fileira. O desenho do corpo e dos pés fica imóvel. A máscara do aço muda sem deformar o cabo ou alterar as duas pegas. São 286 poses revistas entre os 597 pontos leste e 14 combinações medidas de faixa e deslocamento. Em cada combinação K2, as duas palmas ainda têm pelo menos cinco pixels de sobreposição opaca com o corpo.

Com limite de dois texels para o recuo do contorno, dois pré-toques do 2×2 superior persistiam nos passos 20 e 21 da fase −10,25. Os pixels do contato ficavam mais de dois texels abaixo da borda. O recuo a três texels elimina os dois e conserva os contatos admitidos. Na configuração antiga, há seis amostras positivas do 1×1 e cinco do 2×2 com máscara metálica igual à de uma recusa no mesmo atlas. Mudar apenas a silhueta preservaria essas contradições. [Busca de política](../explore_east_pose_policy01.py) · [Análise de borda](../explore_east_edge_trim01.py)

## Treze execuções nativas de contato

Execute `python -B docs/evidence/e1_mining_E_lane_20261111/seam_selector01/build_east_grip_native01.py` e materialize os quatro nomes em `tests/` segundo o [manifesto](../east_grip_native_sources01.json). O ensaio exige a cena normal assinada após a publicação da espada, com o Main `a40672cf`, a vara, a rede, o toque e `project.godot` conforme o recibo. Use `tools/run_scoped_candidate.py`, modo headless e uma raiz nova por rota, com `-- --only-60`.

| Escopo | Script | Rotas |
| --- | --- | --- |
| `remaining` | `test_mining_east_grip_scan01.gd` | 1×1 bottom, 2×2 top, 2×2 bottom. Em cada rota, `critical`, `boundary` e `seam` |
| `control` | `test_mining_east_grip_scan01.gd` | 2×2 top e bottom, ambos `critical` |
| `paired` | `test_mining_east_grip_paired01.gd` | 1×1 bottom e 2×2 bottom, ambos `critical` |

Use `LUNAVALE_MINING_EAST_PILOT_SCOPE` para o escopo e o prefixo `LUNAVALE_MINING_REVIEW_` para `VIEW=right`, `FOOTPRINT`, `EAST_ROW` e `EAST_HOLDOUT`. O scanner confere o deslocamento esperado de cada pose, os pés, o tile, a colisão e a concordância entre seleção e contato. Os cinco inícios antigos bloqueados continuam fora da cobertura. No pareado, o teste compara o comando do corpo antes e depois do ajuste. O replay offline usa os pontos assinados acima. O reteste nativo é separado.

## Movimento no motor

O [modelo de transição](east_grip_easing01.json) usa uma rampa suave de 40 a 140 ms, mantém o deslocamento completo no contato de 140 a 180 ms e o recolhe até 280 ms. Nos 188.314 ticks simulados, com 121 defasagens de quadro a 30, 60 e 144 Hz, a diferença entre amostras fica em até 1 px por eixo. Um texel na manga do K0 conserva a ligação da mão alta quando a ferramenta sobe 1 px. As 43 geometrias de pose e deslocamento amostradas mantêm contato com a silhueta do corpo. Uma combinação K1 tem só um pixel cardinal adjacente e pede atenção em movimento. [Auditoria do punho](../audit_east_grip_easing01.py) · [Receita de rampa](../east_grip_ramp01.gd.txt)

Depois do reteste K2, execute `python -B docs/evidence/e1_mining_E_lane_20261111/seam_selector01/build_east_grip_ramp_gpu01.py`. Materialize os três nomes adicionais do [manifesto GPU](../east_grip_ramp_gpu_sources01.json). Rode `test_mining_east_ramp_gpu01.gd` pelo mesmo lançador de ensaios, com `--mode gpu` e `-- --only-60`, sem variáveis de rota. O ensaio usa o cobre 1×1 da primeira mina e duas posições por teclado na mesma faixa. A primeira admite a célula e deve causar um efeito, gastar quatro de energia e levar o HP de dois para um. A segunda é um golpe livre que usa a manga ajustada e conserva o HP e a energia. Cada gesto grava 31 quadros originais de 960×540, a cadência e o estado da ferramenta. Conferir o braço alto antes de K1, os dois apoios no contato e a saída K3 no tamanho real do jogo. O ensaio e a avaliação visual ainda estão pendentes.

## Prova nativa

As onze varreduras e os dois pares passaram nas 597 posições observadas. O primeiro ensaio da pedra grande chamava o observador antigo com uma intenção incompleta. O sucessor lê o K2 efetivamente preparado. O pareado converteu os valores do JSON nas mesmas unidades vetoriais e de célula do motor. Os cinco pontos iniciais bloqueados pelo mapa continuam na conta de cobertura. [Contato](native_east_contact01.json) · [Relatórios](native_east_contact01.zip)

A rampa passou 777 verificações, com 62 quadros nativos no cobre 1×1. A primeira bancada exigia duas pegas ativas inclusive no fim da recuperação. O reteste compara preparação e recuperação com a pose assinada original e exige as duas pegas no impacto. No quadro K2, o acerto encosta no minério e o gesto livre mantém vão. O acerto teve um efeito, custo 4 e HP de 2 para 1. O vazio manteve HP e energia. [Prancha](east_ramp_native_2x01.png) · [Animação](east_ramp_native_2x01.gif) · [Recibo](east_ramp_native01.json) · [Originais](east_ramp_native01.zip)
