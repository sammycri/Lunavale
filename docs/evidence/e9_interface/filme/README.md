# Cinco para a praça

[Assistir ao curta](cinco_para_a_praca.mp4) · [Legenda em português](cinco_para_a_praca.pt-BR.vtt) · [Roteiro](roteiro.py) · [Verificações](verificacao.json)

[![Cinco para a praça. O personagem entre as duas fileiras de nabos, perto do poço.](capa.png)](cinco_para_a_praca.mp4)

Quando Célia reencontra o rapaz, pergunta pela porta de casa. O pai dele tinha um jeito de levantá-la pelo puxador. É assim que começa a conversa que termina com oito sementes e um regador. Perto dali, no mural, há outro pedido de Célia. Se alguém trouxer cinco nabos, ela pode reabrir a horta junto ao poço.

A história dura cinco manhãs na campanha e **1 min 37 s** no filme. Filmamos o mesmo percurso duas vezes. A primeira partida vem da cópia anterior à E9, já com a correção de estabilidade. A segunda usa a [campanha comum](../../../../scenes/release.tscn) após a integração. Cinco passagens de **Antes** para **Agora** permitem observar o que muda enquanto o lugar e a necessidade do personagem permanecem os mesmos. As cinco sementes no canto da moldura marcam os atos do filme. Também é possível navegar por capítulos em reprodutores que oferecem esse recurso.

| Início | Ato | O que observar |
| --- | --- | --- |
| 00:04 | I · Voltar | O baú de casa guarda a enxada. A página mostra como ela foi deixada e o objeto passa para a mão do rapaz. |
| 00:12 | II · Reconhecer | A caminhada passa pelo poço. A pausa lembra quem procurar. A carta do vale vira para os arredores e traça a rota até o mural. Quando Célia fala, a praça continua visível. |
| 00:39 | III · Aceitar | Célia oferece o material para plantar três nabos. O pedido de cinco para a comunidade é aceito separadamente no mural. Na mochila, mudar o foco da enxada para as sementes revela quantas vieram e quantos dias de rega precisam. |
| 01:00 | IV · Cultivar | Enxada, semeadura e água. O diário indica a hora de descansar. Na terceira manhã, uma só caminhada colhe os cinco nabos da fileira. |
| 01:17 | V · Partilhar | A entrega rende 100 ouros e 25 pontos de cultivo. O recibo e a resposta de Célia indicam onde procurar a mudança. Voltamos ao mesmo ponto nos dias 1, 3 e 5. |

## Como foi filmado

A [filmadora](filmar.gd) inicia uma história nova em cada edição, em uma área de trabalho privada do Windows e com progresso separado. As duas partidas passam pelo baú, computador, praça, conversa, mural, fazenda, cama e entrega. As noites passam pela cama. No terceiro dia, o rapaz conta a Célia sobre a primeira colheita, cumpre o capítulo e depois entrega os cinco nabos do pedido do mural. Os dois recibos são distintos. Visitamos os canteiros no dia da entrega e dois dias depois. A gravação exige a presença dos recibos, o registro da semeadura na praça e a mensagem de horta madura na última visita.

O [condutor de entrada](../../../../tests/real_input_driver.gd) consulta a geometria para planejar as caminhadas e os controles visíveis para escolher os botões. Ele envia os comandos ao jogo por eventos de teclado e, na carta local, de ponteiro. A gravação usa o funcionamento real da campanha para mover o personagem, obter os objetos, aceitar o pedido, colher e dormir. O programa conhece o trajeto de antemão. Isso permite repetir a cena nas duas edições. O teste de descoberta por jogadores continua sendo uma avaliação própria.

