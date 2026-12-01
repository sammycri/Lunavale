# Descanso de Sol e Baltazar e fechamento do BL-024

## Abrigo e correio

O quarto de hóspedes fica a oeste da sala cartográfica. Sol termina de guardar os papéis, passa pelo batente e se recolhe ali enquanto trabalha no Bosque. O quarto a leste do Correio de Lunavale serve de pernoite para Baltazar entre as saídas da praça. Os dois móveis guardam objetos de viagem, com mapa e manta no baú de Sol e bolsa postal e casaco no de Baltazar. As paradas itinerantes da agenda semanal seguem no BL-026. [Abrigo de Sol](../../../scripts/e3_sol_shelter.gd) · [Baú de Sol](../../../assets/art/e3_bosque/sol_travel_chest.source.json) · [Correio](../../../scripts/e3_lunavale_post.gd) · [Baú de Baltazar](../../../assets/art/e3_lunavale/baltazar_road_satchel_chest.source.json)

| Captura | Verificação |
| --- | --- |
| [Quarto de hóspedes](sol/01_quarto_de_hospedes.png) | Sol caminha do secador até perto da cama pelo batente interno. |
| [Folha de campo](sol/02_folha_de_campo.png) | A recarga no quarto conserva a atividade de cartografia aberta. |
| [Quarto do correio](baltazar/01_quarto_no_correio.png) | Baltazar vai das caixas de envelopes ao quarto pela passagem lateral. |
| [Carta em trânsito](baltazar/02_carta_em_transito.png) | A recarga mantém o envelope aceito. Baltazar volta ao balcão pela manhã. |

Os ensaios gráficos partiram de Nova história, em progressos temporários, e ajustaram apenas o relógio para testar os trajetos noturnos e o dia seguinte. Os seis retestes cobriram o levantamento e a carta concluídos, as duas regiões, a taverna e a escola. [Ensaio de Sol](sol/validacao_grafica.txt) · [Ensaio de Baltazar](baltazar/validacao_grafica.txt) · [Retestes](regressoes.txt)

## Critérios de conclusão

| Critério | Evidência |
| --- | --- |
| Soleiras acessíveis e pareadas | A auditoria verificou entrada, saída, chegada, caminho até a porta e retorno à mesma fachada em 29 interiores nas sete regiões. Os ensaios de percurso cruzaram as portas com entrada de movimento e acompanharam a travessia dos moradores. |
| Bases físicas, circulação e mobília | A auditoria carregou as texturas dos móveis e verificou a ocupação das bases. Os ensaios e as capturas por local mostram o batente, as linhas de circulação e os elementos próprios de cada morador. |
| Trabalho, descanso e continuidade | O inventário das regiões vincula locais de trabalho, casa, descanso ou cuidado aos 24 moradores. A auditoria amostrou oito horários em tempo seco e chuva, com 384 destinos transitáveis e aceitos pelo progresso da prévia. |
| Missões e serviços disponíveis | A revisão de 28 percursos cobre os serviços e acessos da expansão. Os ensaios dos quartos conferem as recargas e o retorno ao atendimento, conversa e ponto de interação de cada local. |

A auditoria prepara a adoção e a condição da oficina de Clóvis para inspecionar as duas plantas. Os ensaios próprios da Casa das Marés e da oficina verificam os pré-requisitos e a rotina dessas áreas. Os destinos amostrados cobrem a infraestrutura do BL-024. O BL-025 valida as animações dos moradores, e o BL-026 cobre itinerários completos, eventos e alternativas de encontro. [Auditoria dos 29 interiores](auditoria.txt) · [Inventário e evidências por local](../../16_interiores.md) · [Revisão de 28 percursos](../e3_bl024_auditoria01/README.md) · [Teste](../../../tests/test_e3_exteriors.gd)

