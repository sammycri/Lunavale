# Duas propostas NE de parada, somente fontes/dados

23/10/2026. Próximo lote delimitado paraBL-011.03: NE2 e NE6. Foram lidos os vizinhos do [inventário literal](../../../../assets/art/motion_v5/stop_diagonals/source_inventory01/up_right_native_3x.png), as propostas originaisNE3/7 e sua decisão de coordenação. Nenhum serviço, PNG, motor, catálogo, script de jogo, pivô ou registro foi alterado.

| Entrada | Rota proposta | Holds | Risco a julgar |
|---|---|---|---|
| NE2 | R2→R3→W0→idle | 35/40/65/75ms, total215ms | Recolher a perna livre emR2→R3 sem telescopar o joelho; depois aterrissar sem troca instantânea de apoio. A elevação de cabeçaW0→idle precisa continuar lendo como extensão da compressão |
| NE6 | R6→R7→W4→idle | 35/45/65/75ms, total220ms | Cruzamento de botas emR6→R7 precisa conservar a leitura de cada perna; W4→idle não deve virar arrasto ou troca do apoio |

Os primeiros35ms mantêm a pose da soltura antes da recolha. São uma hipótese de cadência a revisar; não foram escolhidos para ocultar cortes. Os segmentos seguintes usam fontes/durações anteriores como insumos, mas **o parecer de NE3/NE7 não se transfere**. A entrada2 começa emR2, sem voltar aR1 para armar impulso; a entrada6 começa emR6, sem voltar aR5. R4 eR0 reabrem a passada e foram deixadas fora. As outras quatro entradasNE continuam sem rota aceita.

Fontes são copiadas como metadados literais após resolver v3/catalog→v3/actions→v4/catalog→v5/catalog. Os caminhos com nome `dash/up_right` pertencem ao estado **run resolvido**; não significa que a animação de dash virou parada. Run2/3/6/7 têm registro(0,0), walk0/4(0,3), idle(0,0), canvas64² e pivô32,60. Nenhum alinhamento por bbox, reescala ou espelho.

[source2/candidate.json](source2/candidate.json) e [source6/candidate.json](source6/candidate.json) declaram clips compatíveis com o contrato de proposta existente, `transition_from` restrito à própria entrada e gate aberto. Cada `source_clock01.json` liga hashes/metadados a amostras racionais30/60/144Hz. As quatro fontes aparecem ao menos uma vez em cada cronologia antes do término. Amostras posteriores são hold diagnóstico, sem duração extra do clip. Isto é somente seleção CPU, **sem raster, percurso, apoio físico ou aprovação temporal**.

[readback01.json](readback01.json) registra22 inputs estáveis e quatro saídas. A preparação [prepare_NE2_NE6_source01.py](../prepare_NE2_NE6_source01.py) recusa sobrescrever o recibo, verifica que a resolução NE atual coincide com o inventário e lê somente bytes/JSON. Não importa Pillow nem escreve imagens.

Gate seguinte: QA independente lê cada sequência/risco e pode autorizar apenas o piloto de controlador correspondente. Root executa cabeça/pausa/interrupções/posição fracionária/colisão e30/60/144 em pasta nova após o uso corrente da janela. Não herdar umPASS, alterar fonte aprovada ou usar amostras CPU como filme. **Cobertura permanece26/64; sem publicação de parada parcial.**
