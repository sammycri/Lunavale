# Lunavale · Um ano de festas

[![Lanterna e reflexo no cais de Lago Sereno, no começo do filme](capa.webp)](um-ano-de-festas.mp4)

**[Assistir a Um ano de festas](um-ano-de-festas.mp4)** · 2 min 10 s · 720p · áudio estéreo · [legendas opcionais dos sons](sons.pt-BR.vtt)

O primeiro objeto do ano é um postal. Quando chega o inverno, há cinco lembranças na estante da fazenda. A visita acompanha as pessoas que fizeram cada uma delas valer a pena. A carta de Célia faz a ligação com a viagem de volta da abertura do jogo. O desfecho da campanha principal fica para quem jogar.

## Os lugares do filme

![A praça molhada, o viveiro, o lago, a pedreira de outono, a mesa iluminada na neve e a estante da fazenda](lugares.webp)

| Começo | Capítulo | O que observar |
| --- | --- | --- |
| 00:00 | O vale | A lanterna reflete no lago. Na fazenda, o dia já começa na soleira. |
| 00:06 | Correio de Volta | O visitante separa a última carta e escolhe a marca do postal. A mensagem de Célia dá origem a uma resposta escrita à mão. No dia seguinte, há café para dois. |
| 00:34 | Varal das Estampas | A pessoa cruza o jardim do viveiro. Salgueiro e capuchinha deixam uma composição que só se revela quando o linho se abre. |
| 00:53 | Barquinhos do Remanso | O casco sai da rampa. A vela muda de posição para guiar a embarcação entre as boias até a última travessia. |
| 01:09 | Cantoria da Pedreira | O sino é comprado na oficina. Depois de escutar Mara, a pessoa responde à sequência e ensina à roda uma frase sua. |
| 01:34 | Noite dos Caldos | Sob as lanternas, chega a vez de Joana. A escolha da caneca, das conchas e do tempero termina no banco junto ao fogão. |
| 01:51 | Álbum do recomeço | Na estante da fazenda, o postal guarda a marca escolhida, o sino encerra a frase das lajes e a caneca conserva a porção que Joana recebeu. |

Os capítulos estão dentro do arquivo MP4. As falas aparecem escritas no próprio jogo. Para acompanhar os sons por texto, abra `sons.pt-BR.vtt` como faixa de legenda no seu reprodutor. O [caderno musical](../../som/estacoes.md) também oferece as brincadeiras completas.

## De onde vêm as imagens

Os dois trechos foram capturados no Godot 4.7.2-stable (official), na campanha de Lunavale com o calendário normal dos cinco festivais em vigor. A primeira tomada acompanha um único progresso, do dia 1 ao 46. A segunda abre o mesmo arquivo na casa da fazenda. As cinco obras chegaram à estante pelas decisões tomadas nas brincadeiras. O sino foi comprado na banca da pedreira. O convite para o café e a resposta aconteceram na mesa de escrever e no encontro com Célia. A última cena mostra a estante na parede nova, ao lado da janela.

A [direção da partida](filmar.gd) escolhe a hora e o lugar onde cada tomada começa, faz passar as noites fora de quadro, deixa os moradores chegarem às posições da sua rotina e envia comandos de movimento e interação ao jogo. A captura esconde as barras da interface durante as caminhadas. Nos livros e nas mesas, os números, as ilustrações, os textos e o movimento vêm da partida. Os cortes preservam o ritmo das ações. A montagem acrescenta títulos de capítulo, enquadramentos e passagens entre planos. As imagens do filme foram gravadas para esta apresentação. A [mesa de inverno](../../paisagem/luz/caldos.md) recebeu luz própria depois que o primeiro ensaio revelou as lanternas apagadas. A [estante](../../paisagem/interiores/) ganhou uma parede livre.

