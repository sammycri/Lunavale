# G1 — candidata estática única

Uma pose gratuita foi autorada no Workbench após autorização da coordenação. A base literal é `../../C1/body_base.png`, SHA256 `ec3def4dc014795c59225772c013a1432dee60fea9a283f741a021b73633de2a`. `body_base_reference.png` preserva esses bytes. A candidata não deriva do ciclo39 nem transforma os braços de C1/C2 por escala ou arraste de bloco.

## Braços próprios e palmas medidas

O próximo mantém a raiz da manga perto de(29,33), abre o cotovelo em direção a(25,37), retorna pelo antebraço/cuff e termina na palma opaca medida **P(28,40)**. Esse pixel tem RGBA(253,183,125,255) e pertence a uma região de10 pixels de pele conectada por4-adj na vizinhança da palma. A manga/cuff não é um ponto pintado no socket.

O distante sai perto de(36,33), dobra à direita em torno de(40,36..38), retorna pelo cuff lateral e chega à palma opaca **S(36,37)**, RGBA(250,200,145,255), em uma região local de13 pixels de pele conectada. As referências de ombro/cotovelo são volumes raster indicativos, não ossos certificados. Os braços completos têm dois componentes opacos por4-adj,73 e58 pixels, sem membro/ilha adicional. Um pequeno remendo de tecido, dentro da máscara distante, cobre o local antes oculto pelo cuff antigo; não altera a camada core literal nem introduz outro braço.

As caixas máximas aprovadas foram respeitadas: próximo x22..33/y30..45, distante x32..43/y30..44. A receita usa131 coordenadas explícitas e altera124 pixels. Não houve expansão de máscara. Cabeça/mandíbula y0..30 e parte inferior y45..63 coincidem literalmente com C1 aceita; zero diferenças fora da união das máscaras antigas/novas de braços. Não há ferramenta pintada no corpo, mudança de ator/pivô, escala ou apoio.

`arms.png` contém as duas cadeias completas e recompõe `composite.png` sobre o core exatamente. `hands_front.png` é um subconjunto RGBA exato dos punhos/antebraços; não duplica cabeça, pescoço ou pernas.

## Transform rígido e fixture estática

O observador experimental `evidence/native_zero.gd` chamou o MiningPose.bind real uma vez em origemZERO, usando proposal02 literal. Nove fontes permaneceram estáveis e não houve erro/aviso, GPU ou import. O observador não chamou Renderer e manteve os sockets antigos somente na entrada de diagnóstico; ele não certifica a arte G1.

Origem nativa fixa da ferramenta: **(28.092266082763672,39.547813415527344)**; rotação75°; pontaZERO(17.53834342956543,−14.054485321044922). O grip secundário geométrico é(35.819671630859375,37.47726058959961). Esses valores são distintos dos pixels de palma medidos acima. A metadata não é recalculada por feet nem por minério.

A ferramenta E literal mantém40×56, anchors P14,32/S14,24/aresta24,9 e SHA256 `25969ee7cd68f26c16ab0708c7d5bc8d8740d14cad2b8039449f96a3403da338`. As regiões y0..32 e y33..55 cobrem a PNG inteira, com o mesmo transform. Core−1, braços0, parte útil10, punhos20 e cauda−10 preservam a hierarquia existente. Corpo64, pivô32,60, registro0,0 e densidade47/56.

`static_fixture.json` declara somente a fonte G1 na fase.451. Não é um clip MiningVisual configurável: não fornece preparo, ponte ativa ou cobertura de intervalos e tem `authored_inert_preparation=false`. A falta dessas partes é intencional, para não promover uma estática a ciclo. Uma futura prova Main dependerá de autorização e fixture específica.

## Evidências e limite

`evidence/native_C1_G1_C2_1x.png`/4× comparam três endpoints, sem representar animação. `CPU47_C1_G1_C2_1x.png`/4× são composições CPU rotuladas nos contextos vazio/minério à frente/atrás; não são Main, fila real ou contato físico. `source_layers_1x.png`/4× exibem o núcleo, o composto, as cadeias e o subconjunto frontal. A composição CPU mantém a ferramenta separada, sem escala por quadro.

Na leitura autoral, o cotovelo próximo abre entre C1 e C2, ambas as mãos ficam abaixo do rosto e os cuffs seguem ligados às mangas. A mão próxima tem um contorno compacto claro; precisa ser conferida no raster real47 antes de afirmar legibilidade final. A identidade e as solas estão preservadas. Não há ainda aceitação de C1→G1→C2, da quina ativa, peso temporal, retirada ou ciclo.

O primeiro empacotamento CPU falhou ao ler UTF8 como cp1252; `evidence/packaging_attempt01/` preserva o script e o erro. Só o leitor UTF8 do próprio script foi corrigido. PNGs/recibos não foram refeitos.

Custos: uma pose única, três saídas gratuitas Workbench (composto/braços/subconjunto),0 jobs de geração,0 incluídas,US$0. IDs: composto `6b113175-1da5-41ce-ad8c-6ad87fb6d4e0`, braços `f85f04c3-e03e-468d-8453-3fb6d65c0c28`, frontal `ca9f1448-7cfc-4bb3-8fc4-1305aeb014c1`. Pedido/receitas/deltas/recibos/downloads permanecem nesta revisão. GPU, importação e publicação não foram executados.
