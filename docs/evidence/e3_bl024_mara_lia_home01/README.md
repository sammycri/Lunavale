# Moradias de Mara e Lia

## Mara em Pedra Clara

O quarto fica ao norte do ateliê, pela passagem ao lado da estante. O armário guarda um caderno de desenho e uma pedra com fissura ao natural. Mara passa pela bancada, pelo pátio e pelo mirante antes de preparar as amostras e se recolher. [Planta e horários](../../../scripts/e3_mara_workshop.gd) · [Armário, origem e prompt](../../../assets/art/e3_pedra_clara/mara_fault_study_chest.source.json)

| Captura | Verificação |
| --- | --- |
| [Passagem](mara/01_passagem_para_o_quarto.png) | A porta interna separa o quarto do ateliê. |
| [Quarto](mara/02_quarto_de_mara.png) | Cama e armário de estudos pessoais no interior. |
| [Recarga](mara/03_recarga_com_pedido.png) | Continuar mantém o quarto, Mara e o pedido aceito. |
| [Mostruário](mara/04_mostruario_apos_entrega.png) | A etiqueta muda após entregar os cristais e receber a recompensa. |

O ensaio aceitou **Uma nota rachada**, ajustou o horário para acompanhar os destinos de Mara e recarregou com o pedido em andamento. Depois que Mara voltou à bancada, o teste preparou quatro cristais e entregou-os pelo diálogo. O pagamento de 240 ouros saiu uma vez e o mostruário registrou a entrega. O percurso de mineração dos materiais faz parte das suítes de Pedra Clara e da Aurora. [Resultado gráfico](mara/validacao_grafica.txt)

## Lia no Bosque dos Sussurros

A sala de observação tem uma passagem a oeste para o quarto. O baú pessoal guarda um livro de folhas prensadas e desenhos. Antes de emprestar a rede, Lia mantém o primeiro encontro na clareira ou na varanda em caso de chuva. Depois do empréstimo, passa da mesa de campo ao quarto e retoma o cuidado com as plantas pela manhã. [Planta e horários](../../../scripts/e3_lia_field_room.gd) · [Baú, origem e prompt](../../../assets/art/e3_bosque/lia_herbarium_chest.source.json)

| Captura | Verificação |
| --- | --- |
| [Passagem](lia/01_passagem_da_sala.png) | Batente interno e acesso à sala. |
| [Quarto](lia/02_quarto_de_lia.png) | Baú com desenhos e espaço para contornar o móvel. |
| [Recarga](lia/03_recarga_com_rede.png) | A rede e as posições no quarto persistem. |
| [Caderno pela manhã](lia/04_caderno_pela_manha.png) | O caderno de campo continua acessível. |

O ensaio escolheu pegar a rede no diálogo e verificou os passos de Lia pelo batente interno em ambos os sentidos. Os retestes passaram no ateliê, na sala de campo, em Pedra Clara, no Bosque, no abrigo de Sol e na oficina de reparos. As poses de descanso e a agenda completa do elenco seguem no BL-025 e no BL-026. [Resultado gráfico](lia/validacao_grafica.txt) · [Regressões](regressoes.txt) · [Testes com `--mara-home` e `--lia-home`](../../../tests/test_e3_exteriors.gd)
