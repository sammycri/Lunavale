# As cartas de Lunavale

**BL-121 · cartografia da E9.** O caminho da fazenda à Aurora é a prova central deste trabalho. A carta do vale deve mostrar por quais regiões passar. A folha dos arredores deve levar o jogador de onde ele está até a estrada ou a porta certa. Dentro da mina, a planta precisa conservar a forma da galeria que ele está explorando. As três vistas compartilham os sinais de localização e seleção. A [versão ensaiada](registro/folhas.json) e a decisão de ativação no [backlog](../../../21_backlog_producao.md) identificam a campanha à qual as imagens pertencem.

[Antes](registro/anterior.png) · [Carta atual](registro/vale.png) · [Caminho da Aurora](registro/destino.png) · [Limiar na pedreira](registro/pedreira.png) · [Planta anterior](registro/piso-anterior.png) · [Planta com guardião](registro/guardiao.png) · [Galeria do poço](registro/poco.png)

![A caminho do bosque, a carta destaca o trajeto ao sul da praça e mantém um alfinete em Lunavale](registro/vale.png)

## Ler o vale em três escalas

| Vista | Pergunta | Como se chega à resposta |
|---|---|---|
| Carta regional | Como chego a um lugar distante? | As oito regiões têm nomes e silhuetas próprios. O alfinete azul permanece na localização atual e a bandeira vermelha marca o lugar escolhido. Uma linha passa pelas ligações conhecidas e a ficha descreve as direções a partir dos lugares de partida. A viagem rápida segue as permissões da campanha. |
| Arredores | Onde a estrada começa neste lugar? | A planta mostra o chão da região inteira. Se a carta aponta para a Aurora a partir da fazenda, **Arredores** destaca a saída leste para a praça. Em Pedra Clara destaca a própria entrada da mina. Uma lista permite escolher outra estrada, porta ou parada. Os símbolos na gravura também aceitam toque. |
| Planta do piso | Por onde subo, desço ou encontro a água? | O traçado parte da posição exata dos pés na galeria atual. A seleção acompanha as escadas reais e a margem do poço, quando existe. A escada fechada tem símbolo de cadeado e a mesma explicação da passagem em jogo. A consulta preserva a confirmação de retorno à superfície. |

A partir do jogo, abra o mapa com o atalho configurado ou pela pausa. Escolha um lugar e abra **Arredores**. O índice responde a setas, direcional, clique e toque. Pode-se arrastar a lista em telas pequenas. **Ver o vale**, Esc ou B voltam à carta com o lugar selecionado. Ao sair do mapa pela pausa, o foco retorna ao comando que o abriu. Nos interiores, a ficha indica a casa e sua região. A folha local está disponível nos sete exteriores representados pela carta.

A [feira do dia](registro/festa.png) conserva a hora e o local na carta. Para os cinco festivais com atividade e banca, [a planta da região](registro/festa-praca.png) mostra os dois pontos físicos durante o período anunciado. Ao terminar a festa, as marcas desaparecem. A Aurora fechada oferece [uma pista sobre Rony](registro/rony.png). As entradas ligadas a Clóvis e ao Abismo conservam os critérios de revelação da história. O [retorno da galeria](registro/retorno.png) aponta para a escadaria física e permite consultar a rota antes de caminhar.

## Decisões de arte para continuar a coleção

