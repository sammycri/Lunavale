# BL-049 · Vistas de uso das ferramentas

O jogo normal e a prévia da expansão usam quatro vistas para enxada, semeadura, regador, picareta, vara e rede. O jogo escolhe a vista ao iniciar o gesto. A marcha e a corrida continuam com oito direções. Em uma ação diagonal, o personagem usa brevemente o quadro de locomoção registrado antes de assumir a postura cardinal. A célula escolhida, a linha de visão, o custo e o instante de contato vêm da intenção de uso original. [Validação final da picareta](../e5_bl049_pickaxe_matrix/README.md)

O grão e a água chegam ao canteiro escolhido. Em diagonais voltadas ao norte, o regador usa a pose norte para o bico ficar acima do destino. A boia mantém o ponto encontrado na água pela consulta de margem. A linha parte da ponta da vara na pose cardinal. [Prancha das três ações](integradas.png) · [Sequências em movimento](integradas.mp4)

## Primeira revisão de contato

A primeira revisão das três ferramentas encontrou os desvios detalhados abaixo. A enxada e a rede passaram primeiro pelas verificações de contato. A nova família da picareta foi integrada após a matriz gráfica dos quatro materiais e formatos. [Prancha das primeiras candidatas](em-revisao.png) · [Sequências em movimento](em-revisao.mp4)

| Ferramenta | Evidência com os pés fixos | Ajuste artístico necessário |
| --- | --- | --- |
| Enxada | Nas quatro diagonais, a melhor das duas vistas cardinais deixou a borda da lâmina entre 10,1 e 17,2 px da célula escolhida no quadro de contato. O cultivo aplicou o efeito na célula prevista em todos os gestos. | Preparar um apoio de braços e uma pose de contato que cheguem ao canteiro diagonal sem avançar os pés nem desacoplar as mãos do cabo. |
| Rede | Nas quatro diagonais, a melhor vista cardinal deixou o aro entre 12,5 e 18,5 px do inseto no instante da captura. Rotacionar a peça rígida até 30° ao redor da mão preservou a pega e ainda deixou o inseto fora da abertura. | Reprojetar o alcance do aro com o movimento moderado de cima para baixo. Conferir a largura da rede e a captura no inseto visível antes de publicar. |
| Picareta | Os 64 golpes na pedreira mantiveram mira, custo e efeito. A candidata deixou 36 contatos sem testemunho de aço contra a superfície. A família publicada deixou 12 no mesmo conjunto. O segundo cardinal possível não fechou nenhum contato diagonal. | Produzir poses de contato com punhos e ponta compatíveis com o minério da célula escolhida. Validar contorno, oclusão, faces 1×1 e 2×2, formatos retangulares e quatro materiais. |

Na picareta, os 36 casos da candidata incluem os 32 golpes diagonais e quatro golpes leste sobre cobre 2×2. Os 12 da família publicada se distribuem igualmente pelos casos SO 1×1, E 2×2 e NO 2×2. Em cada grupo, os quatro tiers tiveram o mesmo resultado. O controle leste 2×2 dentro da faixa aprovada voltou a registrar contato nos quatro tiers. A candidata retima apenas a apresentação para alinhar sua chave de impacto aos 140 ou 190 ms da intenção original.

| Material da picareta | Golpes | Candidata sem contato | Família publicada sem contato | Controle leste na faixa aprovada |
| --- | ---: | ---: | ---: | --- |
| Inicial | 16 | 9 | 3 | Passou |
| Cobre | 16 | 9 | 3 | Passou |
| Ferro | 16 | 9 | 3 | Passou |
| Lunar | 16 | 9 | 3 | Passou |