O [roteiro de montagem](roteiro.py) escolhe os trechos a partir de marcos observados na partida. O [registro de origem](registro.json) contém datas, posições de início e fim, nomes dos gestos, retângulo de enquadramento, duração das passagens e arquivos musicais. As duas tomadas somam 9.459 quadros e 448 verificações de navegação, jogo, recibos e progresso. O visor original tinha 960 × 540 pixels. O formato final tem 1280 × 720 a 30 quadros por segundo. Os planos de rua que duplicam cada pixel usam o vizinho mais próximo. Os enquadramentos de escala fracionária usam interpolação bicúbica para manter os textos legíveis.

## O que se ouve

Os passos, o papel, o carimbo, a colher, o rolo, a água, as lajes, o banco e o sino são a saída estéreo do jogo no instante de cada ação. Para a montagem, gravamos a partida com o volume da música zerado e o dos efeitos aberto. As cinco partituras originais entram separadamente, para que cada melodia atravesse os cortes da sua festa. Durante a resposta de Mara, a música recua para dar espaço às pedras. A última valsa acompanha a visita à estante. O balanço entre música e efeitos foi preparado para o filme. No jogo, esses volumes continuam independentes.

| Lugar | Faixa original | Caderno |
| --- | --- | --- |
| Praça | Dois endereços | [Composição e notas acústicas](../../som/README.md) |
| Viveiro | Avesso da folha | [Flauta e kalimba](../../som/estacoes.md) |
| Cais | Vento de través | [Gaita, arco e tambor](../../som/estacoes.md) |
| Pedreira | A pedra rachada | [Frases em cinco tempos](../../som/estacoes.md) |
| Brejo e fazenda | A última concha | [A valsa da mesa](../../som/estacoes.md) |

A [prova do arquivo final](prova.json) decodificou os 3.903 quadros e comparou três instantes de cada um dos 25 planos com a composição RGB anterior à compressão. A menor semelhança estrutural de luminância entre as 75 amostras foi 0,9917 em escala de 0 a 1. A comparação local foi feita em 640 × 360. A diferença média de cor em resolução cheia e a assinatura de cada referência também constam no relatório. A forma de onda de 48 dos 48 contatos materiais registrados pôde ser reconhecida na trilha final, usando as amostras originais e uma tolerância temporal de 75 ms. A música e os sons de ambiente estão presentes durante essa medição. O volume integrado é -17,06 LUFS, com pico real de -1,87 dBTP. Essas medidas verificam reprodução e sincronismo. A leitura dos capítulos e a experiência de jogar continuam sujeitas a avaliação humana.

## Repetir a captura

O [modo de gravação do Godot](https://docs.godotengine.org/en/stable/tutorials/animation/creating_movies.html) fornece o áudio PCM de 48 kHz e um vídeo de referência. O roteiro também guarda os pixels RGB do visor antes da compressão. A montagem alinha as duas sequências por um corte de cena em cada tomada. O vídeo de referência serve para conferir o instante de cada quadro. Os pixels usados na edição vêm do visor. Reserve cerca de 17 GB temporários para manter as duas tomadas completas. O MP4 final ocupa 21,8 MiB.

Na raiz do projeto já importado no Godot 4.7.2, defina `$godot` com o caminho do executável no Windows. São necessários Python com pywin32, Pillow, NumPy, SciPy e SoundFile, FFmpeg com libx264, ffprobe e as faces regular e negrito de Palatino Linotype instaladas. A janela usa uma área de trabalho privada e o progresso é descartável. A captura usa a placa gráfica, o processador e o disco do computador. O filme final pode ser assistido em qualquer aparelho com reprodução de H.264 e AAC.

```powershell
$d = 'docs/evidence/e8_festivais/entrega/filme'
$runner = 'docs/evidence/e8_festivais/base/capturar_windows.py'
$work = Join-Path $env:TEMP ('lunavale-filme-' + [guid]::NewGuid())
foreach ($parte in 'year', 'home') {
    python $runner --timeout 1900 --movie 30 --avi $godot "res://$d/abrir.gd" "$work/$parte" --take --rgb "--part=$parte"
    if ($LASTEXITCODE) { throw "Captura interrompida em $parte" }
}
python "$d/montar.py" "$work/year" "$work/home" "$work/edicao"
python "$d/conferir.py" "$work/year" "$work/home" "$work/edicao"
```
