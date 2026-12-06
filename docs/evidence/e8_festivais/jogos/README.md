# Cinco maneiras de brincar no vale

As [mesmas brincadeiras com áudio final](../som/estacoes.md) foram capturadas no Godot após a integração de música e gestos. As tomadas deste caderno conservam a primeira inspeção visual.

A [mesa de Baltazar](correio/README.md) inaugurou as atividades do calendário. As outras quatro provas estão abaixo. Cada filme foi capturado na Godot 4.7.2 com o painel de jogo usado pela campanha. O roteiro injeta toques e arrastos no viewport, avança o relógio local em passos de 1/30 s e registra a imagem após o desenho na GPU. Os exemplos incluem decisões ruins e correções para mostrar o que acontece na segunda tentativa. Os controles, o ritmo de cada objeto, a obra dos anos seguintes e as reações dos anfitriões seguem o [caderno de interação](../design/brincadeiras.md).

| Mesa | Filme e duração | Um momento para observar | Resultado recebido |
| --- | --- | --- | --- |
| Varal das Estampas | [Dobra e impressão](linen/ensaio.mp4), 19,33 s | Depois de tentar pôr a segunda folha sobre a primeira, o dedo escolhe outro ponto. O [pano se abre](linen/dobra.png) e aparece a simetria da tinta. | Samambaia e capuchinha nas casas 2 e 7. 100 pontos e distinção. |
| Barquinhos do Remanso | [Travessia com recuperação](boats/ensaio.mp4), 33,40 s | O barco [raspa na areia](boats/encalhe.png), perde a primeira passagem e alcança as três restantes. | 75 pontos, encalhe no primeiro trecho. Lateral nas passagens igual a −12, 44, −30 e 46. |
| Cantoria da Pedreira | [Chamada e resposta](stones/ensaio.mp4), 22,00 s | A baqueta pousa no apoio durante a [pausa](stones/silencio.png). O [terceiro tempo](stones/confronto.png) difere na resposta. O visitante muda a pausa de lugar ao criar a própria frase. | Eco 3 de 4. Frase guardada de laje fendida, pausa, laje clara, laje fendida. |
| Noite dos Caldos | [O lugar de Joana](broth/ensaio.mp4), 29,00 s | A terceira medida de Ema volta para a panela. Depois do trançado de Ema e do banco de Davi, [Joana se senta](broth/joana.png) para receber sua caneca. | Três pedidos exatos. A porção de Joana leva três conchas e alho dourado. |

As filmagens foram feitas sem mixer, em área de trabalho privada, com os dados de usuário em pasta temporária. Os sinais sonoros têm um registro de tempo separado. Os [dados de verificação](verificacoes.json) cobrem regras e entradas do painel. Convite, deslocamento até a banca, concessão dos prêmios, exposição, reabertura do save e efeitos no mundo pertencem às provas de integração da campanha. Esse limite também se aplica à leitura visual dos retratos. No painel dos caldos, há a troca de expressão e a descida de Joana atrás do balcão. A animação da pessoa de corpo inteiro é da cena exterior.

## O que foi efetivamente exercitado

O [teste das quatro bancas](../../../../tests/e8_craft_activity_test.gd) passou por 4.423 verificações. São asserções sobre os modelos, controles e sinais. Não representam 4.423 sessões humanas. As quatro partidas do segundo ano foram concluídas por teclado remapeado (K para interagir, U e O para deslocar), por eventos de controle (direcional e Y) e por toque simulado. Os três caminhos produziram o mesmo resultado em cada atividade. Testamos sair antes e durante a partida, interromper o tempo, recusar a saída e emitir apenas um resultado final. O [piloto postal](../../../../tests/e8_post_activity_test.gd) passou novamente nas 2.258 verificações após ampliar a fábrica de jogos.