A sonda da rede também girou o braço ativo, a mão e o aro juntos em torno do ombro. O pivô foi marcado na sobreposição da manga com o tronco no quadro de 160 ms. Com os mesmos pés e a mesma escala, o alcance entrou no raio do inseto em NE pela pose norte com 39° e em SO pela pose sul com 28°. NO e SE ainda ficaram fora do aro nos dois cardinais. Trocar a ferramenta de mão durante a composição permitiu o contato geométrico em NO na pose norte com 3°. Esse arranjo exige um gesto próprio do braço oposto. O SE ainda deixou 8,3 px de vão pela melhor vista. [Quadros da rotação](rede-ombro.png) · [Resultados do ensaio](rede-ombro.json) · [Sonda de geometria](probe_rede_ombro.py)

## Piloto de alcance da enxada norte

Um piloto isolado reaproveitou a vista norte e deslocou punhos, cabo e lâmina juntos, com cotovelos articulados a partir dos ombros existentes. O quadro de 210 ms usa deslocamento de 14 pixels nativos. Para o noroeste, só o conjunto de braços e enxada muda de lado. Tronco, cabeça, bolsa e pés continuam na orientação norte.

O Godot confirmou a ponta dentro das duas células diagonais e capturou cinco quadros de cada gesto em tamanho nativo. A prova cobre a enxada inicial com os pés centrados na célula de origem. O piloto ainda precisa de validação de movimento contínuo e aproximações livres, comparação nas quatro variantes de metal e extensão ao sudeste e sudoeste. [Prancha do piloto](enxada_norte_piloto.png) · [Alteração candidata](enxada_norte_piloto.patch) · [Roteiro da bancada](enxada_norte_bancada.gd.txt)

O patch registra a primeira candidata sobre a projeção anterior à integração. Para reproduzir essa bancada histórica, indique a cópia daquela projeção com o patch aplicado em `LUNAVALE_E5_HOE_PROJECTION` e use em `LUNAVALE_E5_PERF_PROFILE` a mesma pasta vazia de `APPDATA`. Para validar a implementação atual, use o teste integrado da enxada descrito abaixo.

## Piloto de alcance da picareta norte

A bancada comparou duas vistas cardinais em 16 golpes preparados pelo fluxo de mira da expansão. Foram usadas as diagonais NE e NO, as rochas 1×1 e 2×2 e os quatro materiais de picareta. O golpe e a pegada do objeto permanecem nas mesmas células. A análise observa os pixels de aço e da face do minério no quadro de 140 ms. Na vista norte, o intervalo de correção das quatro posições foi de 13 a 16 pixels laterais e até 2 verticais. Os quatro materiais deram o mesmo deslocamento em cada posição testada.

A composição inicial da vista norte para NE acrescenta um antebraço que segura a picareta na projeção deslocada, com seis quadros renderizados para cada tamanho de rocha. A revisão contínua dos ombros, da recuperação, do lado NO e das posições livres ainda está aberta. O ensaio não substitui o reteste dos formatos retangulares nem o aceite das quatro vistas. [Prancha NE](picareta_norte_ne_piloto.png) · [Matriz dos quatro materiais](picareta_norte_matriz.txt) · [Roteiro da bancada](picareta_norte_bancada.gd.txt)

O teste de aproximação saiu do centro em oito ou 14 pixels. Dez das 16 posições testadas eram transitáveis. Quatro dessas posições ainda exigiram mais de 24 pixels de ajuste nas duas vistas cardinais, incluindo a borda oposta do cobre 2×2 em NE. A diferença exige tratar a projeção e a preparação do braço além do deslocamento medido no centro. [Aproximações e limites](picareta_norte_aproximacoes.txt)

