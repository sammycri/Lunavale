# Duas voltas ao calendário de Lunavale

Uma única história começou na tela de título, no primeiro dia da primavera, e terminou diante da estante de casa no dia 112. O percurso visitou cada uma das nove festas em ambos os anos. As cinco obras do primeiro ano continuam consultáveis junto das cinco novas. Os oito prêmios dos encontros tradicionais também continuam no histórico. A carteira terminou com 50 ouros.

A sessão usou a campanha publicada em `scenes/release.tscn`, sem ativar datas de ensaio. Houve **111 noites na cama, 18 visitas, 85.143 entradas, 312 momentos registrados e 1.813 verificações sem falha**. O [diário do percurso](dois_anos.json) guarda a posição, o horário, o saldo, os encontros e cada transição de dia. As 8.781,7 s no diário são tempo de simulação, incluindo esperas pelas aberturas e encerramentos. O tempo de processamento depende da máquina.

![As cinco obras estão na mesma estante no último dia, e a página da caneca permite alternar entre anos](112-root_celebration-obras.png)

## O que foi jogado

O operador automatizado escolheu **Nova história**, pulou o filme pelo comando do próprio título e saiu de casa. Usou o diário para abrir **Moradores e aniversários** e **Calendário do vale**, percorreu as estações e confirmou nome, lugar e hora nas nove datas. Repetiu essa leitura no início do segundo ano. Nos cinco encontros de ofício, leu o convite na varanda na véspera, chegou a pé à mesa em preparo e esperou a abertura. No segundo ano, esperou também o encerramento dos nove encontros. O mapa anunciou o destino pela manhã, identificou a festa aberta e retirou o selo na hora de fechar.

O percurso envia teclas e cliques à janela e lê o estado do jogo para escolher a resposta. A caminhada segue a malha transitável, cruza as saídas e passa pelas portas. Os dias sem encontro terminam cedo na cama. Os dias testados somam 112 datas de calendário, com foco deliberado nas festas, nos seus ecos e em um pedido secundário. A prova não cobre todos os objetivos da campanha principal nem equivale a uma avaliação humana da dificuldade. O elenco respeita a apresentação dos personagens. As falas de Clóvis e Rony que dependem da história permanecem reservadas para quando eles forem apresentados.

| Encontro | Dias | O que mudou entre as edições ou persistiu | Saldo após a primeira e a segunda visita |
| --- | --- | --- | --- |
| Correio de Volta | 4, 60 | Seis destinos certos. O primeiro postal recebeu uma folha. No ano 2 chegaram cartas devolvidas, que voltaram para a origem, e o selo escolhido foi o barco. A carta de café para Célia e a resposta de Téo foram lidas separadamente nos dois anos. | 188, 81 |
| Feira do Retorno | 7, 63 | As três cestas saíram da mesa e foram levadas às respectivas bancas. O prêmio de sementes foi entregue uma vez em cada ano. | 188, 81 |
| Varal das Estampas | 13, 69 | A segunda faixa trocou uma matriz pelo trevo do novo ano e mudou as posições da impressão. O varal e o álbum exibiram a faixa escolhida. | 116, 57 |
| Barquinhos do Remanso | 19, 75 | Os dois canais renderam rastros diferentes. O barco passou pelas quatro boias em ambas as corridas. A primeira visita inclui o jantar de Iara na manhã seguinte. | 184, 33 |
| Noite das Luzes | 23, 79 | Ao acender a luz, o jogador caminhou ao fim do píer e pescou no reflexo. Cada edição pagou 45 ouros. | 229, 78 |
| Cantoria da Pedreira | 33, 89 | A resposta acertou as quatro notas. A frase criada mudou de ordem e a pausa foi transferida do terceiro tempo para o primeiro. | 157, 54 |
| Vigília do Brejo | 39, 95 | O operador aguardou parado nos três pontos de observação para completar o caderno. Cada edição pagou 20 ouros e duas ervas. | 177, 74 |
| Noite dos Caldos | 46, 102 | Três pedidos atendidos em cada noite. A caneca de Joana guardou três conchas e alho no primeiro encontro, duas conchas e pão no segundo. | 105, 50 |
| Celebração das Raízes | 55, 111 | O operador recebeu as mudas, plantou-as nos três viveiros e recebeu seis sementes. No dia 112, a mesma história foi aberta de novo. | 105, 50 |