- **Linho, 676 verificações.** Os 81 pares de posições foram examinados em cada um dos dois anos. Os nove que sobrepõem a primeira folha são recusados. Uma espécie pode se repetir sem prejudicar a pontuação. O quarto tipo de matriz entra no segundo ano. Retirar preserva a primeira folha. Arrastar uma matriz e selecionar o ponto por dois toques levam à mesma casa. O segundo dedo não rouba a folha. Na [vista compacta](linen/compacto.png), a peça se amplia para a escolha de posição, com alvos de pelo menos 40 px por lado a 480 × 304 com texto grande. A mesa, a rua e o álbum usam o mesmo compositor de tecido.
- **Barcos, 1.314 verificações.** Simulamos os dois cursos e o retorno ao primeiro no terceiro ano. A vela neutra resultou em zero passagens e nenhuma batida. Corrigir em um degrau no máximo uma vez por segundo alcançou quatro passagens e nenhum encalhe. O mesmo piloto produziu dados idênticos a 30, 60 e 120 Hz de apresentação e em 54 trechos de meio segundo, usando física de 60 Hz. Encalhar conserva o progresso longitudinal. A soltura põe o casco a 78% da margem do mesmo lado, com a vela ao centro. Sair do foco durante a corrida a converte em trechos, aguardando o próximo gesto. A [carta de curso](../../../../scripts/festivals/boats_course.gd) serve ao álbum e à vista da água. A prova compacta revelou água além da moldura. O recorte foi corrigido no painel compartilhado e [conferido na GPU](boats/compacto.png).
- **Lajes, 949 verificações.** Foram montadas as 108 frases válidas, incluindo três notas iguais e uma pausa em qualquer posição. A baqueta se desloca entre as lajes. A escuta dura 0,58 s por tempo, com contato a 0,09 s. Para duas notas iguais, pausa, outra nota, os sinais partiram em 0,51, 1,09 e 2,25 s a partir do início da preparação. A pausa não dispara amostra. Responder não exige acertar um instante. Reouvir conserva o que já foi tocado. Ver sinais mantém as formas à vista. A frase autoral pode ser editada, inclusive trocando a pausa com uma nota. O ano seguinte começa com ela, quando presente. Dados anteriores inválidos recorrem à chamada de Rui. [Leitura em tela compacta](stones/compacto.png).
- **Caldos, 1.484 verificações.** Testamos cada combinação de três recipientes, quatro medidas e três coberturas, para cada um dos três clientes nos dois cardápios. O vazio não pode seguir para a cobertura e uma quinta medida para na borda. A devolução, a troca de louça, a troca do acabamento e a confirmação de servir diferente foram exercitadas. Cada morador espera até o visitante terminar de ler sua reação. O resultado guarda o que foi servido à última pessoa, inclusive se diferir do pedido. O nível e a cobertura usam o compositor da peça doméstica. A [mesa cheia](broth/mesa.png) reúne as três porções da rodada. [Cartão e alvos em tamanho compacto](broth/compacto.png).

As capturas de movimento somam 3.112 quadros. Os quatro arquivos H.264 foram decodificados e contados com ffprobe, com os totais de 580, 1.002, 660 e 870 quadros, respectivamente. O registro de cada mesa está em seu `cenas.json`. As tomadas principais são de 704 × 448. Depois de entregar a obra, cada roteiro abre a mesma banca no segundo ano com a obra anterior, texto grande e movimento reduzido em 480 × 304. A inspeção visual incluiu malhete, pausas, rolo, dobra, sobreposição da louça, leitura dos rostos, boias, esteira, chegada e recorte compacto. Diversão, legibilidade em aparelhos físicos e conforto das decisões não podem ser determinados pela repetição programada.

## Repetir sem afetar o jogo salvo

Os testes de bancada podem ser executados a partir da raiz com o executável Godot disponível no PATH. O argumento opcional depois de `--` limita o teste a uma mesa. Para rodar todas, omita esse argumento. As pastas de saída devem ser novas para cada ensaio.

```powershell
$godot = (Get-Command Godot_v4.7.2-stable_win64_console.exe).Source
$case = 'stones'
$run = Join-Path $env:TEMP ('lunavale-oficio-' + [guid]::NewGuid())
New-Item -ItemType Directory $run | Out-Null
$original = $env:APPDATA
try {
    $env:APPDATA = $run
    & $godot --headless --path . --script res://tests/e8_craft_activity_test.gd -- $case
} finally {
    $env:APPDATA = $original
}
$docs = 'docs/evidence/e8_festivais'
python "$docs/base/capturar_windows.py" $godot "res://$docs/jogos/oficios.gd" "$run/filmagem" $case --clip
python "$docs/jogos/montar_ensaio.py" "$run/filmagem" "$run/ensaio.mp4"
```

A captura privada precisa do Python com pywin32. A montagem precisa de FFmpeg. Sem `--clip` a Godot grava apenas os quadros de inspeção e os estados. Para gerar o JSON das asserções, defina `LUNAVALE_E8_REPORT` com o caminho de um arquivo temporário antes do teste.

## Marcações para a sonorização

Em `cenas.json`, `cues` contém pares de quadro e chave pública emitidos pelo painel real. O instante é o índice dividido por 30. Eventos cujos índices alcançam o total de quadros pertencem à verificação compacta posterior. A concha usa `broth_pour`, `broth_return`, `broth_topping`, `broth_serve`. O varal emite `linen_leaf`, `linen_roll`, `linen_open`, `linen_pin`. O casco emite `boats_launch`, `boats_trim`, `boats_gate`, `boats_ground`, `boats_release`, `boats_dock`. As lajes emitem `stones_1`, `stones_2` e `stones_3`, com a mesma ordem de timbres da lembrança. Se desejar conferir a sincronização depois de importar as amostras, o utilitário abaixo monta uma audição sem precisar repetir o jogo.

```powershell
python "$docs/jogos/montar_ensaio.py" "$docs/jogos/$case" "$run/com-efeitos.mp4" --samples assets/audio/festivals
```

O nome de cada WAV precisa corresponder à chave. O arquivo de saída deve estar livre. A montagem usa a primeira amostra de cada gesto e preserva os tempos da captura. A trilha, as variações, o volume e o ambiente da campanha precisam de uma escuta no mixer real.
