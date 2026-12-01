# Revisão independente — enxada oeste starter, ciclo02

**Parecer favorável ao corpo e à sequência autoral como candidato de produção.** Os onze quadros são legíveis na composição real de47 pixels. Não encontrei defeito anatômico ou de empunhadura que exija reter este corpo antes de preparar os outros materiais W. O aceite permite essa ampliação como revisão; não publica a enxada e não comprova o relógio do controlador.

Revisor: agente `/root/hoe_w_cycle_qa`, distinto do autor do ciclo. Revisão realizada em29/10/2026 na pasta original. Nenhuma execução Godot, manipulação de janela, alteração de fonte, catálogo ou backlog pelo revisor.

## Imagens examinadas

Abri os dois PNGs nativos da execução GPU: `cycle_starter_1x.png` e `cycle_actual47_crop2x.png`. O primeiro contém todos os onze quadros no compositor inalterado, na escala de jogo47/56. O segundo amplia literalmente os mesmos pixels em2×; sua equivalência foi conferida nos onze recortes.

Abri separadamente a prancha nativa `cycle_w02/full.png`. Decodifiquei os onze quadros do GIF fonte, com seus holds originais, e abri a prancha auxiliar `source_gif_frames3x.png`. Os PNGs `source_gif_frame00..10.png` são decodificações auxiliares do GIF, não capturas adicionais do motor. A prancha usa ampliação inteira por vizinho mais próximo. A comparação entre esses quadros e os quadros GPU permite avaliar poses e ordem; **não assisti a um filme de execução do Main**.

## Leitura dos onze quadros

| Quadro | Observação óptica |
|---|---|
| K0 —0ms | Preparação04 preservada: duas pegas distintas, mangas ligadas ao tronco, cabo termina junto à palma inferior. Ferramenta separada da bota. |
| K1 —50ms | Reúne a ferramenta mantendo duas mãos no cabo; cotovelo próximo dobra, sem punho solto ou braço amputado. Cabeça e pés mantêm identidade. |
| K2 —90ms | Elevação reconhecível. A mão alta passa perto do rosto, mas continua legível como empunhadura. Lâmina inteira dentro do quadro; não invade a borda. |
| K3 —130ms | Início da descida para oeste: braço próximo dobrado e distante acompanhando o cabo. Não vi lacuna entre manga, antebraço e palma. |
| K4 —170ms | Braços se estendem à esquerda e lâmina aponta ao chão. O cabeçote preserva sua forma; não parece ferramenta lateral batendo com a haste. |
| K5 —210ms | Contato02 preservado, com lâmina baixa junto à guia do chão. As palmas pequenas continuam distinguíveis na ampliação literal, sem alongar o cabo ou mover o ator. |
| K6 —240ms | Puxada curta em direção ao corpo mantém a lâmina baixa e os braços ligados. O deslocamento é pequeno, adequado à enxada; não é um segundo golpe de picareta. |
| K7 —270ms | Seguimento da puxada: haste retorna quase horizontal, lâmina ainda baixa. Joelhos, cintura e botas não se separam. |
| K8 —310ms | Recolhimento sobe a lâmina; cotovelos voltam a dobrar. A ferramenta não atravessa o rosto nem perde o cabeçote. |
| K9 —350ms | Retoma a preparação04 literalmente. A relação entre ferramenta e mãos permanece igual à entrada. |
| K10 —390ms | Idle próprio oeste, com ferramenta oculta. Silhueta em repouso sem abertura adicional de pernas; alpha e pixels visíveis conferidos contra o idle original. |

O personagem fica apoiado durante o trabalho; isso é coerente com cavar/puxar. Não há arrasto de pés, distorção de ferramenta ou troca de roupa perceptível nessas fontes. A recuperação K8→K9→K10 contém mudanças perceptíveis de braço e desaparecimento previsto da ferramenta no idle; a suavidade dessa passagem ainda precisa ser julgada no playback real, junto da entrada e da saída da ação.

## Integridade e limites

A auditoria de leitura `audit01.py` concluiu **132 verificações, zero falhas**, com35 arquivos de entrada fixados por SHA256. Conferiu os22 pins do handoff, os recibos headless/GPU e suas fontes atuais, os três atlases contra os arrays RGBA nativos, os onze footprints de pés, o idle final e as durações do GIF. A execução GPU da coordenação registra315 verificações sem falhas e foco válido; isso é evidência técnica separada deste parecer óptico.

Os66 registros de composição são onze poses × duas alturas numéricas × três posições numéricas. **A captura óptica só demonstra altura47.** Altura56 foi preparada numericamente. Os relógios30/60/144 são amostragem pura de fase; não demonstram custo, efeito, pausa, troca de ferramenta, input ou retorno ao idle no Main. A soma autoral é420ms; K5 começa em210ms. Não houve animação do controlador ou terreno nesta bancada.

O resultado autoriza usar este corpo W como base compartilhada para cobre, ferro e lunar em candidatos separados. Cada cabeça e sua composição precisam de revisão própria; depois, o conjunto precisa passar pelo controlador real e pelos critérios da família completa. As outras vistas e materiais não foram aprovados por este documento. Não há publicação normal ou encerramento de BL-011.02/E1.

Recibos e pins desta revisão: `technical01.json` e `review01.json`. Os originais examinados permaneceram intactos.
