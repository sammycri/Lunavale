# A mesa do Correio de Volta

**BL-107 · Brincadeira de Baltazar validada isoladamente em 05/12/2026.** O [filme de 19 segundos](mesa.mp4) mostra a mesa que o jogador manipula, da demonstração à impressão do postal. Ele acompanha as seis cartas, incluindo um engano e a recuperação. A imagem foi gerada pela Godot com as mesmas ilustrações e a mesma interface destinadas à campanha. Os instantes das ações foram programados. O clipe está sem áudio. A [especificação](../../design/brincadeiras.md) contextualiza as decisões. O [contrato de integração](../../design/integracao.md) separa a prova pública da mensagem particular para Célia.

![Mesa ilustrada com três malotes e o primeiro envelope](03_triagem.png)

## O que o visitante faz

Baltazar mostra uma carta que vai para o lago. O selo tem o mesmo barco da bolsa azul. Ver o exemplo, ir direto à remessa e voltar ao passeio são escolhas independentes. Nas seis cartas da primeira edição, o selo quadrado dá o destino. No segundo ano, três delas vêm devolvidas. O carimbo redondo mostra para onde devem voltar. Quem participou antes vê a marca que escolheu na última edição. A pessoa que faltou recebe o convite de estreia e a mesma explicação sobre devoluções.

O visitante pode tocar o malote ou levar o envelope até ele com o dedo. No teclado e no controle, escolhe a bolsa e confirma. Ler os sinais amplia a carta e identifica as duas marcas em palavras. Quando a escolha é correta, o papel entra pela boca do malote enquanto o próximo sai da pilha. Quando é incorreta, volta à mesma posição e Baltazar ajuda a encontrar a marca. A segunda dica é mais explícita. Uma carta que precisou de ajuda reduz o número de entregas de primeira uma única vez. A pilha pode ser concluída com qualquer resultado.

Na última entrega, o postal de Téo vem do lado direito da mesa para o centro. Os malotes cedem lugar aos carimbos. O visitante escolhe qual impressão quer guardar e pode experimentar outra antes de confirmar. A campanha recebe um único resultado público. Não há decisão sobre Célia nem leitura de dados privados na mesa. A confirmação da transação, a estante, a carta do ônibus e os reencontros são verificados pela integração da campanha.

| Momento | Quadro para inspecionar |
| --- | --- |
| Uma tentativa incorreta deixa a mesma carta disponível | [Papel devolvido](06_recuperacao.png) |
| No acerto, a borda do couro cobre a base do papel | [Inserção na boca](09_insercao.png) |
| O carimbo faz contato com a imagem do coreto | [Pressão](11_impressao.png) e [postal pronto](12_postal.png) |
| Outra edição muda a regra de leitura | [Carta devolvida](14_devolvida.png) |
| A apresentação se adapta ao espaço e ao dispositivo | [480 × 304 com texto grande](16_compacta.png) e [controle](18_controle.png) |

## Resultados de execução

| Prova | Resultado |
| --- | --- |
| [Regras e comandos](checks.json) | 2.258 verificações em 11 grupos, zero falhas. Incluem 18 percursos completos. Cruzamos primeiro e segundo ano, teclado remapeado, controle remapeado e toque, com três desempenhos. Todos os recibos passaram também pelo validador de dados da campanha. |
| Remessas | Em 32 anos de ensaio, cada lote preservou seis trajetos distintos, duas entregas em cada malote e uma carta comum no início. A partir do segundo, três devolvidas. A marca final está sempre à escolha do visitante. |
| Falha e retomada | Duas tentativas erradas na mesma carta, seguida de correção e cinco acertos diretos, resultaram em 83 pontos. Errar todas ainda permitiu guardar o postal. Acertar todas rendeu 100 e a distinção. Confirmar e cancelar emitiram seus sinais uma única vez. |
| Comandos reais da interface | Entrada pela janela da Godot com eventos de tecla, botão, analógico, toque, arrasto e mouse. Conferimos tecla remapeada, tecla anterior ignorada, retorno do foco ao teclado, dois dedos, perda de foco, cancelamento do sistema, clique duplo, mouse emulado, analógico mantido, pausa no meio de voo e sinal tardio de uma vista antiga. |
| Visual e movimento | [28 situações registradas](captura.json) e 571 quadros de filme a 30 fps. O [ensaio por pixels](medidas.json) passou em 19 verificações. Na inserção, 1.103 pixels mudaram na abertura e zero na região frontal do couro. Comparados ao postal em branco, os três carimbos alteraram somente o canto de 38 × 38 px. Os desenhos diferiram entre si em 261 a 288 pixels. |
| Clima e leitura | Avançar 0,51 s mudou 191 pixels apenas na abertura da lona sob chuva. Em tempo seco ou com efeitos reduzidos, a mesma comparação não mudou pixels. No quadro compacto, o carimbo e o selo da carta tiveram maior correspondência com os respectivos malotes em escala de cinza. Isso verifica as formas, sem atribuir percepção ou conforto a uma pessoa. Quatro tamanhos × duas opções de texto foram inspecionados quanto a cortes, sobreposições e acerto dos alvos. |
| Som | O registro confere os sinais `post_paper`, `post_slide`, `post_return` e `post_stamp`. Verificamos o instante de emissão em diferentes taxas de atualização. A síntese, a mixagem e a escuta dos efeitos são responsabilidade da frente de áudio. |
| [Desempenho isolado](perfil.json) | Em Godot 4.7.2 / OpenGL, RTX 3060 Ti, cada cenário teve 60 quadros de aquecimento e 360 amostras. Na triagem sob chuva, os percentis 95 foram 0,014 ms na atualização medida, 0,262 ms na renderização em CPU e 0,056 ms em GPU, com 87 chamadas de desenho. Vinte ciclos adicionais de abrir, jogar e fechar retornaram a 2 nós, zero órfãos e 6.574.749 bytes de texturas, iguais à linha de base aquecida. A medida cobre somente a mesa nessa máquina. |

