# Família de mineração — BL-011.05

Execução iniciada em 21/10/2026, a pedido de Sammy. Estado: **produção e revisão; publicação normal bloqueada até aceite da família completa**. Prioridades e dependências continuam no [backlog único](../../21_backlog_producao.md).

O [piloto leste aprovado](../e1_mining_east_pilot_20261021/README.md) é a base congelada. Serão sete corpos próprios novos, cinco poses por vista, oito vistas totais e quatro tiers reais: inicial, cobre, ferro e lunar. Corpo e equipamento permanecem separados; a ação resolve uma única célula capturada e permite gesto no vazio. As outras vistas não são espelhamentos do corpo leste.

## Cadência e responsabilidades

São 475 ms totais. E/N/O usam 100/40/40/220/75 ms e efeito aos 140 ms; S usa 150/40/40/170/75 ms e efeito aos 190 ms, conforme a [referência medida](../e1_stardew_mining_motion_20261021/reference_motion.md). **Adaptação própria de Lunavale:** NE/NO adotam o ritmo E e SE/SO o ritmo S. A referência tem quatro cardeais; suas medidas não incluem diagonais.

Direção e produção corporal, integração do controlador e QA independente trabalham em paralelo. Somente a coordenação executa Godot. Os corpos têm um ledger novo limitado a 42 gerações incluídas/US$ 0, sem fallback pago; o ledger leste está encerrado. Ferramentas usam edições exatas gratuitas dos materiais nas quatro projeções curtas próprias, conservando alfa, cabo, pegas e contorno.

## Resultados parciais

- [Plano de atuação](design_plan01.md) e [35 skeletons](design_skeletons01.json): preflight independente favorável para a primeira rodada de sete jobs. Isso não aceita os desenhos que o serviço produzirá.
- [Ferramentas por material](../../../assets/art/action_v6/mining_family01/equipment/manifest.json): 16 conjuntos, sendo quatro fontes iniciais literais e 12 variantes exatas. [Comparação de pixels](equipment_technical.json): apenas 960 pixels de metal recoloridos no conjunto; dimensões, alfa, madeira, contorno e pegas intactos. [Prancha](equipment_16_native2x.png). Composição e ciclos ainda não são aprovados por esse resultado.
- [Controlador lógico](logic01.json): 4.607 verificações sintéticas, zero falhas. Os corpos repetidos e tiers com a mesma fonte usados pela fixture provam contratos, não arte.
- [Regressão do piloto leste](east_flow01.json): 2.839 verificações em 13 casos, zero falhas, fontes estáveis após os novos hooks.

A suspeita inicial sobre o idle NE foi retirada após exame isolado do PNG e conferência independente: é uma vista de costas para nordeste. Não houve geração ou substituição de idle. O check-only direto do Node Main falhou por não disponibilizar o autoload Game nesse modo; a execução correta pelo consumidor SceneTree passou. Ambos os logs estão preservados em `run_logs`.

## Recuperação e publicação

A primeira rodada de sete jobs produziu os 35 PNGs próprios originais. Os [IDs, recibos e custos por vista](../../../assets/art/action_v6/mining_family01/body/ledger.json) permitem recuperar resultados sem reenviar pedidos. Foram 21 gerações incluídas/US$ 0, saldo observado de 814 restantes/1.186 usadas; a reserva restante é para correções justificadas, dentro do teto. A revisão corporal e as montagens ainda estão em andamento.

O [QA dos equipamentos](qa_equipment01.md) aceitou as fontes e os materiais; a leitura independente confirmou os 960 pixels e todos os invariantes. Isso não aceita contraste contra minério ou a animação. O catálogo de publicação tem um único ponteiro, atualmente **desativado**: se selecionado, exige perfil com hash correto e aprovação declarada de todas as oito vistas e quatro tiers, antes de fornecer qualquer direção. [23 verificações desse bloqueio](run_logs/publication02.txt) passaram; nenhum candidato foi ativado no jogo normal.

## Gates restantes

Originais e skeletons; cinco corpos vazios, atuação e identidade; palmas e partição exata; composição literal em 56/47 px das 32 combinações; Main contínuo no vazio e no minério, com relações de profundidade geometricamente possíveis em 30/60/144 Hz; trocas, cancelamento, pausa e efeito único; revisão independente; regressão ampla e publicação atômica. A [matriz de QA](qa_matrix.json) distingue casos executáveis de hipóteses N/A, ainda sem aceite automático. Evidência parcial não encerra BL-011.05 ou E1.

