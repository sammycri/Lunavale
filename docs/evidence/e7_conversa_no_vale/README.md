# Conversas na praça de Lunavale

A oferta de Célia no primeiro dia revelou dois problemas. O botão **Até logo** ficava parcialmente escondido abaixo da rolagem e o retrato exibia o corpo inteiro em miniatura. A reprise percorreu a abertura da distribuição até a praça em um perfil privado. As imagens do antes e do depois usam a mesma oferta, a mesma rota e o mesmo enquadramento.

## Composição em jogo

- A caixa junto à base tem acabamento próprio, um nome com cor do morador e menos escurecimento sobre a praça. O busto de Célia vem da vista frontal da sua própria arte, em resolução de origem. As falas de Bento continuam usando as poses animadas de seu retrato autoral.
- **Aceitar o pedido dos três nabos** e **Até logo** ficam visíveis juntos, fora da rolagem. O convite, os assuntos opcionais e o retrato cabem por inteiro na tela de 960 × 540. Com a fonte ampliada na tela de 640 × 360, o texto e os assuntos rolam e os dois botões continuam acessíveis.
- Uma fala curta abre com a ação principal em foco. Quando a fala excede a área disponível, o foco começa na leitura e permite rolar pelo direcional ou pelo teclado. O toque seleciona respostas e permite percorrer a área de leitura. Os atalhos de interação continuam definidos pelos controles do jogo.

## Capturas e medições

| Momento | 960 × 540 | 640 × 360 com fonte ampliada e área segura simulada |
| --- | --- | --- |
| Pedido de Célia | [Antes](antes/celia-960.png) · [Depois](depois/celia-960.png) | [Antes](antes/celia-640.png) · [Depois](depois/celia-640.png) |
| Primeira fala de Bento | [Antes](antes/bento-960.png) · [Depois](depois/bento-960.png) | [Antes](antes/bento-640.png) · [Depois](depois/bento-640.png) |
| Fala longa de Bento para verificar a rolagem | [Início](depois/fala-longa-960.png) · [Rolada](depois/fala-longa-rolada-960.png) | [Início](depois/fala-longa-640.png) · [Rolada](depois/fala-longa-rolada-640.png) |

Também estão disponíveis a [captura original do primeiro dia](dia01-original.png), o [registro da reprise anterior](antes/roteiro.json) e o [registro da revisão](depois/roteiro.json). A caixa da oferta em 960 × 540 passou de 348 para 278 px de altura lógica. A área de retrato foi de 58 × 72 para 102 × 118 px, com a despedida integralmente visível nas duas resoluções.

## Verificação jogada

O [roteiro da distribuição](../../../tests/test_e7_conversation.gd) saiu da abertura, encontrou o computador, chegou à praça, recusou a oferta sem levar itens e depois aceitou por toque. O teste verificou as oito sementes e o regador, abriu e avançou com Bento pelo controle, encerrou com B e rolou uma fala extensa com o direcional e Page Down. A fala extensa é uma amostra do roteiro de teste, com o retrato de Bento da distribuição.

O registro gráfico em Xvfb isolado soma 2.376 eventos de entrada. Também passaram os roteiros [de conversa e entrega](../../../tests/test_e2_village_dialogue.gd), [de abertura por toque](../../../tests/test_e2_touch_story.gd), [de controles e acessibilidade](../../../tests/test_e5_controls.gd) e [de falas da praça e do trabalho sob chuva](../../../tests/test_e3_exteriors.gd).

## O pedido dos três nabos exige uma escolha

Antes da correção, um clique duplo no centro de **Responder** abria a oferta e acionava **Aceitar** na mesma posição. A primeira tentativa de correção cobriu o mouse. O toque duplo ainda entregava o kit na tela compacta. A interface passou a tratar tanto os eventos de toque quanto os eventos de mouse que a Godot emite para o mesmo gesto.

A reprise gráfica usou o mouse em 960 × 540 e o toque com emulação em 640 × 360. Nos dois casos, o segundo acionamento do gesto manteve a oferta aberta com zero sementes. Foi possível escolher **Até logo**, reencontrar Célia e aceitar com um novo toque. A mochila recebeu oito sementes e o regador. Manter Enter pressionado ao abrir a oferta também preservou a decisão. Bento continuou respondendo ao controle e a fala longa pôde ser rolada. [Registro das duas resoluções](gestos-e-oferta.json)
