# Parecer independente — BL-011.03, 21/10/2026

**Aceite restrito:** corpos dos sete dashs novos favoráveis; rastros NE/NW favoráveis na revisão corrigida. A família completa ainda depende da recaptura visual dos rastros S/N/W/SE/SW no runtime corrigido. A reseleção de parada E é favorável exclusivamente para saída da corrida na pose 6; isso não conclui BL-011.03.

Revisão somente de leitura do jogo, catálogos, fontes, testes e `project.godot`. Os recortes e auditorias desta pasta são mídia de revisão, não alterações de sprites ou novos testes do jogo. Não foi gerada arte. A análise temporal foi feita pelos quadros consecutivos originais indexados nos filmes e pelos traces das capturas; não se declara teste humano, desempenho em aparelhos ou validação dos mapas finais.

## Dash: parecer por vista

| Vista e captura | Gesto, identidade, apoio e emenda em 1× | Veredito desta rodada |
| --- | --- | --- |
| S, `south02` | Agachamento frontal começa com o impulso; não vira para SE como a primeira versão rejeitada. Braços e joelhos fecham a silhueta durante o avanço; cabeça, cabelo e roupa conservam volume. Recupera apoio e repouso sem abrir as pernas no idle. | Corpo favorável; rastros atuais exigem retake. |
| N, `north01` | Flexão e impulso vistos pelas costas, com bolsa e faixa legíveis. Apoio recuperado sem salto vertical de registro; o deslocamento constante herdado do idle é `(0,2)`. Projeção frontal/costas tem menos inclinação aparente que as diagonais, mas o gesto finito é distinto do repouso e começa junto do avanço. | Corpo favorável; rastros atuais exigem retake. |
| W, `west` | Arrancada baixa e passada estendida voltadas à esquerda; cabeça e tronco não encolhem no miolo. A recuperação recolhe a perna e volta ao idle original. Recorte comum `(0,10,64,64)` preserva a fonte 64×84. | Corpo favorável; rastros atuais exigem retake. |
| SE, `south-east` | Tronco e cabeça antecipam a diagonal, braços seguem atrás e pés retomam o apoio ao fim. Rosto e bolsa não trocam de lado. Movimento é uma ação finita, sem reiniciar um ciclo de corrida ao sair. | Corpo favorável; rastros atuais exigem retake. |
| SW, `south-west` | Impulso oposto próprio, sem espelhamento de SE. Mantém rosto/roupa e leitura da perna anterior na diagonal; recolhe a passada e volta ao apoio neutro. | Corpo favorável; rastros atuais exigem retake. |
| NE, `north-east` | Inclinação para cima/direita e impulso imediato; bolsa conserva identidade. Rastros corrigidos acompanham as poses baixas já iniciadas, sem a silhueta ereta indevida recém-criada. | Corpo e rastros corrigidos favoráveis. |
| NW, `north-west` | Vista própria de costas/esquerda, braços e passada acompanham a direção. O gesto é mais ereto que NE por sua pose autoral, mas continua finito, com apoio e retorno coerentes. Rastros corrigidos não introduzem pose ereta incompatível no início. | Corpo e rastros corrigidos favoráveis. |

Inspecionados em cada uma das sete pastas: entrada, impulso e emenda nos quadros **8–20 / 121–133 / 232–244**, respectivamente nas rodadas 30/60/144; colisão completa 201–212 na rodada 60. Também conferidos quadros integrais de colisão S/SE 95 e W/NW 317, mantendo o cenário no lugar. As pranchas `burst_*` seguem apenas o raster capturado para ler anatomia; `first_context_*`, os originais e filmes preservam o espaço e a direção. Alguns recortes de colisão ficam maiores quando a oclusão pelo poço impede localizar todo o sprite; isso é explicitado nos JSONs e não representa mudança do jogo.

Os traces das três frequências confirmam três percursos livres de aproximadamente **100,8**, custo único **9**, direção vetorial correta e ausência de flash de dano sem golpe. No quarto impulso, a base do poço limita o percurso; nas diagonais há deslizamento lateral pelo contorno, não se promete parada integral de todos os eixos no primeiro contato. As imagens mostram oclusão coerente pelo poço; `walkable` permanece verdadeiro em todos os samples da captura. Isso valida o obstáculo de calibração, não todos os obstáculos do jogo.

