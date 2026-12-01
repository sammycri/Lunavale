# Observatório de Sora na prévia da E3

Décimo segundo lote do BL-024. Abra `./tools/play.ps1 -E3Preview` e vá ao Lago Sereno. Siga a trilha a leste do Santuário das Águas até o observatório com cúpula azul. O caderno fica ao lado da mesa. Na margem oeste, perto do píer, a placa **Observar as águas** permite consultar e anotar a condição atual.

O caderno distingue corrente diurna, noite seca e chuva. Ao anoitecer com tempo seco, quatro pontos de luz pulsam sobre a água. Sora cruza a soleira entre o observatório e a margem. Na chuva, ela retorna à mesa. O jogador escolhe quando registrar a observação. As três entradas persistem após carregar a partida e o capítulo segue no mesmo ponto. [Planta, rotinas e observações](../../../scripts/e3_sora_observatory.gd) · [Fachada](../../../assets/art/e3_lago_sereno/sora_observatory_front.geometry.json) · [Luneta](../../../assets/art/e3_lago_sereno/sora_lake_telescope.source.json) · [Mesa de cartas](../../../assets/art/e3_lago_sereno/sora_shore_desk.source.json)

| Captura | Verificação |
| --- | --- |
| [Fachada](01_fachada.png) | Trilho de acesso e soleira a leste do santuário. |
| [Interior](02_interior.png) | Sora junto à mesa, luneta, janela e corredor até a porta. |
| [Caderno diurno](03_registro_diurno.png) | Primeira anotação feita por escolha do jogador. |
| [Luzes na margem](04_luzes.png) | Sora e os pontos de luz em água não caminhável. |
| [Caderno na chuva](05_caderno_na_chuva.png) | As três condições no caderno depois de salvar e recarregar. |

O ensaio gráfico começou em Nova história e percorreu o mapa com entradas de jogo. O teste ajustou o relógio para comparar as faixas de rotina e usou a chuva do quarto dia do calendário. As regressões confirmaram a rota do lago e os serviços da oficina, incluindo a amarra no píer. [Teste com `--sora`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt) · [Regressões](regressoes.txt)
