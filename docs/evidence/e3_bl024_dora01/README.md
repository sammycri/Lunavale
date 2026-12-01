# Cozinha de Dora na prévia da E3

Sétimo lote do BL-024. Abra `./tools/play.ps1 -E3Preview`, entre em Lunavale e siga a alameda a sudeste do poço. A fachada tem a porta sob o toldo vermelho. A sala reúne fogão de pedra, bancada com tigelas e mesa de refeições. O caminho até o batente aparece na praça e no mapa.

O fogão abre o caderno de receitas. Dora recebe o jogador na cozinha, sai para fazer a pausa perto da mesa comunitária e volta à bancada quando chove. A compra e o preparo de refeições usam as transações do jogo. A entrega comunitária continua na praça. [Planta e rotina](../../../scripts/e3_dora_kitchen.gd) · [Fachada e batente](../../../assets/art/e3_lunavale/dora_kitchen_front.geometry.json) · [Bancada](../../../assets/art/e3_lunavale/dora_prep_island.source.json) · [Fogão](../../../assets/art/e3_lunavale/dora_stone_hearth.source.json) · [Mesa](../../../assets/art/e3_lunavale/dora_meal_table.source.json)

| Captura | Verificação |
| --- | --- |
| [Fachada](01_fachada.png) | Caminho de pedra, placa e batente ao sul do poço. |
| [Contorno da bancada](02_contorno_da_bancada.png) | O jogador anda atrás da bancada. A oclusão revela seus pés. |
| [Receita](03_receita.png) | Preparo de ensopado no fogão de Dora. |
| [Comércio](04_comercio.png) | Dora tem ensopado à venda por 98 ouros. |
| [Mesa comunitária](05_mesa_comunitaria.png) | A entrega da comunidade permanece na praça. |
| [Trabalho na chuva](06_trabalho_na_chuva.png) | Dora volta a trabalhar na bancada durante a pausa habitual. |

O ensaio começa em Nova história e atravessa a porta por movimento. A verificação de contato cobre o embasamento da fachada e os apoios dos móveis. O teste prepara um nabo e uma erva no progresso isolado para exercitar a receita, compra outro ensopado pelo comércio e recarrega a partida no mesmo cômodo. Em seguida mede a saída de Dora da cozinha e sua volta na chuva do quarto dia, com o relógio posicionado no horário da pausa. A abertura da campanha também foi repetida para verificar seu cultivo, preparo de comida na fazenda e retorno da Aurora. [Teste com `--dora`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt) · [Regressões](regressoes.txt)