### A carteira e o jantar de Iara

No dia 1, Iara entregou a vara e o operador aceitou **Jantar depois da espera** por diálogo. Duas pescarias no píer renderam quatro peixes, vendidos pela caixa da fazenda a 30 ouros cada. O pedido continuou no diário durante o Correio, a Feira, o Varal e os Barquinhos. Na manhã do dia 20, o operador ouviu o que Iara achou do barco, voltou ao píer, pescou quatro peixes e [entregou três para o jantar](20-boats-jantar.png). Recebeu 140 ouros e 25 pontos de experiência em pesca. O quarto peixe ficou na mochila. O registro do pedido permaneceu concluído durante todo o segundo ano.

| Movimento | Ouros |
| --- | ---: |
| Carteira inicial | 140 |
| Venda de quatro peixes | +120 |
| Jantar de Iara | +140 |
| Duas Noites das Luzes e duas Vigílias | +130 |
| Cinco peças da estante | −240 |
| Dez alimentos consumidos | −240 |
| Carteira no dia 112 | **50** |

Cada peça foi inspecionada gratuitamente antes do pagamento. Ao retornar no ano 2, a peça já comprada continuava na estante e o estoque de comida estava renovado em três porções. A compra do lanche e o consumo na mochila foram verificados em cada festa. A cada visita, a prova abriu de novo a campanha pelo título e verificou os prêmios acumulados, obras, mercado, respostas dos moradores e saldo. No álbum, navegou entre as festas e os respectivos anos. Os [percursos por ocasião](../integracao/temporadas/README.md) detalham as escolhas de manter ou substituir uma obra na mesma edição.

## O que a revisão encontrou

Na Vigília, o caminho de ensaio tentava caminhar ao sul da marca sobre o limite da passarela. A rota agora segue a própria marca. No Correio do segundo ano, o operador aprendeu a ler o sinal de devolução e a usar o malote da origem. A cena da escrivaninha começa direto no papel quando a primeira lembrança já foi contada. Ambos os casos refletem regras do jogo que precisam ser observadas por quem joga.

Na [agenda capturada logo após a venda](01-broth-agenda.png) ainda aparecia um aviso da caixa sobre a parte inferior do calendário. A captura foi mantida como registro da descoberta. Depois da sessão, ajustamos a visibilidade desse aviso ao entrar no calendário social e incluímos uma regressão em `tests/test_festival_map.gd`.

## Reprodução

Com Godot 4.7.2 e Python no Windows, o comando abaixo cria uma área de trabalho privada e um perfil temporário. A operação não move o ponteiro nem pressiona teclas da sessão pessoal. Não é necessário preparar saves nem datas. O arquivo final identifica a versão da Godot, o modo de janela, as datas publicadas e o resumo SHA-256 do roteiro.

```powershell
$base = "docs/evidence/e8_festivais"
$godot = (Get-Command Godot_v4.7.2-stable_win64_console.exe).Source
$saida = Join-Path $env:TEMP "lunavale-dois-anos"
python -X utf8 "$base/base/capturar_windows.py" --timeout 2400 $godot res://tests/test_festival_calendar_run.gd $saida --photos
python -X utf8 "$base/calendario/conferir.py" "$saida/dois_anos.json" --publicado
```

O verificador reconta os 111 avanços pela cama e as 18 visitas a partir dos dados. Confere calendário, horários, selo no mapa, convite, atividade, compra, consumo, resposta no dia seguinte, prêmios e saldo. A pasta de evidências inclui doze imagens selecionadas. `python docs/evidence/e8_festivais/calendario/conferir.py --publicado` também compara a assinatura dos arquivos locais com [o manifesto](sha256.txt). Para visitar uma data por conta própria, use o [passeio separado](../passeios/README.md).