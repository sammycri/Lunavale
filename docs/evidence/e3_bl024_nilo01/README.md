# Loja de sementes de Nilo na prévia da E3

Segundo lote do BL-024, integrado em 23/11/2026. Em `./tools/play.ps1 -E3Preview`, siga para o lado leste da praça e caminhe pela porta sob o toldo da loja de sementes. Nilo atende no balcão, faz uma pausa na praça e confere os canteiros do lado de fora. A chuva leva o atendimento para dentro no horário em que ele faria a pausa.

O balcão com caixa e livro de vendas, o armário de sementes e a bandeja de mudas foram criados para a loja. As bases deixam os corredores livres e a sobreposição do balcão permite passar por trás dele. A porta usa o batente da fachada existente como referência para colisão e travessia. As lojas de Nilo e Iara usam o mesmo carregamento de fachadas e interiores, com plantas, móveis e horários próprios. [Planta e horários](../../../scripts/e3_nilo_shop.gd) · [Balcão](../../../assets/art/e3_lunavale/nilo_counter.source.json) · [Armário](../../../assets/art/e3_lunavale/nilo_seed_cabinet.source.json) · [Mudas](../../../assets/art/e3_lunavale/nilo_seed_tray.source.json)

| Captura | Verificação |
| --- | --- |
| [Fachada](01_fachada.png) | Placa e acesso pela porta existente na praça. |
| [Loja](02_loja.png) | Balcão, armário, bandeja e corredores. |
| [Atrás do balcão](02a_atras_do_balcao.png) | Passagem a pé e transparência do móvel ao encobrir o jogador. |
| [Sementes](03_sementes.png) | Acesso ao comércio de Nilo pela conversa no balcão. |
| [Pausa](04_pausa_na_praca.png) | Volta pela porta da loja no horário de almoço. |
| [Abrigo](05_trabalho_abrigado.png) | Nilo no balcão ao meio-dia de um dia chuvoso. |

O teste entrou pela fachada, contornou o balcão, falou com Nilo, comprou quatro sementes de nabo por 48 ouros e conferiu que a compra não antecipa a obtenção da enxada. Salvou e recarregou dentro da loja, com a compra e o comerciante preservados. As duas travessias de Nilo foram medidas passo a passo, com verificação da chegada correspondente. O teste avançou o calendário pela rotina normal de descanso e comparou o mesmo horário em dia aberto e chuvoso. [Teste dos exteriores com `--nilo`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt)

A Banca de Iara e as quatro estradas da praça passaram no reteste. A abertura da E3 até o retorno da Aurora, a rota de fazenda e praça da E2 e as rotinas de Célia e Bento também passaram. [Regressões](regressoes.txt)
