# BL-051 · Perfil de desempenho da campanha E5

Medições de 24/11/2026 no Windows 11 Pro 22631, Intel Core i5-13400F (10 núcleos, 16 threads), 31,8 GiB de RAM, armazenamento NVMe e NVIDIA GeForce RTX 3060 Ti (driver 616.92). O Godot 4.7.2 executou a prévia expandida `campanha-a` com Compatibility/OpenGL 3.3. A janela solicitada foi 1920×1080, a área cliente efetiva 1920×1061 e o viewport lógico 977×540.

Os alvos de distribuição definidos para a primeira versão são Windows, Linux, macOS, Web, Android e iOS. Este perfil usa Windows em desktop como referência. Aparelhos Android e iOS e máquinas Web/Linux/macOS de referência ainda precisam ser registrados e medidos na validação das plataformas. O orçamento inicial para quadros durante o jogo é 16,67 ms a 60 fps.

## Execução reproduzível

No Windows, execute `./tools/benchmark-e5-preview.ps1 -Godot <caminho-do-executável>`. O script cria um desktop Windows privado sem tirar o foco do desktop em uso e grava medição e save em um novo perfil temporário. O modo `-Mode headless` cobre lógica, tempos de entrada e I/O com o renderizador dummy. As colunas de GPU, memória de textura e draw calls ficam indisponíveis nesse modo. Use `-TransitionInput` para a prova por eventos reais, `-TerrainStages` para a sonda de terreno e `-SoakMinutes 4` para a sessão longa com caminhada.

O benchmark abre o mesmo ponto de entrada da prévia, inicia uma história, avança pelo calendário até a primeira chuva e prepara a expedição do Abismo. Ele usa o caminho de troca de região do jogo em cinco cenários, com três passagens por cenário e 120 quadros regulares por visita. Cada janela de 120 quadros inicia após os dois primeiros quadros da visita, que têm tempos próprios. As transições do perfil desligam o checkpoint dentro de `set_region` para separar o custo de construção da cena da gravação. O teste de entrada por eventos segue o caminho real de travessia.

O limite de 120 fps e o VSync desativado dão margem para medir picos sem quantização a 60 Hz. P50/P95/P99 usam a posição imediatamente superior na amostra ordenada. Os intervalos vêm de relógio de parede. As medidas CPU/GPU do renderizador são do viewport e as amostras CPU do processo e da memória do Windows têm intervalo nominal de 250 ms. O monitor `TIME_PROCESS` do Godot pode continuar expondo o último tempo de um quadro de entrada durante a janela seguinte. Use os tempos separados de entrada e os intervalos de relógio para atribuir esse pico.

## Resultado no desktop de referência

| Cenário | Primeiro quadro, base | Primeiro quadro, após índice | Primeiro quadro, após guarda | Revisitas finais | Máximo de quadro estável |
| --- | ---: | ---: | ---: | ---: | ---: |
| Fazenda, chuva | 2.064,2 ms | 1.913,6 ms | 1.865,0 ms | 21,4–23,9 ms | 8,49 ms |
| Praça, chuva | 218,1 ms | 189,9 ms | 59,3 ms | 36,2–43,0 ms | 8,84 ms |
| Brejo, chuva | 245,4 ms | 220,1 ms | 99,6 ms | 87,8–107,8 ms | 10,21 ms |
| Aurora, piso 12 | 106,7 ms | 100,5 ms | 94,0 ms | 83,3–95,4 ms | 11,64 ms |
| Abismo, piso 24 | 42,1 ms | 36,6 ms | 37,3 ms | 37,5–44,9 ms | 9,90 ms |

- Na rodada final, nenhum dos 1.800 intervalos estáveis excedeu 16,67 ms. O maior P99 por visita foi 10,61 ms. A renderização do viewport teve P99 de até 4,68 ms na CPU e 4,38 ms na GPU. O Abismo chegou a 1.342 draw calls na primeira execução e permaneceu o cenário com mais chamadas de desenho.
- Os saves de 2,6 a 6,9 KB duraram 9,87–27,16 ms após as intervenções, incluída a validação. A leitura e instalação do último save levaram 26,40 ms. Os registros distinguem esse reprocessamento de dados do custo da cena de destino. As sessões foram medidas em storage local e com progresso isolado.
- A memória residente do processo atingiu 543,62 MiB amostrados e a privada 947,53 MiB. O monitor de memória estática do Godot atingiu 216,65 MiB. A memória de texturas chegou a 513,25 MiB na primeira passagem pela fazenda e ficou entre 350,08 e 367,47 MiB nas revisitas. As duas passagens quentes repetiram 1.320–1.329 recursos vivos.
- A carga da prévia até a cena de título pronta levou 5,27 s na execução final. Abrir a história e gravar seu primeiro arquivo acrescentou 361,63 ms. O primeiro quadro da fazenda neste perfil inclui a inicialização de todos os moradores e foi medido após a preparação do dia chuvoso. O perfil de jogo não inclui uma plantação densa ou um input contínuo de combate.

