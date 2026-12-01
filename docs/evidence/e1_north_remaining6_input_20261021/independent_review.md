# Parecer independente — seis tomadas N

**Favorável às seis entradas no escopo restrito de sessão de revisão.** Examinei as pranchas nativas de60Hz de todas as entradas, as sequências30/144 de N0/N4/N5 e, ampliadas3×, as sequências30/60/144 de N1/N2/N6. Conferi a sequência de fontes realmente amostrada, os resultados e o auditor de pixels. Os filmes preservam todos os quadros e estão disponíveis para revisão; minha análise visual rastreável está nos PNGs e sequências consecutivas, sem afirmar uma nova captura ou uma vista não observada.

| Entrada | Leitura temporal na tomada |
| --- | --- |
| N0 | A bota direita da imagem conserva a leitura de apoio; W0 baixa a esquerda e o idle encerra o gesto. O recolhimento de braço/joelho não arma um passo seguinte. A recuperação de altura do torso é breve e visível na ampliação, sem salto dominante em1×. |
| N1 | A tomada mostra R1→W1→W0→idle nas três frequências. O contrabraço recolhe e a bota livre baixa durante a pequena reversão W1→W0. Não vejo recuo nem novo impulso. A investigação dos últimos quadros de144Hz, descrita abaixo, descartou a suspeita de metade ausente do corpo. |
| N2 | R2 começa com ambos os lados acima da dupla plantada. W0 recebe primeiro o lado direito da imagem; o outro chega no idle. A compressão é concentrada, mas lê como aterrissagem finita, sem uma segunda elevação para correr. O corte permanece mais marcado que N0, especialmente3×; isso não é apresentado como interpolação perfeita. |
| N4 | R4 mantém o lado esquerdo da imagem como apoio predominante. W5 recolhe o lado oposto e o contrabraço antes do neutro. Não aparece a pose extra de propulsão que a seleção evitou. |
| N5 | A bota esquerda quase apoiada recebe o peso em W5, enquanto a direita desce até o idle. A cabeça/ombros recuperam altura no último estágio; a tomada conserva identidade e roupa e não relança a passada. |
| N6 | A maior compressão inicial do lote é visível: R6→W7 baixa os dois lados e recolhe o braço. As sequências30/60/144 encerram essa aterrissagem no idle sem passar para R7 ou trocar novamente o apoio. Em1× a leitura continua uma parada curta; na ampliação o corte é mais perceptível, sem parecer novo impulso. |

A roupa, bolsa e alça mantêm continuidade. A cabeça de costas permanece reconhecível; a mudança de volume/altura das fontes walk para idle é uma recuperação breve, não uma vista nova aprovada por contagem. Nenhum aceite foi importado de N3/N7: o julgamento acima é das seis tomadas próprias, com os tempos e fontes que estavam no candidato CPU.

## Dúvida N1/144 investigada

A coordenação apontou possível estreitamento/corte nos frames153/154 de `source1/boards/144_settle_only_3x.png`. O fechamento artístico foi retido enquanto os PNGs completos eram inspecionados. Não alterei a prancha nem recapturei a sessão.

`source1/inspection153_154/report.json` mostra que os recortes do board são exatamente os pixels dos PNGs completos153/154, dentro da tela960×540. Os dois PNGs completos têm o mesmo hash. Seus retângulos corporais54×54 também coincidem em todos os2916 pixels com o frame155, que já está em idle normal; há apenas um pixel de diferença na translação da câmera, compensado ao extrair o retângulo. A emenda de término registra direction=up e `hero/idle/up/00.png`. Os recortes isolados4×/8× mostram ambos os braços, botas e o corpo inteiro nas três colunas.

A leitura foi confirmada pela coordenação, que retirou a suspeita de corte/troca. Não foi encontrado bug de runtime neste término. A dúvida e seus PNGs originais ficam preservados como investigação, sem atribuir uma causa de exibição que não medimos.

## Apoio técnico e limites

Os99 arquivos congelados antes da execução permanecem iguais. O harness genérico é o mesmo usado anteriormente; não houve edição de suas guardas nem dos candidatos. As90 emendas ocupadas são idênticas, todas as poses declaradas aparecem nas três frequências, a posição mundial fica fixa durante o assentamento e a pausa/interrupções cumprem seus contratos. Isso sustenta a prova de controlador, mas os números não substituem a leitura artística por entrada.

As cenas usam saveoverride isolado e calibração declarada, seguidas de input real. O fundo pode mover-se pela câmera sem transladar o ator. O menu de pausa oculta o personagem; ali o teste observa estado e clock. O teste de mapa chama a API de transferência e não percorre uma passagem do mundo. O filme30fps pode não amostrar o último bitmap da corrida antes da soltura; os PNGs pontuais preservam a emenda real na fase zero.

O parecer não aprova publicação normal, outras40 combinações, novos pixels, NPCs ou conclusão de E1. A coordenação aceitou este lote somente para a sessão de revisão, conforme `coordination_review.md`.
