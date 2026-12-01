# Sete vistas restantes da ferramenta — revisão narrativa02

Revisão02 substitui os requisitos narrativos de autoria de `plan01.md`. A tabela histórica permanece literal, mas a expressão antiga que pedia uma adze larga estava errada e não deve entrar em prompts, fixtures ou sprites. A identidade obrigatória é a ferramenta própria já usada em N: **duas pontas curvas estreitas, uma principal longa e uma contraponta curva mais curta**, com soquete central e cabo de madeira curto junto à mão. Nenhum exemplo externo é input.

Referências próprias prioritárias: `res://assets/art/action_v6/mining_north_human_pilot02/tool_lunavale01/source01.png`, SHA `891ecb147e5859f75648ff220ae5db65332c10b6387d25db185bdb49cf497b49`, e `res://assets/art/action_v5/equipment/pickaxe_short_tail01/east.png`, SHA `744523ff5662e4f86061f6d92c19c74649e1ea528d3c28f460d4c19de66db215`. Foram lidas visualmente nesta frente e os hashes conferidos no disco; a correção não reinterpreta o legado como autorização artística futura. Corpos, sockets, clocks, ordem de camadas e JSON literal não mudam. O gate N continua limitado ao que o root/QA efetivamente aprovaram; esta revisão não emite novo aceite.

Planejamento para depois do gate focal Main N. Não gera arte, não modifica corpos, não executa engine e não publica família. Fonte literal: `mining_northeast_lowered_pilot01/integration03/profile_pending01.json`, SHA `59858d453d49fc41a59b4ff92dd54a82de9588cc57995f20daac1102683687ec`. Referência própria de volume/identidade: N Lunavale `fixture_pending01.json`, SHA `8cd00919eb4ecde850a3d6587af11ca6d65dc33735cfef9c1e7cbeadb2d67df2`.

`literal_inputs01.json` contém as35chaves, paths/retângulos/camadas exatos, sockets, origem/rotação/depth, proveniência de mãos e equipamento existente dos quatro tiers. Não é uma fixture executável. Seus51PNGs referenciados coincidem com os hashes declarados:0divergências. A classificação de palmas vem dos testemunhos históricos de59858; a extração não fabrica um novo aceite óptico.

## Tabela7×5 do estado atual preservável

Cada célula: **corpo, projeção atual; P/S; evidência; θ em graus / depth**. `O`=palma observada na proveniência; `I`=guia inferida oculta; `–`=secundária inativa/placeholder, nunca segunda palma. A origem atual da ferramenta é exatamente P nas35chaves. `active` é verdadeiro apenas quando S não tem `–`. Rotação em radianos com precisão original e `visible:true` estão no JSON.

`E`=east.png, `L`=north_long.png, `M`=north_middle.png, `Q`=north_short.png, todos atuais sob `res://assets/art/action_v5/equipment/pickaxe_short_tail01/`. Esses códigos descrevem o legado; não aprovam a perspectiva. Por exemplo, o nome `canonical_east` em S não torna a vista frontal.

| Vista | K0 carga | K1 avanço | K2 contato | K3 assenta | K4 retirada |
|---|---|---|---|---|---|
| **S** | SA0,E;25,13/33,11 OO;+75.964/−10 | SA64,E;24,14/32,12 OO;+75.964/−10 | SC0,E;28,50/33,56 OO;+144.462/+10 | SS0,E;28,51/33,57 OO;+144.462/+10 | SA256,E;18,42/18,42 O–;+75/−10 |
| **SE** | SEA0,E;40,18/41,10 OO;+7.125/+10 | SEA64,E;42,17/44,9 OO;+14.036/+10 | SEC0,E;43,50/49,55 OO;+129.806/+10 | SES0,E;43,51/49,56 OO;+129.806/+10 | SEA256,E;22,44/0,0 O–;+75/+10 |
| **SW** | SWA0,E;25,18/24,10 OO;−7.125/+10 | SWA64,E;23,17/20,10 OO;−23.199/+10 | SWC0,L;24,51/19,56 OO;−148.969/+10 | SWS0,L;24,52/19,57 OO;−148.969/+10 | SWA256,M;42,44/0,0 O–;−125/+10 |
| **NE** | NEA0,E;41,23/46,17 IO;+39.806/−10 | NEA64,E;42,24/48,18 IO;+45/−10 | NEA128,M;44,47/50,44 OO;+36.870/−10 | NEA192,M;44,48/50,44 OO;+29.745/−10 | NEA256,M;41,47/47,43 OO;+29.745/−10 |
| **NW** | NWA0,E;18,17/0,0 O–;+49.399/−10 | NWA64,E;17,19/0,0 O–;+54.462/−10 | NWA128,M;17,47/15,40 OO;−42.510/−10 | NWA192,M;17,47/15,40 OO;−42.510/−10 | NWA256,Q;21,45/0,0 O–;−90/−10 |
| **W** | WA0,E;21,18/23,10 OO;+14.036/+10 | WA64,E;19,17/17,9 OO;−14.036/+10 | WA192,L;28,41/20,41 OO;−105.945/+10 | WS0,L;28,43/20,43 OO;−105.945/+10 | WA256,M;35,46/0,0 O–;−90/+10 |
| **E** | EA0,E;43,17/41,9 OO;−14.036/+10 | EA64,E;45,17/48,9 OO;+20.556/+10 | EA192,E;36,40/44,40 OO;+90/+10 | ES0,E;36,42/44,42 OO;+90/+10 | EA256,E;29,45/29,45 O–;+75/+10 |

