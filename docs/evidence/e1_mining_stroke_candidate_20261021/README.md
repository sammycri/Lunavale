# Picareta E — protótipo de trajetória e reação ao contato

21/10/2026. **Piloto restrito; a guia temporal de pilot05 recebeu parecer independente favorável e aceite da coordenação.** Não ativa uma nova picareta no jogo normal nem encerra BL-007.04, BL-011 ou E1. `mining_stroke_review_profile` começa vazio; só o harness instala a hipótese E. O corpo cinza é referência de escala, e a ferramenta é uma guia sobreposta: braços, oclusão e família completa continuam ausentes. Os registros de pilot04 abaixo preservam a curva anterior.

## Revisão atual: pilot05

A hipótese02 acrescenta preparo explícito antes da descida. A ponta passa por `(12,-33)/0°` na fase 0, `(16,-27)/90°` na fase 0,20, `(16,-13)/150°` na fase 0,35 e `(25,-12)/100°` na fase 0,50. Só 0,20–0,50 permite efeito: **0,084–0,210 s** da ação de 0,42 s. A retirada reverte todo o caminho realmente atingido, incluindo preparo, até a pose inicial; isso resolve a extração quase nula do golpe próximo em pilot04. Não altera alcance, ferramenta ou origem pelo alvo.

`pilot05/headless_result.json` registra 170 verificações e `gpu_result.json`, 1.124, sem falhas; são 324 PNGs e 17 fontes congeladas. O novo obstáculo parcial produz toque em **0,14025 s** nas três taxas e na consulta inteira. A tentativa anterior com o obstáculo da curva antiga permanece preservada, sem ser apresentada como aprovada. Testes puros de varredura/contrato passaram em 146 verificações.

[Parecer independente](pilot05/independent_temporal_review.md), [filme atual](pilot05/review.mp4), [impacto próximo](pilot05/stills/near_impact.png) e [retirada](pilot05/stills/near_recovery.png). QA conferiu 248 amostras do renderer, as fontes e o tempo VFR; máximo arredondamento visual de ponta 0,680037 px. O filme tem 325 quadros por repetição terminal explícita. Preparação/descida/hold/retirada receberam parecer favorável, conferido e aceito pela coordenação. Não há aceite de anatomia ou oclusão: a guia sobreposta não prova as mãos reais.

`finalize.py` agora exige `--pilot` explícito. Preservar os diretórios históricos; para outra revisão usar nova pasta e fontes coincidentes com os hashes daquela captura. A preparação de uma mão e a prova E dos quatro perfis minerais são próximos gates independentes; outras vistas, corpo, tiers e publicação normal continuam pendentes.

## Resultado verificável

`pilot04/headless_result.json` registra 170 verificações; `gpu_result.json`, 1.124 verificações e 324 quadros, sem falhas. As 17 fontes acompanhadas coincidem antes/depois e foram copiadas, conferidas por SHA, em `pilot04/source_snapshot`. Não se alega estabilidade de toda a árvore. Save pessoal não foi acessado; o slot isolado foi removido e cena/áudio liberados.

O ator caminha por input D até a base do cobre03b, sem ajuste posterior para acertar. O mesmo comando Espaço exerce posições próxima/intermediária/distante, fora de alcance, parede, alvo removido/movido, recuperação vazia, captura de perfil/tier/força, capacidade, pausa, mapa e um update de 0,5 s. Os casos percorrem atualizações nominais de 30/60/144 Hz; fronteiras de cenário usam passos fracionários explícitos. São fixtures declaradas, não descoberta humana, campanha ou exploração contínua.

O caso com face parcialmente encoberta produz contato em **0,158918918918919 s** nas três frequências e na consulta inteira. A [revisão independente de LOS](../e1_mining_stroke_partial_los_20261021/refined03/README.md) reproduziu o defeito anterior e confirmou a correção, com uma única transação.

## Contrato candidato

