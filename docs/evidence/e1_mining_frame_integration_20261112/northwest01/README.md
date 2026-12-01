# Noroeste do cobre autoral 2×2

As duas posições de `diagnosis01` foram comparadas nas quatro picaretas com a arte anterior e a autoral. O recorte `-1,-1` já assinado em K1, K2 e K3 foi combinado com a rampa da própria vista, de 100 a 140 ms, com sustentação até 180 e retorno até 246 ms. Com a correção, a posição com folga produz contato por vértice em (980, 401), dentro da célula (30, 12). O recorte mantém os pés e as duas distâncias de pegada. A posição (1003,534, 427,7765) que já encosta mantém o plano original e a marca.

As 97 admissões do scanner W03 reproduziram os pontos e a visibilidade nativos. O mesmo conjunto medido com a arte autoral tem 17 folgas, frente a três na arte anterior. Em oito admissões de cada arte, a primeira marca global ficava fora da célula selecionada e outra marca válida existia nela. [Varredura](scanner_all01.json)

A faixa W03 −7 deve ser tratada à parte. Os deslocamentos mínimos assinados no eixo X para seus três vãos são +1, +3 e +4, com marca na célula (29, 12). A referência interna da ponta continua em (28, 12). A rampa comum acrescenta contato prematuro em K1 no último ponto, e a composição de 2× mostra a massa à direita do herói enquanto a projeção avança à esquerda. O ajuste autoral desta proposta não altera essa faixa.

O [patch privado](northwest_authored_follow01.patch.txt) passou por `git apply --check` no leitor histórico. O ajuste só atua sobre o cobre autoral 2×2 assinado com plano base zero. A bancada chama `choose_northwest_authored_follow(geometry, admission.cell, _mining_frame_contact, resolver)` no ramo admitido da vista `up_left`. A decisão verifica a célula capturada antes e depois da translação. [Medições focais](report01.json) · [Prévia 2×](noroeste_foco_2x.png)

## Ensaio no Godot

Os 20 casos passaram, com 3.070 verificações e 1.760 eventos de teclado. Em cada processo, uma história privada criou o piso procedural de semente 82424. O teclado caminhou até uma das duas posturas registradas, selecionou a picareta e bateu no cobre 2×2 `ore:1:1:false:1`. Os níveis superiores foram equipados pela transação normal de melhoria. [Laudo](matrix01_report01.json) · [Registros e fontes ensaiadas](matrix01_records01.zip)

| Contorno | Postura | Resultado nos quatro níveis |
| --- | --- | --- |
| Autoral | Já toca | Plano zero e marca em (980, 401) |
| Autoral | Com folga | Translação (−1, −1) e marca em (980, 401) |
| Anterior | Já toca | Plano zero e marca em (980,5; 401,5) |
| Anterior | Com folga no contorno autoral | Plano zero e marca em (981,5; 402,5) |
| Autoral com escolha desligada | Com folga | Plano zero e nenhuma marca |

A célula selecionada permaneceu (30, 12). Cada golpe consumiu quatro de energia e fez uma chamada de trabalho a 150 ms, inclusive na contraprova sem marca. As quatro fases preparadas foram verificadas. O ciclo de pausar e continuar preservou o resultado e cancelou o golpe pendente sem débito adicional. O ensaio foi executado sem janela e usou as posições registradas com quatro casas decimais. A varredura contínua e W03 permanecem no escopo da prova separada.

O [pacote](matrix01_records01.zip) conserva a cópia exata do leitor, do controlador e dos testes ensaiados. O leitor-base foi `ae7a0921d95775ddf9ff59d4930aa9c7d573c316b62ac42a0936acdd79eab923`. O leitor privado resultante foi `6307afbf390f897c347f1135779c6242d721c47f02419ac49260f60233ed9692`. A publicação normal permaneceu desativada no ensaio.

O [ensaio conjunto](../bundle01/follow02/native03/receipt01.json) integrou o ajuste com oeste e sul. Os três níveis melhorados passaram a tocar no cobre autoral na rota com folga. A inicial manteve a pose no ponto que já encostava. A [revisão gráfica](../bundle01/follow02/native03/oeste_noroeste_2x.png) cobre a inicial e a lunar nas rotas arquivadas.
