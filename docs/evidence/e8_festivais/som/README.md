# A música que acompanha o passeio

As cinco composições estão documentadas no [piloto do Correio](piloto.md) e no [caderno das quatro estações](estacoes.md). O caderno traz os filmes com som, partituras, créditos e testes de reprodução. O texto a seguir conserva o estudo de referência anterior à produção.

No primeiro contato com o Correio de Volta, a harpa marca os passos da chegada. A flauta baixo enuncia a frase que o vale já conhece. Mais adiante, os instrumentos trocam de função. É o momento em que quem levava uma carta passa a esperar uma resposta. O estudo pode ser ouvido em [Dois endereços](dois_enderecos.ogg). A partitura, os instrumentos e os resultados de reprodução estão neste caderno. O [relatório do piloto do BL-107](piloto.md) documenta a integração e permite ouvir uma rodada de triagem gravada na campanha.

## O que aconteceu na Feira do Milênio

A [partida de referência](../chrono/README.md) verificou as atividades e os interlocutores da feira. Para estudar o som, [reproduzi parte do percurso](capturar.py) na mesma cópia local em Snes9x, com captura digital estéreo a 32.040 Hz, sem abrir um dispositivo de som. As 108 imagens verificadas durante o trajeto corresponderam às registradas na partida. Coletei vinte momentos em que deixei o jogo continuar sem comandos, entre vinte segundos e quatro minutos por momento. Para catorze trechos, parti do mesmo ponto e comparei a sequência de botões da partida com a espera de igual duração. Uma terceira execução repetiu os botões. As catorze repetições de controle produziram o mesmo sinal digital, amostra por amostra. O áudio da referência ficou na sessão temporária. A [análise](analisar.py) conserva apenas [medidas numéricas](feira.json).

| Lugar ou gesto | Observação | Consequência para Lunavale |
| --- | --- | --- |
| Entrada, fonte, corrida, balcão de bebidas, demonstração de Lucca antes da virada | Janelas de dez segundos em locais distintos se alinham ao som da praça, com similaridade espectral acima de 0,99. Sua estrutura retorna cerca de 87,15 s depois. | Deixar a frase musical continuar quando se alterna entre pessoas, banca e brincadeira. Evitar o reinício perceptível em cada conversa. |
| Conversa na fonte | Os 7,94 s comparados coincidiram com ficar parado. O resultado inclui abrir a janela de texto. | Conservar o tempo da música. É possível baixar suavemente o volume durante a fala. |
| Prova das bebidas e gesto de dança | Os trechos de 18,92 s e 6,31 s, respectivamente, coincidiram com a espera nas mesmas condições. A sequência do palco de dança já tem identidade distinta antes do gesto. | O movimento da mão pode receber um pequeno som físico, sem substituir o tema por outra faixa a cada pressão de botão. |
| Tenda e dança | Na tenda, encontramos retornos em torno de 26,30 s. No palco das danças, em torno de 38,50 s. As duas passagens se afastam da praça na comparação espectral. | Dar um timbre reconhecível a cada ambiente. Mudar a música quando a experiência realmente muda de lugar ou função. |
| Prêmio da imitação | A primeira diferença com a espera aparece aos 0,97 s. A diferença forte fica concentrada perto da entrega. | Prever um encerramento musical breve, depois deixar o passeio continuar. Conferir se a mensagem e a peça entregue tornam o desfecho legível mesmo em silêncio. |
| Encontro com Marle e demonstração da máquina | No contato com Marle a diferença aparece a 0,92 s. Na passagem selecionada da demonstração, a 1,42 s. Uma janela posterior da máquina comum volta a se alinhar à praça. Na abertura do portal essa semelhança cai. | Reservar a mudança marcante para o gesto narrativo. No Correio, a decisão privada sobre a carta pode deixar a chuva e a dobra do papel se destacarem. |

Os atrasos foram medidos a partir do começo de cada trecho de comandos, que pode incluir caminhada. Não medem latência de controle. A análise de recorrência compara a distribuição de energia por faixa de frequência ao longo do tempo. Indica períodos aproximados e continuidade. Não determina, sozinha, uma fronteira de partitura ou o instrumento responsável por cada nota. Uma sequência já iniciada pode continuar igual sem novos botões. As conclusões se restringem ao trecho comparado. O estudo de [Stardew Valley](../stardew/README.md) contribuiu com o ritmo do passeio, as conversas e o uso dos prêmios em casa. O estudo de sinal digital deste caderno cobre Chrono Trigger e Lunavale.

## O som que Lunavale já tem

A [cena de distribuição](../../../../scripts/release_campaign.gd) usa o [som da campanha](../../../../scripts/vertical_slice_sound.gd) e a [composição original do vale](../../../../scripts/soundscape.gd). A melodia começa com ré, lá e fá sustenido. Em quatro frases de quatro segundos, uma voz aguda de ataque arredondado responde ao baixo. Os espaços vazios pertencem ao fraseado. As cinco propostas abaixo aproveitam esse parentesco de maneiras diferentes.

