# Do convite à resposta de Célia

No piloto do **Correio de Volta**, o mesmo postal atravessou cinco cenas. Téo ajudou a carimbá-lo na praça. Uma cópia foi para a grade do coreto, outra para a estante da Casa do Recomeço. Após uma noite de sono e duas aberturas de “Continuar”, ainda era possível identificar a marca de folha escolhida pelo jogador. A carta para Célia seguiu separada até a conversa do café.

A primeira jornada usou a campanha candidata em um perfil descartável. A [prova de percurso](jornada.json) identifica a base utilizada pelo campo `release`. O mesmo roteiro aceita `--release` para exercitar diretamente a campanha publicada. O aceite da imagem em movimento e dos tempos de quadro cabe à avaliação conjunta da praça.

## A jornada de cinco dias

A automação consultou a geometria para planejar caminhadas e os rótulos para navegar. Partiu de “Nova história”, pulou o filme pelo comando da interface e usou a cama em quatro noites. Todas as trocas de região ocorreram por caminhada. Dia, hora, posição, saldo, mochila e resultados evoluíram pelas ações da campanha. O tempo da simulação avançou em passos de 1/30 s. A rodada recebeu o mesmo intervalo durante cada animação. O ensaio gráfico percorreu **25 momentos, 2.652 entradas e 331,2 segundos simulados**. Passou pelas 61 verificações incluindo as capturas. O percurso sem renderização teve 36 verificações funcionais.

| Quando | O que aconteceu |
| --- | --- |
| Dia 3, 7h04 | Na varanda, Baltazar deixou [um convite datado](quadros/01-convite.png). O selo mostra a mala aberta. A legenda situa a festa no lado da praça que se alcança vindo da fazenda. |
| Dia 4, 7h16 | Na praça, a mala estava em preparação. A resposta indicou a abertura às 10h. O personagem esperou no local até que o relógio chegasse à hora. |
| Dia 4, 10h | O jogador viu a demonstração, mandou a terceira carta para a bolsa errada, recebeu a carta de volta e corrigiu o destino. Após seis entregas, escolheu a folha e guardou o postal. Foram 5 de 6 de primeira, 83 pontos. O relógio continuou marcando 10h. |
| Dia 4, 10h02 | Na [banca de Amélia](quadros/03-banca.png), passou da inspeção para a confirmação. Pagou 48 ouros pelo papel e 24 pelo biscoito. O saldo passou de 140 para 68. O papel ficou disponível na estante e um biscoito entrou na mochila. |
| Dia 4, 10h04 | O personagem atravessou a rua, lembrou da mensagem que não enviou no ônibus e [convidou Célia para um café](quadros/convite-cafe.png). |
| Dia 4, manhã e tarde | Baltazar, Amélia e Téo atenderam na primeira parte da festa. Célia ocupou o posto de Téo à tarde. A conversa de cada morador abriu junto de seu corpo no mapa. |
| Dia 4, 13h13 | Na [grade do coreto](quadros/coreto.png), a folha impressa já estava visível. A prova pública abre na edição selecionada. A compra de papel e a carta particular ficam fora da visão da praça. |
| Dia 4, 13h33 | O [álbum em casa](quadros/estante.png) reuniu a folha impressa e o papel de andorinhas comprado. O postal pode ser virado. |
| Dia 5, 7h27 | Depois de dormir, criar outra instância da campanha e usar “Continuar”, o jogador encontrou Célia e [respondeu sobre o açucareiro](quadros/celia-2.png). Outra instância carregou a carta com a conversa marcada como ouvida. |

A coleta de imagens da jornada preservou a tela inteira. Um segundo ensaio detalhou **22 vistas do painel** com a imagem recortada no limite da janela ilustrada. Nessa segunda prova as posições foram preparadas para isolar a apresentação. Os toques passaram pelo viewport, com as duas compras efetivadas pela campanha. O [recibo da apresentação](paineis.json) registra o estado normal e o compacto de cada etapa. A [relação das imagens](quadros.json) indica origem, resolução e SHA-256 de cada amostra arquivada.

## Decisões verificadas

