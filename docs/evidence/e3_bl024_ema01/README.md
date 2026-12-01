# Casa das Marés na prévia da E3

Sexto lote do BL-024. Abra `./tools/play.ps1 -E3Preview` e siga pela passarela leste de Brejo Manso. Ema fica do lado de fora antes da adoção. Depois de derrotar o guardião do piso 4, interaja com a casa levando seis madeiras e um peixe. A adoção de Lume abre a soleira para Ema e para o jogador.

O armário reúne a louça de Ema, a toalha e os panos secos. A cesta de junco tem manta costurada e um peixe de tecido. O tapete retoma os juncos da margem e a barra das paredes acompanha os verdes da fachada. A casa preserva cama, fogão, baú e a interação no cantinho de Lume. [Planta e rotina](../../../scripts/e3_tidal_cottage.gd) · [Armário](../../../assets/art/e3_brejo_manso/ema_linen_cabinet.source.json) · [Cesta](../../../assets/art/e3_brejo_manso/lume_reed_bed.source.json)

| Captura | Verificação |
| --- | --- |
| [Ema antes da adoção](06_ema_antes_da_adocao.png) | Ema atende do lado de fora com a soleira fechada. |
| [Soleira](07_soleira.png) | A porta abre quando Lume é acolhido. |
| [Interior](08_interior.png) | Casa em escala de jogo com Ema no armário e Lume junto ao jogador. |
| [Cesta](09_cesta.png) | Interação do cantinho de Lume. |
| [Pedido](10_entrega.png) | Recibo de **Um canto seco**, com dez madeiras e 130 ouros. |
| [Chuva](11_retorno_na_chuva.png) | A chegada à casa no quarto dia do calendário. |
| [Trabalho abrigado](12_panos_na_chuva.png) | Ema volta ao armário no horário em que faria a pausa externa. |

O ensaio abre uma Nova história, pega a vara com Iara e pesca no Remanso. A madeira reunida e a vitória sobre o guardião do piso 4 foram preparadas no progresso isolado para testar a condição de adoção. A tentativa anterior ao guardião preserva os materiais. Depois da adoção, o teste mede as travessias de Ema pela soleira, passa atrás do armário, abre o cantinho de Lume, verifica o mapa e recarrega a mesma partida. O pedido recebe dez madeiras preparadas para a entrega. O teste posiciona o relógio na pausa seca e avança três dias pelo calendário para comparar a mudança de rotina na chuva. [Teste com `--ema`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt) · [Regressões](regressoes.txt)