O [ensaio isolado em Godot](perfil_lunavale.gd) instancia a mesma classe de som e configura os volumes da campanha, com música em 50% e efeitos em 70%. O [registro](vale.json) inclui cada timbre, camada e situação. O loop do vale dura 16 s, em mono, a 22.050 Hz. O nível integrado do arquivo sem o ganho da cena é −24,7 LUFS, a variação de nível é 0,7 LU e o pico verdadeiro é −12,7 dBTP. A faixa ocupa 705.602 bytes de PCM. Os 32 efeitos somam 327.096 bytes, e os três ambientes, 529.206 bytes. Na chuva, o ganho do tocador de música é −11,70 dB. Ao conversar, cai para −18,64 dB, enquanto a chuva também recua. Os tocadores de ambiente permanecem ativos mesmo quando seu ganho é praticamente inaudível.

Em seis instâncias novas, preparar a música, as vozes e o ambiente pela primeira vez levou de **491 a 590 ms** em Godot 4.7.2 para Windows sem janela e saída Dummy. Em cada instância, a chamada seguinte levou de 0,004 a 0,006 ms. Um ensaio exploratório anterior, sob outra carga, chegou a 752 ms. É trabalho de criação do som na primeira chamada. O teste não isola a contribuição de cada camada nem corresponde ao tempo total desde o título até a fazenda. A rodada arquivada verificou a liberação das reproduções no encerramento. Preparar as faixas novas antes de abrir o jogo mantém esse custo fora das festas. Uma revisão posterior pode comparar as amostras antigas geradas em execução com versões pré-calculadas, conservando o timbre.

## Cinco propostas com um parentesco audível

| Festa | Tema e forma | Relação com a brincadeira |
| --- | --- | --- |
| Correio de Volta | **Dois endereços**, quatro tempos a 86 bpm. A flauta baixo atravessa a rua sobre a harpa. Claves discretas lembram os carimbos. Por quatro compassos a harpa recebe a melodia, e a flauta responde no registro grave. | A música atravessa a triagem sem reiniciar. As abas das bolsas têm som de tecido. O carimbo de Téo é curto e seco. Ao abrir a carta privada, recuar o tema para escutar a chuva. |
| Varal das Estampas | **Avesso da folha**, seis por oito. Kalimba e flauta tenor começam em lados opostos. A resposta refaz em sentido inverso o contorno da primeira frase. Retirar uma voz durante o desdobrar do pano. | A prensa produz um contato macio. Ao pendurar, duas batidas de madeira indicam os prendedores. O som da revelação deve acompanhar o desenho espelhado. |
| Barquinhos do Remanso | **Vento de través**, dois tempos largos. A harmônica sustenta a linha sobre cordas dedilhadas e tambor de aro. Uma segunda frase antecipa a batida e sugere a vela enchendo. | Um estalo de pano acompanha a mudança de direção, junto com a fita visível. A passagem próxima à boia recebe um toque de madeira. O volume do vento jamais deve encobrir o aviso. |
| Cantoria da Pedreira | **A pedra rachada**, cinco tempos agrupados em três e dois. Balafon grave, pedra percutida e intervalos de silêncio. Uma nota curta abre o espaço que a pedra rachada preenche com a cauda mais longa. | Na roda de composição, abaixar ou suspender a linha melódica enquanto o jogador escuta os próprios toques. Oferecer as mesmas indicações por luz, forma e duração. A lembrança em casa pode repetir a sequência original do jogador. |
| Noite dos Caldos | **A última concha**, valsa lenta em três tempos. Piano acústico, sopro grave e cerâmica. A melodia começa no registro médio e desce quando Joana se senta. | Diferenciar concha vazia, líquido e tigela pousada. A última entrega permite que a frase termine sem uma sequência de avisos sobrepostos. |

A princípio cada região terá uma faixa estéreo terminada e efeitos curtos independentes. As propostas de títulos e arranjos podem mudar com a encenação. Apenas a primeira tem uma maquete neste estudo. O [roteiro dos moradores](../narrativa/README.md) e o [levantamento da campanha](../base/README.md) orientam as escolhas. O agrupamento das pedras deixa uma pausa perceptível tanto na música quanto no gesto de mão fechada. A brincadeira precisa continuar compreensível para quem joga com todo o som desligado.

## Maquete do Correio de Volta

[Ouvir Dois endereços](dois_enderecos.ogg) · [Partitura e renderização](ensaio.py) · [Notas acústicas de origem](origens.json) · [Medição do arquivo](ensaio.json) · [Reprodução no Godot](prova.json)

Compus vinte compassos com alturas, pausas, harmonia e troca de voz escritas na partitura. As durações dos compassos variam um pouco nas chegadas e nas respirações. A primeira frase vem das três notas de abertura de Lunavale. O trecho central entrega a fala à harpa. A volta guarda um compasso mais aberto para que o som do papel possa aparecer. As últimas vibrações atravessam a emenda. A sensação de sala e as reflexões estéreo são preparadas junto com a música.

