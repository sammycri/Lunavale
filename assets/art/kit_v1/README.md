# Kit mínimo BL-012.01

Kit integrado aprovado pela coordenação e por revisão independente no escopo BL-012.01/BL-012.02; evidências e limites estão no HANDOFF. Perfil comum `lv47-pixel-camera1`: escala global 47/56, origem de câmera e dimensões raster quantizadas. Não ajustar tamanho por objeto ou quadro. As fontes e evidências010/013 permanecem preservadas.

## Fontes existentes por referência

Casa, oficina, arco e poço usam os PNGs aceitos de `pilot_v1` e os contatos de produção de `space_v1`; as bases rasas do estudo010 não serão reaproveitadas. Solo/caminho e água usam os dois Wang32 selecionados e as composições de baixo contraste. A árvore ornamental segue restrita à vila e não representa floresta madura.

## Novas amostras

1. **Árvore madura de floresta:** primeiro conceito192×192 em Pro Flash, usando a casa aceita somente como referência de material/pixel. Copa contínua e densa que esconde galhos superiores, tronco natural inferior e verde oliva discreto. Nenhuma variante antes de revisar a fonte1× e sua presença junto das construções e do herói.
2. **Rocha de mineração:** hipótese40×40 nativos, massa única com corpo visível34–36px, pivô aproximado(20,36), sem halo ou chão pintado. Base baixa≈26×12px e face superior≈20×8px serão autoria física separada, não o bbox completo. Os polígonos finais dependem da imagem real.

O contrato do golpe usa Q=P+direção8×25 no chão. A cabeça ocupa um retângulo orientado de meia-extensão2×3 unidades lógicas, centrado em Q−(0,12). A face de trabalho deve projetar para dentro da base ao somar12 unidades lógicas, equivalentes a≈14,30px de fonte. Essa altura é uma hipótese de autor, não altura3D inferida do alpha. Se a nova imagem não suportar essa leitura, a revisão será proposta à coordenação antes de integrar. A geometria legada não será copiada silenciosamente para a nova fonte.

## Orçamento e rastreabilidade

Reserva própria: até25 gerações incluídas, US$0, sem compras. Os10 da frente de animação são separados. Saldo compartilhado observado antes desta frente:898. Atribuir custos aos recibos de cada job; mudanças do saldo total podem incluir a outra frente. [ledger.json](ledger.json) registra pendências, consumo confirmado e decisões. Requests preservam prompts, parâmetros, IDs e hashes das referências; base64 repetida é omitida, mantendo o arquivo original correspondente.

O primeiro fetch da referência por URL falhou antes de criar job, sem consumir saldo. O mesmo conceito foi enviado por transporte inline, com pixels idênticos. Os jobs existentes foram recuperados após o desligamento, sem duplicação. Consumo próprio confirmado: 12 incluídas (árvore 6, rocha01 cinco, rocha02 uma), US$0. O snapshot de saldo 885 é compartilhado e não é atribuído integralmente a esta frente.

## Retomada e candidatos atuais

- **Árvore:** fonte original e remapeamento oliva preservados. A base foi refinada para 21×10 pixels nativos no tronco inferior;210/210 pixels da região são opacos. Copa e raízes laterais não são o collider. O [percurso no Main](evidence/tree_contact/result.json) passou 243 verificações,214 quadros em 7,13 s, com 60 atualizações/s e captura a 30 fps, contato norte/sul, contorno, fade 0,28 atrás da copa e dash. Uma posição inicial de fixture, depois somente eventos de teclado. Zero interrupções de foco; hashes antes/depois iguais e teardown limpo. [Filme](evidence/tree_contact/walk.mp4) SHA18804da995b68b9a7b85868fc1263468593fed55cf247342606f205a7188d399. Coordenação e animação aprovaram a árvore no escopo do kit; isso não aprova vento, animações legadas ou reconstrução da floresta inteira.
- **Rocha01:** rejeitada por ocupação pequena. **Rocha02:** recuperada do job original e rejeitada por múltiplos volumes/pedestal. Nenhuma foi ampliada.
- **Pedra autoral03:** desenho novo 40×40 no PixelLab Workbench gratuito, sete cores observadas da pedra01, sem copiar ou redimensionar seus pixels. Silhueta única, topo amplo e frente mais escura; duas revisões rastreáveis corrigem base/fraturas e a emenda dos planos. Ocupação 36×34 px, altura apresentada 28,54 unidades. [Prancha1×](evidence/tree_mature_01_olive_1x.png) mostra herói/casa/árvore/pedra na escala comum. [Geometria proposta](geometry/stone_03.json) usa pivô(20,37), base/face poligonais e plano 12 lógico. [7.396 verificações](evidence/stone_geometry.json) confirmam ocupação e projeção da face na base; não substituem abordagens físicas ou revisão visual. O piloto gráfico no Main passou 928 verificações, 406 quadros e oito contatos direcionais no mesmo objeto, sem reposição de HP ou reposicionamento do herói. A coordenação aprovou aparência, paleta, pivô e suporte nesse escopo. QA passou a geometria dos 12 pisos, liberando as variantes nativas; o teste de seus PNGs/metadados reais passou 814 verificações, 6.632 eventos, 16 minérios e 12 pisos, sem clones.

O catálogo referencia os quatro materiais aprovados por hash; sua leitura não instala perfis nem aprova materiais automaticamente. Main normal faz a publicação completa antes de criar o mundo. O helper de geometria de runtime e os mapas são propriedade da integração; esta frente entrega pixels, pivô e polígonos, sem alterar main/world/ResourceGeometry.

A [correção do leitor de imagem](evidence/imported_texture_reader/README.md) preserva esse agregado atômico: desenvolvimento valida PNG/SHA/canvas e template valida Texture2D/canvas pelo caminho lógico importado. Leitor real 60 PASS, startup 28 PASS e materiais 814 PASS, com fontes estáveis; nenhuma exportação/PCK ou plataforma foi certificada. Os JSONs ainda precisam ser incluídos explicitamente no empacotamento futuro.

## Tentativas preservadas e limites

`evidence/tree_contact_attempt_01` mantém a rota que encontrou corretamente a água em vez do contorno seco; não foi aprovada. `tree_contact_base_v1` mantém a passagem válida antes do refinamento do retângulo de tronco. `tree_contact_invalid_metadata` registra a lista achatada pelo gravador de JSON: o mundo recusou o prop, o harness falhou e depois recebeu guarda de interrupção antecipada. Nenhum runtime foi afrouxado para aceitar metadados inválidos. Quadros brutos permanecem localmente ignorados no Git; PNGs representativos, relatórios e filme ficam preservados.

A captura de composição anterior com argumento de linha de comando duplicado foi inválida; `evidence/attempt_invalid_cli` guarda a imagem sem árvore. O harness agora recusa fonte ausente antes de renderizar. A prancha final usa o caminho correto e o renderer real, sem edição posterior dos pixels.

PNG é o render target lógico 960×540; notch é fixture 40/24/28/20, não medição de aparelho. O percurso não aprova animações antigas, rotinas, campanha, descoberta humana, desempenho ou os sete mapas. O chão/água e as cinco colocações são uma substituição explícita desta instância para revisar o kit.

Este kit não produz sete mapas, não aprova todos os biomas, não corrige animações e não altera main/world/interface. O aceite depende de fonte revisada, metadados, composição em Godot e parecer independente.
