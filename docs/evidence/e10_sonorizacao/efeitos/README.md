# Os materiais da rotina, da água e da mina

[Ouvir a montagem de 13 segundos](materiais.ogg) · [Receitas do estúdio](estudio.py) · [Catálogo das 161 tomadas](tomadas.json) · [Teste na campanha](../../../../tests/test_e10_material_audio.gd) · [Resultado](resultado.json)

A sonorização dos festivais inspirou a separação dos gestos em preparação, contato e consequência. A fazenda começa com sons próximos e movimentos pequenos. A terra tem um corpo macio e alguns grãos depois do corte. Na colheita entram folhas e uma fibra curta cedendo. A parte audível do regador acompanha a água que de fato molha a célula. Passadas em terra, relva, madeira e pedra revezam quatro tomadas por material no passo da animação. A ferraria de Bento tem piso de lajes. O canto de cerâmica da sala de Célia ocupa a área correspondente na gravura da E8. As outras partes da sala soam como madeira.

Na Aurora, o peso do contato segue sendo rocha. Cobre, ferro e cristal alteram a ressonância do corpo e a textura dos fragmentos. O golpe que lasca a rocha é curto. O que a quebra soma uma camada mais grave e a dispersão dos pedaços. Recolher a pilha toca separado depois que os itens entram na mochila. A espada tem ar durante o gesto, impacto no contato, metal no bloqueio e corpo na derrota. Dano ao protagonista, aviso de criatura, alerta do guardião e os três perigos de piso têm sinais próprios. Cuspideira e escavador usam seus sons de ação. Os demais perfis continuam com as assinaturas de ataque existentes.

Na pescaria, a linha passa pelo ar no lançamento e a boia toca a água uma vez na primeira espera. Belisco e mordida têm intensidade e contornos diferentes. A mordida recebe prioridade no conjunto de vozes. A captura confirmada combina água e duas ressonâncias breves. Uma recolhida precoce tem o mecanismo da carretilha e o escape tardio tem um respingo descendente. O cancelamento padrão mantém a discrição da troca de contexto. Rede e peixe já se distinguem pelo material e pelo desenho do fechamento.

O gesto de mudar itens toca depois de a posição mudar. A família do baú só toca depois da transferência. O balcão soa diferente ao receber e ao entregar mercadorias. As portas têm contato de madeira quando se atravessam cômodos. A mochila usa um fecho de couro e as folhas do diário e da carta compartilham papel. Os efeitos de interação seguem o volume de Efeitos.

## Como os sons foram desenhados

As tomadas combinam texturas filtradas, ressonadores e pequenos fragmentos com ataques e caudas separados. A variação é determinística para cada família. Cada efeito tem de duas a quatro versões. São 55 efeitos, 161 arquivos e cerca de 3,76 MB em PCM mono de 44,1 kHz antes da importação. Cada assinatura e pico foi conferido. O lote usa síntese original e dispensa bibliotecas externas de efeitos.

O [catálogo de execução](../../../../scripts/audio/gameplay_cues.gd) determina as tomadas, a prioridade e o intervalo mínimo dos eventos suscetíveis a rajadas. Os ganchos permanecem junto dos resultados da ação. O limiar de saturação da fila protege mordida, alerta e dano. Cenas históricas usam o banco e as atribuições anteriores. Áudio obrigatório à compreensão mantém aviso visual.

## Ouvir e reproduzir

A montagem separa três frases. Nos primeiros quatro segundos se ouvem passos, enxada, sementes, água, colheita e baú. A frase seguinte acompanha lançamento, boia, belisco, mordida e captura, de 4,43 s até 7,44 s. Depois vêm passos de pedra, rocha, cobre, quebra, coleta e a sequência de combate. As tomadas são as mesmas do jogo. Os intervalos do trecho foram escolhidos para comparar texturas. Uma gravação com os canais simultâneos exige executar a partida.

A partir da pasta principal, rode o estúdio com Python, NumPy e SciPy. A lista com `--playlist` usa também FFmpeg e libvorbis.

```powershell
$e10 = 'docs/evidence/e10_sonorizacao/efeitos'
python -X utf8 "$e10/estudio.py"
python -X utf8 "$e10/escutar.py" --playlist
```

A prova na campanha abre o modo normal em perfil isolado. Usa ponteiro, toque simulado, controle e teclado no cultivo. Na pesca, lança no lago, acompanha cada fase e aguarda o sinal que permite recolher. Na mineração e no combate, usa alvos preparados para repetir o contato. O [relatório geral](../README.md) registra as provas de mixagem, as limitações e o conjunto de trilhas. O ensaio em Godot 4.7.2 passou em 230 verificações, incluindo a leitura das 161 tomadas, com perfil isolado e saída Dummy. Repetimos também as provas de áudio da E2, combate da Aurora e ciclo de corte de árvore. A inspeção do som em aparelhos e as sessões humanas continuam com os critérios de escuta e conforto do projeto.