Na primeira revisão gráfica, o texto ampliado foi cortado na janela compacta. Também era possível agir enquanto a próxima carta ainda se deslocava da pilha. Encurtamos as frases compactas, medimos as larguras de rótulo e fizemos a entrada da próxima carta acontecer durante a entrega da anterior. Assim o papel já está na posição certa quando aceita outro gesto. O malote, sua área de toque e o foco usam a mesma transformação de coordenadas. As amostras sob os carimbos usam o papel serrilhado dos envelopes. O shader da campanha não participa desta prova.

## Onde continuar no projeto

- [Regra de triagem](../../../../../scripts/festivals/post_round.gd) contém lotes, fases, tempos, erros e cálculo da pontuação. O resultado é `score`, `distinction` e `work`. A obra pública só contém `stamp`, `clean` e `returned`.
- [Mesa ilustrada](../../../../../scripts/festivals/post_table.gd) desenha as regiões do atlas, chuva, pilha, boca e impressão. `draw_keepsake(canvas, rect, stamp_id)` desenha o mesmo postal em qualquer tamanho, inclusive em casa.
- [Gestos e falas da mesa](../../../../../scripts/festivals/post_game.gd) ligam a regra às bolsas e ao postal. [Painel](../../../../../scripts/festivals/game_panel.gd) concentra foco, troca de dispositivo, suspensão e reconhecimento de gestos. A [entrada pública](../../../../../scripts/festivals/game_view.gd) expõe `begin`, `consume`, `request_back`, `set_suspended`, `snapshot` e os sinais de término/áudio.
- A prova integrada deve abrir a mesa a partir do mapa da campanha normal, confirmar o efeito no registro, visitar a estante depois de carregar, testar uma compra e distinguir cada escolha de correspondência privada. Esta frente isolada não verifica essas transações, nem dispositivos físicos ou satisfação humana.

## Repetir as provas

A partir do projeto, o [teste de estados e entradas](../../../../../tests/e8_post_activity_test.gd) usa controles do jogo. A [captura da mesa](../mesa_postal.gd) e o [perfil](../perfil_mesa.gd) podem usar o [desktop privado](../../base/capturar_windows.py) com perfil temporário. O comando abaixo mantém os dados de usuário separados e deixa todas as imagens em uma nova pasta temporária. A medição usa Python com Pillow. O adaptador de janela privada requer pywin32 e o filme requer FFmpeg.

```powershell
$godot = (Get-Command Godot_v4.7.2-stable_win64_console.exe).Source
$base = 'docs/evidence/e8_festivais'
$out = Join-Path $env:TEMP ('mesa-' + [guid]::NewGuid().ToString('N'))
$profile = Join-Path $out 'perfil-privado'
New-Item -Type Directory -Path $profile -Force | Out-Null
$oldData = $env:APPDATA
$oldReport = $env:LUNAVALE_E8_REPORT
try {
    $env:APPDATA = $profile
    $env:LUNAVALE_E8_REPORT = Join-Path $out 'checks.json'
    & $godot --headless --path . --script res://tests/e8_post_activity_test.gd
} finally {
    $env:APPDATA = $oldData
    $env:LUNAVALE_E8_REPORT = $oldReport
}
python "$base/base/capturar_windows.py" $godot "res://$base/jogos/mesa_postal.gd" $out --clip
python "$base/jogos/medir_mesa.py" $out
python "$base/base/capturar_windows.py" $godot "res://$base/jogos/perfil_mesa.gd" "$out/perfil"
ffmpeg -framerate 30 -i "$out/clip/%04d.png" -c:v libx264 -crf 15 -pix_fmt yuv420p -movflags +faststart -an "$out/mesa.mp4"
```
