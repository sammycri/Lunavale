# Abrigo de Rony em Brejo Manso na prévia da E3

Quinto lote do BL-024, integrado em 23/11/2026. Abra `./tools/play.ps1 -E3Preview`, siga ao sul de Lunavale e atravesse o Bosque pelo leste. A placa perto da entrada do Brejo indica o abrigo a nordeste da passarela. O mapa registra sua posição dentro do abrigo.

A sala combina tábuas, esteira e três móveis próprios. A mesa guarda as anotações da patrulha, o suporte reúne a capa, o lenço e o broquel, e a cama fica no canto de descanso. Rony atravessa a porta entre a patrulha e o abrigo, onde se recolhe à noite e trabalha durante a chuva. O encontro da história tem prioridade sobre a rotina de abrigo. [Planta e horários](../../../scripts/e3_rony_shelter.gd) · [Mesa](../../../assets/art/e3_brejo_manso/rony_patrol_table.source.json) · [Suporte](../../../assets/art/e3_brejo_manso/rony_cloak_stand.source.json) · [Cama](../../../assets/art/e3_brejo_manso/rony_patrol_cot.source.json)

| Captura | Verificação |
| --- | --- |
| [Chegada](01_chegada.png) | Placa do abrigo na passarela oeste. |
| [Chuva](02_chuva.png) | Entrada pela fachada em um dia chuvoso do calendário. |
| [Interior](03_interior.png) | Mesa, cama, suporte e posição de trabalho de Rony. |
| [Mapa](04_mapa.png) | Nome do abrigo e localização em Brejo Manso. |
| [Entrega](05_entrega.png) | Conclusão do pedido dos ensopados e recompensa de 240 ouros. |
| [Rastros na chuva](06_rastros_na_chuva.png) | Rony chega ao posto de investigação durante o capítulo ativo. |

O ensaio principal começou em Nova história e avançou três noites pelo calendário para observar a chuva. Mediu as travessias de Rony passo a passo, entrou atrás dele, contornou a mesa e recarregou dentro do abrigo. A conversa revelou a pista da Aurora. O jogador aceitou **Patrulha de barriga cheia**, entregou dois ensopados do estoque inicial e recebeu 240 ouros uma vez. Quando o tempo abriu, o jogador e Rony voltaram à passarela pela porta. A pista obtida no abrigo permitiu entrar na mina e regressar pela escadaria. [Teste com `--rony`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt)

A variante `--rainy-patrol` preparou o capítulo de reencontro para isolar sua prioridade. Rony saiu do abrigo fisicamente, voltou aos rastros e transmitiu a pista na chuva. O percurso principal da campanha chega ao capítulo pelos objetivos normais. A regressão da Casa das Marés verificou que a porta depende da adoção de Lume. Os mapas de navegação compartilham a geometria de margem e píer e dispensam a rasterização dos terrenos invisíveis. [Resultado gráfico da patrulha](validacao_patrulha.txt) · [Regressões](regressoes.txt)
