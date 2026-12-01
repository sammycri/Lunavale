# Pegas, ponta e alvo — análise técnica somente leitura

**O perfil 96716 não encaixa a arma automaticamente na pedra e não resolve as duas mãos por IK.** O desenho obedece à origem e à rotação autoradas, com escala fixa `altura/56`. A pega secundária mede o encaixe e pode invalidar uma pose; não escolhe a rotação nem diminui a ferramenta. A retenção artística das duas diagonais A permanece válida. Nenhum alias, código, atlas, perfil, relógio ou alvo foi alterado; nenhum engine foi executado.

## Quem controla cada coisa

| Campo / caminho | Efeito real no caminho atual |
|---|---|
| `tool.origin`, `tool.rotation`, `grip_primary` | Posicionam e giram rigidamente o PNG. O destino local subtrai a pega primária. Não consultam pedra, célula ou segunda mão. |
| `grip_secondary`, socket secundário | Calculam a distância entre a mão desenhada e a pega prevista. Com a mão ativa e ferramenta visível, erro acima de 2 px recusa a pose. Não há transformação corretiva. |
| `working_edge` | Calcula a aresta visual: `origem + R(rotação) × (aresta − pega_primária) × escala`. No caminho de família, não desloca pixels e não autoriza dano. |
| `contact_native` | Precisa coincidir com a referência canônica de direção/alcance/altura da face; caso contrário a pose é recusada. Produz `contact_expected/contact_error` para diagnóstico, sem levar a aresta até a pedra. Não determina o dano. |
| Evento/célula API3 | Aos 140 ms, consome o token e resolve o ocupante atual da célula congelada, com LOS, tipo, HP, força e energia. O ponto de faísca vem da geometria do mineral/célula. A ponta desenhada não expande esse domínio. |

Evidência direta: `scripts/semantic_renderer.gd:23–32,54–76,148–155`; `scripts/review/mining_family.gd:110–122`; `scripts/main.gd:1190–1201,1262–1285`; `scripts/main.gd:908–950`; `scripts/work_intent.gd:20–47`. A ordem da pedra apenas particiona comandos por profundidade em `main.gd:2176–2198`; não altera pose ou alcance.

Há dois outros ramos que não devem ser confundidos com este. O fallback de compatibilidade em `main.gd:2225–2236` tem ângulo e comprimento projetado guiados por `action_target`, mas a família selecionada retorna antes dele e não o usa. O estudo opt-in de stroke usa uma trajetória física autorada: `mining_stroke.gd:87–103` calcula a ponta, e `mining_pose.gd:33–48` deriva a origem da ferramenta a partir dela. Também não é um solver que procura a pedra; o perfil atual exige `rigid_trajectory=""` e segue o renderer comum.

## O que um alias poderia fazer

Uma variante de pega mais próxima **pode manter o mesmo PNG canônico inteiro**, a mesma escala, pega primária, ponta, segmentos e profundidade. No canônico E, a pega primária é `[14,32]`, a secundária atual `[14,24]` (8 px) e a aresta `[24,9]`. O candidato de análise `[14,27]` fica a 5 px da primária, sobre pixel opaco real da haste (`#593b29ff`), dentro da mesma faixa contínua. Não foi instalado nem aprovado como pega.

Mudar **somente a secundária** entre dois descritores canônicos, mantendo os demais dados, deixa os comandos desenhados e a ponta iguais; muda apenas a medição de pega/possível recusa. Portanto, isso permite investigar duas mãos mais próximas sem reduzir a arma inteira. Não transforma por si só um gesto alto em um golpe baixo.

A troca atual para `north_short` é outra alteração: sua distância primária→aresta é 11,05 px nativos, contra 25,08 no PNG canônico. Em escala 47/56 são aproximadamente 9,27 e 21,05 px. A miniatura percebida é compatível com a projeção mais curta e sua oclusão atrás do corpo; não é um ajuste automático de escala ao alvo.

O loader atual **recusa** tanto um novo alias quanto a mudança de secundária sob o nome canônico: `mining_family.gd:12–15,246–253` fixa quatro projeções e seus anchors. Um alias futuro exigiria um delta explícito e restrito do contrato, mantendo o canônico antigo intacto e os quatro tiers geometricamente iguais. A fonte PNG já existe, mas isso não torna a alteração de schema/rig automaticamente aprovada. Por decisão posterior do root, não haverá esse incremento agora.

## Por que o alias isolado não conserta A

As mãos atuais de impacto/assentamento distam cerca de 5 px. Abaixo, o contrafactual usa o canônico completo, secundária `[14,27]` no lado da haste em direção ao cabeçote, primária e corpo intactos, e a rotação que alinha essa pega ao vetor das duas mãos. São contas **ideais no canvas nativo do corpo**, sem arredondamento, câmera, mundo, engine ou encaixe a uma pedra.

| Pose A | Aresta atual ideal | Rotação com o alias alinhado às mãos | Aresta ideal com o alias |
|---|---|---:|---|
| NE K2 | `(52.86,26.59)` | 168,69° | `(38.70,44.51)` |
| NE K3 | `(52.65,32.49)` | 191,31° | `(32.68,43.59)` |
| NW K2 | `(11.60,17.80)` | 0° | `(29.00,3.00)` |
| NW K3 | `(9.14,22.41)` | −11,31° | `(23.30,4.49)` |

NW continua orientado para cima, pois sua mão superior permanece acima da primária. Em NE a ponta muda para outra região. Se apenas mantivermos as rotações atuais com essa pega canônica de 5 px, o erro secundário ideal fica entre 3,16 e 3,19 px nativos (aproximadamente 2,65–2,68 em 47/56), antes dos efeitos reais de rasterização. Isso não é um resultado de engine nem uma prova universal de falha: mostra que não basta trocar o campo sem rever a geometria autorada. Colocar a secundária abaixo da extremidade para inverter o eixo, ou desativar a mão, também inverteria/ocultaria o problema de identidade em vez de resolvê-lo.

O artista confirmou a causa corporal e propôs priorizar **um piloto NW** com K2/K3 mais baixos e atuação coerente, preservando identidade LEFT/RIGHT e mantendo K0/K1/K4. A alternativa já disponível `north_middle` será examinada antes de qualquer alias. As duas mãos ativas devem continuar apoiadas em pele real; uma mão oculta continua hipótese declarada. Não mover ator, pedra ou relógio, nem resolver as mãos a partir de um alvo de cena. Corpo, ferramenta e passagem K1→K2→K3→K4 precisam de nova pré-composição e QA antes de ampliar matrizes.

O JSON irmão guarda os números sem arredondamento, pixels de referência e SHA de 12 fontes antes/depois. Main continua SHA `90904303…63807`, renderer `81ebbe9e…1d687`, perfil `96716c61…01c36`. O parecer Main externo `c67db903…98f2` retém a expansão; nenhum runner/plano novo de large/matriz foi escrito antes da pausa. Esta análise não libera geração, execução, contato oculto ou publicação.