Os números depois do alias são o X do retângulo nativo `[x,0,64,64]`, não o índice da ação. Isso preserva o reaproveitamento literal do antigo frame3 como K2 em E/W. Paths sob `res://assets/art/action_v6/`:

| Alias | Fonte corporal literal |
|---|---|
| EA | `mining_east_pilot01/layers01/{body_base,hands_front}.png` |
| ES | `mining_ew_contact01/body/right/settle03/partitions01/{body_base,hands_front}.png` |
| WA | `mining_family01/body/left/layers/{body_base,hands_front}.png` |
| WS | `mining_ew_contact01/body/left/settle03/partitions01/{body_base,hands_front}.png` |
| SA | `mining_family01/body/down/layers01/{body_base,hands_front}.png` |
| SC / SS | `mining_tile_contact01/body/down/{contact02,settle03}/{body_base,hands_front}.png` |
| SEA | `mining_family01/body/down_right/layers02/{body_base,hands_front}.png` |
| SEC / SES | `mining_tile_contact01/diagonal_contact02/body/down_right/{contact02,settle03}/{body_base,hands_front}.png` |
| SWA | `mining_family01/body/down_left/layers02/{body_base,hands_front}.png` |
| SWC / SWS | `mining_tile_contact01/diagonal_contact02/body/down_left/repair01/{contact02,settle03}/{body_base,hands_front}.png` |
| NEA | `mining_northeast_lowered_pilot01/atlas03/body_full.png` |
| NWA | `mining_northwest_lowered_pilot01/atlas01/body_full.png` |

Pares corporais usam depth0/20; os dois atlases completos usam depth0. A ferramenta atual E/L/M/Q tem segmentos complementares com offsets0/−20; portanto `tool.depth` não resume sozinho a ordem real. Preservar a partição literal, sem esconder equipamento para simular perspectiva. N atual usa cinco projeções próprias48×64 com grips locais P23,58/S25,52 e depth−10; não transplantar esses anchors aos outros corpos.

## Próximo piloto: S/starter

Manter as cinco fontes SA0/SA64/SC0/SS0/SA256 e o registro64×64/pivô32,60/altura56→47. A atuação frontal já tem mãos e joelhos próprios; a primeira mudança é a projeção da ferramenta. Não copiar poses N nem espelhar sua arte. Clock S existente475/190ms: K0 começa0ms, K1 150ms, K2 190ms, K3 230ms, K4 400ms. Contato N140ms não se transfere a S.

| Chave S proposta | Requisito de volume e composição |
|---|---|
| S0 carga | Cabeçote levantado atrás/acima da cabeça, pitch elevado e topo/espessura legíveis; cabo conecta as duas palmas superiores observadas. A ferramenta pode ficar atrás do cabelo/torso pelo depth existente−10; não alterar palmas para mostrá-la inteira. |
| S1 avanço | Vista própria da entrada no arco para a câmera, com mudança de pitch/encurtamento aparente coerente entre S0 e S2. Não resolver com a mesma PNG girada75.964°. |
| S2 contato | Ponta curva principal longa dirigida para baixo/primeiro plano e contraponta curva mais curta para cima/fundo. As duas pontas são estreitas e pertencem ao cabeçote Lunavale N/E; não há lâmina larga ou flange. Soquete e madeira pertencem ao mesmo objeto N/E. Cabo curto termina junto à mão P, sem cauda longa. Metal e shaft seguem as duas pegas visíveis no plano frontal, sem mover mãos ou minério. Depth+10 com mãos à frente. |
| S3 assenta | Corpo comprime1px, conservando P/S. Reusar a imagem S2 somente se pitch/yaw de fato permanecerem iguais; o deslocamento do corpo não prova igualdade de orientação. Se há afundamento/torção/reação angular, desenhar S3 próprio. |
| S4 retirada | Ponta sai do plano de contato; pitch muda para a guarda e retorno ao idle. Mão secundária está solta/inativa. Ferramenta atrás do tronco pelo depth−10 é permitido, sem cortar ou substituir o corpo. Uma retirada própria evita o salto de perspectiva S3→idle. |