A busca ampliada na vista norte encontrou contato visual ao deslocar a ferramenta 30 px para leste e 16 px para norte no cobre 2×2 em NE. Em NO, a pedra 1×1 exigiu 30 px para oeste e o cobre 2×2 exigiu 29 px para oeste e 14 px para norte. Na busca que combinou giro de até 42° e deslocamento de até 20 px, essas posições continuaram sem contato. Esses valores são medidas da composição diagnóstica. A pose precisa distribuir o alcance entre tronco, ombros e braços com os pés firmes. [Piloto de tronco sul](../e5_bl049_pickaxe_south/README.md#piloto-de-tronco-para-cobre-22-em-so)

A inclinação em torno do quadril alcançou a borda do cobre 2×2 distante em NE aos 140 ms. O raster mostra ombros desnivelados e uma pega que ainda exige novos recortes de mangas e punhos para completar o gesto. A pose ficou em bancada. [Prancha, medidas e roteiro](picareta_norte_quadril/README.md)

## Piloto da rede em quatro vistas

A bancada usa postura sul para SE e SO e postura norte para NE e NO, ambas com novo apoio de braço e punho. O aro desce para a abertura aos 160 ms e conserva os oito vértices lógicos de cada diagonal. No Bosque, as quatro diagonais passaram em corrida, captura viva no centro e na borda, oclusão sob a copa e recarga. As oito entradas foram exercitadas e as quatro cardinais de controle usaram as poses publicadas. Essas capturas documentam a candidata integrada à expansão. [Bancadas e comparação](rede_se/README.md)

## Enxada e rede na campanha expandida

A enxada calcula a vista pela célula escolhida e registra a projeção uma vez antes do gesto. O corpo usa a vista norte ou sul nas diagonais. A nova geometria mantém os pés fixos, os punhos apoiados e a lâmina dentro do canteiro selecionado aos 210 ms. A prova usou 112 interações pela entrada normal, cruzando quatro materiais e sete posições em cada diagonal. A célula e o custo também passaram no reteste com a família ativa. [Validação em campo](../../../tests/test_e5_hoe_projection.gd) · [Quadros das posições extremas](enxada_em_campo.png) · [Bancada sul](../e5_bl049_hoe_south/README.md)

A rede articula o braço a partir da vista norte ou sul e guarda a abertura lógica de cada aproximação. As oito entradas da corrida e 16 situações com insetos vivos passaram, incluindo borda, fora da abertura e copa. O reteste do renderer da campanha gerou 280 quadros idênticos aos da bancada, pixel por pixel. A prova inclui o instante da captura, energia, recarga e retorno à locomoção. [Clipes e roteiro no Bosque](rede_se/README.md)

## Validação

O ensaio da expansão começa no título e usa eventos reais do Godot para selecionar ferramentas e agir. São oito entradas para cada gesto de cultivo, oito capturas de insetos sobre a abertura de jogo, oito lançamentos em seco e oito em água, com conferência do ponto da boia e recibo único. As posições de teste são declaradas na abertura de cada caso. A rodada gráfica captura o render do jogo em um desktop privado, a 960×540, com recortes em tamanho nativo nas pranchas.

O regador também passou por teclado, controle e toque direto na célula. A corrida anterior ao gesto manteve a vista NE e forneceu o quadro inicial da transição. O caso de rede por toque no jogo base voltou a passar após posicionar o inseto de teste na abertura assinada no instante de contato. O ensaio base verificou 84 condições, produziu 180 eventos de toque e mouse e terminou com zero falhas. A cobertura de toque e controle desta etapa usa eventos sintéticos no computador. [Suíte da expansão](../../../tests/test_e5_cardinal_actions.gd) · [Suíte de toque](../../../tests/test_touch_input_flow.gd)

Para reproduzir o ensaio em uma sessão nova do PowerShell, use a pasta principal de Lunavale e informe o caminho da Godot. A opção de ambiente da mineração inclui a comparação dos quatro tiers.

```powershell
$godot = "C:\caminho\para\Godot_console.exe"
$profileRoot = Join-Path ([IO.Path]::GetTempPath()) ("lunavale-cardinal-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $profileRoot | Out-Null
$env:APPDATA = $profileRoot
$env:LUNAVALE_E5_TEST_APPDATA = $profileRoot
$env:LUNAVALE_E5_CARDINAL_MINING = "1"
& $godot --headless --path . --script tests/test_e5_cardinal_actions.gd -- --e3-preview --e5-playtest=campanha-a
```

As capturas usam a mesma suíte com `LUNAVALE_E5_CARDINAL_CAPTURE=1` em uma instância gráfica isolada. A suíte guarda os quadros na pasta `cardinal-frames` do perfil temporário.
