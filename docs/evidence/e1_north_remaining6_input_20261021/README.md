# Seis paradas N — controlador e revisão

**N0/N1/N2/N4/N5/N6 aceitas restritamente pela coordenação para a sessão de revisão.** Os candidatos foram executados sem alteração em `tests/review_run_stop.gd`, com fontes/importação nativa já existente, input real e atualizações30/60/144. Não houve importação nesta frente, nova arte, ajuste de registro, exportação ou publicação de paradas no catálogo normal.

| Entrada | Headless | GPU | PNGs capturados | Fontes na captura do harness |
| --- | ---: | ---: | ---: | ---: |
| N0 | 317 | 657 | 340 | 33 |
| N1 | 331 | 538 | 207 | 34 |
| N2 | 317 | 536 | 219 | 33 |
| N4 | 319 | 581 | 262 | 33 |
| N5 | 319 | 600 | 281 | 33 |
| N6 | 325 | 634 | 309 | 33 |
| Total | **1928** | **3546** | **1618** | — |

As12 execuções terminaram sem erros, avisos, foco inválido ou repetição de tentativa. A coleta anterior ao primeiro Godot congelou99 fontes em `sources_before.json` e `source_snapshot/payload`, conferidas antes/depois de cada execução e da auditoria de mídia. O índice completo é de conclusão; não é um baseline global anterior ao trabalho. O projeto do usuário foi lido e arquivado, sem alteração.

Cada entrada tem seu diretório `sourceN`: `headless01/`, `gpu01/`, `boards/` e `audit.json`. Os filmes `gpu01/review.mp4` e `detail_3x.mp4` usam todos os PNGs capturados em ordem, com contagem ffprobe idêntica ao conjunto de entrada. Há pranchas nativas `boards/60_finite_1x.png` e ampliação nearest `boards/{30,60,144}_settle_only_3x.png`. Todas as três poses de N0/N2/N4/N5/N6 e as quatro de N1 aparecem efetivamente nas três frequências. O filme é30fps; o erro acumulado máximo da amostragem em144Hz foi4,167ms, abaixo de um update6,944ms.

Foram576 eventos de input e4133 updates na tomada gráfica. As90 emendas de entrada têm zero pixels diferentes entre saída e entrada, com ocupação de paleta do ator entre785 e824 pixels por recorte; os42 PNGs pontuais por entrada preservam evidências de entrada e interrupções. Pausa congela estado/fase/posição; movimento cancela para walk, Ctrl para dash e a transferência de mapa por API limpa a parada para idle. O mapa por API é uma prova de ciclo de vida, não de navegação pelo mundo.

A calibração usa o piso quadriculado próprio do harness, uma colocação explícita por frequência em(2048,25;2048,25) e saveoverride isolado por PID/frequência. Depois dessa calibração a corrida e a obtenção da fonte de soltura são por input. O controlador observa outra pose antes da entrada requerida. O personagem permanece na posição mundial da soltura durante o assentamento; o fundo pode deslocar-se pela câmera. O piso não é arte final de cenário.

`independent_review.md` registra a leitura artística por entrada. `coordination_review.md` registra a decisão posterior do root: as seis novas entradas somam24/64 aceites restritos(E/S/N), deixando40 pendentes. No momento desse aceite o launcher18 ainda aguardava integração da coordenação; não foi editado por esta frente. A publicação normal continua ausente.

Uma dúvida visual sobre N1/144 foi investigada antes do aceite. Frames153/154 pareciam estreitos na prancha; `source1/inspection153_154/` compara PNGs completos, recortes e idle normal155 em1×/4×/8×. O retângulo corporal54×54 tem2916 pixels iguais entre153/154/155; o término registra direção up e a fonte idle/up original. O board original coincide com seus recortes de PNG e permanece intacto. Não foi encontrado corte ou troca de direção, não houve recaptura e a suspeita não foi tratada como bug de runtime.

Limites: fontes selecionadas por entrada e direção N, altura normal47 e enquadramento de calibração. Não certifica outras direções, NPCs, anatomia nova, navegação, colisão de cenário ou conclusão de E1. Pausa exibe menu e oculta o corpo; a garantia nesse trecho é estado/clock. Nem todo último quadro da corrida é amostrado pelo filme30fps; as emendas pontuais demonstram o bitmap de saída e a entrada literal na fase zero.
