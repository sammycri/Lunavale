# Fazenda do Recomeço na prévia da E3

Sexto lote do BL-023, integrado em 23/11/2026. Na prévia `./tools/play.ps1 -E3Preview`, Nova história começa na fazenda. O caminho a oeste da casa leva ao pomar. A caixa de vendas fica a leste dos canteiros, em um recuo da estrada da praça. As placas e o mapa indicam esses destinos.

As quatro macieiras usam um sprite original, com contato no pé do tronco e transparência das copas durante a passagem por trás. A caixa de vendas ganhou cobertura, base própria e ponto de interação diante do balcão. As duas artes têm pivô e área de contato registrados junto aos arquivos. [Macieira, geometria e prompt](../../../assets/art/e3_farm/orchard_apple.geometry.json) · [Caixa de vendas, geometria e prompt](../../../assets/art/e3_farm/harvest_box.geometry.json) · [Composição da fazenda](../../../scripts/e3_farmstead.gd)

| Captura | Verificação |
| --- | --- |
| [Pomar](01_pomar.png) | Trilha a partir da casa e posição das macieiras. |
| [Sob a copa](02_sob_a_copa.png) | Passagem atrás da árvore e transparência da copa. |
| [Canteiro](03_canteiro.png) | Enxada do baú aplicada à célula indicada. |
| [Caixa de vendas](04_caixa_de_vendas.png) | Balcão acessível pela frente e sinalização na estrada. |
| [Interface de venda](05_interface_de_venda.png) | Abertura da interação a partir do balcão. |
| [Estrada leste](06_estrada_leste.png) | Ligação visual e travessia para Lunavale. |
| [Mapa](07_mapa.png) | Posição atual e referências da fazenda. |

O ensaio gráfico começou no título, verificou a colisão do tronco, entrou na casa para buscar a enxada, preparou um canteiro, abriu a interação da caixa de vendas e atravessou a estrada até a praça. Ao voltar, salvou e recarregou com o canteiro preservado. Foram 2.135 quadros simulados e 2.697 eventos de entrada. [Teste dos exteriores com `--farm`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt)

O teste da abertura na prévia da E3 também passou desde a partida sem ferramentas até a colheita dos três nabos, a entrega da missão e o retorno da Aurora. A rota de fazenda e praça da E2 passou em 120 verificações. O cultivo usa os 48 canteiros da fatia. A ampliação da área de cultivo e as árvores frutíferas jogáveis seguem no BL-041. [Teste da abertura](../../../tests/test_e2_opening_story.gd) · [Regressão da rota E2](../../../tests/test_e2_farm_town.gd)
