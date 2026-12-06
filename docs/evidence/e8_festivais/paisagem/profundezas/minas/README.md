# Uma viagem pelo subsolo

A escadaria da Aurora atravessa o calcário iluminado de Pedra Clara. Lá dentro, o mesmo tom de mel aparece nos planos da rocha exposta e nas bordas dos degraus. O Abismo abre com xisto e metal escuro, que reaparecem no aro da escada de retorno. A partir dali cada expedição escolhe sua geologia. As duas cavernas chegaram à campanha em 5 de dezembro de 2026 no BL-111.02, junto aos [três santuários](../README.md).

O [painel das travessias](resultados/portais.webp) coloca lado a lado o instante anterior à passagem pelo portão e a chegada à primeira galeria, em fotogramas do próprio percurso.

| Percurso filmado no jogo | O que observar |
| --- | --- |
| [Mina da Aurora · 28,5 s](resultados/aurora.mp4) | Travessia do portão, dois contatos da picareta, recolha do cobre, confronto, escada de retorno, cancelamento, descida e saída do segundo piso. |
| [Abismo das Memórias · 18,3 s](resultados/abismo.mp4) | Aproximação pelo paredão de Pedra Clara, encontro na cisterna, escolha de permanecer, descida e retorno confirmado à superfície. |

Os filmes mostram o enquadramento habitual de 960 × 540 e a movimentação produzida por teclas no próprio jogo. A simulação avança a 60 Hz. A captura preserva um quadro em três, sem áudio e com a barra de itens oculta para examinar o chão. As janelas de confirmação continuam visíveis. A visita começa num progresso isolado, com o acesso das duas minas conquistado e o personagem já em Pedra Clara. O teste seleciona a ferramenta do inventário, caminha até a posição, orienta o personagem e envia o comando de uso. As entradas, os degraus e as mudanças de andar respondem à travessia normal. O [registro da visita](resultados/percurso.json) conserva os 2.808 passos de simulação, a contagem de 1.962 eventos e os pontos de interesse. O material registra uma partida automática. A opinião de jogadores sobre a dificuldade e a leitura espontânea precisa de observação humana.

## Do calcário à raiz

[Compare as três galerias da Aurora](resultados/aurora.webp) e [as três formações do Abismo](resultados/abismo.webp). Em cada par de imagens a câmera, a planta, os recursos e os habitantes coincidem. As seis capturas em resolução de jogo aparecem na tabela.

| Exemplo da campanha | Material e ofício |
| --- | --- |
| [Aurora 1](resultados/aurora-01.webp) | Calcário, ardósia e fósseis. A marcenaria sustenta os cortes de pedra, e a bancada de prospecção recebe a luz direta da lanterna. |
| [Aurora 6](resultados/aurora-06.webp) | Galeria de alvenaria avermelhada. Tubulação, ventilação e aparelhagem de cobre lembram o trabalho que antecedeu a descoberta de Clóvis. |
| [Aurora 10](resultados/aurora-10.webp) | Placas frias de rocha-mãe. As luzes azuladas seguem as fraturas que desembocam na Raiz. |
| [Abismo 1](resultados/abismo-01.webp) | Cisterna mineralizada em verde, com calhas de água, comportas, válvulas e gotejamento. |
| [Abismo 8](resultados/abismo-08.webp) | Abóbada de raízes, halos lilases e filamentos que soltam esporos. |
| [Abismo 24](resultados/abismo-24.webp) | Fenda ferruginosa. Barras, corrente e luz de forja deixam entrever o marco da expedição ao fundo. |

