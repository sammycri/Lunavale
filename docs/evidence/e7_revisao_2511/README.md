# Segunda revisão dos refinamentos da E7

25/11/2026 · Godot 4.7.2 Compatibility · Windows com RTX 3060 Ti nas capturas.

## Bosque dos sussurros e Verdelume

O Bosque tem grupos de pinheiros e árvores de copa larga junto às trilhas, com sub-bosque, sombra e folhas no chão. A figueira continua sendo o marco da clareira. Em Verdelume, a vegetação se concentra ao redor dos espaços de cultivo e das passagens. A fazenda, o lago e o brejo receberam grupos menores, sem cobrir o pomar, as margens ou as passarelas. A composição usa a relação entre massas de copas, trilha e clareira observada nos mapas de Stardew Valley. [Galeria oficial](https://www.stardewvalley.net/media/) · [Bosque Secreto](https://wiki.stardewvalley.net/File:SecretWoods.png)

| Área | Árvores manejáveis | Copas com vizinha até 109 unidades | Capturas |
| --- | ---: | ---: | --- |
| Bosque | 67 | 63 | [Entrada norte](bosque-norte.png) · [Trilha](bosque-trilha.png) · [Clareira](bosque-figueira.png) · [Brejo](bosque-beira-leste.png) |
| Verdelume | 64 | 59 | [Viveiro e caminhos](verdelume.png) |

O roteiro andou da trilha norte, por baixo do arco, até a figueira e atravessou a saída para o Brejo Manso. A auditoria também conferiu as saídas oeste e norte, aproximações dos moradores e caminhos em Verdelume. As copas mantêm colisão só na base. Os IDs e as posições das árvores persistiram nos dias 1, 4, 9 e 55. Ao derrubar uma árvore, a sombra correspondente sai do piso junto com a liberação da base. [Roteiro](../../../tests/test_e7_forest_layout.gd)

As três artes novas partiram da ImageGen integrada com referências autorais de Lunavale. Os arquivos de geometria registram prompts, âncoras e hashes. A importação e a auditoria do inventário de exportação encontraram as três imagens e os respectivos arquivos de geometria. [Copa larga](../../../assets/art/e7_woodland/canopy_oak.geometry.json) · [Pinheiro](../../../assets/art/e7_woodland/spruce.geometry.json) · [Sub-bosque](../../../assets/art/e7_woodland/understory.geometry.json)

## Retestes dos refinamentos

| Cartão | Cobertura nesta revisão |
| --- | --- |
| BL-060 · Bordas | 32 travessias automáticas, 32 cantos, 16 testes em interiores e minas e 14.281 verificações de câmera, recortes e pesca. A montagem do terreno e dos prolongamentos usa o mesmo mapa de tiles e passou 24.778 verificações. [Antes e depois](../e7_viewport_edges/README.md) |
| BL-061 · Natureza | Cinco capturas em janela real, caminhos conectados e bases sólidas limitadas aos troncos. [Roteiro e perfis](../../../tests/test_e7_forest_layout.gd) |
| BL-062 · Árvores | Corte, coleta única, solo livre, plantio, crescimento, retomada e fuga quando a árvore cai. [Roteiro e resultados](../e7_woodland/README.md) |
| BL-063 · Fauna | 224 dias, 277 pontos de apoio nos cinco perfis de casca e sequências em árvore nova e anterior, com lebre e pato em seus habitats. As janelas ocuparam entre 1,27% e 2,22% do tempo jogável por região. [Animações e rastros](../e7_woodland/README.md#revisão-da-fauna-em-25112026) |
| BL-064 · Combate | 223 verificações dos dois inimigos e Save5. O percurso do Abismo cobriu quatro pisos, três biomas, o guardião e a renovação explícita. [Combate](../e7_abyss_species/README.md) |
| BL-065 e BL-066 · Casas | Auditoria repetida para 29 interiores, 24 moradores e 5.712 destinos. Os percursos de reforma e decoração da Fazenda e da Casa das Marés voltaram a passar. [Fachadas e interiores](../e7_bl065_066_casas/README.md) |
| BL-067 · História | A sonda conferiu os marcos anteriores e posteriores à apresentação de Clóvis, o altar, o arco e a entrada do Abismo. [Sonda](../../../tests/test_e7_world_presentation.gd) |
| BL-068 · Clima | Calendário e reações do cenário passaram com 309 verificações headless, 327 gráficas e 49 de áudio. [Chuva no Bosque](chuva-bosque-2.png) · [Neve no Bosque](neve-bosque-2.png) · [Vento em Verdelume](vento-verdelume-2.png) · [Chuva no Lago](chuva-lago-2.png) · [Neve na Fazenda](neve-fazenda-2.png) · [Vento no Brejo](vento-brejo-2.png) |
| BL-069 · Mochila | Painel único validado com teclado, mouse, controle e toque, três tamanhos de janela, área segura simulada e Save5. [Capturas e comprovantes](../e7_bl069_mochila/README.md) |

## Desempenho em movimento

A bancada nativa mediu 56 visitas em sete áreas, com 6.720 intervalos de quadro durante 62 segundos. Em cada área ela andou a partir dos mesmos pontos, inclusive no Bosque e em Verdelume sob chuva. Cada floresta teve 960 amostras, todas abaixo de 16,67 ms. O pior percentil 95 de uma visita foi de 10,45 ms no Bosque e 9,23 ms em Verdelume. A parte síncrona da primeira entrada mediu 69,16 ms no Bosque e 32,10 ms em Verdelume. A Aurora registrou o único intervalo acima de 16,67 ms. A medição usou cliente de 1920 × 1061 com viewport de 977 × 540. [Medições](desempenho.json) · [Roteiro](../../../tests/benchmark_e5_preview.gd)

## Campanha

O roteiro começou no título, por **Nova história**, restaurou Clóvis e o Núcleo e entrou no Abismo depois de registrar os 18 capítulos. Foram 63.128 quadros de simulação e 60.602 eventos de entrada. As demais sessões usaram perfis descartáveis. A prévia abre com `./tools/play.ps1 -E3Preview` na pasta principal. [Registro das execuções](validacao.txt)

O parecer artístico, as sessões humanas e os testes em Mac, Android físico e iPhone permanecem na rodada final. [Backlog da E7](../../21_backlog_producao.md#e7-revisão-final-e-escopo-condicionado)
