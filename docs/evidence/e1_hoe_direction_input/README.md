# Enxada S/N: ciclos e pilotos no Main

20/10/2026. Os ciclos inicial de frente e costas passaram pela verificação técnica, com **227 verificações lógicas e 735 gráficas por vista**, sem falhas. Cada captura contém 251 quadros e nove contatos em 30/60/144 atualizações. A revisão independente dos ciclos completos permanece pendente; estes resultados não encerram BL-011.01.

O Main abre pelo título e prólogo, com o kit mineral normal. Toda aproximação ocorre por teclado desde a chegada da história na fazenda: não há atribuição de posição ao ator para encaixar a arte. Os casos exercitam contato normal, troca de slot/tier/direção após capturar a intenção, pausa/retomada e cancelamento pelo título. As caminhadas entre casos não aparecem nos filmes, portanto há cortes declarados entre os casos e entre frequências. A captura amostra 30 quadros por segundo; a simulação usa a frequência indicada na pasta.

| Vista | Erro máximo da lâmina | Mão principal | Segunda mão |
|---|---:|---:|---:|
| Frente/S | 0,5292 px | 1,0328 px | 1,0475 px |
| Costas/N | 0,5266 px | 0,9233 px | 0,9226 px |

Os erros usam unidades lógicas do jogo. Os PNGs de contato confirmam pixels reais da paleta de aço perto do ponto de trabalho; contar esses pixels não aprova anatomia. A enxada de costas permanece atrás do corpo e abre a lâmina à direita da cabeça. A vista frontal separa cauda, parte útil e mãos, compartilhando uma única transformação rígida. O compositor não recebe o alvo para esticar ou reposicionar a ferramenta.

Os dois trabalhos de 15 poses consumiram quatro gerações incluídas cada. O lote de ações registra 21 de 24 incluídas consumidas, US$0. Os arquivos de 96×112 permanecem intactos. Um único recorte transparente de 64×64 por vista preserva a escala do idle: S em (16,12), N em (16,14), com pivôs (32,60)/(32,58). Essa diferença constante incorpora o registro original do idle de costas. Não houve recorte pela silhueta, ajuste de tamanho ou alinhamento por quadro. O neutro original registrado ocupa os extremos; as saídas geradas dos extremos continuam preservadas.

As mãos frontais foram extraídas no PixelLab Workbench dos pixels originais, sem recoloração ou deslocamento; recibo, mapa de alterações e auditoria estão no lote. A validade anatômica e temporal dessas máscaras ainda exige parecer. Os contatos isolados anteriores receberam revisão independente favorável para autorar os ciclos; essa aprovação não é transferida automaticamente aos 15 quadros.

Os candidatos são injetados somente na memória do teste. Tiers 1–3 e demais direções/famílias continuam ausentes; o tier 3 do caso adversário apenas demonstra que trocar equipamento não reescreve um gesto já capturado no tier 0. `gpu_result.json` contém hashes antes/depois estáveis por vista. `source_snapshot/` preserva somente bytes que correspondem ao hash registrado; `snapshot_report.json` explicita eventuais versões anteriores indisponíveis. Os índices incluem hashes dos quadros brutos locais, mesmo quando não são versionados.

A primeira tentativa N tinha uma asserção incorreta de quantidade de comandos: os dois segmentos autorais estão atrás do corpo. Foi corrigido o teste para verificar a profundidade de todos os segmentos, preservando runtime e tentativa em `north/attempt01_depth_assertion/`. O manifesto normal continua sem essas ações. Não houve exportação nem acesso ao save pessoal.
