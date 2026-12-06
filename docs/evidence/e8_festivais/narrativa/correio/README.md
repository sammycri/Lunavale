# O que a praça sabe, o que fica entre os dois

**BL-107 · Moradores, correspondência e encontro com Célia · 5 de dezembro de 2026**

Na primavera 4, a primeira coisa que Baltazar vê dentro da mala é uma carta para ele. Alguém a endereçou “aos cuidados da praça”. Ele cuida das outras primeiro. Téo escolheu o coreto para o postal da vila e imprimiu a escada ao contrário. Dá para acrescentar uma marca à impressão, perguntar pela carta de Baltazar, ouvir a história da dobra em forma de andorinha de Amélia e atravessar a rua até a mesa de escrever. Lá, o protagonista pode responder à mensagem que o trouxe de volta ao vale. A escolha da marca e a escolha da frase são independentes.

**Estado da prova.** Os cinco ensaios gráficos foram repetidos após integrar o BL-107 à cena de distribuição. O [relatório final](prova/resumo.json) identifica a campanha normal e os arquivos de código usados. O ensaio atual exige essa cena. Este caderno se limita aos moradores e à carta. O [projeto geral](../../design/README.md) acompanha as demais frentes.

## Ver a festa e o encontro

| Momento | O que observar |
| --- | --- |
| [Chegada](prova/pessoas.png) e [Téo selecionado](prova/alvo_teo.png) | Na região e horário da festa, a placa da mala fica livre. O nome com contorno surge sobre a pessoa em foco a até 40 pixels. Quando o foco passa para outra pessoa, a primeira perde o nome. |
| [Gestos dos quatro](prova/gestos.png) | Da primeira linha à última, Baltazar, Amélia, Téo e Célia. As colunas mostram a postura de trabalho, quatro momentos do gesto e o repouso. Ao se aproximar, a pessoa se vira para atender. |
| [A mensagem](prova/convite.png) e [a escrita em movimento](prova/tinta.webp) | A cena recupera o convite de Célia e a tentativa de resposta no ônibus, inclusive se o jogador pulou a abertura. A revisão mostra exatamente o que irá dentro do envelope. |
| [A pergunta de Célia em movimento](prova/cafe.webp) e [o que ela sentiu falta de perguntar](prova/saudade.png) | A ilustração das duas canecas foi criada para esta conversa. O vapor sai do café. As três escolhas de açúcar levam a respostas próprias. A última linha espera o jogador. |
| [Carta em 480 × 270](prova/compacta_carta.png) e [açúcar em 480 × 270](prova/compacta_acucar.png) | Com texto ampliado, o nome de quem fala sobe para o cabeçalho e a inscrição usa letra de imprensa. Com movimento reduzido, a frase aparece completa e o vapor cessa. |
| [A carta da terceira edição](prova/terceira.png) | A primeira carta continua dizendo “Cheguei.”, mesmo depois de uma folha guardada e de um segundo envio, “Ainda tô aqui.” |

## O que muda ao conversar

A fala de Amélia acompanha a troca de turno. Com Téo na mesa, ela pede o primeiro coreto torto para si. Se ele ainda está no caminho, ela fala dos biscoitos e do papel. Com Célia presente à tarde, comenta sobre o pano seco. A manhã chega com Baltazar, Amélia e Téo em suas posições, mesmo quando chove. Célia vem à tarde e ocupa o canto de Téo. Eles se deslocam pela rotina do jogo. Há períodos sem uma pessoa ao lado de cada objeto, em que a atividade e a compra continuam disponíveis.

A carta respondida da caixa do lago, o desenho da escola e a colheita entregue a Célia só entram na conversa após suas respectivas ações. A missão escolar em curso conserva Téo na rotina regular. O pacto de Amélia e o desfecho de Célia preservam sua prioridade. Existe uma escolha específica para falar da fazenda ou de um pedido ativo. A visita à festa não marca uma missão como aceita. O posto continua oferecendo o postal deixado pelo menino quando ele já saiu. A lembrança pública de Téo no dia seguinte distingue telhado, folha e barco.

Na mesa de escrever, a recordação da viagem, a folha em branco e a revisão acontecem antes da gravação. É possível levantar e deixar a escolha para depois. Confirmar sela a decisão daquela edição. O histórico particular aparece em **Diário → Meu correio**. A partir do dia seguinte, a resposta é ouvida quando o jogador encontra Célia e aceita ficar com ela. A opção de mudar de assunto segue disponível. A frase curta recupera uma caneca lascada guardada no alto do armário. O convite para café leva à pergunta sobre o açúcar. Guardar a folha mantém o gesto privado. Cartas de anos anteriores que aguardam resposta continuam acessíveis, pela ordem mais recente de envio.

