# QA independente — piloto leste de mineração

21/10/2026, BL-011.05. Plano de avaliação por agente que não autorará as novas fontes. Li a [pesquisa primária](../e1_stardew_mining_motion_20261021/reference_motion.md), os requisitos de [BL-011.05/011.02](../../21_backlog_producao.md), o [diagnóstico do ciclo E retido](../../../assets/art/action_v5/pickaxe_east/cycle_pilot01/DIAGNOSIS.md) e o [aceite restrito do G0 curto](../../../assets/art/action_v5/pickaxe_east/body_keyposes02/G0/main_hold_short_tail01/independent_endpoint_review01/README.md). Este documento define o exame do piloto; não aprova fontes novas, não cria outra fila de produção e não encerra o cartão ou E1.

## Baseline examinada de fato

Abri com `view_image` o idle E literal64×64, a ferramenta curta40×56, o composto corporal G0 e a prancha Main47 de três contextos em1×. Não executei motor nem editei imagens/runtime/testes/catálogos.

| Fonte própria examinada | SHA256 |
| --- | --- |
| `assets/art/motion_v3/hero/idle/right/00.png` | `be16708b3e2651f8417653013f6437106308036ee3a0a73b6fb11bfe48c01528` |
| `assets/art/action_v5/equipment/pickaxe_short_tail01/east.png` | `744523ff5662e4f86061f6d92c19c74649e1ea528d3c28f460d4c19de66db215` |
| `assets/art/action_v5/pickaxe_east/body_keyposes02/G0/revision01/composite.png` | `35d393da80cdc0cce83a49f0f01822962dc966a6e6ffdbe1b27ef3bdcbf097b5` |
| `assets/art/action_v5/pickaxe_east/body_keyposes02/G0/main_hold_short_tail01/post_capture_cpu01/G0_Main_contexts_1x.png` | `2554964a04d2643c43d2763fdc5652defcf54c53a630ed4edd71c0bf01457404` |

O idle fornece identidade reconhecível: cabelo castanho, perfil/rosto, roupa verde-azulada, alça/bolsa e botas marrons. G0 mostra duas pegas conectadas e a cauda curta na composição examinada. Sua postura é próxima do repouso e **não** demonstra uma picaretada com peso. A aprovação estática de mãos/pivôs não será herdada como aceite da nova atuação. O socket `hand` do idle é provisório (`hand_authored=false`).

A referência usa cinco registros,100/40/40/220/75ms emE, efeito no início do terceiro aos140ms e soma nominal475ms na condição declarada. Isso é leitura dos dados da instalação, não cronômetro de gameplay. Não serão copiados pixels, silhuetas traçadas, pivôs ou ângulos absolutos da referência: o recorte/pivô da ferramenta própria é diferente.

## Gate das cinco chaves

Examinar corpo sem ferramenta, ferramenta isolada e composição final nas mesmas câmera, densidade47/56, canvas64×64/pivô(32,60)/registro(0,0). As posições das palmas devem vir das mãos realmente desenhadas em cada fonte. P(14,32), S(14,24) e aresta(24,9) são anchors da PNG curta; não são coordenadas corporais a impor às poses. A geometria medida confirma a composição depois da leitura visual.

| Chave / janela nominal | O que a imagem precisa comunicar | Motivo para reter |
| --- | --- | --- |
| A /0–100ms | Carga legível: ombros/braços levantam junto à ferramenta, tronco/quadril e joelhos preparam o esforço; perfil E e pelo menos um apoio percebido no chão. | Idle com braços apenas rotacionados; ferramenta junto ao rosto sem antecipação corporal; botas flutuantes. |
| B /100–140ms | Avanço para a descida, com mudança coerente de eixo de peito/ombros e mãos conduzindo o cabo. Precisa ler como passagem ao golpe, não como segunda pose neutra. | Braços telescópicos, punhos desconectados, cabelo/rosto trocando de personagem, cabo atravessando cabeça. |
| C /140–180ms | Contato visual/descarga do peso: corpo inclina ou flexiona de modo controlado, ombros/quadril acompanham, metal e direção do gesto são reconhecíveis em1×. | Corpo vertical quase imóvel, golpe explicado só por faísca/texto, cabeçote oculto no momento essencial ou mão fechada sobre o rosto. |
| D /180–400ms | Assentamento próprio depois do golpe, com reação/continuidade do corpo e suporte estável. A sustentação longa precisa parecer intenção, não congelamento involuntário. | C repetida sem atuação/assentamento ou preparo reproduzido ao contrário sem pós-golpe próprio. |
| E /400–475ms | Recuperação que recompõe apoio, braços, roupa e cabeça antes da entrada no idle literal. | Salto de silhueta/sola no fim, desaparecimento brusco da ferramenta ou troca de base sem transição legível. |

As cinco imagens precisam ter funções distintas no conjunto; não se exige diferença arbitrária de N pixels. O critério é a atuação percebida na escala do jogo. O pé pode pivotar e o joelho pode flexionar; congelar literalmente ambas as botas não é requisito. É proibido compensar encaixe movendo o ator mundial, deslizando o sprite inteiro, achatando pernas ou ajustando a pose conforme o minério/posição do mundo.

