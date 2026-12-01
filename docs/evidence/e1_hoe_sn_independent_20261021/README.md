# Parecer independente — enxada inicial S/N

21/10/2026. **Parecer favorável aos ciclos completos S e N e aos respectivos pilotos históricos de Main/input, no escopo abaixo.** Não identifiquei defeito bloqueador de anatomia, volume, pega, oclusão ou sincronismo do contato nas sequências analisadas. O aceite anterior de E não foi usado para aprovar estas vistas.

## Revisão visual

Inspecionei as quinze poses compostas de cada vista e os pixels realmente capturados no Main em 30/60/144 atualizações por segundo. As seis pranchas `*_sequence_1x.png` mostram os gestos normal, com troca de seleção e com pausa/retomada em linhas separadas. Cada recorte segue os pés declarados pela captura, com tamanho fixo; não há alinhamento pela silhueta, reescala ou correção do personagem. Os rótulos são quadro capturado/pose autoral. `audit.json` mapeia cada recorte à imagem original e ao tempo simulado.

Na vista S, o levantamento acima do ombro, a descida e o recolhimento têm leitura contínua. A posição de apoio e o volume se mantêm. No impacto, duas mãos envolvem a haste em alturas distintas, com a parte útil abaixo dos pés no ponto de solo. A cauda fica atrás do corpo e a parte útil à frente; a máscara de mãos mantém a pega à frente da ferramenta, sem um segundo corpo, braço solto ou punho deslocado. As poses voltam ao neutro compacto.

Na vista N, cabeça, mochila e ombros continuam de costas. O corpo se inclina à esquerda para abrir a lâmina à direita da cabeça; a ferramenta não atravessa a cabeça. Os dois segmentos permanecem atrás do corpo, de modo que as mãos e braços originais do corpo fazem a oclusão. O contato é legível e o recolhimento recupera o apoio e a referência neutra, sem o salto de registro que afetou outros pilotos. A menor extensão vertical aparente é coerente com o contato para cima no plano do chão; não foi obtida reduzindo a escala por quadro.

As duas matrizes `*_nine_contacts_1x.png` incluem **todos os nove contatos por vista**, não apenas uma imagem escolhida. Também examinei as pegas nas poses 2/7/12 a 3× nearest em `grips_detail_3x.png`, usando os mesmos pixels dos quadros 5/10/14 do piloto a 30 Hz. Essa ampliação serve à inspeção; a legibilidade e o parecer temporal consideram as imagens de jogo a 1×.

## Contato, composição e controles históricos

Cada vista passou 227 verificações lógicas e 735 gráficas no harness do coordenador, com 251 quadros capturados e nove contatos. Os 18 primeiros efeitos de solo selecionam a pose 7, incluindo todas as três frequências. A lâmina toca o mesmo Q25 capturado pela intenção. Conferi também os pixels reais de aço registrados nos PNGs de contato, todos com cor correspondente e a até dois pixels de Q; essa prova de pixels complementa, sem substituir, a inspeção anatômica.

| Medida em pixels lógicos | S | N |
|---|---:|---:|
| Maior erro da lâmina nos nove contatos | 0,5291 | 0,5265 |
| Mão principal, nove contatos | 1,0327 | 0,9232 |
| Segunda mão, nove contatos | 1,0474 | 0,9225 |
| Mão principal, todas as 146 amostras ativas | 1,2362 | 1,2048 |
| Segunda mão, todas as 146 amostras ativas | 1,2684 | 1,2470 |

As amostras ativas mantêm uma transformação rígida e escala 47/56. O contato S usa profundidades −10/0/10/20; N usa −30/−10/0. A extração frontal de S foi conferida independentemente contra os corpos históricos: cada pixel opaco da máscara coincide exatamente em RGBA e coordenada com o corpo de origem. As máscaras dos quadros 0–5 e 14 são vazias; nos demais, os punhos/antebraços são promovidos porque a parte útil passou à frente. N não usa esse overlay, pois sua ferramenta fica atrás do corpo.

O piloto abre título/prólogo e chega aos canteiros por eventos de teclado. Não desloca o ator por atribuição para encaixar o gesto. A troca de slot, movimento oposto e mudança adversarial direta para tier 3 ocorrem depois de capturada a intenção tier 0; o gesto preserva essa captura. Isso não apresenta arte de tier 3. A pausa conserva relógio do gesto e solo, e o cancelamento pelo título não deixa efeito/custo posterior, conforme os relatórios e o harness histórico preservado.

## Rastreabilidade e tentativas

A auditoria desta revisão verificou os hashes dos **613 arquivos** do índice original, os seis filmes (960×540, 30 fps e quantidade de quadros correspondente), os logs finais sem erros/avisos e os snapshots contra os hashes efetivamente registrados nos relatórios GPU. S possui 36/36 fontes monitoradas preservadas e N 35/35; nenhuma fonte histórica monitorada está indisponível. Isso não é um baseline global de todos os arquivos do jogo.

Os relatórios anteriores registram fontes iguais antes/depois de suas próprias rodadas. Foram usados esses bytes congelados, sem atribuí-los ao runtime que a coordenação está alterando agora. Os filmes permanecem por referência, com hashes em `audit.json`: `../e1_hoe_direction_input/{south,north}/{30,60,144}/review.mp4`. As caminhadas entre casos não foram filmadas continuamente; os cortes e tempos omitidos estão declarados na auditoria. Nas pranchas desta revisão, os quadros encobertos pelo menu durante a pausa foram omitidos e identificados no mapa, não apresentados como observação visual através do menu.

A tentativa `north/attempt01_depth_assertion/` permanece **inválida** e preservada no dossiê de origem: o harness assumia quantidade/ordem inadequada de comandos, embora ambos os segmentos N estivessem corretamente atrás do corpo. O teste foi corrigido sem afrouxar o runtime. Ela não foi usada para aprovação ou contada como uma rodada final.

## Limites do aceite

Este parecer cobre somente os bytes candidatos da **enxada inicial S/N** e os pilotos históricos em solo válido. A regra desses pilotos ainda escolhia/validava o alvo antes de iniciar a ação. Portanto **não valida BL-007.03 nem o novo uso livre de ferramentas sem reconhecer um alvo antes do gesto**. Esse comportamento precisa de sua implementação e verificação próprias no runtime novo; os filmes antigos não comprovam uma execução nova.

Os candidatos continuam restritos à memória de teste. Não foram aprovadas outras direções, famílias ou tiers ausentes, nem a publicação de uma família incompleta. Não se encerram automaticamente BL-011.01, E1 ou a revisão geral de todas as animações. Não foram executadas novamente as 46 suítes, não houve exportação, geração de arte ou acesso ao save pessoal por esta revisão.

A alteração local do usuário em `project.godot` foi preservada. Seu hash foi lido no início e no fim da auditoria e permaneceu igual; não foi restaurado ao snapshot histórico. Todas as gravações desta frente ficaram exclusivamente nesta pasta de revisão. `review_evidence.py` somente lê relatórios/fontes e cria auditoria e recortes analíticos; nunca abre Godot ou edita dados de jogo.
