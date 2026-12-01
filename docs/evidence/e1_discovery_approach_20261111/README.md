# Visibilidade do caminho da Mina da Aurora

BL-009.03 continua em revisão. Sammy confirmou entrada e observou o interior. A sessão começou junto à mina e não há informação sobre caminho, slot ou retorno. O [lançador de descoberta](../../../tools/play.ps1) abre o título normal no [slot isolado persistente](../../../tests/playtest_discovery.gd). Uma nova história parte da fazenda. Uma sessão continuada pode começar perto da entrada dependendo do progresso daquele slot.

## Falha reproduzível na apresentação

Na [captura arquivada da entrada fechada](../e0_mine_locked.png), o telhado e a fachada em primeiro plano cobrem a parte da placa que nomeia a Mina. Restam “siga os trilhos ↑” e duas entradas de silhueta semelhante. Os trilhos da Aurora aparecem apenas na boca. A [captura da saída norte de Lunavale](../e0_town_sign.png) mostra que o destino existe na placa de borda. As imagens registram os pontos fotografados, e não o que uma pessoa leu durante a caminhada.

O [layout de Pedra Clara](../../../scripts/outdoor_layouts.gd) abre um ramal para leste antes do último trecho norte da Aurora. A placa parcialmente encoberta vem de [Main](../../../scripts/main.gd), que a desenha antes dos props ordenados. Em [DungeonLandmarks](../../../scripts/dungeon_landmarks.gd), os trilhos da boca terminam em Y290. A propriedade da entrada, os volumes, o cadeado de Rony e o ponto de retorno continuam em [World](../../../scripts/world.gd).

## Candidata privada

A [mudança para o Main normal](wayfinding01.patch.txt) prolonga os trilhos da Aurora pela parte final do caminho pavimentado. A placa vai de `(1164,338)` ao acostamento sul `(1282,391)`, com “Mina da Aurora ↖” indicando a boca à esquerda. O primeiro sinal em Pedra Clara, o trilho curto na boca e a abordagem do Abismo são preservados. Os trilhos novos entram antes dos props e do herói. A candidata não muda piso, colisão, entrada ou saída, condições de acesso, salvamento ou tempo de transição.

A [preparação](prepare_wayfinding01.py) confrontou os 12 pontos centrais com o caminho de 68 px. A maior distância do eixo do trilho ao da pavimentação é 9,33 px. A meia largura dos dormentes e a margem de traço somam 22 px, deixando o desenho dentro do limite de 34 px nas amostras. O método preserva a terminação de linha de cada fonte, verifica a âncora da entrada e recusa um bloco de Main divergente. `git apply --check --cached` passou para o patch normal e `git apply --check` passou para a [variante sobre a espada](wayfinding_sword01.patch.txt) durante o ensaio da versão correspondente. Na [comparação nativa](fork_native_comparison01.png), a placa mudou para fora da fachada, o nome ficou legível na bifurcação e o trilho continuou para a entrada à esquerda. As duas execuções preservaram a mesma trilha de 7.174 eventos e as mesmas posições nas sete capturas de cada versão. Passaram 41 verificações por versão, com Rony, travessia e retorno. A candidata foi carregada em uma cena privada e o jogo normal continua com a placa anterior. [Recibo](native_approach01.json) · [Originais](native_approach01.zip)

Em outro baseline de Main, gerar a partir dos bytes correspondentes por `python -B docs/evidence/e1_discovery_approach_20261111/prepare_wayfinding01.py --main CAMINHO_DO_MAIN --output CAMINHO_NOVO.txt`. Aplicar somente durante ensaio isolado com restauração de Main e DungeonLandmarks. O patch não pertence ao lote assinado da espada.

## Prova no jogo

Usar `scenes/main.tscn`, viewport lógico 960×540, uma história no slot temporário e `real_input_driver.gd`. Em uma execução base e outra candidata, caminhar pelos mesmos pontos de Pedra Clara e registrar quadros com câmera real e posição efetiva. Usar a posição de chegada real na vila, o ramal perto de `(1040,434)`, a curva `(1120,402)` e a frente dos trilhos `(1184,315)`. Repetir o enquadramento fechado no volume da entrada, usando o caminho do [teste de travessia](../../../tests/test_dungeon_access_flow.gd). Conferir se o nome aparece inteiro antes da escolha entre ramais, se a continuação dos trilhos aponta para a boca correta e se nenhuma placa ou travessa encobre a silhueta do herói.

O caminho automático deve continuar comunicando Rony ao tentar entrar sem permissão, atravessar a boca aberta sem pressionar E, manter o herói no primeiro piso até cruzar a saída e restaurar o controle na superfície. O teste de travessia já executa esses eventos por entrada real e protege o save. Se o primeiro acesso do ensaio for um atalho para observar os quadros, rotular essa escolha de fixture. Comparar GPU em foco, sem cortes de câmera, com o HUD normal. Um quadro aprovado verifica legibilidade no enquadramento observado. O percurso por automação verifica travessia.

## Observação humana

Quem prepara a sessão oferece o título no slot isolado com **Nova história**. A instrução da pessoa observada é “Encontre a mina e volte à superfície. Use as pistas do jogo como usaria normalmente.” Registrar onde procurou, qual indicação reconheceu, como interpretou qualquer bloqueio, como atravessou e como encontrou a saída. Anotar se precisou de ajuda ou se parou. Guardar identificação da versão, a opção escolhida no título e o relato, sem pedir explicações que revelem a rota durante o teste. A pessoa pode consultar diário, mapa, diálogo e placas do jogo. A preparação desse roteiro e a candidata não encerram o cartão.

## Cena normal com a espada ativa

O [ensaio reversível](rehearse_wayfinding_normal01.py) aplicou a mudança nos dois arquivos da cena normal, com o seletor da espada ativo. Jogo atual e candidata passaram 41 verificações cada e registraram os mesmos 7.174 eventos e posições nas sete capturas. A [prancha da bifurcação](fork_native_sword01.png) mostra a placa por inteiro e os trilhos até a boca. O [recibo](native_approach_sword01.json) e os [originais](native_approach_sword01.zip) registram os hashes e a restauração. O teste de 84 suítes usa o [novo plano](../e1_discovery_next_gate/run_wayfinding84_candidate01.py).

A [publicação local](../e1_discovery_next_gate/local_wayfinding_release01.json) passou as 84 suítes, importou no projeto normal e repetiu a travessia após a instalação. A [observação humana](#observação-humana) continua pendente.
