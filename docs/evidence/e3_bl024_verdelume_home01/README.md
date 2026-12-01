# Moradias em Verdelume

## Flora e Caio

O quarto de Flora fica a oeste do viveiro. O aparador ao lado da cama guarda um livro de flores prensadas e a prensa de madeira. Caio usa o quarto a leste do apiário. No baú dele ficam um modelo de colmeia e um cachecol. Os dois moradores caminham do trabalho ao quarto pelo batente interno e retomam a atividade pela manhã. [Planta do viveiro](../../../scripts/e3_flora_conservatory.gd) · [Aparador de Flora](../../../assets/art/e3_verdelume/flora_bedside_press.source.json) · [Planta do apiário](../../../scripts/e3_verdelume_apiary.gd) · [Baú de Caio](../../../assets/art/e3_verdelume/caio_hive_models_chest.source.json)

| Captura | Verificação |
| --- | --- |
| [Quarto de Flora](viveiro_apiario/01_quarto_de_flora.png) | A passagem entre o viveiro e a área de descanso está livre. |
| [Retorno ao viveiro](viveiro_apiario/02_flora_no_viveiro.png) | Flora volta à bancada e a loja vende sementes após recarregar. |
| [Quarto de Caio](viveiro_apiario/03_quarto_de_caio.png) | A cama e o baú têm contato próprio e deixam passagem. |
| [Caderno de Caio](viveiro_apiario/04_caderno_de_caio.png) | Após o amanhecer, o morador voltou à bancada e o caderno da aula abre. |

## Inês

A casa fica a leste do apiário, pelo ramal norte da trilha. O baú guarda o cesto de coleta e um xale. Inês passa pela varanda numa noite seca, recolhe-se pela porta e volta ao apiário pela mesma trilha ao amanhecer. [Planta da casa](../../../scripts/e3_ines_home.gd) · [Fachada e soleira](../../../assets/art/e3_verdelume/ines_cottage_front.geometry.json) · [Baú de coleta](../../../assets/art/e3_verdelume/ines_collecting_chest.source.json)

| Captura | Verificação |
| --- | --- |
| [Varanda](ines/01_varanda_de_ines.png) | A placa, o ramal e a soleira indicam o acesso. |
| [Interior](ines/02_bau_e_descanso.png) | Inês chega à cama e a base do baú obstrui somente os pés do móvel. |
| [Triagem do dia seguinte](ines/03_triagem_de_manha.png) | A moradora retorna ao posto e o lote seco continua registrado. |

Os ensaios partiram de Nova história em pastas de progresso temporárias e ajustaram o relógio para acompanhar as travessias. A recarga preservou as posições dentro das três moradias e o registro da triagem. O ensaio comprou uma semente de cenoura no viveiro depois que Flora voltou do quarto. Os retestes abrangem Verdelume, o Bosque, a entrega de flores no viveiro e o pedido de vaga-lumes no apiário. As poses de descanso e a agenda completa seguem no BL-025 e no BL-026. [Ensaio de Flora e Caio](viveiro_apiario/validacao_grafica.txt) · [Ensaio de Inês](ines/validacao_grafica.txt) · [Regressões](regressoes.txt) · [Ensaios `--verd-rest` e `--ines-home`](../../../tests/test_e3_exteriors.gd)