O Godot 4.7.2 desenha o visor de 960 × 540. Nos trechos gravados, cada quadro representa dois passos de simulação de 1/60 de segundo. Capturamos a cor antes da compressão, a 30 quadros por segundo. A montagem mantém essa cadência. Viagens entre tomadas, parte dos plantios e a segunda noite ficaram fora do corte. A moldura de 1024 × 640 deixa o visor inteiro no tamanho nativo durante as comparações. Os textos do filme ficam na margem. O título, o plantio e a horta usam recortes do visor com ampliação inteira. Cada recorte e intervalo constam do [registro de montagem](registro.json). As páginas, os retratos, as mensagens e o movimento são os que apareceram na partida.

A música é o [Tema do regresso](../../../../assets/audio/opening/tema_do_regresso.ogg), do prólogo do Lunavale. Gravamos os efeitos estéreo com o volume da música do jogo zerado. Na montagem, a melodia da casa acompanha o começo e a frase da chave de Célia retorna perto da semeadura. Na lavoura, a música cede espaço aos gestos de trabalho. A legenda destaca falas escritas, ações e sons. Há uma faixa opcional no MP4 e uma cópia separada em WebVTT.

## O que vale repetir em futuras revisões

Escolher uma necessidade concreta e voltar ao mesmo ponto depois de atendê-la permite avaliar a continuidade do jogo. A carta leva ao mural, o mural formula o pedido, a mochila informa o tempo de cultivo, o diário lembra a próxima ação e a praça mostra o resultado. O último plano precisa dos três estágios reais da horta. Essa sequência também permite observar se o rosto de Célia e as palavras que usa continuam ligados ao lugar onde a conhecemos. A [direção permanente](../../../27_direcao_permanente.md) reúne os critérios para outras histórias.

A [verificação](conferir.py) confere os tempos dos 2.919 quadros, os fluxos de imagem, áudio e legenda, as posições dos cinco pares e os comandos da colheita. Com as duas gravações originais, compara 105 amostras do vídeo já codificado com as imagens de origem e verifica mudanças dentro de cada ação. A [galeria](../levantamento/galeria.html) cobre outras páginas e tamanhos de tela. O filme cobre esta história por teclado e ponteiro em um tamanho de visor. Não mede desempenho em aparelho físico nem substitui sessões humanas de legibilidade e acessibilidade.

## Reproduzir

Na raiz do projeto, a conferência do vídeo publicado precisa de Python 3.12 com Pillow, NumPy, SciPy e SoundFile, além de ffmpeg e ffprobe no caminho de execução.

```powershell
$filme = 'docs/evidence/e9_interface/filme'
python -X utf8 "$filme/conferir.py"
```

Para gravar novamente, prepare a edição atual e uma cópia independente da edição anterior com recursos já importados pelo Godot. A filmadora distingue as duas interfaces e a montagem rejeita a cena de estudo. O [lançador privado](../../e8_festivais/base/capturar_windows.py) requer Windows e pywin32. Ajuste os três caminhos abaixo. Use uma pasta nova com espaço para a cor sem compressão, o áudio e a montagem. As duas partidas originais usaram aproximadamente **7,7 GiB** no disco de trabalho. Os arquivos de trabalho ficam fora do repositório.

```powershell
$filme = 'docs/evidence/e9_interface/filme'
$godot = 'D:/Godot/Godot_v4.7.2-stable_win64_console.exe'
$base = 'D:/Lunavale-anterior-a-E9'
$trabalho = 'D:/Lunavale-filme'

python -X utf8 "$filme/gravar.py" $godot "$trabalho/antes" --antes $base
python -X utf8 "$filme/gravar.py" $godot "$trabalho/depois"
python -X utf8 "$filme/montar.py" "$trabalho/antes" "$trabalho/depois" "$trabalho/entrega"
python -X utf8 "$filme/conferir.py" "$trabalho/entrega" --antes "$trabalho/antes" --depois "$trabalho/depois" --write
```

O registro inclui a versão dos programas de montagem e as assinaturas da filmadora, da música e de uma seleção dos arquivos de cada campanha. Para refazer as cenas antigas é preciso dispor da cópia antiga do projeto. As imagens e os sons que chegaram ao corte final já estão no MP4.