As **18 amostras individuais** de harpa, flauta baixo barroca, claves e marimba vêm da [Versilian Community Sample Library](https://versilian-studios.com/vcsl/), produzida pela Versilian Studios e colaboradores, sob [CC0 1.0](https://github.com/sgossner/VCSL/blob/c1ea7bcc3c7309650ab0da9d15c9cd1fbc4a4c7e/LICENSE). O manifesto identifica arquivo, versão e SHA-256 de cada nota. A composição e a montagem são próprias de Lunavale. A renderização lê exclusivamente essas notas. Nenhuma gravação ou melodia dos jogos de referência entra na faixa.

O arquivo final da maquete tem 55,97 s, 177 ataques de nota, 530.571 bytes, estéreo a 32 kHz. No FFmpeg, a medição EBU R128 retornou −24,7 LUFS, pico verdadeiro de −11,7 dBTP e variação de 2,3 LU. O nível integrado coincide com o da música inicial. Uma segunda renderização feita após baixar apenas as 18 notas listadas reproduziu o mesmo arquivo, byte por byte. Ela foi feita em Python 3.12.1 com NumPy 2.4.6, SciPy 1.18.0, SoundFile 0.12.1 e FFmpeg N-117568 com libvorbis. Outras versões de codificador podem gerar bytes diferentes.

No [teste de reprodução](provar_ensaio.gd), o Godot decodificou 9.728 blocos de 512 amostras estéreo a 44,1 kHz. Houve duas passagens inteiras pela emenda e mais um segundo de reprodução. O primeiro carregamento e a produção do primeiro bloco levaram 2,55 ms. O percentil 95 de decodificação por bloco foi 0,027 ms. Nas janelas de 200 ms em torno das duas passagens, a maior diferença entre amostras consecutivas foi inferior a 0,010 em escala normalizada. A amplitude permaneceu finita, sem saturação ou interrupção de blocos. Esses resultados cobrem o arquivo e o decodificador do Godot em Windows. A mistura com a chuva, a transição da campanha e a experiência em aparelhos dependem do piloto integrado. Não houve escuta humana.

## Integração a testar no piloto

1. Escolher a faixa quando o evento abre na região do jogador. Reservar sobreposição de dois tocadores apenas durante a passagem de uma música à outra. Conservar a posição ao conversar, comprar, jogar e fechar o painel.
2. Manter o ajuste de música independente de efeitos. Verificar o silêncio no valor zero e a mudança de volume durante uma transição. Cancelar uma transição anterior ao sair e entrar rapidamente. Não deixar uma voz de festa tocar na mina, no título ou depois do horário.
3. Deixar o tema da praça audível em torno da chuva. Ao abrir a história, aplicar a redução de volume da conversa. Usar sons breves nos gestos do jogo e uma animação correspondente para cada aviso.
4. Medir primeira entrada, retorno, dois ciclos completos, cancelamento e vinte trocas de área. Verificar liberação de recursos, quantidade de tocadores e tempos em Godot. Confirmar inclusão do Ogg na lista de recursos da distribuição. O [importador de áudio](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_audio_samples.html) permite indicar a repetição da faixa. A [documentação de AudioStreamOggVorbis](https://docs.godotengine.org/en/stable/classes/class_audiostreamoggvorbis.html) descreve o início e o deslocamento do ciclo. A [API de reprodução](https://docs.godotengine.org/en/stable/classes/class_audiostreamplayback.html) permite produzir blocos para verificação. O [modo de áudio da Web](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html) merece conferência própria antes de atribuir ao navegador os resultados do desktop.

## Reproduzir os estudos

Execute na raiz do projeto. Para a análise da referência, use uma cópia local autorizada e o núcleo correspondente ao manifesto do percurso. Os sinais ficam apenas na pasta temporária. A reconstrução da maquete usa só as notas CC0. Requer Python com Pillow, NumPy, SciPy e SoundFile, além de FFmpeg com libvorbis. Defina `$core`, `$rom` e `$godot` com os caminhos locais. A pasta temporária precisa ser nova.

```powershell
$s = 'docs/evidence/e8_festivais/som'
$tmp = Join-Path $env:TEMP ('lunavale-som-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $tmp | Out-Null
python -X utf8 "$s/capturar.py" $core $rom "$tmp/pcm"
python -X utf8 "$s/analisar.py" "$tmp/pcm" "$tmp/feira.json"
python -X utf8 "$s/preparar_notas.py" "$tmp/notas"
python -X utf8 "$s/ensaio.py" "$tmp/notas" "$tmp/maquete"
Get-FileHash "$tmp/maquete/dois_enderecos.ogg", "$s/dois_enderecos.ogg"
$anterior = $env:APPDATA
$somAnterior = $env:LUNA_SOM_TEMP
try {
    $env:APPDATA = $tmp
    $env:LUNA_SOM_TEMP = $tmp
    & $godot --headless --audio-driver Dummy --path . --script "res://$s/perfil_lunavale.gd"
    & $godot --headless --audio-driver Dummy --path . --script "res://$s/provar_ensaio.gd"
    python -X utf8 "$s/ver_emenda.py" "$tmp" "$tmp/prova_resumo.json"
} finally {
    $env:APPDATA = $anterior
    $env:LUNA_SOM_TEMP = $somAnterior
}
```

