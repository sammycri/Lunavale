# Espaço visual, câmera e contato

Contrato de integração de BL-013 em20/10/2026. O estado e as dependências continuam no [backlog único](21_backlog_producao.md). Este documento descreve o perfil escolhido e as interfaces; não encerra o cartão, a revisão gráfica em movimento ou a produção da fatia.

## Perfil escolhido

`scripts/visual_space.gd`, perfil `lv47-pixel-camera1`: corpo fonte56px →47 unidades de mundo; todos os novos elementos usam47/56. Posição e dimensões de desenho são quantizadas pela mesma regra para a grade lógica, preservando o canvas e o pivô. Não medir bbox para redimensionar um quadro nem ajustar a escala de uma ferramenta para fazê-la alcançar um alvo. Bbox mede ocupação, não tamanho do personagem.

A [comparação controlada](evidence/e1_scale_comparison/README.md) isolou a alteração temporal de amostragem. Com câmera fracionária e47/56, regiões estáticas mudavam mesmo após compensar o deslocamento inteiro. Câmera inteira removeu essa alternância nas três regiões medidas. Fonte1:1 conserva mais detalhe, porém aumenta o mundo19,15% nesta tela; exigiria novo enquadramento e revisão dos assets. A escolha47/56 mantém a composição aceita. **Não é uma afirmação de raster nativo1:1 ou de preservação de todos os detalhes de fonte.**

O projeto usa viewport base 960 × 540, filtro nearest e aspecto `expand`. Uma janela 1024 × 768 tem área lógica de 960 × 720. Formatos mais largos ampliam a largura lógica. A escala da janela pode ser fracionária e a origem da câmera é arredondada na grade lógica. [Configuração do projeto](../project.godot)

## Câmera e área útil

`ValePixelCamera.update` segue uma posição contínua com amortecimento próprio e arredonda somente a origem final da imagem. Camera2D usa zoom 1 e fica sem suavização interna. Com larguras ímpares, o centro pode ser fracionário e a origem do canvas permanece inteira. [Controlador](../scripts/pixel_camera.gd)

No interior do mapa, a câmera segue a posição do jogador em direção à área útil do HUD. Ao chegar perto da saída, o limite do mapa passa a guiar o quadro. A câmera admite apenas a extensão necessária para manter o corpo dentro da área segura. O painel que cruza a silhueta reduz sua opacidade temporariamente e conserva os controles. A trilha estende o material pelos cantos do tile junto à borda. O limite físico e o contato com cada saída continuam nos mesmos pontos. Salas e minas menores que a área visível ficam centradas em seus eixos compactos. [Matriz de bordas](evidence/e7_viewport_edges/README.md)

A área segura do HUD nativo usa `origem da janela × Window.get_final_transform() × get_global_transform_with_canvas()`. A composição inclui ampliação inteira e faixas; `CanvasItem.get_screen_transform()` sozinho falhou no Windows com popups embutidos. Origem Android/iOS é zero, verificada por fonte do backend; Window embutida/SubViewport exigem outro mapeamento explícito. A [prova gráfica](evidence/2026-10-20_e1_touch_safe_area.md) separa janela/getters reais de recortes simulados e não certifica notch físico.

Pesca usa um foco específico: corpo, ponteira, boia/reflexos e curva completa de lançamento. A missão sai temporariamente do HUD e a dica ocupa uma faixa alta; a banda central permanece livre para a linha. Um lançamento que não cabe é recusado antes de energia/RNG. Ao encerrar/cancelar, a apresentação normal retorna. A prova integrada cobre uma orientação; o contrato puro também cobre oito direções e distâncias96/160. A inspeção gráfica final continua necessária.

## Props de fonte nativa

`VisualPropGeometry` é puro, sem Game/textura/arquivo. Coordenadas:

| Campo | Unidade e origem |
|---|---|
| `native_canvas` | Largura/altura inteira da fonte |
| `alpha_bbox` | Retângulo ocupado, no canvas |
| `pivot_native` | Ponto dos pés, no canvas |
| `footprints_native` | Retângulos de chão relativos ao pivô |
| `door_native`, `passage_native` | Retângulos no canvas; porta não é automaticamente vazia |
| `sort_offset_native` | Deslocamento vertical relativo aos pés |

