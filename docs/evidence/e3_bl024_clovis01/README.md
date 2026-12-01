# Oficina de Reparos em Pedra Clara

Vigésimo primeiro lote do BL-024. Na prévia da E3, a oficina fica entre o Posto dos Mineiros e o guincho. A placa e o piso indicam a entrada. O ensaio deste lote usou a vitória sobre o guardião do oitavo piso como marco de abertura. [Planta](../../../scripts/e3_clovis_workshop.gd) · [Fachada](../../../assets/art/e3_pedra_clara/clovis_repair_front.geometry.json) · [Bancada](../../../assets/art/e3_pedra_clara/clovis_repair_cradle.source.json) · [Estante](../../../assets/art/e3_pedra_clara/clovis_instrument_rack.source.json)

A bancada mostra o progresso de cada componente e aponta a origem da engrenagem, do selo e do chip. O reparo usa a receita da campanha, consome as peças numa única ação e salva Clóvis desperto. O mostrador muda, Clóvis começa a se deslocar e a primeira conversa registra o despertar.

| Captura | Verificação |
| --- | --- |
| [Oficina fechada](01_oficina_fechada.png) | Fachada, sinalização e motivo do acesso fechado. |
| [Clóvis dormente](02_clovis_dormente.png) | Entrada pelo batente, corredor da bancada e posição de repouso. |
| [Peça pendente](03_peca_pendente.png) | Lista de peças e reparo indisponível com o chip ausente. |
| [Clóvis desperto](04_clovis_desperto.png) | Mostrador ativo, mudança de posição e recibo do reparo. |
| [Conversa após recarga](05_conversa_depois_da_recarga.png) | Primeira fala, após voltar pelo menu principal e escolher Continuar. |

O ensaio usa Nova história com progresso isolado. O teste prepara o marco do guardião e os materiais para validar o serviço, o consumo exato, a recarga, a conversa única e a volta à superfície de Pedra Clara. O [percurso posterior do BL-033](../e4_bl033_camara_azul01/README.md) acrescenta a descoberta na Câmara Azul e a transferência física. A soleira passa a abrir com a chegada de Clóvis em jornadas que iniciaram o resgate. O arquivo de Amélia foi retestado com o diálogo de linhagem dentro da oficina. [Teste com `--clovis-workshop`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt) · [Regressões](regressoes.txt)