- Ponta E autorada de `(16,-13)/150°` até `(25,-12)/100°`, entre fases 0,32 e 0,5 da ação de 0,42 s. Grips, PNG e escala 47/56 são rígidos; nenhum alvo escolhe o caminho.
- Geometria contínua por SAT sobre triângulos da face, com cabeça de meia extensão 2×3. Fronteiras fechadas contam como contato, sem inflar o volume. [Reteste da primitiva](../e1_copper03b_natural_approach_20261021/sweep_primitive_review/SAT04_RETEST.md).
- Primeiro toque geométrico calculado no segmento autoral completo, aceito somente quando seu tempo entra no intervalo recém-percorrido. Se a LOS o bloqueia, consultas posteriores usam uma malha fixa da própria ação, com espaçamento máximo de **0,25 pixel lógico**. É uma aproximação explícita de visibilidade, não LOS analítica contínua; independe das fronteiras dos updates.
- Cena atual, primeiro tempo e depois ID estável; nenhuma reprodução de trecho antigo. Só o próprio alvo é ignorado pela LOS. Uma tentativa é consumida antes dos callbacks, inclusive quando energia/capacidade recusam o efeito.
- Previsão futura não confirma impacto. Apenas o tempo de toque efetivo prende a pose; depois, a extração inverte o prefixo percorrido com dano desligado. No vazio, o movimento completa o caminho. Essa regra já recebeu parecer favorável de princípio da animação; ainda precisa de corpo autorado.

A diferença máxima entre ponta física e ponta do PNG após arredondamento visual foi **0,650751 pixel lógico**. A escala física não acompanha esse arredondamento. Os braços neutros da guia não são uma demonstração de pegada; o contato máximo E foi revisto separadamente e o próximo extremo ainda precisa de arte.

## Mídia e reprodução

[Filme integral](pilot04/review.mp4), [impacto próximo](pilot04/stills/near_impact.png), [minério movido](pilot04/stills/moved_real_impact.png), [parede parcial](pilot04/stills/partial_los_impact.png), [recuperação](pilot04/stills/near_recovery.png), [remoção](pilot04/stills/removed_no_impact.png) e [vazio fora de alcance](pilot04/stills/outside_miss.png).

O filme usa os timestamps reais da simulação, inclusive passos fracionários, com cortes declarados entre fixtures. O concat usa timebase de 1 ms para preservar todos os PNGs; a codificação inicial padrão de 25 fps foi descartada antes do aceite. `ffprobe` confirmou 325 quadros codificados em 10,844 s: 324 originais e uma repetição terminal para conservar a duração do último. Não é um filme CFR de movimento artificialmente lento. Os quadros brutos ficam locais em `frames/`, ignorados pelo Git; o filme, stills, timestamps, fontes e relatórios são preservados.

Executar `tests/test_mining_stroke_flow.gd` pela Godot em headless usa `test-results/mining_stroke_candidate`. Uma captura nova exige backend gráfico, `-- --capture --evidence-root=res://test-results/nova_revisao`. **Não executar novamente sobre os diretórios históricos.** `finalize.py` somente confere/copia fontes atuais que ainda correspondam aos hashes e prepara mídia; não altera pixels de jogo nem publica o perfil.

## Tentativas preservadas e limites

`attempt01_invalid_overlap_fixture.json` guarda uma expectativa errada de desempate: dois minerais sobrepostos se bloqueiam mutuamente na LOS. O teste foi corrigido para exigir a recusa, sem relaxar a parede ou a LOS. O desempate por ID não é apresentado como demonstrado por essa fixture.

`pilot01` precede a separação de preview e impacto; `pilot02` precede a correção de LOS parcial e do relógio de captura. São relatórios históricos incompletos de fontes, sem aceite final ou promessa de reconstrução exata de todos os bytes. `pilot03` contém 170 verificações lógicas aprovadas, mas dois critérios de intervalo mínimo de captura eram incompatíveis com os passos fracionários de 0,08/0,16 s; não é um PASS gráfico. `pilot04` valida o erro acumulado do relógio e codifica o tempo real. Nenhuma dessas correções de harness altera HP, custo, prêmio, alcance ou exigência de LOS.

As três outras vistas cardinais, diagonais, outros materiais, dungeon gerada, corpo/mãos, sons finais, dispositivos e descoberta humana estão fora deste piloto. O minério ainda usa a recompensa imediata existente; drops físicos pertencem a BL-019.01/E2. O problema normal de aproximação permanece aberto até a trajetória completa ser aprovada e ativada. Não houve exportação.