A escala vem somente do perfil global. `validate` devolve erros; `footprints`, `alpha_bounds` e `sort_y` transformam com o mesmo perfil. Geometria inválida não gera objeto nem colisão fantasma. `world.add_visual_prop` valida antes de publicar o prop e suas bases. O renderer usa fonte/canvas/pivô declarados e não recupera um asset antigo como fallback.

O catálogo de integração é `ValeVisualPropCatalog`, em `assets/art/space_v1/manifest.json`. Ele referencia as fontes selecionadas de010, mantendo o estudo e seus hashes históricos intactos. A faixa frontal de16px da casa/oficina do estudo era rasa demais para uma construção fechada. O perfil de chão agora declara48px nativos de profundidade, mantendo a borda frontal. É uma projeção autoral de piso, não uma medida3D inferida pelo alpha. A revisão exige pressão norte/sul, contorno e passagem atrás a mais de52 unidades dos pés, sem entrar no interior pela parede.

`should_occlude` considera a ordem dos pés e a interseção visual da cabeça ao chão. Um corpo inteiramente no vão transparente de um arco não provoca fade; sobreposição com lintel/pilar pode provocar. Ao entrar num volume que esconde o herói, a opacidade cai imediatamente a0,28; ao sair, recupera gradualmente. Colisão continua na base, independentemente do alpha visual.

## Água compartilhada

`world.set_visual_terrain(renderer, water_query)` recebe callbacks de desenho e ocupação de água do mesmo terreno. Ambos são exigidos antes da publicação; configurar outra região remove os callbacks. `world.water_at(point)` é a consulta pontual comum ao lançamento e ao contato corporal. `touches_water` amostra o corpo, usando essa consulta. Não duplicar um polígono aproximado no teste para fazer a pesca passar.

O terreno010 usa as16 combinações Wang e uma máscara derivada dos pixels efetivamente pintados. Uma maioria3×3 fecha pequenos buracos de reflexo, com tolerância declarada de até1px nativo na margem. A classificação fica em cache. Pressionar a margem com corpo/diagonal/dash e lançar na água são provas diferentes; uma aproximação no vídeo não comprova contato.

## Minérios e reconstrução

**Adendo21/10/2026:** o [contrato de grade e interação](25_grade_e_interacao.md), solicitado posteriormente por Sammy, substitui a autoridade da face/volume estreito descrita nos parágrafos históricos abaixo. Minerais normais reservam footprint inteiro1×1/2×2; a célula vizinha é o alvo do efeito. Base de desenho/face/altura continuam metadados visuais. A mudança não converte telhados/copas/pilares em caixas sólidas e não aprova automaticamente arte grande ou sua geração.

`ResourceGeometry` define uma base poligonal para a rocha atual33×30, separada da face superior e do volume de cabeça. A base foi conferida contra alpha opaco; a altura da face12 é uma hipótese semântica explícita. A fonte legada de três lóbulos não recebeu aprovação artística. BL-012 deve rever/substituir o visual junto dos metadados; BL-011 deve usar contato real, sem esticar ferramenta para compensar distância.

Recursos vivos bloqueiam corpo/dash e entram na ordenação pelo apoio. O LOS da mineração ignora somente o próprio alvo; outros minérios continuam bloqueando. Esgotar minério libera navegação e incrementa `navigation_revision`, usado pelos caches de rota. O gerador já reserva um caminho às escadas: ele deve funcionar antes de minerar. Salas laterais podem exigir mineração; a prova de exploração precisa abrir essas passagens por contatos reais e depois alcançar todo o chão livre e os recursos restantes.

Geração de exteriores consulta somente chão/obstáculos fixos, preservando o percurso RNG antigo. Minério removido não pode deslocar IDs/posições/fases de recursos ou insetos ao reconstruir o mesmo dia. Chegadas legadas sobre uma nova base procuram chão seguro próximo; movimento normal continua contínuo, sem saltar contatos.

## Evidência e limites de produção

`tests/test_pixel_camera.gd`, `test_visual_prop_geometry.gd` e `test_visual_space_flow.gd` verificam contratos e integração por entrada, com fixtures declaradas e slots isolados. Capturas/filmes finais e seus hashes devem se referir à versão efetivamente revista. Comparação estática, teste de entrada e playtest humano não são intercambiáveis. Minérios, gestos/sockets e o kit de produção precisam de seus próprios metadados e revisões; o cenário global ainda não foi substituído por este perfil.
