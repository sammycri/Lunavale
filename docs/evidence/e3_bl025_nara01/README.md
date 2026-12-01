# Caminhada e corda de Nara na E3

Nara tem repouso, partida, caminhada e parada nas oito direções na prévia `./tools/play.ps1 -E3Preview`. As vistas cardinais usam a arte original de Nara. As diagonais e as poses com a corda foram desenhadas com o ImageGen integrado. A bandana e o cabo acompanham a direção da personagem. Na vista noroeste, o cabelo oculta as pontas da bandana. [Oito vistas](oito_vistas.gif) · [Prancha de passadas](paradas_e_passadas.png) · [Arte e prompts](../../../assets/art/e3_nara/provenance.json)

## Casa, cais e oficina

Os ensaios seguiram Nara pelas portas da moradia e da oficina. Durante o horário do cais, ela chega à margem a pé. Na chuva, volta ao casco. Na oficina, ela puxa o trecho solto da corda, enrola a volta e baixa o rolo. O gesto começa depois da parada e se interrompe durante a conversa. [Passo sudeste em jogo](passada_sudeste.png) · [Nara no cais](nara_no_cais.png) · [Corda na oficina](corda_na_oficina.gif) · [Oficina na chuva](oficina_na_chuva.png)

## Verificação

O Godot percorreu 24 trechos retos e 21 viradas a 30, 60 e 144 Hz, incluindo uma retomada após parada curta. Das 21 viradas, 19 mantiveram o mesmo apoio, com oscilação projetada de até 1,41 px. A partida e a parada foram verificadas nas oito vistas. A entrega do pedido, a recarga, a saída pelo cais e a rotina de Iara no mesmo mapa também passaram. [Percurso gráfico](grafico.txt) · [Percurso sem janela](sem_janela.txt) · [Rotina residencial](casa.txt) · [Reteste de Iara](iara.txt) · [Reteste de Rony](rony.txt)

O atlas de locomoção de Nara é carregado quando ela e o jogador estão na mesma região. O percurso conferiu a liberação do atlas ao sair da região. [Auditoria das poses](auditoria.txt)

## Conversa na oficina

Ao falar com Nara na oficina, ela mostra no retrato a ponta desfiada de uma corda. Cada gesto tem três poses e mantém a última enquanto o jogador escolhe a resposta. O assunto muda conforme o pedido avança. As opções de aceitar e entregar continuam no menu de pedidos. A opção “Outros assuntos” dá acesso às interações habituais da moradora. [Gestos em jogo](conversa01/antes_e_depois.gif) · [Ponta desfiada](conversa01/ponta_desfiada.png)

Com o pedido aceito e as fibras na mochila, Nara confirma que o material serve e aguarda a entrega. Entregar consome oito fibras, rende 120 ouros e mostra o recibo. Nara então ergue o nó reforçado. A fala e a conclusão aparecem novamente após recarregar a partida, com as mesmas quantidades de fibras e ouro. [Nó reforçado](conversa01/no_reforcado.png) · [Recibo](conversa01/entrega.png) · [Percurso gráfico](conversa01/grafico.txt) · [Percurso sem janela](conversa01/sem_janela.txt) · [Reteste da pescaria de Iara](conversa01/iara.txt)