- A paisagem regional é uma ilustração esquemática. O lago se abre a leste, a pedreira ocupa o alto e os bosques acompanham a borda sul. Os caminhos são desenhados a partir da rede de ligações da campanha. Cada povoado usa miniaturas das fachadas reais da E8. Compomos as fachadas em alta resolução e preparamos cinco tamanhos nativos, preservando inclinação do telhado, contato com o chão e luz. O lugar atual e o escolhido têm prioridade visual.
- A folha local é um levantamento do terreno da primavera, com a câmera do jogo na mesma projeção e sem os atores. A gravura preserva os pontos que alguém reconheceria a pé. Casas, pontes, árvores e caminhos mantêm sua relação espacial quando a janela muda de tamanho. Uma lavagem de cor discreta abre espaço para os sinais por cima. O suporte azul escuro preenche o espaço restante sem deformar a planta.
- A mina usa uma gravura geológica escura como suporte. As galerias de ocre são desenhadas célula por célula, com veio claro na borda superior e espessura embaixo. Uma casa, um poço e uma escada têm símbolos distintos também pela forma. Se o jogador estiver sobre um marco, é o símbolo que muda de posição na folha. Um traço fino o liga ao ponto do contato.
- A rosa dos ventos, os doze sinais e as miniaturas foram preparados para leitura em escala nativa. A ficha de papel conserva os títulos Fraunces e as legendas Atkinson da [direção de arte](../../../27_direcao_permanente.md). Seleção, foco e acessibilidade precisam ser conferidos com texto ampliado. Na largura [480 × 280](registro/compacta.png) mantenha o índice legível. Quando uma ficha precisa de mais espaço, permita rolar até o fim por comando ou gesto.
- As três matrizes próprias foram produzidas com geração de imagem para a paisagem, o suporte geológico e os sinais. As matrizes e suas descrições estão em [atelier](atelier). As gravuras locais vêm do próprio jogo. As fachadas têm como fonte os objetos de [povoamento da E8](../../../../assets/art/landscape/settlement). O [compilador](atelier/compilar.gd) usa o Godot para preparar os recursos e reabri-los, verificando pixels e metadados.

## Como preservar a correspondência com o jogo

O [levantamento](levantamento.gd) registra os sete exteriores inteiros com a transformação da câmera conhecida. Amostra o chão a cada 16 unidades, incluindo o meio de cada ligação horizontal ou vertical. A distância ao centro do caminho pintado orienta a escolha entre rotas viáveis. Os contatos de saída, limiares de porta, marcas do festival e posição do jogador vêm da campanha em execução. A folha local consulta as bases de colisão atuais ao abrir e remove os trechos cobertos. O índice de caminhos é construído uma vez por folha. Mudar a seleção percorre o índice existente. Uma única gravura local fica em memória para a próxima abertura.

A [planta do piso](../../../../scripts/interface/cartografia/floor.gd) lê as células da expedição em curso, os pés, a margem e o centro dos gatilhos. A prova de três expedições encontrou seis rotas que raspavam nas quinas quando a linha era arredondada. Seguir os corredores ortogonais resolveu os seis casos. Na superfície, a linha pode acompanhar uma curva do calçamento se a largura do trecho estiver livre. A prova que começa nas entradas rodoviárias encontrou um desvio junto à escola. Aumentar a margem da curva eliminou as colisões nas amostras. As duas provas acompanham o projeto para detectar regressões.

A folha dos arredores é uma representação histórica do lugar. As marcas e os bloqueios consultados na abertura são atuais. A imagem de fundo mantém o terreno de primavera levantado, inclusive quando a estação ou a decoração da fazenda mudam. A linha serve para orientar a caminhada. O último trecho pode terminar em um objeto interativo ou um limiar fechado e o jogador ainda precisa se aproximar e interagir quando chegar. A posição de pessoas e animais em movimento fica fora do levantamento. Ao alterar estradas ou fachadas, refaça a gravura e a malha de chão.

## O que foi verificado

Na campanha normal, as cinco provas funcionais somaram 3.371 verificações. Ao comparar as 136 tomadas finais com a candidata, 135 coincidiram pixel por pixel. A tomada do poço em 480 × 280 diferiu em cinco pixels ao longo da borda superior. O registro identifica a região exata da diferença.

