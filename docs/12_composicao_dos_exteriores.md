# Composição dos exteriores

Esta revisão altera a geografia visual dos sete mapas sem trocar a campanha, os endereços dos moradores, a horta ou os pontos de travessia. `scripts/outdoor_layouts.gd` contém as rotas, clareiras, paletas, conjuntos de árvores, canteiros e zonas de coleta de cada lugar. `world.gd` transforma esses dados em terreno e colisão.

## Decisões de composição

| Lugar | Organização |
|---|---|
| Fazenda | Casa como centro doméstico, pomar a oeste, horta ao sul, pátio de criação a leste. Uma entrada chega da vila e os ramais atendem aos serviços. |
| Lunavale | Praça compartilhada com poço, quadro e mesa; ruas conectam as três frentes de serviço e as quatro saídas. |
| Bosque | Trilha sinuosa passa pelo arco antigo; clareiras menores atendem Lia e Sol. Árvores formam conjuntos, com espaço livre para exploração. |
| Lago | Caminho de chegada liga as casas, a praia e o cais; ramal de pedra chega ao santuário. A água possui uma margem recortada. |
| Brejo | Passarela de tábuas organiza o caminho até a Casa das Marés; um ramal chega ao remanso. Rony ocupa uma clareira junto da passagem. |
| Pedra Clara | Piso mineral, área de trabalho e rota de acesso às duas entradas subterrâneas; o santuário fica num desvio próprio. |
| Verdelume | Viveiro, casas em árvores e nascente ligados por uma trilha assimétrica; pequenos canteiros identificam o trabalho com mudas. |

Os cruzamentos são unidos por operações de polígonos antes do desenho. Isso evita contornos, tampas e sobreposições de vários caminhos no mesmo encontro. As frentes da oficina, loja de sementes e casa de Dora usam três volumes distintos; casas do lago e brejo combinam os módulos existentes de telhas azuis e vermelhas. Ramais da vila são 22% mais estreitos. Jardins domésticos e trechos de cerca explicam o uso do terreno junto das casas. A caixa de vendas, o quadro e a mesa têm contato físico e entram no mesmo desenho por profundidade dos demais objetos. A textura do solo tem contraste reduzido, as flores aparecem em pequenos canteiros e os recursos renováveis ficam em áreas de coleta fora da passagem principal. As árvores usam uma proporção próxima à imagem de origem e um vocabulário de escala consistente.

A água desenhada e a água física usam o mesmo polígono. O cais continua com uma área de suporte própria, sem permitir pisar nas margens transparentes da textura. Troncos, bases, pilares, profundidade e transições automáticas conservam o contrato da revisão anterior.

## Verificação

- `tests/test_world_geometry.gd`: **872 verificações aprovadas**, incluindo todos os moradores, marcadores, recursos, insetos, saídas, pilares, contato das bases e cais.
- `tests/test_outdoor_layouts.gd`: **246 verificações aprovadas**. Percorre as linhas centrais dos caminhos para detectar uma estrada desenhada através de uma casa ou tronco, verifica acesso dos NPCs, coleta fora da rua e contato da água.
- `tests/test_campaign.gd`: campanha completa **18/18**, **1.034 ações**, **20,5 minutos simulados**, com save isolado e sem injetar recursos ou flags de progresso.
- `tests/render_outdoors.gd`: sete imagens produzidas pelo renderizador real da Godot (OpenGL, RTX 3060 Ti), inspecionadas em `test-results/outdoors/`. O roteiro é uma revisão de terreno/props; a captura final do controlador também é necessária para julgar câmera, oclusão e animação juntos.

## Limites atuais

Esta revisão organiza e harmoniza o acervo existente. Ela não produz sete conjuntos arquitetônicos novos: a mesma casa modular ainda aparece em lugares diferentes. Os materiais misturam sprites de diferentes resoluções originais, e água/solo são superfícies estáticas. Portanto, aprovação de geometria e da campanha não significa que o acabamento visual já atingiu o alvo final. A próxima produção de cenários deve substituir fachadas e detalhes por um tileset com densidade de pixel única, mantendo estes layouts e seus testes de passagem.

Nenhum executável foi exportado e nenhum save do jogador foi utilizado pelos testes.

## Revisão de materiais e mobiliário

Os caixotes agora usam o sprite original `industrial_rooftop/crate.png` do acervo de Miaupocalipse. O quadro de avisos e a mesa receberam imagens dedicadas pelo ImageGen integrado, com a casa existente como referência de madeira/contorno; os retângulos desenhados anteriormente foram removidos. `scripts/outdoor_materials.gd` recorta apenas margens transparentes com AtlasTexture e ancora cada objeto nos mesmos pés, preservando ordenação e colisão. Os seis PNGs originais de `assets/art/outdoor_v3/` permanecem byte a byte iguais às fontes; origens, hashes e prompts completos acompanham os arquivos.

As ruas e pátios de pedra utilizam o material repetível quente de Amber Ruins, com lajes de aproximadamente 24 unidades. Terra e pedra agora têm texturas próprias, bordas de quatro unidades e transição irregular de terra para grama. A praça central e o pátio da casa foram reduzidos e arredondados no layout, mantendo os caminhos e todos os pontos de interação. Os jardins domésticos usam `crops.png`, substituindo folhas quadradas e bordas vetoriais.

O ponto de galinheiro passa a mostrar o galinheiro original de Whisker Farm, em vez de uma estufa, com posição, escala de canvas e footprint preservados. O computador da infância recebeu um CRT bege, teclado e bancada originais pelo ImageGen integrado, junto da casa em (674,440). O marcador existente (672,460) permanece acessível. A colisão ocupa somente os últimos 11 pontos da base; o jogador pode passar atrás do monitor e da bancada. O terminal futurista com emblema de outro jogo foi rejeitado.

Comparação reproduzível: capturas anteriores `test-results/outdoors_before_surface_review/farm.png` e `town.png`; novas `test-results/outdoors/farm.png` e `town.png`. Foram recapturados os sete mapas pelo renderizador GPU e repetidos os testes afetados: 874 verificações de geometria e 250 de layout aprovadas (incluindo quatro verificações do computador). Esta rodada não muda missões, marcadores, posições dos NPCs, cultivo ou regras de movimentação.
