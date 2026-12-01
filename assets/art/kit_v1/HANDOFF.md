# Handoff do kit piloto — BL-012

Revisão em 20/10/2026. **Kit aprovado e integrado no escopo BL-012.01/BL-012.02**, com aceite da coordenação e parecer independente da animação. Este documento entrega fontes/contatos e registra limites; prioridades, dependências e conclusão pertencem ao backlog único. Esse aceite não encerra E1 nem os cartões de cenário global e ferramentas.

## Revisão recebida

Coordenação e animação aprovaram a aparência e a segmentação da pedra03 para o **piloto físico**, após inspeção da prancha 1×. A coordenação aprovou a árvore no escopo do kit com seu percurso e limites. Isso não é aprovação expressa de Sammy nem encerramento de BL-012. O registro de perfis no `ResourceGeometry`, a verificação dos pisos e a publicação do lote são responsabilidade da integração.

As fontes/contatos abaixo ficam congelados durante esse piloto. Não produzir variantes antes de seu resultado. `variant_palette_plan.json` é somente especificação, sem PNGs ou publicação.

## Fonte e coordenadas da árvore

Fonte selecionada: `sources/tree_mature_01_olive.png`,192×192, SHA `dbc01f86ca8ef2882d6d51c526241cd466d0fec4f8b6d0d268ea020a2ffec56d`. Derivação exata de1.962 pixels da fonte original; alpha/silhueta preservados. Original, recibo e receita ficam no lote.

`ProductionKitCatalog.definition("forest_tree")` retorna metadados de `manifest.json`: canvas192×192, alpha_bbox(21,7,140,177), pivô(88,182), base relativa(-11,-10,21,10), sort0. A escala é global47/56; não ampliar a ornamental da vila para obter este porte. Base corresponde ao tronco inferior observado,210pixels opacos; exclui copa e raízes laterais decorativas. Alpha confirma ocupação, não mede profundidade3D.

`evidence/tree_contact/result.json` + `walk.mp4` + quatro PNGs mostram o Main real em fixture declarada:243 verificações,214 quadros a30fps/60atualizações, uma posição inicial,84 eventos de teclado, zero perda de foco e fontes estáveis. Contato sul/norte, contorno, passagem atrás da copa, fade0,28, retorno e dash foram exercitados. Teardown liberou cena/áudio. O vídeo mede simulação controlada, não desempenho ou input humano; não aprova animações legadas.

## Fonte e coordenadas da pedra

Fonte selecionada para o piloto: `sources/stone_authored_03.png`,40×40 nativos, bbox(2,3,36,34), SHA `9bdb16adcbd77c88659a26bcd2d5e5662e4fe3ad898a8e8e5f129546d4ad850c`. Sete cores da rampa de pedra observada foram usadas em um desenho original no PixelLab Workbench. Nenhum bitmap rejeitado foi ampliado ou copiado; escala global47/56 produz28,54unidades visíveis de altura.

Geometria está em `geometry/stone_03.json`. Canvas/pivô são nativos; **os polígonos são relativos ao pivô**, sem escala embutida. Altura da face é em unidades lógicas, explicitamente diferente dos pontos nativos.

| Campo | Valor |
|---|---|
| Pivô nativo | (20,37) |
| Base | (-13,-10),(-9,-13),(9,-13),(13,-10),(10,-5),(1,-2),(-7,-3),(-12,-6) |
| Face `upper_main` | (-10,-24),(-5,-27),(4,-26),(9,-23),(5,-19),(-6,-19),(-11,-22) |
| Altura de face lógica |12 |
| Sort nativo | (0,-2) |
| Revisão | `stone_authored_03_geometry_v1` |

`check_stone_geometry.gd` decodifica os bytesPNG originais para inspeção, sem tratar textura importada como fonte. Foram7.396 verificações sem falhas/avisos:3.599 amostras na base e1.897 na face, em grade de0,25pixel nativo. Ambas regiões estão sobre alpha opaco; toda a face projetada para baixo em12/(47/56) fica dentro da base. Esse plano é autoria semântica, não uma altura3D inferida da imagem.

Essas verificações **não provam abordagem física**. O piloto seguinte deve registrar o perfil centralizado, desenhar usando o pivô declarado e testar seleção/contato/abordagens através de Main e mineração progressiva dos12pisos. Não copiar largura/altura/offset para pontos dispersos nem usar `draw_sprite` com pivô inferior presumido.

O [piloto gráfico de contato](evidence/stone_contact/README.md) foi executado com o perfil centralizado antes de criar Main: 928 verificações sem falhas, 406 quadros a 30 fps e 594 eventos de teclado. Uma posição inicial; pressão nas duas faces do suporte, circulação, passagem atrás e oito contatos direcionais no mesmo objeto. O nono golpe esgota a pedra e a caminhada cruza sua antiga base. Fontes e metadados ficaram estáveis. A coordenação reviu as capturas nativas e conferiu o filme, aprovando aparência/paleta/pivô/base no escopo mostrado. QA encerrou o reteste de geometria em 12 pisos com 606 verificações, 6.552 eventos e fontes estáveis; os tipos minerais foram preservados, com a geometria candidata clonada explicitamente em memória. Esse gate liberou veios nativos, mas não equivale ao teste final dos materiais reais. Picareta legada e oclusão do golpe não estão aprovadas por esse resultado.

## Família mineral candidata