Pausa: posição, fase, pose de origem e relógio físico ficam constantes nas **9/18/44 amostras** modais, conforme a taxa. O menu cobre o personagem; a imobilidade durante o menu é sustentada pelos traces e pela volta à sequência, não por fingir que a pose estava visível sob um painel opaco. Ao retomar, os gestos completam a recuperação sem teleportar o ator.

### Proveniência e limite de versão

Cada vista contém 2.150 verificações, 336 quadros, três taxas e zero falhas declaradas. Conferidos independentemente **132 arquivos de snapshot**: 19 por vista, exceto N com 18; todos coincidem com os hashes antes/depois das respectivas capturas. Filmes 960×540, 30 fps, 11,2 s. `audit.json` contém SHA-256 de filme/result e diferenças com o estado local no momento da auditoria; `temporal_audit.json` contém os cálculos de pausa/rumo e os limites.

Em todas as sete vistas, o último quadro visível e seu alpha coincidem exatamente com o idle da direção. O registro é constante e igual ao idle, e não há pixels opacos fora do recorte comum. Esses fatos não substituem a revisão visual descrita acima.

S/N foram capturadas com Main `bcdcd8c2…`, W/SE/SW com `6d9dbc20…`; NE/NW com `ebbd2516…`, que já contém o relógio corrigido dos rastros. As cinco primeiras capturas **não** comprovam rastros da revisão nova. E/retake02 mantém seu aceite anterior em `docs/evidence/e1_dash_review/retake02/`; este parecer não o reinterpreta como nova captura. As próximas mudanças de ferramentas BL-007.03 não podem ser inferidas de um filme de dash.

## Parada E, reseleção 02 e controlador

**Favorável para o piloto E/pose 6.** Quadros 13–23, 119–129 e 220–230 mostram entrada, assentamento e idle nas três taxas. A seleção usa exatamente a corrida original 6, fontes 1/2/3/7 e idle original. A segunda passada do primeiro candidato não aparece: o corpo recolhe o gesto e assenta, sem voltar a lançar outra passada completa.

A entrada reaproveita bitmap, recorte, pivô e registro `(0,1)` da pose 6 original, verificados contra o catálogo de corrida capturado. O spawn é fracionário `(550,25;350,25)` e há 15 observações de entrada na pose 6. No primeiro assentamento o ator não se desloca. Em 144 Hz o primeiro quadro de filme já está na fase 0,12: a entrada de fase zero está comprovada pelo controlador/observações, não aparece necessariamente como um quadro adicional no filme de 30 fps.

Captura congelada: **461 verificações / 305 quadros**, 18 fontes com snapshot e hashes antes/depois idênticos, filme SHA-256 `a104c9f39daec3085a853bffbcf2a8178bc6e0cf65a6f19a66839b1fd6c26d4b`. Pausa visível nos menus e fases congeladas 36–44 / 141–149 / 240–249; retomada termina no idle. Movimento e dash interrompem a parada sem atraso. Troca de mapa e liberação da cena estão verificadas pelo harness; não são confundidas com conteúdo artístico novo no filme.

A revisão lógica posterior passou **157 verificações** e aceita índice inteiro serializado como `6.0`, rejeitando frações, não finitos, duplicações e índices fora do catálogo. Conferi a diferença explícita em `actor_transitions.gd`: a mudança é a validação/canonicalização do número inteiro, sem ampliar a cobertura para outra pose. Essa lógica posterior não é atribuída à captura gráfica congelada.

Ainda faltam as demais poses de soltura e direções. A pose 6 não pode ser emprestada para elas, nem o piloto chamado de parada completa. Um plano de cobertura/custo deve preceder qualquer geração adicional.

## Próximo critério de liberação

Recapturar S/N/W/SE/SW com Main congelado na revisão atual, preservar os filmes antigos, conferir snapshots antes/depois e revisar rastros em 1× nas três taxas. Com as cinco favoráveis, a família dash pode ser encaminhada para integração normal pela coordenação. A parada permanece uma entrega parcial até haver cobertura artística e de controlador das demais solturas.
