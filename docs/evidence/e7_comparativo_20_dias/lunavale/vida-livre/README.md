# Duas jornadas de vida livre no Lago Sereno

Este ramo copia `manha-11.save` da [primeira passagem](../partida-inicial.zip) e abre **Continuar** na distribuição atual. Ele começa na fazenda às 7h02 do dia 11, com 501 ouros, um peixe e a vara já adquirida. O SHA-256 da manhã de origem é `65931313d84c0fd2048fdddbd6666ff1aff274fa9afb596928dc3be712ff9616`.

## Método

O [condutor](roteiro.gd) consultou a carta, as placas e os comandos visíveis. Usou a geometria da cena para caminhar entre saídas, soleiras, balcões, o píer e a cama, e para se aproximar dos moradores sem teleporte. A tecla de recolhimento foi pressionada quando o HUD mostrou **Recolha agora**. A espera percorreu o relógio natural da distribuição e cada dia virou pelo descanso em casa. A configuração testa um percurso assistido com perfis privados e entradas de jogo. A [sessão](sessao.sh) roda no Xvfb separado.

A sessão gráfica de 960 × 540 terminou com 17.144 entradas, 49.606 quadros de simulação e 22 observações registradas. Os dois descansos tiveram confirmação de gravação pelo jogo. [Recibo da sessão](rodada.json)

## Dia 11 · margem e pesca em tempo seco

- A ficha do lago indicou a Banca de Iara, o píer e o atendimento coberto em dias de chuva. Fui até a banca e pude entrar às 7h51. Havia material de pesca organizado, com a bancada vazia. Na margem, Iara explicou às 7h54 que procura a linha junto às estacas, onde a água escurece primeiro. A frase faz sentido ao sair do prédio e ver a água e os apoios do píer. [Ficha do Lago Sereno](11-carta-lago.png) · [Banca às 7h51](11-banca-margem-seca.png) · [Iara na margem](11-iara-na-margem.png)
- Lancei do extremo do píer e esperei o texto **AFUNDOU!** junto à boia e a chamada de recolher no HUD. Às 8h08, o card registrou **Lambari-de-cobre** e duas unidades na mochila. A animação mostrou o peixe junto à vara. Lume, adotado no progresso original, acompanhou do interior até o píer. [Fisgada](11-fisgada.png) · [Peixe recolhido](11-recolhimento.png)
- Voltei à praça na hora do almoço para procurar o vendedor de sementes. Às 12h20 a loja permitiu a entrada e o balcão estava vazio. Às 12h23, Nilo falou da pausa e da lista de compras na praça. Escolhi **Ver mercadorias e serviços** e o menu abriu naquele lugar. Consultei as mercadorias e conservei os 501 ouros. [Balcão vazio](11-nilo-balcao-no-almoco.png) · [Conversa na praça](11-nilo-na-praca.png) · [Menu de comércio na praça](11-comercio-na-pausa.png)
- Voltei ao píer. Às 18h33 a lanterna estava acesa, Sora estava na margem e Lume me acompanhava no píer. A volta passou pela estrada oeste até a praça e pela saída da fazenda. [Píer às 12h48](11-pier-antes-do-anoitecer.png) · [Píer às 18h33](11-lanterna-acesa.png)

## Dia 12 · banca e pesca em dia de chuva

- Voltei pelo mesmo caminho e às 7h51 encontrei Iara na bancada. A carta descreveu corretamente a rotina coberta. Iara abriu com a mesma frase sobre as estacas na margem. [Iara na banca](12-iara-na-banca.png)
- Pesquei do mesmo ponto e recolhi pelo aviso às 8h05. O card anunciou **Acará-de-vidro** às 8h06 e a mochila passou de três para cinco peixes. A espécie e seu desenho eram reconhecíveis sob a chuva. São duas capturas observadas em condições diferentes. [Recolhimento na chuva](12-recolhimento.png)
- Na volta à praça, Nilo estava atendendo atrás do balcão às 12h31. Ele comentou a estação e o prazo de colheita. O lote de quatro sementes de nabo custava os mesmos 48 ouros que o menu do dia anterior. Consultei os preços e fui descansar com os 501 ouros e os cinco peixes. A manhã gravada do dia 13 abriu às 7h02 na fazenda. [Nilo no balcão](12-nilo-no-balcao-chuva.png) · [Mercadorias](12-comercio-no-balcao.png) · [Manhã gravada](13-manha-gravada.png)

## Pontos reproduzíveis

1. **Balcão vazio com entrada livre.** Visitar a loja de Nilo às 12h20 de um dia seco e procurá-lo na praça. A pausa fica perceptível pelo ambiente e pela fala. O catálogo fica disponível com ele fora do balcão. O percurso abriu o catálogo e preservou o saldo. Um aviso junto à porta pode informar que Nilo está na praça e tornar a mudança de rotina mais fácil de ler.
2. **Rotina de chuva com a mesma abertura de Iara.** Comparar a conversa antes das 8h na margem em dia seco e na banca durante chuva. O mapa e a posição mudam corretamente. Uma fala sobre a água vista da janela ou as linhas molhadas daria consequência à mudança que a carta anuncia. As falas de Nilo já se distinguem entre a pausa e o balcão.
3. **Assunto opcional aparece cortado na conversa de Iara.** Nos dois encontros a ação principal e a despedida ficam inteiras em 960 × 540. **Gostos e lembranças** ocupa a segunda linha de assuntos e parte de seu botão fica sob o limite da rolagem. O contraste é fácil de reproduzir por qualquer uma das duas rotas.

A [revisão do BL-095](../../../e7_encontros_e_turnos/README.md) repetiu estas jornadas com falas por contexto, rolagem revista e consulta de preços na pausa de Nilo.