## Intervenções verificadas

1. O grafo de moradores rasteriza as bases estáticas com a mesma expansão de colisão usada pelo mundo. A mudança vale para a primeira varredura. Água, portas, saídas, minérios, validação de arestas e movimento continuam usando seus testes físicos existentes. A montagem das 34 áreas de navegação passou de 1.175 para 1.032 ms na rodada intermediária. A configuração do roteador padrão da praça passou de 155 para 133 ms, e a do brejo de 139 para 118 ms. A comparação escalar verificou 28.702 pontos, todas as suas conexões e 72 caminhos idênticos em cinco exteriores e três interiores.
2. A campanha expandida omite o roteador padrão da região quando tanto o catálogo completo quanto os personagens disponíveis têm rotina gerenciada. O caminho padrão permanece para uma lista mista e para a campanha de compatibilidade. A rodada final registra zero configurações do roteador padrão por visita na expansão. O segundo ajuste levou a parte síncrona da entrada fria de 158,1 a 25,4 ms na praça e de 166,3 a 46,6 ms no brejo.
3. A simulação integrada e recarga dos moradores passou por 3.544 quadros e 2.438 eventos de entrada no roteiro `--resident-simulation`. O encontro com Iara na chuva passou por 2.638 quadros e 2.948 eventos, incluindo a travessia do Lago para a banca. A regressão direcionada confirmou a escolha do roteador na expansão, no elenco misto com Célia no caminho padrão e na campanha de compatibilidade. O roteiro `--resident-dialogue` reproduziu a mesma falha de contexto com e sem as duas otimizações. A Feira do Retorno ocupa o horário do almoço no dia 7. A coordenação separou as cenas da pausa e do entardecer para outro dia seco. O roteiro corrigido passou com 11.783 quadros e 2.586 eventos, sem edição das falas.

## Resposta do controle nas travessias

Em seis travessias gráficas pelas bordas Fazenda → Praça e Bosque → Brejo, com o checkpoint normal de transição, o personagem respondeu à tecla mantida no primeiro quadro após a chegada. Uma nova tecla na direção contrária também deslocou o personagem no primeiro quadro. A chegada após o comando levou 144,05–193,16 ms. O quadro com a tecla mantida levou 7,89–9,14 ms e a resposta à nova tecla, 7,12–8,24 ms. As esperas de entrada acima de um quadro seguem registradas mesmo com a continuidade de comandos verificada. [Seis registros e resultado do teste](transition_input_desktop.txt).

## Memória e picos após quatro minutos

A rodada longa usou a mesma RTX, resolução e cinco regiões da primeira medição, em chuva. Foram 244,68 s de coleta, 45 ciclos completos, 225 visitas e 27.000 quadros. A cada visita, o teste apertou e soltou as ações de movimentação e conferiu a posição resultante. O personagem percorreu entre 109,71 e 113,68 pixels lógicos por visita sem sair da região prevista. A hora começa às 07:00 em cada ciclo para comparar as mesmas agendas. A simulação avança normalmente dentro da visita, inclusive para moradores fora da câmera e inimigos nos dois andares. Foram feitas 135 gravações em um slot isolado, além dos autosaves do jogo.

| Região | Primeiro quadro nas visitas aquecidas, mediana inicial → final | Memória estática, diferença | Texturas, diferença |
| --- | ---: | ---: | ---: |
| Fazenda | 25,00 → 21,91 ms | +1,13 MiB | 0,00 MiB |
| Praça | 39,40 → 35,06 ms | +1,14 MiB | 0,00 MiB |
| Brejo | 97,53 → 87,11 ms | +1,14 MiB | 0,00 MiB |
| Aurora 12 | 82,10 → 73,56 ms | +1,14 MiB | 0,00 MiB |
| Abismo 24 | 39,96 → 37,45 ms | +1,14 MiB | 0,00 MiB |

As medianas acima comparam os ciclos 4–10 e 39–45. O número de recursos carregados repetiu os mesmos valores em cada região nessas janelas. A memória de vídeo reportada pelo Godot cresceu 8,13 MiB em dois degraus nos ciclos 23 e 27, com o mesmo valor por região nos últimos 19 ciclos. Não houve aumento de texturas. A memória estática inclui o custo de manter os registros da medição até a gravação do JSON. A medição descreve o comportamento nessa janela de quatro minutos.

Entre as janelas de 30–60 s e 210–240 s do processo, a mediana residente passou de 530,43 a 495,98 MiB, e a privada de 818,07 a 823,98 MiB. Os picos amostrados foram 549,33 MiB residentes e 949,16 MiB privados. O registro do Windows teve 950 amostras. Uma repetição prolongada em hardware com menos memória continua indicada para confirmar o comportamento dos buffers e da memória privada fora deste desktop.