| Prova | Cobertura |
|---|---|
| [Vistas pareadas](registro/folhas.json) | 72 pares de tomadas da carta e da mina com as mesmas condições de câmera. Outras 64 tomadas mostram as novas folhas de arredores. Incluem interior, festa, 480 × 280, 640 × 360 com margens, texto ampliado e 1280 × 720. O registro contém dimensões, resumos dos arquivos e a implementação usada. |
| [Conteúdo e interação](registro/itinerarios.json) | 208 verificações. Localização, portais e condições dos oito pisos da Aurora, 51 pontos na superfície, foco, teclado, controle, toque e os cinco festivais durante e após seu horário. |
| [Estradas](registro/trilhas.json) | 12 origens rodoviárias, 103 destinos e 24.347 amostras intermediárias de caminhada. O trecho final até um objeto ou porta é tratado separadamente da validação de chão. |
| [Abismo](registro/abismo.json) | 290 verificações em 36 pisos de três expedições consecutivas, cobrindo os três biomas. Compara a geometria, posição, contato e condição de cada escada. |
| [Jornada jogada](registro/jornada.json) | 14 verificações pela campanha. Um perfil com a Aurora liberada percorre a linha desenhada usando comandos de movimento, desde a fazenda, passando pela praça e a pedreira até a mina. Retorna pela escadaria após confirmar. A prova de descoberta humana permanece distinta deste percurso automatizado. |
| [Escala e custo](registro/escala.json) | 2.756 verificações de composição, precisão e seleção em oito tamanhos, margens e dois tamanhos de texto. Inclui gesto de rolagem. Em 70 ciclos de abertura e fechamento, a contagem de nós permaneceu estável e não houve nós órfãos. As medições cobrem a criação da carta, a criação da folha local e a troca de destino, com mediana, percentil 95 e máximo em microssegundos. |

Na medição de criação da interface normal, a mediana foi de 16,25 ms para a carta, 20,34 ms para a folha local e 0,064 ms para trocar de destino. A montagem ocorre ao abrir cada vista. O traçado permanece estático enquanto a seleção está parada. Durante o piloto, preparar os controles antes de inserir a carta no painel reduziu a mediana da criação de 26,60 ms para 9,97 ms.

As medidas de custo vêm de um processo de teste no Windows, com Godot 4.7.2 e renderização de compatibilidade. Variações de carga da máquina influenciam os tempos. As provas de controle e toque usam eventos processados pelo jogo. Dispositivos móveis físicos e leitores de tela seguem o plano geral de validação.

A [recriação dos recursos](registro/recriacao.json) repetiu o levantamento das regiões na campanha normal. As sete imagens e as sete malhas coincidiram byte por byte com o levantamento usado no piloto. Nos dez recursos recompilados, apenas o identificador local gerado pelo Godot variou. O [verificador](atelier/conferir.py) reconhece esse campo e exige igualdade em todo o restante do arquivo.

## Repetir a prova

Na pasta do projeto, defina `$godot` com o caminho do executável da versão utilizada. O roteiro cria perfis separados em uma área de trabalho privada no Windows. A pasta de saída deve ser nova e ficar fora do projeto. Para ensaiar a candidata antes da ativação, acrescente `--candidate` ao primeiro comando e retire `--normal` do segundo.

```powershell
$cartas = "docs/evidence/e9_interface/cartografia"
$hud = "docs/evidence/e9_interface/hud"
$saida = Join-Path $env:TEMP ([Guid]::NewGuid().ToString())
python "$cartas/repetir.py" $godot "$saida/cartas"
python "$hud/percursos.py" $godot "$saida/percursos" --normal
```

O primeiro roteiro abre a cena real do jogo em cada lote. `--sem-fotos` omite as duas séries longas de capturas. O segundo faz uma cópia descartável e repete os nove percursos anteriores da HUD mais os dois percursos de atlas e navegação subterrânea. Nove desses testes carregam a cena de lançamento. Os testes de interface da E2 e de controles da E5 mantêm suas cenas históricas. A opção `--normal` preserva a escolha da interface de cada cena nessa cópia. Ambos encerram com falha se algum caso falhar.

Para renovar o levantamento e compilar a arte em uma pasta separada, use os comandos abaixo. Inspecione os desenhos em 1×, aplique as novas gravuras em uma cópia e rode novamente os lotes antes de substituir os [dez recursos de jogo](../../../../assets/art/interface/cartografia).

```powershell
$captura = "docs/evidence/e8_festivais/base/capturar_windows.py"
python $captura $godot "res://$cartas/levantamento.gd" "$saida/levantamento"
$env:LUNAVALE_CARTA_SURVEY = "$saida/levantamento"
$env:LUNAVALE_CARTA_PREVIEW = "$saida/imagens"
$env:LUNAVALE_CARTA_DEST = "$saida/recursos"
& $godot --headless --path . --script "res://$cartas/atelier/compilar.gd"
```
