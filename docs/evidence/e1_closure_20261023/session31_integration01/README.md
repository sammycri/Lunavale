# Sessão de revisão: Run3 oeste, cobertura proposta 31/64

Integração de fonte somente, 23/10/2026. `tests/playtest_animation.gd` recebeu uma única definição: `run_stop_w3`, entrada de corrida3 na direção `left`. O candidato `243e5a5ef33a0a96cbf08ced82038455424973a2412c2064af8c5f2ca2d2ee13` permanece intocado. O gate independente `75cc0c5810a0e29850bb4e5f7eabc9f50ba1c227566e65a0a24af626187b5716` permite somente esse controlador focal na revisão; não os outros sete índices oeste ou publicação normal.

O snapshot anterior `playtest_animation_before01.gd` conserva todos os bytes de SHA `c6142dd01a169c4e2039cf9d01efdaeee43df9a44b9c5651794e5c9652df863c`. Fonte integrada: SHA `0774fa3c3e6b6b7feffc4c8e93af8081ffd59ac090a2bf3f6d22950f1dbb0234`. `previous30_inputs01.json` registra as30 definições antigas e hashes de seus candidatos e clips. A auditoria `audit_source01.py` confirmou que continuam iguais; removendo apenas as edições declaradas, recompõe integralmente o código anterior.

A nova definição exige o SHA do candidato e do gate, aceite focal, correspondência de path/direção e lista de fontes exatamente `[3]`. Antes de instanciar Main, verifica as cinco fontes de quadro contra os hashes do candidato e `ResourceLoader.exists`; registra os pins em `sources_checked`, que o smoke confere novamente ao terminar. Esse ramo aplica-se exclusivamente à definição nova, sem modificar os contratos históricos das outras30.

Também foi corrigido o relatório de cobertura antes contraditório: seu contador era30, mas `stop_coverage` estava fixo em `28/64`. UI, JSON e mensagem final agora derivam a contagem de `candidate_stops.size()`. O smoke exige31 definições e igualdade entre definições e clips preparados. A UI nomeia somente W3 entre as novas entradas oeste.

`source_witness01.json`, SHA `f3a01f16d2fd625398c795d837b5cd063f64b36b735bd76d05b7122959b853aa`, documenta essa auditoria CPU e seus limites. Os quatro catálogos normais pinados no candidato continuam intactos. F8, slot separado, restauração de catálogos e teardown não tiveram alteração no código.

Nenhum Godot, desktop, serviço de arte ou PNG foi executado/escrito por esta tarefa. Parse, smoke headless, smoke Windows e QA independente pertencem às próximas verificações coordenadas pela root. Esta preparação não demonstra o resultado dessas execuções, não fecha a família de paradas nem publica candidatos no jogo normal.