Os sons de lápis, envio ou gaveta acompanham a revisão e a decisão efetiva. Ao ouvir Célia, a pergunta chama as duas canecas. Escolher uma ou duas colheres muda o som. O diário conserva a frase e a memória sem repetir o envio nem tocar os sons de decisão. A integração e a análise do som têm um [registro próprio](../../som/README.md).

## Como foi verificado

Os cinco ensaios foram executados com renderização gráfica em uma área de trabalho privada, Godot 4.7.2 e um progresso descartável. O [resumo](prova/resumo.json) guarda a versão, os resultados e a identificação dos arquivos de código no momento da prova. Os percursos começam em datas e posições preparadas. As interações testadas com visitantes usam E, teclado, controle ou toque pelo sistema de entrada do jogo. Isso demonstra serviço disponível em posições conhecidas. A chegada desde a fazenda, a descoberta sem dicas e a experiência subjetiva exigem evidências diferentes. Nenhuma sessão humana ou teste em celular físico foi registrada aqui.

| Ensaio | Resultado na campanha normal |
| --- | --- |
| [Pessoas](prova/pessoas.json) | 41 verificações de foco, nome, postura, pausa, posição efetiva, presença dos colegas e progresso da campanha. |
| [Percurso](prova/percurso.json) | 197 verificações. Conversar com os quatro moradores, aproximar-se da mesa por ambos os lados, mudar a frase, afastar-se antes de confirmar, enviar ou guardar, dormir, reabrir e ouvir uma resposta. As três opções de açúcar, a interrupção antes do fim e o retorno ao diário passam pelo teclado. |
| [Variações](prova/variacoes.json) | 150 verificações. As três marcas públicas são preparadas para exercitar as reações e o histórico anual. Os testes da brincadeira ficam na frente de jogos. Há casos com carta guardada entre dois envios, assuntos urgentes, falha forçada de gravação e repetição, controle e toque em tela compacta. |
| [Molduras](prova/molduras.json) | 38 páginas distintas × 4 tamanhos × 2 opções de letra, totalizando 304 combinações. Verifica fala visível inteira, inscrição dentro da folha, caligrafia disponível e botões dentro do painel. Tamanhos de 480 × 270, 568 × 304, 820 × 320 e 960 × 540. |
| [Movimento](prova/movimento.json) | 26 imagens distintas da escrita em 38 amostras. 46 imagens distintas das canecas em 46 amostras. As animações são recortes do painel em execução, com intervalos fixos para comparação. |

Há 416 verificações no relatório. Os limites das páginas são agregados por tamanho e opção de letra, de modo que os 304 casos fazem parte da contagem agregada. A primeira rodada detectou carta em branco e falas incompletas com fonte ampliada. A moldura compacta reorganiza o cabeçalho, mede a inscrição e mantém os botões acessíveis. A comparação dos gestos revelou uma virada de corpo a cada repetição. O morador agora sustenta a postura de trabalho entre os movimentos e se volta para o visitante quando abordado.

## Repetir sem tomar a tela

Executar na raiz do projeto, no Windows, com o editor Godot instalado e os recursos importados. O lançador prepara um diretório privado. A coleta rejeita execuções com outra cena.

```powershell
$d = 'docs/evidence/e8_festivais/narrativa/correio'
$engine = (Get-Command Godot_v4.7.2-stable_win64_console.exe).Source
$out = Join-Path $env:TEMP ('lunavale-correspondencia-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path $out | Out-Null
foreach ($ensaio in 'pessoas','percurso','variacoes','molduras','movimento') {
    python docs/evidence/e8_festivais/base/capturar_windows.py $engine "res://$d/$ensaio.gd" $out
    if ($LASTEXITCODE) { throw "Falha em $ensaio" }
    Copy-Item "$out/godot.log" "$out/$ensaio.log"
}
python "$d/guardar.py" $out
```

A coleta requer Python com Pillow. Relatórios e imagens ficam em `prova/`, fora da distribuição. A [caligrafia](../../../../../tools/art/festival_post_ink.gd) é desenhada por traços próprios e preparada em uma folha com quatro inscrições. Para regenerá-la ao alterar as frases, executar `godot --headless --path . --script res://tools/art/festival_post_ink.gd` e importar os recursos. O jogo exibe a folha pronta com uma operação de desenho por inscrição. A [arte das canecas](../../atelier/originais/post_cups_01.png) tem uma versão de 648 × 216 pixels no jogo. O desenho da névoa usa dois traços curtos sobre cada superfície, apenas com a cena aberta e a animação habilitada.