Cobre, ferro e cristal foram desenhados por seleções internas e mapas de rampa no PixelLab Workbench, sem consumir gerações ou dinheiro. Ferro recebeu 41 patches guardados para reduzir a aparência de giz; cristal recebeu 37 para separar facetas. Primeiras versões, mudanças e recibos continuam preservados. Todos os PNGs mantêm canvas 40×40, alpha idêntico à pedra03, pivô e polígonos. Mudaram 93, 90 e 104 pixels, respectivamente, entre os 962 pixels opacos; a pedra entre veios continua com sua rampa original.

| Material | Fonte selecionada | SHA256 |
|---|---|---|
| Cobre | `sources/copper_01.png` | `0966e6284f4b7c7c789d3ae9bf3a4773519c318826e9eb36ad6876bbd56c973c` |
| Ferro | `sources/iron_01.png` | `2f7d5f976a3ac84a089532bb3ec748cff9ed1bdbf32cc53110e8f967da0091eb` |
| Cristal | `sources/crystal_01.png` | `c0564da5b40a500f6dd5a444b12bb2f484ef4f526a417a7217a819a73f9f5500` |

Coordenação e QA independente revisaram a [prancha lógica 1×](evidence/mineral_variants_1x.png) e as fontes nativas, com parecer favorável à aparência/paleta/densidade e distinção dos veios no contexto mostrado. A linha escura é um teste de contraste com modulação sintética declarada, não uma noite implementada. O runtime atual ainda não muda a iluminação com o relógio.

`manifest.minerals` guarda somente `geometry_path`, SHA256 da metadata e estado de revisão, sem polígonos duplicados. Os documentos finais `geometry/stone_01.json`, `copper_01.json`, `iron_01.json` e `crystal_01.json` foram aprovados após o teste dos materiais reais; o histórico `stone_03.json` está intacto. O [snapshot candidato anterior](evidence/material_candidates_before_approval/index.json) preserva os bytes e hashes usados naquela rodada. `ProductionKitCatalog.mineral_result(id)` lê e verifica a referência com erro estruturado e cópia isolada. `mineral_profiles_result()` exige as quatro aprovações de catálogo/metadata e devolve todas as definições ou nenhuma. Em desenvolvimento exige existência/SHA/canvas dos PNGs; em template exige recurso importado Texture2D/canvas, mantendo o SHA da fonte como proveniência. Não instala geometria, não gera fallback e não substitui o validador de pipeline futuro.

`check_mineral_catalog.gd` passou primeiro 23 verificações focadas com `approved=false`: referências, hashes, canvas, compilação geométrica e isolamento; o agregado recusou candidatos sem expor definições parciais. A rodada independente `test_native_material_flow` consumiu as artes/metadados reais pelo catálogo, sem clones: **814 verificações, 6.632 eventos, 16 minérios** entre arena de quatro tipos e 12 pisos gerados, zero falhas/avisos e fontes estáveis. Conferiu alpha exato, pivô/base/face, IDs, fontes, revisões, recompensas e experiência. Coordenação e QA aprovaram as famílias no escopo BL-012.01. Os estados finais foram então publicados e o agregado estrito passou 22 verificações com `approved=true`.

Main normal passou a validar e instalar o conjunto completo antes de criar o mundo; isso é responsabilidade da integração, não um efeito oculto do catálogo. `render_kit_handoff.gd` verificou o kit inteiro por inicialização normal, sem instalar perfis de teste. A [captura integrada](evidence/integrated_handoff/README.md) passou **2.843 verificações, 913 quadros e 1.270 eventos** com zero falhas/interrupções e os mesmos 111 hashes antes/depois. Os 111 fontes foram preservados byte a byte em snapshot. Arco, poço, passagem atrás da casa/copa, quatro materiais com contato/recompensa/base liberada e Pausa/Continuar foram exercitados no mesmo percurso. Filme 960×540/30 fps, 30,433 s; cena/áudio liberados. A animação emitiu [parecer independente favorável](evidence/integrated_handoff/independent_review.md), e a coordenação revisou as capturas nativas e concedeu o aceite do kit. O estado final do catálogo registra esse aceite depois da captura; o snapshot preserva os bytes anteriores e nenhum PNG/geometria foi alterado por essa anotação.

## Origem, custo e rejeições

Consumo desta frente confirmado por recibos:12 incluídas de uma reserva25; US$0; nenhuma compra. Árvore6, rocha01 cinco, rocha02 uma. Desenho manual, duas revisões e remapeamento de cores foram gratuitos. Saldo885 é snapshot compartilhado na retomada, não saldo final nem custo exclusivo desta frente.

Rocha01 ficou pequena e rocha02 tinha vários blocos/pedestal. Ambas permanecem como rejeitadas. Os três desenhos autorais e receitas/revisões estão preservados; a revisão02 mudou base/fraturas, a03 fechou um encontro incorreto de faces. As tentativas gráficas inválidas/falhas ficam no diretório de evidência, com suas causas, sem serem transformadas em PASS.

## Limites da entrega

A [correção posterior do leitor](evidence/imported_texture_reader/README.md) mantém o contrato atômico e distingue original PNG em desenvolvimento de textura importada em template. Passaram 60 verificações do leitor real, 28 de startup normal e 814 de materiais, com fontes estáveis. A fixture de recurso em cache não equivale a execução em template/PCK; nenhuma plataforma ou exportação foi certificada por essa rodada. A proposta, tentativa inválida do harness, snapshots e provas anteriores permanecem preservados.

O handoff integrado está concluído no escopo do kit e pode servir como entrada de BL-014 quando as demais dependências desse cartão forem cumpridas. Cenários globais, bordas provisórias fora da pequena fixture, iluminação e ferramentas permanecem nos seus cartões; nenhuma reconstrução dos sete mapas ou da narrativa foi feita por esta frente. Não gerar outro lote de equipamento antes dos pilotos E/S/N liberarem essa dependência.
