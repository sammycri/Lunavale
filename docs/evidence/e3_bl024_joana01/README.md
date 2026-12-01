# Posto comunitário de Joana na prévia da E3

Décimo quarto lote do BL-024. Abra `./tools/play.ps1 -E3Preview` e vá a Brejo Manso. O posto de Joana fica entre a oficina de Davi e a Casa das Marés. Uma placa aponta para o ramal da passarela que chega à porta.

Joana separa ervas na bancada, visita a passarela junto à Casa das Marés e retorna para trabalhar dentro quando chove. O banco acolchoado dá à sala um lugar de descanso. O caderno perto da bancada dá pistas para **Aromas do caminho** e registra o uso das ervas depois da entrega. A oferta, o aceite e a entrega são feitos pela conversa com Joana. [Planta e rotinas](../../../scripts/e3_joana_post.gd) · [Fachada](../../../assets/art/e3_brejo_manso/joana_wayside_post.geometry.json) · [Bancada](../../../assets/art/e3_brejo_manso/joana_herb_station.source.json) · [Banco](../../../assets/art/e3_brejo_manso/joana_rest_settle.source.json)

| Captura | Verificação |
| --- | --- |
| [Posto na passarela](01_posto_na_passarela.png) | Fachada, placa e porta entre a oficina e a Casa das Marés. |
| [Bancada](02_bancada.png) | Joana no posto de trabalho, banco e corredor livre. |
| [Entrega](03_entrega.png) | Cinco ervas consumidas e confirmação de 150 ouros. |
| [Caderno](04_caderno.png) | O registro da entrega reaparece ao carregar. |
| [Visita](05_visita.png) | Joana chega a pé à passarela junto à Casa das Marés. |
| [Trabalho na chuva](06_chuva_no_posto.png) | No horário da visita, Joana volta à bancada pela porta. |

O ensaio começou em Nova história. O caderno foi lido antes do aceite. As cinco ervas foram coletadas no mundo, o pagamento foi conferido e a partida foi salva e reaberta pelo título. O relógio foi ajustado para observar a rotina em tempo seco e na chuva natural do quarto dia. Os retestes cobriram o Remanso, a adoção de Lume, a oficina de Davi e o abrigo de Rony. [Teste com `--joana`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt) · [Regressões](regressoes.txt)