Os θ da tabela são auditoria do estado atual, não instruções para girar a nova arte. Para cada imagem nova, medir grips/edge na projeção escolhida e declarar seu transform; a mesma geometria rígida deve explicar mãos e bordo. Se preservar corpo+pegas for fisicamente impossível para uma chave, registrar o bloqueador e revisar somente essa pose; não encaixar pela escala, mover o personagem/alvo ou deformar cabo/cabeçote.

## Ordem de autoria e riscos concretos

1. **S/starter**, um piloto de cinco projeções. Fecha perspectiva frontal, legibilidade diante do tronco e troca depth−10/+10. Risco: S2/S3 já têm mãos sobre a região das botas; não ampliar a oclusão dos pés nem chamar sobreposição existente de novo aceite corporal.
2. **SE/starter**: eixo do golpe para baixo/direita, com ponta curva principal longa próxima nesse quadrante e contraponta curva mais curta no quadrante oposto, ambas estreitas. K0/K1 ainda não autorizam E lateral só por estarem levantadas; precisam yaw45° e pitch de cada fase. Risco: mão secundária baixa em K2/K3 e salto de contato para retirada.
3. **SW/starter**: eixo para baixo/esquerda, desenho próprio da face oposta do mesmo metal. Preservar repair01 literal de corpo/mãos. Risco: as duas pontas assimétricas e os grippoints não são o espelho de SE; atual troca E→L→M denuncia a necessidade de um arco volumétrico coerente.
4. **NE/starter**: eixo para cima/direita, ponta curva principal longa no fundo e contraponta curva mais curta voltando à câmera/esquerda; nenhuma extremidade vira pá ou lâmina larga. Conservar atlas03, inclusive recolhimento K4 corrigido. Risco: P0/P1 são guias ocultas e S é visível; não inventar palmaP ou exigir enxergar através do corpo. K2/K3/K4 têm dois testemunhos de mão, mas isso não aprova a futura projeção.
5. **NW/starter**: eixo para cima/esquerda, vista independente. Conservar atlas01. Risco: S0/S1 são0,0 placeholders inativos; as guias históricas25,11 e24,14 continuam inferências sem aceitar pega dupla. K4 possui mão livre. Não espelhar NE nem ativar placeholders.
6. **W/starter**, revisão lateral localizada: plano de golpe lateral permite conservar linguagem/silhueta do master E, sem obrigação de inventar foreshortening frontal. **Reuso bitmap direto é hoje verificável só em K0/K1**. K2/K3 usamL, K4 usaM; precisam vista lateral W com anchors/edge corretos. Exemplo: girar E em−90° alinha vetor P→S(−8,0) em K2, mas seu bordo fica próximo de(5,31) nativo, enquanto o contato canônico é(2.212766,45.702128). Isso não é uma substituição válida; não corrigir deslocando o ator/alvo ou alongando cabo.
7. **E/starter**, auditoria de retenção: as cinco chaves usam a mesma projeção própria E em um plano lateral, portanto podem conservar a PNG e sua rotação rígida legítima. K2/K3 têm mesma orientação e corpo de reação distinto; K4 solta a segunda mão. Nova arte somente se a leitura conjunta comprovar mudança de pitch/yaw ausente, nunca por regra de gerar cinco arquivos por direção.

Após cada piloto: fonte própria→composição5chaves→ciclo+idle→Main focal limitado com alvo/vazio, preservando origem/célula. Reuso de projeção exige orientação física igual; chaves diferentes não obrigam imagens diferentes, e nomes diferentes não provam volume. Nenhum piloto parcial libera a família8×4.

## Tiers posteriores

Nos35estados existentes, os quatro tiers têm iguais rect/P/S/edge por `view_id`; isso é fato do baseline, não promessa de compatibilidade da arte nova. Primeiro estabilizar os sete starters com a N candidata. Depois criar variantes materiais realmente distintas de cada projeção necessária, com mesmo padrão de pegada/escala e registro; medir cada PNG/tier. Reutilizar ciclos corporais é desejado; clonar um starter em quatro IDs e chamar isso de quatro tiers não satisfaz o contrato. A ponta curva principal longa e a contraponta curva mais curta permanecem estreitas e assimétricas nos quatro materiais; variar acabamento/material não autoriza introduzir lâmina larga, pá ou flange: nenhuma fase/direção pode usar flip horizontal/vertical automático como nova vista sem leitura volumétrica independente.

Somente dados e planejamento foram gravados nesta pasta. Os arquivos executados/congelados de Main, loader, bancada, pointer, ferramentas e backlog não foram editados.
