# Casa de Iara e Nara no Lago Sereno

Na prévia E3, siga a trilha da margem até a alameda entre a oficina de barcos e a banca de Iara. A placa junto à fachada verde indica a soleira. A sala liga o quarto de Iara a oeste ao de Nara a leste. As duas têm horários de recolhimento próprios. [Planta](../../../scripts/e3_lake_sisters_home.gd) · [Rotina de Iara](../../../scripts/e3_iara_shop.gd) · [Rotina de Nara](../../../scripts/e3_lake_boat_workshop.gd)

Iara guarda o caderno de observações do lago, uma concha e uma lamparina. O baú de Nara tem uma bússola, um nó marinheiro e uma manta. A fachada e os dois móveis foram desenhados com ImageGen na escala das construções da margem. As camas fazem parte do acervo doméstico. [Fachada e prompt](../../../assets/art/e3_lago_sereno/lake_sisters_cottage.geometry.json) · [Armário e prompt](../../../assets/art/e3_lago_sereno/iara_lake_journal_cabinet.source.json) · [Baú e prompt](../../../assets/art/e3_lago_sereno/nara_compass_chest.source.json)

| Captura | Verificação |
| --- | --- |
| [Casa entre a oficina e a banca](01_casa_entre_as_oficinas.png) | Trilha, soleira e placas legíveis na margem. |
| [Sala e quartos](02_sala_e_quartos.png) | A sala conecta os dois batentes internos. |
| [Quarto de Iara](03_quarto_de_iara.png) | Armário com o caderno e espaço para circular ao redor. |
| [Quarto de Nara](04_quarto_de_nara.png) | Baú com bússola e manta junto ao seu lugar de descanso. |
| [Recarga](05_recarga_no_quarto.png) | O jogador e as irmãs mantêm suas posições na moradia. |

O ensaio ajustou os horários em Nova história com progresso isolado. Conferiu as bases da fachada e dos móveis, a passagem atrás dos móveis e as soleiras na ida e na volta de cada irmã. Recarregou no quarto de Nara, avançou um dia pelo calendário e abriu o quadro de travessias depois do retorno ao trabalho. Passaram os retestes do Lago Sereno, da banca de Iara, da oficina, do observatório e do correio. A animação de descanso e a agenda completa seguem no BL-025 e no BL-026. [Teste com `--sisters-home`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt) · [Regressões](regressoes.txt)
