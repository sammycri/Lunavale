# Oficina de Davi na prévia da E3

Décimo terceiro lote do BL-024. Abra `./tools/play.ps1 -E3Preview` e entre em Brejo Manso vindo do Bosque dos Sussurros. Siga pela passarela principal após o abrigo de Rony. A oficina de telhado verde fica na clareira ao norte, com uma trilha curta até a porta. A saída sul da oficina volta ao mesmo batente.

A bancada tem uma morsa, ferramentas e sobras de madeira. Na outra mesa, a maquete permite comparar dois apoios com um teste de água. A base inteira represa a corrente. O vão deixa uma folha passar sob as tábuas. O esboço só vai para a parede quando o jogador escolhe prendê-lo à planta. A escolha fica no progresso e pode ser consultada de novo na maquete. É uma atividade local ligada ao trabalho de Davi e ao cuidado com os anfíbios do Brejo. [Planta, rotinas e maquete](../../../scripts/e3_davi_workshop.gd) · [Fachada](../../../assets/art/e3_brejo_manso/davi_marsh_workshop.geometry.json) · [Bancada](../../../assets/art/e3_brejo_manso/davi_joinery_bench.source.json) · [Maquete](../../../assets/art/e3_brejo_manso/davi_footbridge_model.source.json)

| Captura | Verificação |
| --- | --- |
| [Clareira](01_clareira.png) | Continuidade da passarela até o batente. |
| [Bancada](02_bancada.png) | Davi em seu posto, maquete, saída e corredores internos. |
| [Esboço registrado](03_planta.png) | O registro exige testar e escolher pendurar o esboço. |
| [Inspeção](04_inspecao.png) | Davi chega a pé ao posto a caminho do Remanso. |
| [Na chuva](05_bancada_na_chuva.png) | Davi volta pela porta e chega à bancada. |
| [Retomada](06_esboco_apos_retomar.png) | O esboço está visível na parede após carregar. |

O ensaio começou em Nova história e percorreu a rota com comandos de jogo. Verificou as colisões dos móveis, as duas simulações, o mapa, a recarga e as travessias do carpinteiro. O relógio foi ajustado para comparar o mesmo horário de rotina em tempo seco e na chuva do quarto dia. [Teste com `--davi`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt) · [Regressões](regressoes.txt)