Checkpoint de entrada: `290120644c115ed42b678b81cb897324cb3c5603`, com 61 suítes anteriores aprovadas. Configuração pessoal preservada: `project.godot`, SHA256 `5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06`. Nenhum processo Godot/Python/FFmpeg da execução anterior estava ativo na retomada. Não houve exportação.

## Gates anteriores à captura final

Os sete corpos foram aceitos para composição após leitura dos 35 originais; uma ilha de um pixel em O3 foi removida por edição declarada, mantendo o original. As partições são exatas e não redesenham membros. O sul usa 5.467 pixels opacos, divididos em 4.730 de corpo e 737 de mãos; as seis outras vistas novas conservam 29.853 pixels efetivos. O leste aprovado permanece intacto.

A composição inicial reteve NO2/3 (cabeça da ferramenta escondida pelo cabelo) e SO4 (metal sobre a face). Foram corrigidas apenas projeção/rotação. O fluxo real encontrou ainda duas pegas que excediam 2 px em posições fracionárias; a varredura independente descobriu outras duas combinações de alinhamento. A revisão03 usa palmas reais e projeções curtas compatíveis; nenhum corpo foi deformado, nenhuma tolerância foi ampliada e não houve novas gerações. [QA estático03](qa_static03.md) e [direção de arte](design_static03_review.md) liberaram a captura, sem antecipar seu aceite.

[Precisão03 e fluxo completo](pre_capture_gates.json), com relatórios brutos comprimidos sem perdas: 256.634 verificações de precisão/256.632 preparações e zero falhas; 86.629 verificações no Main/216 casos/24.848 registros e zero falhas. O fluxo cobre cancelamento, pausa, troca de célula/slot/tier e fronteiras literais, além de dois ciclos por caso. Fontes permaneceram estáveis. O controlador lógico atualizado passou 4.646 checks; o contrato de leitura de fontes passou 50, incluindo texturas nativas sem PNG de desenvolvimento no ramo template simulado. Isso não é exportação ou teste em dispositivos.

O perfil candidato corrente é `profile_pending03.json`, SHA256 `79b98bfcae707c4211e68afaaeea52abbe9c9dd5e62e1b7aec8bf965af0724e9`. As capturas finais são feitas no chão de floresta para afastar a placa provisória que poluía a arena de mina. Toda captura conserva o viewport original; recortes de revisão são fixos por caso e mantêm os índices/tempos de todos os quadros, inclusive repetições exatas. A gravação PNG usa oito tarefas limitadas, somente após readback imutável, com junção antes do relatório e hash dos pixels anterior à codificação. [Comparação do método](capture_encoding_equivalence.json): os 352 recortes ator/recurso são idênticos ao método sequencial; a mensagem da interface varia com o tempo real fora dessa área.

A captura final de 30 Hz está em execução; 60 e 144 Hz e o aceite dos ciclos ainda são gates pendentes. O ponteiro permanece desligado.

## Retenção visual03 e correção focal

As capturas completas03 passaram numericamente nas três taxas: 72 casos/3.240 PNGs em30Hz;72/6.336 em60Hz;72/15.192 em144Hz. A [leitura independente30/60](qa_capture03_30_60.md) reteve SE/SW: na pose2 a cabeça da ferramenta ainda está acima da coroa, enquanto a pose3 alcança a pedra. As seis outras vistas receberam parecer restrito; N continua com a oclusão autoral declarada, sem certificação de palmas/cabeça metálica invisíveis. Nenhum resultado numérico ou hash remove esse bloqueio visual.

A solução proposta usa a pose3 existente como impacto2 e autora apenas um novo assentamento3 por diagonal. Os dois pedidos Pixen passaram preflight, mas ambos os retornos abriram os braços e foram rejeitados antes de máscaras ou integração. Recibos/originais permanecem no ledger; consumo acumulado23/42 incluídas/US$0,19 ainda disponíveis no teto. Não houve retry automático ou publicação. A direção de arte avalia uma edição determinística focal com anatomia e apoio preservados; uma diferença cosmética não atende ao gesto.

O [freeze de67 dependências](carry_forward03_basis.json) permite verificar as seis vistas inalteradas. QA concordou com reaproveitar sua evidência03 apenas se clips inteiros, materiais, fontes e caminho de renderização forem literalmente idênticos em04; elas não serão chamadas de recapturas04. As duas diagonais exigem novas capturas nas três taxas, além de nova composição32, precisão nativa e matriz funcional216 da família completa. O [verificador da matriz](verify_complete_family.py) não aceita arte nem publica.
