# Matriz em movimento da picareta · BL-049

O teste Godot abre Nova história pelo teclado e executa golpes por movimento e clique reais. Usa a cena normal ou a expansão, prepara os quatro tiers na mesma posição da mochila e repõe o HP da rocha entre casos. O movimento final até a posição de ataque, a seleção da célula, o relógio de impacto, o golpe, o retorno e a nova caminhada passam pelo fluxo do jogo. [Código do teste](../../../tests/test_e5_pickaxe_matrix.gd)

A matriz percorre 160 posições e materiais. Cada configuração usa todas as células externas imediatas da reserva, com o quadrado de rocha mais próximo como alvo. São oito acessos em 1×1, dez em cada retângulo e doze em 2×2, executados com picareta inicial, de cobre, de ferro e lunar. O ensaio complementar percorre 64 diagonais com os pés próximo ao limite oposto da célula de origem. O relatório JSON registra a posição final dos pés, o material, a entrada em oito direções, a vista cardinal esperada e as fontes de corpo usadas pelo renderer.

| Formato | Fonte da rocha | Cobertura |
| --- | --- | --- |
| 1×1 | Pedra da pedreira com vínculo publicado | 32 perímetro + 16 diagonais distantes |
| 2×1 | Fonte original de pedra 2×1 compilada no catálogo temporário da revisão | 40 perímetro + 16 diagonais distantes |
| 1×2 | Fonte original de pedra 1×2 compilada no catálogo temporário da revisão | 40 perímetro + 16 diagonais distantes |
| 2×2 | Cobre da pedreira com vínculo publicado | 48 perímetro + 16 diagonais distantes |

Para os retângulos, a bancada usa as mesmas fontes de pedra da E1 e instala o observador da fonte durante o lote. O gesto e a aplicação do dano passam pelo Main. As artes retangulares ficam nessa configuração temporária do teste. Os quatro materiais da matriz são os da picareta. [Fontes de pedra verificadas na E1](../e1_generated_rectangles_20261111/README.md)

O oráculo usa os pixels de metal e rocha, exclui as áreas declaradas como sombra, considera a oclusão pelo corpo e restringe o ponto à célula escolhida. Aresta e sobreposição contam como contato e a coincidência apenas por um vértice é anotada no diagnóstico. O efeito mecânico mantém os 140 ou 190 ms da direção lógica, debita quatro pontos de energia uma vez e respeita a força do material. A captura grava 42 quadros consecutivos a 60 Hz em cada ciclo. A adequação do encaixe da mão e do braço e a leitura do gesto são avaliadas nos quadros e em movimento.

## Execuções de 24/11/2026

| Cena e condição | Mecânica | Vista cardinal esperada | Contato por aresta ou sobreposição |
| --- | ---: | ---: | ---: |
| Base anterior, perímetro | 160/160 | 96/160 | 108/160 |
| Candidata, perímetro no jogo normal com GPU | 160/160 | 160/160 | 160/160 |
| Candidata, diagonais distantes no jogo normal com GPU | 64/64 | 64/64 | 64/64 |

As duas execuções gráficas desta candidata intermediária usaram a Godot 4.7.2, OpenGL de compatibilidade e RTX 3060 Ti em um desktop isolado. Resolveram os atlas pelo mesmo caminho do jogo e gravaram 9.408 quadros em todo o ciclo. O resultado mecânico e óptico cumpre a matriz. A leitura artística dos extremos sul exige atenção à inclinação e à silhueta dos braços. As capturas são anteriores ao último ajuste de oclusão no norte. [Recibo de execução](capturas.json) · [Prancha das diagonais distantes](impactos-distantes.png) · [Perímetro em movimento](perimetro-em-movimento.mp4) · [Diagonais distantes em movimento](diagonais-em-movimento.mp4)

Após o ajuste de oclusão, cinco sondas GPU confirmaram a ponta visível nos golpes norte diretos e o contato nas aproximações diagonais. A ampliação do noroeste distante revelou linhas do chão atravessando o torso. A leitura independente do atlas confirmou linhas internas inteiras de alpha zero em 60 de 75 quadros do corpo. Essa candidata ficou em revisão artística. [Ampliação do noroeste no impacto](noroeste-impacto-6x.png)

## Candidata final antes da publicação

A composição final preencheu todas as linhas internas do corpo norte e adicionou contrapeso à passada sul. A comparação reproduziu o mesmo golpe noroeste 2×2, com a roupa contínua no quadro de impacto. No sul distante, a perna traseira se dobra para contrabalançar o alcance e a empunhadura permanece legível durante o retorno. [Torso noroeste antes e depois](noroeste-torso-antes-depois.png) · [Revisão em movimento a 1×](revisao-final-1x.mp4)

Os dois lotes finais rodaram na cena normal com GPU e a seleção candidata isolada. Os 160 golpes do perímetro e os 64 golpes diagonais distantes passaram em direção cardinal esperada, contato por aresta ou sobreposição, célula, dano, energia e recuperação. Os 9.408 quadros dos quatro materiais e formatos foram gravados sem erros de carregamento, pose ou descarte. As versões do atlas norte e do script sul coincidiram nas duas execuções e permaneceram estáveis do início ao fim. [Recibo final](capturas-finais.json) · [Prancha de impacto](impactos-distantes-finais.png) · [Perímetro completo](perimetro-final.mp4) · [Aproximações distantes](diagonais-finais.mp4)

## Reteste após ativação local

Os mesmos 224 casos passaram na cena normal com a política padrão ligada, em dois perfis de execução inéditos. As rodadas da publicação confirmaram o percurso mecânico, a vista esperada e o contato direto com as fontes definitivas. Os registros da engine terminaram sem erros. [Recibo da seleção padrão](publicacao-normal.json)

## Reproduzir

Na pasta principal, aponte `$godot` para o executável console da engine.

~~~powershell
$env:APPDATA = Join-Path $env:TEMP ("lunavale-e5-pickaxe-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $env:APPDATA | Out-Null
$env:LUNAVALE_E5_TEST_APPDATA = $env:APPDATA
$env:LUNAVALE_E5_PICKAXE_ROUTE = 'normal'
$env:LUNAVALE_E5_PICKAXE_MODE = 'candidate'
$env:LUNAVALE_E5_PICKAXE_APPROACHES = 'perimeter'
& $godot --headless --path . --script res://tests/test_e5_pickaxe_matrix.gd -- --e3-preview --e5-playtest=campanha-a
~~~

Use um diretório temporário novo a cada execução. A rota `expansion` usa o fluxo da prévia. O modo `candidate` ativa a revisão dentro do processo. Use `release` para testar a seleção padrão após a publicação local e `baseline` para registrar uma versão anterior à promoção. Use `diagonal-limit` para o lote de aproximações distantes. Para capturas, inicie a mesma cena em modo gráfico com `LUNAVALE_E5_PICKAXE_CAPTURE=1`. A pasta `pickaxe-matrix-*` no perfil temporário recebe `matrix.json` e os recortes PNG.

No modo `candidate`, `LUNAVALE_E5_PICKAXE_PROBE` aceita uma lista de identificadores `case` do recibo, separados por vírgula. Esse diagnóstico curto tem pasta própria e serve para comparar uma pose durante a produção.
