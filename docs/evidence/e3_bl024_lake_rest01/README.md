# Descanso de Gaspar e Sora no Lago Sereno

## Taverna do Lago

Na prévia E3, a taverna fica a oeste da oficina de barcos, num desvio da estrada de Lunavale. Gaspar passa das redes ao chá no salão no fim do dia e depois cruza o batente do quarto. O salão ganhou uma mesa com chaleira e xícaras. O banco do quarto guarda uma cesta de chá e um papel dobrado. As peças são originais e usam a base física do móvel. [Planta](../../../scripts/e3_lake_tavern.gd) · [Fachada e prompt](../../../assets/art/e3_lago_sereno/lake_tavern_front.geometry.json) · [Mesa e prompt](../../../assets/art/e3_lago_sereno/lake_tavern_tea_table.source.json) · [Banco e prompt](../../../assets/art/e3_lago_sereno/gaspar_tea_bench.source.json)

| Captura | Verificação |
| --- | --- |
| [Fachada](gaspar/01_fachada_da_taverna.png) | Caminho, soleira e placa antes da oficina. |
| [Salão](gaspar/02_gaspar_no_salao.png) | Passagem atrás da mesa e Gaspar junto às xícaras. |
| [Quarto](gaspar/03_quarto_de_gaspar.png) | Entrada interna e móveis do quarto. |
| [Recarga](gaspar/04_recarga_na_taverna.png) | Continuar restaura o jogador e Gaspar no quarto. |

O ensaio ajustou o horário depois de encontrar Gaspar na oficina. Acompanhou a saída pelo batente, a entrada na taverna, o trajeto do salão ao quarto e o retorno à oficina na manhã seguinte. O quadro de travessias continuou acessível. [Resultado gráfico](gaspar/validacao_grafica.txt)

## Quarto de Sora

O quarto abre pela passagem a leste da luneta. O planisfério de latão, a manta dobrada e o tapete com estrelas diferenciam o espaço de descanso da sala de observação. Sora ainda volta à luneta depois de ver as luzes da margem e recolhe-se mais tarde. [Planta e horários](../../../scripts/e3_sora_observatory.gd) · [Armário e prompt](../../../assets/art/e3_lago_sereno/sora_planisphere_cabinet.source.json)

| Captura | Verificação |
| --- | --- |
| [Passagem](sora/01_passagem_da_luneta.png) | Conexão caminhável entre observatório e quarto. |
| [Quarto](sora/02_quarto_de_sora.png) | Armário, cama e posição de descanso. |
| [Recarga](sora/03_recarga_no_observatorio.png) | Continuar restaura o quarto e Sora. |
| [Caderno](sora/04_caderno_pela_manha.png) | Observações acessíveis após a virada do dia. |

O teste confirmou a luneta à noite, os passos de Sora pelo batente interno em ambos os sentidos, a recarga no quarto, o caderno pela manhã e a saída para o lago. Os retestes passaram no lago, na oficina, no observatório, na casa de Iara e Nara e no correio. As agendas completas e os gestos de descanso seguem no BL-026 e no BL-025. [Resultado gráfico](sora/validacao_grafica.txt) · [Regressões](regressoes.txt) · [Testes com `--gaspar-home` e `--sora-home`](../../../tests/test_e3_exteriors.gd)
