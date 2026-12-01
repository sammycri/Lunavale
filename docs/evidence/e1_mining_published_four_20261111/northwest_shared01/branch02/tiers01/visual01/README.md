# BL-011.05 — ciclo contínuo noroeste, captura e recuperação

A bancada usa a inclinação diagonal e o atlas capturado no gesto. Está preparada para a picareta inicial e a de ferro em pedras 1×1 e 2×2. Cada execução cobre 33 quadros por gesto, com repouso nas pontas, na última posição livre da faixa −7, no primeiro acerto da mesma faixa e no gesto livre da faixa +7. A rota seca da inicial 2×2 passou. [Fontes e escopo](sources01.json)

| Inicial 2×2 em janela | Resultado |
| --- | --- |
| Livre −7 | Nenhum pixel da paleta de aço sobre o cobre em K0–K4. Sem dano, custo ou efeito. |
| Acerto −7 | A mesma célula (30, 12) recebeu 1 de dano, com custo 4 e uma marca. O vão anterior de 7,28 px fechou na prova nativa. |
| Livre +7 | K0/K1/K2 sem aço sobre o cobre. Durante a recuperação, 15 pixels em K3 e 18 em K4. Sem dano, custo ou efeito. |

Os 99 quadros de jogo tiveram foco preservado e assinaturas verificadas. O ZIP integral está em test-results/e1_northwest_continuous_gpu01/native_northwest_visual01.zip. A amostra no repositório conserva sete PNGs originais assinados, incluindo os pontos de maior sobreposição e os controles. [Recibo](capture02/receipt01.json) · [Amostra nativa](capture02/original_samples01.zip) · [Livre +7](capture02/free_plus7_2x.gif) · [Livre −7](capture02/free_minus7_2x.gif) · [Acerto −7](capture02/hit_minus7_2x.gif)

A projeção offline cobriu 54 gestos livres dos quatro materiais e 486 posições de K0/K1, sem sobreposição visível da ferramenta com o cobre. Em 1.566 posições do ciclo, K3/K4 tiveram sobreposição prevista, confirmada na captura acima. A busca em 14 posições físicas encontrou uma alternativa privada para os próximos testes. O recolhimento K3 pode manter o deslocamento de 5 px e a rotação de 10° do K2. No K4, 5 px também funcionam com a rotação retornando a 0°. A passagem ao repouso precisa de revisão para evitar salto do tronco. O candidato de correção ainda não foi executado ou publicado. [Preparação](windup_projection01.json) · [Resumo do ciclo](recovery_projection01.json) · [Alternativas](recovery_candidates01.json)

## Reprodução

Execute a partir da pasta original, com o executável de console em $godot. Sem a opção --gpu, o executor só repete a rota seca. A captura gráfica deve ocorrer quando a janela estiver livre.

~~~powershell
$work = 'docs/evidence/e1_mining_published_four_20261111/northwest_shared01/branch02/tiers01/visual01'
python -B "$work/prepare_nw_visual01.py"
python -B "$work/run_nw_visual01.py" --godot $godot --output test-results/e1_northwest_dry_replay01 --material starter --size 2x2
python -B "$work/run_nw_visual01.py" --godot $godot --output test-results/e1_northwest_gpu_replay01 --material starter --size 2x2 --gpu
python -B "$work/audit_nw_windup01.py" test-results/nw_full_projection_replay01.json --full
~~~
