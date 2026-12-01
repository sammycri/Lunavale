# S — cinco chaves de origem: parecer independente

**Favorável para seguir ao ensaio do ciclo sul completo no Main com starter.** Não identifiquei defeito anatômico conclusivo que exija reautorar estas cinco fontes antes desse ensaio. Isto não aprova o ciclo executado no jogo, alcance, efeito, outros materiais ou publicação.

Abri os dois PNGs reais da GPU, o atlas nativo completo e a folha nativa de revisão. Decodifiquei os cinco quadros do GIF e os quatro layers NPZ; abri também as três pranchas auxiliares derivadas literalmente desses pixels, com nearest e recortes fixos declarados. A ampliação confirma a leitura em tamanho real, não a substitui. Não executei Godot nem alterei fontes, arte ou estado normal.

## Leitura das poses e das passagens

- **K0→K1:** mesma identidade, ombros e duas pegas sobre a cabeça; a preparação de K1 é breve, com apoio reconhecível. Não vejo inversão de braços ou ferramenta desconectada. O cabeçote próprio continua visível acima/ao lado da cabeça.
- **K1→K2:** a cabeça inclina à frente, o tronco dobra junto ao quadril e os braços seguem até as mãos à frente das pernas. A cabeça vista mais por cima condiz com o mergulho sul; não é troca para uma vista de costas. Os dois apoios e a pelve continuam legíveis. Há mudança grande de silhueta em uma única transição, pretendida como descida rápida, e não prova de movimento interpolado.
- **K2→K3:** o rebote novo é legível: cabeça sobe, tórax descomprime e antebraços/mãos recolhem mantendo o cabo curto e rígido. Não encontrei nuca solta, cintura interrompida, mãos flutuando ou pé extra. O corpo conserva a base aberta de apoio de K2. A picareta continua identificável e o metal não vira uma lâmina diferente no recolhimento.
- **K3→K4:** volta à mesma pessoa, paleta, roupa e repouso sul; a ferramenta desaparece conforme a chave de repouso declarada. Cabeça, braços e pernas mudam novamente de silhueta. Essa emenda precisa ser observada no Main, especialmente a eventual impressão de salto ao fechar a base das pernas e erguer o rosto.

Os tempos de origem são 150/40/40/170/75 ms, com contato aos 190 ms. **K3 é uma pose discreta sustentada por 170 ms:** os 9 px da cabeça e 6 px das mãos são diferenças espaciais K2→K3 no atlas, não um deslocamento contínuo distribuído nesses 170 ms. O GIF real contém 150/40/40/170/80 ms, total 480; os últimos +5 ms são a quantização declarada do preview. A fixture permanece 475/190. As pranchas decodificadas permitem revisar as cinco chaves e sua cadência declarada; não alego ter observado um filme temporal do controlador real.

## Proveniência e adapter02

A auditoria independente terminou com **217 verificações, zero falhas e 51 arquivos fixados por hash**. Native source_headless02: 432/0; source_gpu02: 441/0; helper puro: 255/0, explicitamente sem gate artístico. Os 15 `invalid_pose_keys` da primeira tentativa continuam preservados.

O console real demonstra que `segments` tinha chave `StringName` no equipamento decodificado; no sucessor é `String`, mantendo os mesmos 11 nomes de equipamento e 13 de sample. O corpo da conversão anterior permanece literal sob o nome `_sample_legacy`; o novo limite preserva valores, recusa colisões de nomes, e mantém o helper estrito inalterado. Não é uma correção de arte nem uma flexibilização da allowlist. A causa confirmada é esta representação de chave, sem inferência de defeito de PNG.

Conferi diretamente K0/K1 RGBA dos originais com padding transparente, K2 RGBA manual03, K4 alpha e todos os pixels visíveis do idle original, equipamento oculto em K4 e igualdade da recomposição NPZ→full nativo em todas as cinco chaves. Os cinco quadros GIF preservam alpha e RGBA visível dessas composições. Os dois PNGs GPU foram decodificados inteiros e conferidos contra os hashes de bytes/RGBA registrados. Todas as fontes fixadas pelos relatórios permanecem iguais no disco.

## Próximo gate e limites

Prosseguir com **todo o ciclo S starter por input no Main**, preservando os outros sistemas. Examinar as emendas K1→K2, K2→K3 e K3→idle em 30/60/144 Hz, sem transformar o desenho em interpolação por pressuposto. O ensaio precisa separar gesto livre/negação R8, contato nas frações afetadas e posição dos efeitos; a faísca anteriormente deslocada continua pendente. A antiga pose central distante permanece inelegível no experimento R8 e não foi recuperada por esta fonte.

As três origens fracionárias e a seleção pura em 30/60/144 nos relatórios são verificações numéricas de composição/seleção. Não representam três locais fotografados no mundo, passagem temporal em Main, faixa contínua de contato, mecânica de quatro tiers, cancelamento/pausa, animação das outras sete vistas ou família completa. Não autorizar graft de K2 nem publicação normal com este parecer. E1 permanece em execução.

Arquivos de apoio: `audit01.json`, `checks01.json`, `adapter_diff_independently_derived01.txt`, `crop_recipes01.json` e as três pranchas `actual_*.png` nesta pasta. As capturas e os originais permanecem imutáveis.