Houve quatro intervalos acima de 16,67 ms entre 27.000 quadros de jogo, com máximos de 28,38 a 31,91 ms aos 62,4, 121,9, 182,2 e 242,5 s. A cadência é compatível com o autosave de 60 s. O teste não instrumentou a chamada do autosave para atribuir esses picos. O maior P99 de uma visita foi 11,33 ms. Os 135 saves medidos separadamente tinham 2,7–6,9 KB. A mediana de gravação foi 26,94 ms, o maior tempo foi 104,66 ms e a última leitura levou 8,22 ms. O tamanho e o conteúdo desses arquivos refletem a sessão isolada. [Resumo comparativo](soak_desktop_summary.json), [visitas](soak_desktop.json) e [processo](soak_process.json).

## Atlas e importação

A [amostra de importação](import_atlas_sample.json) repete o projeto temporário com os mesmos oito PNGs de personagens, casas, diálogo, apoios de animação e piso. Os arquivos somam 3,51 MB e geraram 3,82 MB de artefatos `.ctex`. O comando `godot --headless --editor --import --path <projeto-temporário>` levou 3.653 ms na primeira importação e 2.242 ms com o cache aquecido. A amostra inclui inicialização de um editor isolado. A importação integral do projeto permanece sem medição.

O perfil da prévia confirmou que a arte dos moradores já usa texturas com custo observável na primeira passagem. Alguns pacotes de animação/retrato carregam PNGs via `Image.load_from_file` e o Godot emite aviso específico para exportação. Na E6 é preciso validar esses mesmos pacotes a partir de builds exportadas. As duas intervenções deste perfil preservam as texturas e efeitos da prévia.

O [perfil por etapa](terrain_stages_desktop.json) mediu três repetições com o atlas aberto. No Brejo, a imagem RGBA de 1.600×1.088 (6,64 MiB) leva 4,78–5,04 ms para ser composta e 0,67–0,99 ms para registrar e sincronizar a textura. A Aurora 12 usa um atlas de 256×256. A busca da textura já residente leva 0,01–0,02 ms, e a submissão do terreno e da arena ao CanvasItem leva 1,91–1,97 ms, dentro de entradas síncronas de 58,5–59,2 ms. Esses tempos deixam a maior parte do custo de entrada na preparação da região, dos encontros e dos atores para instrumentação adicional.

## Preparação dos moradores e leitura dos saves

Uma sonda headless mediu 878,07 ms para carregar de uma vez os sprites dos 24 moradores antes do primeiro quadro na fazenda chuvosa. A simulação continua preparando todas as rotas. Depois que as posições são restauradas, o carregamento de sprites atende os personagens da região e os inimigos presentes. A mesma chamada usou 1,12 ms quando a fazenda estava vazia. O teste de Davi fora da tela passou, incluindo deslocamento, chegada e recarga em 3.351 quadros e 1.724 eventos.

Na [repetição gráfica integrada](regional_actors_desktop.json), a entrada inicial na fazenda passou de 1.865 a 1.089 ms comparando com a rodada anterior. A preparação de rotas respondeu por 1.046 ms. Praça e brejo ficaram em 64 e 96 ms na primeira visita. Os 1.800 quadros estáveis ficaram abaixo de 16,67 ms, com máximo de 11,03 ms. A série do processo da mesma execução está disponível. [Amostras do Windows](regional_actors_process.json)

A leitura de Save 5 aplica o estado depois de uma validação do formato e da exploração. As migrações anteriores mantêm sua própria verificação. Na sonda sem renderização com 12 pisos do Abismo, cinco leituras passaram de 120–126 para 39–47 ms. A gravação dos mesmos bytes validados levou 93–99 ms em quatro repetições com backup, contra 156–172 ms antes de retirar a segunda validação do temporário. Save 5 passou 180 verificações e a amostra histórica Save 4 passou 131. [Falhas de escrita e recarga](../e5_bl052_resilience/README.md)

## Estado do critério

O desktop de referência ficou dentro do orçamento em 26.996 dos 27.000 quadros da rodada longa. A preparação de 34 áreas ainda ocupa cerca de 1 s do primeiro quadro de jogo. As entradas e checkpoints de progresso pesado continuam acima de um quadro e têm medidas separadas. A transferência para uma tela de carregamento precisa contabilizar o tempo total e conservar os comandos. O próximo perfil pode separar a preparação de atores, a montagem da região e dos encontros e os picos periódicos de autosave. O comportamento de memória além da amostra de quatro minutos e em aparelhos de menor capacidade permanece por verificar. Compartilhar a malha gerenciada com a malha visual requer validar a água utilizada pelos dois mundos e os modos de aproximação das estradas.

Resultados integrais da [base](baseline_desktop.json), [índice inicial](culling_desktop.json) e [rodada final](culling_and_router_guard_desktop.json). Séries do processo da [base](baseline_process.json), [índice](culling_process.json) e [rodada final](culling_and_router_guard_process.json). O contrato das métricas de CPU/GPU por viewport está na [referência RenderingServer do Godot](https://docs.godotengine.org/en/stable/classes/class_renderingserver.html#class-renderingserver-method-viewport-get-measured-render-time-gpu).