Inspecionar especialmente ombro→cotovelo→punho→palma e o braço distante. Duas bolinhas de pele nos sockets não substituem membros conectados. Mão frontal pode cobrir o cabo na pega, mas não apagar sua continuidade útil nem criar uma terceira mão. O cabeçote/trecho entre pegas e a extremidade curta permanecem identificáveis. Não alongar a cauda rejeitada para alcançar uma palma mal colocada.

O corpo deve sair sem picareta/haste pintada nele. A ferramenta aparece por fonte e metadados separados; ocultá-la deve revelar mãos/corpo íntegros, sem ferramenta residual ou buraco deixado por remoção. A mesma fonte curta deve ser resolvida de verdade pelo binder. Uma troca de metadados não pode selecionar outro corpo ou uma cópia do mesmo tool sob outro nome e ser chamada de prova de substituição visual. Cobertura de todos os tiers fica no cartão completo; o piloto precisa preservar a separação arquitetural e não homologar variantes inexistentes.

No primeiro gate, apresentar as cinco chaves com idle literal antes/depois, composição em1× e detalhe nearest ampliado para inspeção de anatomia. A ampliação auxilia; uma pose que só lê ampliada não passa. Avaliar no chão/contexto atual claramente rotulado, sem conceder aceite ao cenário legado. G0 pode aparecer como comparação histórica, jamais como uma das cinco chaves novas com aprovação herdada.

## Gate contínuo no motor

Depois das estáticas aceitas, avaliar pelo menos dois ciclos completos de input: gesto vazio e aproximação por caminhada a um minério, cada qual mostrando idle de entrada e retorno. Usar o Main/binder/câmera/ordenação reais em modo de revisão explícito. Não selecionar fases manualmente, injetar receipt de acerto ou mover o ator após a origem inicial declarada. A comparação temporal precisa permitir ver a sequência inteira; stills isolados não aprovam fluidez.

Conferir a cadência efetiva do perfil E: limites0/100/140/180/400/475ms, um evento de efeito ao cruzar140ms, recuperação inerte e movimento liberado no término. O piloto não pode desenhar475ms enquanto mantém silenciosamente o callback da ação normal em210ms. Tampouco deve adotar o update da referência que descarta resto de tempo. Declarar as taxas de simulação e de captura; capturar a60 atualizações/s é recomendável para não resumir as chaves de40ms a uma amostra de filme30fps. Relatar amostras ausentes honestamente.

Avaliar carga→descida→contato→assentamento→retorno, emendas com idle e repetição após recuperação. Reter ciclo que, apesar de cinco arquivos corretos, pareça tronco congelado, rotação de braços ao lado do rosto, salto de roupa/cabeça, escorregão de apoio ou metal que pisca/desaparece. Não exigir que a cabeça da picareta atravesse uma face pequena para autorizar dano: a regra atual é a célula inteira capturada.

O teste funcional deve manter seleção/efeito por tile, LOS e transação única. Gesto no vazio deve existir sem custo/prêmio; tangenciar uma pedra com a direção mirando outra célula deve respeitar a mira, sem autoaim. Revalidar célula, ocupante e intenção no evento, inclusive alvo removido/movido e inputs concorrentes.30/60/144 atualizações/s e um delta que atravesse o evento devem consumir o efeito uma vez. Pausa, cancelamento, troca de região/título e troca de equipamento não podem duplicá-lo. Não é necessário refazer todos os estudos históricos: selecionar regressões que atinjam o novo perfil e seus consumidores, depois o gate exigido pelo repositório.

Ver a composição sem minério e com minério à frente/atrás do corpo na escala real. A ordenação deve preservar mãos e arco essencial sem pôr o cabo atravessando rosto/corpo nem fazer o metal sumir no recurso. O indicador norte sobre o corpo já está retido em BL-011.04; o piloto E não herda aprovação dessa camada e não precisa fingir que o defeito foi resolvido aqui.

## Como o parecer será fechado

Classificar cada observação por fonte/quadro/contexto e consequência: **retido**, **favorável estático**, **favorável temporal/funcional no escopo**. Reter quando identidade, anatomia, apoio, hierarquia ou leitura do golpe falharem, mesmo que todos os checks numéricos passem. Pequenas diferenças de expressão podem ser intencionais; registrar a leitura em vez de inventar tolerância anatômica universal.

O handoff deve ligar PNGs originais/layers/metadados, hashes atuais, origem/custo, fonte de ferramenta efetivamente usada e tomada temporal com taxas declaradas. Uma reconstrução CPU ou hipótese não vira captura do Main por ter aparência semelhante. Confirme o índice antes/depois e a preservação dos originais; não é necessário duplicar centenas de arquivos para essa verificação.

O aceite deste piloto libera somente o próximo trabalho definido pela coordenação no BL-011.05. Não aprova outras sete vistas, tiers/famílias completos, cenário, aparelhos físicos, publicação parcial normal ou encerramento de E1. Este plano será aplicado às novas fontes quando forem entregues; **nenhuma delas foi revisada ainda**.