- A abertura inclui as 10h e termina às 16h em ponto. O convite fica disponível na véspera e no próprio dia até o encerramento. A mala mantém uma resposta sazonal em outros dias. Ler ou sair de uma atividade preserva o percurso e a carteira.
- A participação cria [uma peça assinada](quadros/08-postal.png) mesmo com enganos. Em outra rodada, o melhor desempenho é guardado. A substituição da peça exposta depende de [uma escolha entre as duas](quadros/09-escolha-compacto.png). O próximo ano conserva a edição anterior e introduz cartas devolvidas.
- A [banca após a compra](quadros/06-outra-escolha.png) dá foco ao item disponível. O papel pode ser examinado depois da aquisição. O [biscoito de selo](quadros/07-biscoito-compacto.png) explica preço, destino e efeitos antes de cobrar. São três unidades por edição e uma compra de papel por campanha.
- Uma tentativa antiga não consegue cobrar outra vez após a janela ser substituída. Falha de gravação desfaz o pagamento e a entrega. O resultado do jogo pode ser reenviado após falha de disco sem repetir a rodada. A confirmação ocorre depois da escrita.
- A carta privada exige passar pela escrivaninha. É possível jogar sem escrevê-la e escrevê-la sem jogar. A leitura pública recebe apenas a obra e o histórico de seus anos. A estante mostra também a peça de Amélia.
- Os botões da banca têm nomes acessíveis com o preço, o estoque ou a marca escolhida. O ensaio da interface inclui segundo dedo, toque cancelado, ponteiro emulado, perda de foco, redimensionamento e tentativa de pagar duas vezes. O foco volta à oferta inspecionada. Os avisos de coleta ficam fora dos painéis de festa.

## Validações e limites

| Prova | Resultado no piloto |
| --- | --- |
| `tests/test_festival_book.gd` | 254 verificações de dados, datas, estoque, mochila, isolamento da carta, gravação e restauração. |
| `tests/test_festival_visit.gd` | 137 verificações da integração. Prepara horários e posições, usa entradas reais para jogar quatro partidas de duas edições e cobre falhas de gravação e chamadas atrasadas. |
| `tests/test_festival_counter.gd` | 59 verificações, incluindo 48 combinações de conteúdo e dimensões com texto ampliado. |
| `passeio.gd` | 439 verificações gráficas, incluindo tamanho dos textos nas capturas de 704 × 448 e 432 × 280. |
| `tests/test_festival_inventory.gd` | O inventário identificou as dez folhas de arte em distribuição e os 41 recortes no ensaio inicial. Ocupação estimada de 3.514.352 bytes em RGBA8 sem mipmaps. O teste segue os atlas ativos. |
| `tests/test_save_v5.gd`, `tests/test_save_v5_compatibility.gd`, `tests/test_item_catalog.gd` | Passaram 180 verificações do progresso atual, 131 de compatibilidade com um progresso histórico e 714 do catálogo. |

As imagens foram feitas com a Godot 4.7.2, OpenGL 3.3 e uma RTX 3060 Ti em área de trabalho Win32 privada. A jornada demonstra acesso e funcionamento por entradas simuladas. Descoberta espontânea, avaliação subjetiva, leitura por tecnologia assistiva, telas físicas e desempenho sob carga têm escopos próprios. O som e a fluidez da praça têm provas específicas. Não foi produzido instalador.

## Repetir

Na raiz do projeto, estes comandos geram novas capturas em diretórios temporários. Para a validação após integração na campanha principal, adicione `--release` depois de `--photos`. A versão sem esse argumento avalia a base do piloto.

```powershell
$godot = (Get-Command Godot_v4.7.2-stable_win64_console.exe).Source
$raiz = 'docs/evidence/e8_festivais'
$id = [guid]::NewGuid().ToString('N')
$jornada = Join-Path $env:TEMP "jornada-$id"
$paineis = Join-Path $env:TEMP "paineis-$id"
python -X utf8 "$raiz/base/capturar_windows.py" $godot res://tests/test_festival_journey.gd $jornada --photos
python -X utf8 "$raiz/base/capturar_windows.py" $godot "res://$raiz/integracao/passeio.gd" $paineis
```

Para renovar os recibos desta pasta após inspecionar as imagens, execute `python -X utf8 "$raiz/integracao/documentar.py" $jornada $paineis`. O programa verifica o resultado das duas execuções antes de copiar a seleção de imagens. Para os testes funcionais, use `& $godot --headless --path . --script res://tests/test_festival_visit.gd`, trocando o nome do script conforme a tabela. A compatibilidade histórica exige uma pasta nova informada por `-- "--evidence-root=res://test-results/compat-$id"`.
