# BL-049 · Rede com quatro vistas de uso

## Apoio sul

O piloto usa cabeça, peito, pernas e apoio dos pés da vista sul. O novo braço ativo sai do ombro direito com cotovelo flexionado e mantém a mão no encaixe da rede. A mão de apoio fica junto ao corpo. O aro sobe antes da descida e percorre a coluna do alvo com um deslocamento lateral curto. A bancada compara a pose sul publicada, a pose sudeste publicada e o piloto. [Prancha comparativa](comparacao.png) · [Ciclo em câmera lenta](comparacao.mp4)

| Quadro | Centro nativo do aro |
| --- | --- |
| Preparo alto, 32 ms | (53, 20) |
| Descida, 65 ms | (54, 29) |
| Descida, 99 ms | (54, 45) |
| Aproximação, 132 ms | (53, 62) |
| Contato, 160 ms | (53, 78) |

A geometria usa uma única peça sul rígida em todo o ciclo. O eixo permanece preso ao punho, que fica em (47, 56) no impacto. O segmento do ombro à mão chega a 24,35 px nativos. A posição dos oito vértices do aro aos 160 ms coincide com a abertura lógica já assinada para SE. O teste sensível à linha de visão e à disponibilidade do inseto continua na família publicada. [Impacto de 160 ms](impacto.png) · [Bancada reutilizável](bancada.gd)

A revisão capturou 21 quadros a 60 Hz em uma instância gráfica privada do Godot 4.7.2, com um quadro extra no contato exato. Os ensaios geométricos verificaram descida monotônica desde 32 ms, a abertura sudeste no impacto, o registro da ferramenta na mão e o alvo aceito pela geometria publicada.

## Apoio norte

NE e NO usam cabeça, tronco, bolsa e apoio dos pés da vista norte. O aro norte publicado é mais largo que as duas aberturas diagonais. A candidata usa a peça rígida assinada em NE e reflete apenas o braço e a peça em NO. O registro de 2 px do corpo norte em Y restaura o alinhamento com o alvo no plano do mundo.

O preparo chega ao ponto mais alto aos 65 ms. A partir daí o aro desce de Y=5 para Y=33 até os 160 ms, incluindo o registro do corpo. Os centros finais no quadro são (59, 33) em NE e (5, 33) em NO. O maior alcance do ombro até a mão na descida foi 20,04 px nativos. Os oito vértices coincidiram com cada abertura assinada, mantendo escala e pés. A revisão comparou as duas poses publicadas e a candidata em 21 quadros a 60 Hz, com um quadro adicional aos 160 ms. [Prancha norte](norte.png) · [Ciclos norte em câmera lenta](norte.mp4)

## Prova no Bosque

A bancada passou pela tela de título, abriu uma partida com progresso temporário e usou a cena da expansão no Bosque. O apoio sul também foi avaliado em SO, espelhando braço e rede ao redor do pivô, com rosto e bolsa na vista sul. Os oito vértices da candidata SO coincidiram com sua abertura de captura. Os apoios norte e sul seguem isolados do catálogo do jogo. [Prancha sul no Bosque](mapa.png) · [Ciclos sul no Bosque](mapa.mp4)

- **Corrida e volta ao movimento.** As oito entradas pelo teclado passaram com Espaço pressionado durante a corrida. As quatro diagonais conservaram o quadro de corrida antes de assumir a postura norte ou sul. As quatro entradas cardinais reproduziram a pose publicada. Os pés ficaram no ponto de empunhar durante o golpe. O reteste sem janela confirmou a retomada imediata da corrida em cada direção após a recuperação.
- **Centro e borda.** Em cada diagonal, a rede capturou um inseto vivo no centro e a 2,8 px da extremidade do aro. A abertura aceita até 3 px de margem. A 3,2 px o golpe saiu vazio. O relógio lógico continua com contato aos 160 ms, cruzados na décima atualização a 60 Hz.
- **Oclusão.** A captura nativa sob a copa passou nas quatro diagonais. A copa reduziu sua opacidade pela regra da cena, com o piloto desenhado no mesmo plano de ordenação que o herói.
- **Energia e recarga.** Capturar consumiu três pontos uma única vez. O golpe vazio preservou energia. Pressões durante o gesto e durante o intervalo entre o fim da animação e o fim da recarga ficaram bloqueadas. Um novo gesto foi aceito depois da recarga e a captura anterior permaneceu única.

A corrida e a captura foram observadas em casos distintos. Correr perto dos insetos continua acionando o susto do jogo. Os casos de captura usaram insetos gerados pela partida, com movimento original e sem reposicionar os insetos. A posição inicial do jogador foi calculada para cada amostra de centro, borda, exterior ou copa.

A rodada final passou sem janela e com render gráfico. Foram 16 situações de captura viva e 280 quadros de comparação no desktop privado. [Prancha norte no Bosque](mapa_norte.png) · [Ciclos norte no Bosque](mapa_norte.mp4) · [Registro das quatro diagonais](mapa_validacao.txt)

Para abrir a verificação geométrica, passe o script à Godot na pasta principal do jogo.

```powershell
& $godot --headless --path . --script docs/evidence/e5_bl049_cardinal/rede_se/bancada.gd
& $godot --headless --path . --script docs/evidence/e5_bl049_cardinal/rede_se/bancada.gd -- --rede-norte
```

Para repetir a prova no mapa, execute a segunda bancada com uma pasta temporária exclusiva usada em `APPDATA` e `LUNAVALE_E5_PERF_PROFILE`.

```powershell
$profileRoot = Join-Path ([IO.Path]::GetTempPath()) ("lunavale-rede-mapa-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $profileRoot | Out-Null
$env:APPDATA = $profileRoot
$env:LUNAVALE_E5_PERF_PROFILE = $profileRoot
& $godot --headless --path . --script docs/evidence/e5_bl049_cardinal/rede_se/mapa.gd
```

O desktop privado usa as mesmas bancadas. A geométrica grava os PNGs em `rede-se` ou `rede-norte` e a do Bosque grava em `rede-mapa`. [Composição compartilhada](pose.gd) · [Bancada de mapa](mapa.gd) · [Cena isolada](mapa_campanha.gd)

## Repetição na campanha

O teste do Bosque aceita `LUNAVALE_E5_NET_INTEGRATED=1` para executar a cena da campanha e seu renderer atual. A repetição do dia 24/11 comparou 280 capturas com a bancada e confirmou igualdade pixel a pixel. O método conserva as 16 situações de captura e as oito entradas da corrida. A variante aprovada está ativa na prévia da expansão.