A distribuição dos materiais do Abismo é um exemplo da semente 81427. Os números da tabela identificam as fotografias. O sorteio de outras expedições continua a cargo do gerador. O [estudo inicial da Aurora](../fontes/minegoal.png) partiu de uma captura do jogo para estabelecer a proporção entre altura dos paredões, espessura das escoras e estatura do protagonista. As [fontes originais](../fontes) e os pedidos de arte acompanham o projeto de desenvolvimento. A paleta da rocha, a montagem das peças e a posição de cada luminária são próprias de Lunavale. A luz pontual e a alternância entre passagens e pontos de interesse foram orientadas pelos [estudos de paisagem](../../estudos), com referências de [Core Keeper](https://store.steampowered.com/app/1621690/Core_Keeper/) e [Children of Morta](https://store.steampowered.com/app/330020/Children_of_Morta/).

### Construção a partir da planta de jogo

- A célula lógica mantém 32 × 32. Cada amostra contém o estado da própria célula, sete vizinhos, distância à galeria e duas intensidades de luz. Quatro células de margem permitem completar a rocha além da sala quando há espaço visível ao redor do mapa. Uma sala de 40 × 26 produz um mapa de 48 × 34.
- A face dos cortes voltados para a câmera alcança 57 pixels de altura. Uma passagem imediatamente acima limita essa altura. O topo da rocha tem um bordo claro, lado frio e sombra de contato. Os lascados deslocam a pintura em alguns pixels e preservam a grade de colisão. O terreno é desenhado como uma superfície contínua no [material da Godot](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/canvas_item_shader.html).
- As paredes disponíveis determinam o ponto de trabalho, a peça de destaque, as lâmpadas e os suportes. A composição reserva espaço para as saídas. As escolhas decorativas derivam da semente sem consumir a sequência aleatória da simulação. Uma abertura de uma célula recebe uma moldura delgada. Os cofres pequenos permanecem centralizados na própria célula. Cascalho e sombra de contato ligam o minério ao chão.
- A luz oscila a 24 amostras por segundo. A ventoinha, as gotas e os esporos têm movimentos locais. A opção de efeitos reduzidos estabiliza a iluminação e as peças. Em alto contraste, os degraus recebem inscrições de direção e a marcação geométrica dos perigos fica sempre exposta.
- O [painel de mecanismos](resultados/instrumentos.webp) mostra o tablado do primeiro guardião, o regulador do segundo e o selo do terceiro. O guincho abre após a vitória, transporta o próprio Clóvis e deixa a cabine vazia. Os três terminais da Raiz preservam os números e acendem conforme seus circuitos são ligados. O espelho de água do poço do terceiro piso conserva suas ondulações e área de pesca.
- Os [três perigos em ação](resultados/perigos.webp) usam uma fratura, uma placa de descarga e uma trama de raízes em repouso. Durante a carga e o impacto, as formas de aviso acompanham a região afetada e o tempo original. O painel dos mecanismos e o dos perigos usam estados preparados para obter os instantes exatos, inclusive o movimento do guincho.

## Verificações da integração

1. A [assinatura de cada planta](resultados/plantas.json) reúne os dados gerados, ocupação, inimigos vivos, inventário do andar, recursos, obstáculos, portas, interações, arena, guincho, Raiz e poço. As consultas de passagem e água cobrem 16.640 pontos por piso em intervalos de oito pixels. Os resultados coincidiram nos **12 pisos da Aurora e nos 24 do Abismo, em 599.040 posições**. A imagem de ocupação devolvida pela placa correspondeu às 37.440 células. A escada de subida fica no lado norte de uma célula transitável em todos os mapas. A saída liberou os recursos do material, da planta e do equipamento.
2. O teste de recursos executou 18.899 verificações, incluindo 18 plantas irregulares criadas por sorteio isolado e amostras ao redor de suas margens. As seis imagens de jogo em resolução completa coincidiram pixel a pixel entre a candidata e a versão integrada.
3. A [comparação da animação](resultados/sinais.json) encontrou 27.667 pixels diferentes em duas amostras da luz, zero diferença com movimento reduzido e 456 pixels da legenda de alto contraste. O guincho, as conexões e os avisos tiveram diferenças visíveis em cada estado sucessivo.
4. A [prova dos elencos](resultados/elenco.json) acompanha **265 criaturas de 11 variantes**, incluindo os três perfis de guardião e as espécies das duas minas. A preparação agora seleciona as folhas efetivamente usadas por esses habitantes e mantém as que passam ao andar seguinte. Um inimigo cujo desenho depende do catálogo geral conserva o carregamento daquele catálogo. Para os elencos da prova, a antiga folha de 1.572.864 pixels deixou de ser carregada. As 108 imagens completas de 1280 × 832 antes e depois dessa mudança tiveram assinaturas idênticas. O relógio das ondulações do poço avança no mesmo passo de 1/60 s do personagem nessa comparação.
5. O [inventário de distribuição](resultados/inventario.json) contém sete recursos novos que totalizam **1.867.269 bytes**. Entram na memória a amostra do material atual e a folha comum de equipamento. A textura de índices, sua paleta, a planta e a folha somam 1.259.648 bytes de pixels decodificados nesse mapa. A estimativa abrange as imagens da nova paisagem. O tamanho total do processo também depende dos atores, das outras camadas, da Godot e do dispositivo. A reconstrução independente de todos os materiais e da folha de equipamentos reproduziu os mesmos 2.716.160 bytes de imagens, com as mesmas regiões de corte. O pacote da Web aberto com a Godot no Linux carregou o material já no primeiro piso. O [dossiê de distribuição](../../portatil/README.md) registra as verificações específicas de plataforma.

6. As [nove regressões da versão integrada](resultados/regressao.json) passaram. O elenco da Aurora teve 295 verificações, o poço 192 e o duelo 2 contatos e 9 amostras. No Abismo, houve 223 verificações de espécies e salvamento. A bateria do gerador V3 usou `--state-only` para exercitar conteúdo salvo, recompensas e transições. A execução exploratória de 2.048 sementes completas do Abismo foi interrompida e fica fora dos resultados. O próprio gerador permanece intacto. Na Aurora, as provas de distribuição cobriram 1.536 pisos com perigos, 2.048 plantas com reservas de minério e 256 plantas do Núcleo com 768 leituras de Clóvis junto aos encaixes. O roteiro de regressão ajusta a variável de isolamento própria do duelo e permite o tempo necessário à amostra completa de perigos.

## Desempenho e limites

A sequência dos [quatro ensaios](resultados/medicoes.json) foi anterior, atual, atual, anterior. Cada sessão começou em perfil próprio e mediu seis pisos sob a mesma sequência de teclas. Placa RTX 3060 Ti em OpenGL, resolução interna de 960 × 540, sincronização vertical desligada. Cada piso teve 30 quadros de aquecimento e 240 de amostra. As trajetórias coincidiram. Havia uma campanha longa rodando a 30 Hz em outro processo. Os valores são a mediana dos percentis 95 dos dois ensaios de cada versão. Esta bateria mede a pintura do cenário antes da otimização posterior das folhas de criaturas.

| Piso | Quadro completo em ms, antes → agora | Renderização na GPU em ms, antes → agora | Chamadas de desenho, antes → agora |
| --- | ---: | ---: | ---: |
| Aurora 1 | 8,41 → 6,60 | 1,53 → 0,28 | 611 → 54 |
| Aurora 8 | 9,36 → 8,61 | 1,18 → 0,29 | 472 → 83 |
| Aurora 12 | 11,01 → 10,37 | 1,50 → 0,30 | 521 → 107 |
| Abismo 1 | 7,89 → 4,95 | 1,91 → 0,26 | 1.163 → 50 |
| Abismo 8 | 10,50 → 5,88 | 2,02 → 0,27 | 1.327 → 61 |
| Abismo 24 | 11,20 → 7,20 | 1,62 → 0,31 | 1.297 → 74 |

Quatro dos 2.880 quadros medidos em cada versão passaram de 16,67 ms. Antes da revisão das rotas dos moradores, a [primeira atualização](resultados/estreia.json) de uma campanha carregada diretamente no ensaio chegou a 1,3–1,5 s nas duas versões. Ao caminhar antes de entrar, o custo inicial apareceu na superfície. A instrumentação local identificou a configuração inicial das rotas dos moradores e, separadamente, o preparo da planta e das imagens ao trocar de piso. A geração, a validação da expedição e a primeira compilação de materiais ainda podem exceder um quadro de travessia. Estes dados descrevem a máquina de teste e distinguem uso contínuo de carregamento. Devem ser lidos junto dos ensaios portáteis e de inicialização da etapa.

Na [medição isolada das criaturas](resultados/preparo.json) cada amostra começa com o catálogo limpo de inimigos, alternando as duas políticas no mesmo processo. O cronômetro termina quando todas as imagens para o primeiro desenho estão disponíveis. Houve oito amostras por política em cada um dos seis pisos. Na Aurora 1, a mediana passou de 89,99 para 1,64 ms. Nos demais pisos, os intervalos de medianas ficaram entre 74,54–129,73 ms antes e 5,83–22,15 ms depois. A folha antiga estava fora do cache no início de cada amostra. O sistema tinha outros testes ativos, e a duração de uma entrada normal também depende da geração, do salvamento e do estado de memória do dispositivo.

## Reprodução por outro desenvolvedor

A reconstrução usa Python com Pillow, NumPy e os módulos de preparação indicados nos [materiais dos santuários](../README.md). A Godot empacota os resultados e confere os bytes após a leitura. Os comandos abaixo usam um diretório novo para os resultados. A opção `--apply` do reconstrutor atualiza os recursos de produção. O lançador gráfico cria um perfil e uma área de trabalho privados. Ajuste `$godot` para o executável de console instalado.

```powershell
$godot = (Get-Command godot).Source
$d = 'docs/evidence/e8_festivais/paisagem/profundezas/minas'
$launch = 'docs/evidence/e8_festivais/base/capturar_windows.py'
$work = Join-Path $env:TEMP ([guid]::NewGuid().ToString('N'))
python "$d/reconstruir.py" $godot --out "$work/artes"
& $godot --headless --script "res://$d/conferir.gd" -- "$work/artes"
& $godot --headless --script res://tests/test_landscape_mines.gd
python "$d/regressao.py" $godot "$work/regressoes"
python $launch $godot "res://$d/verificar.gd" "$work/geometria" aurora abismo --expect
python $launch $godot "res://$d/elenco.gd" "$work/elenco" aurora abismo --current
python $launch $godot "res://$d/sinais.gd" "$work/sinais" aurora-01 aurora-04 aurora-06 aurora-08 aurora-10 aurora-12 abismo-24
python $launch $godot "res://$d/tempos.gd" "$work/tempos"
python $launch $godot "res://$d/percurso.gd" "$work/visita" --film
python "$d/../filmar.py" "$work/visita" --clear
```

A gravação completa utiliza cerca de 1,46 GB de imagens temporárias. O codificador requer FFmpeg e confere a contagem antes de liberar os arquivos RGB. Sem `--film` a visita guarda só os marcos do percurso. Para comparação da versão anterior, `estudio.py` cria em uma pasta de teste uma cópia dos scripts com os arquivos de arte compartilhados. A opção `--base` conserva o desenho antigo do terreno. O script `elenco.py` aceita `--old` para restaurar a seleção antiga de folhas nessa cópia. `pares.gd` alterna as políticas no mesmo processo. `instrumentar.py` destina-se à atribuição de custos em uma cópia isolada e acrescenta sobrecarga de observação.
