# Campanha completa com combate por teclado

O sucessor abre Nova história e o prólogo pelo menu real de um slot vazio. Segue a sequência dos 18 capítulos, a entrega a Rony, o primeiro combate do Abismo, a descida e a retomada pelo menu Continuar. A bancada restaura o progresso que estava em memória e apaga apenas os arquivos da sessão isolada.

O combate usa o planejador da bancada focal do piso 2. A aproximação procura uma posição caminhável com linha de visão e margem na geometria assinada. A direção vem do último passo real. As teclas selecionam a espada, movem o herói, atacam e recuam durante a preparação de guardiões. A execução usa o relógio nativo a 60 Hz no combate e aguarda a recuperação ao limpar o piso. Os demais passos preservam a coreografia anterior da campanha, que usa a colisão do jogo e callbacks da interface. A bancada completa é uma regressão de campanha automatizada com input real no combate e no início/retomada, com o restante do percurso scriptado.

O relatório distingue os ramos da história e do Abismo, o piso, as identidades geradas, o tier, as vistas efetivamente usadas e a espécie observada. A lista de sucessos exige os 12 pisos da história e o primeiro combate do Abismo, além do desfecho e da missão de Rony já conferidos pelo roteiro original. A geometria é um oráculo de navegação do teste. Acerto, tempo, custo, HP, recuo e recompensa continuam com o controlador.

## Perfis

| Argumento | Main candidato | Escopo |
| --- | --- | --- |
| --profile=diagnostic | 8df40020 | Mesma ponte do diagnóstico inicial e da prova focal. O layout novo fica fora deste percurso. |
| --profile=layout | a40672cf | Ponte combinada de espada, vara, rede e layout validada no smoke privado. Requer o helper com os bytes aprovados. |

Os dois perfis leem o mesmo conjunto assinado da espada, as publicações normais da vara e da rede, e o Main normal 514a4e22. O relatório fixa essas fontes antes e depois. O perfil e o ramo de masmorra são campos independentes. A progressão do jogo determina o tier que a campanha realmente usa.

## Ativar e executar

Copiar os dois arquivos .gd.txt para .gd de mesmo nome, preservando os hashes do [recibo](source_review02.json).

- tests/campaign_sword_stance_planner01.gd.txt
- tests/test_campaign_sword_input02.gd.txt

A bancada também requer tests/sword_private_regression_fixture01.gd, usada pelo ensaio focal. Para o perfil layout, copiar docs/evidence/e1_sword_rod_net_bridge_20261112/combat_feedback_layout_runtime01.gd.txt para scripts/combat_feedback_layout.gd. Essa cópia é o único arquivo de apoio adicional ao perfil layout.

~~~powershell
python tools/run_scoped_candidate.py --godot $godot --script res://tests/test_campaign_sword_input02.gd --output res://test-results/e1_campaign_sword_input02/diagnostic01 --mode headless --timeout 720 -- --profile=diagnostic
python tools/run_scoped_candidate.py --godot $godot --script res://tests/test_campaign_sword_input02.gd --output res://test-results/e1_campaign_sword_input02/layout01 --mode headless --timeout 720 -- --profile=layout
~~~

Cada execução grava report01.json. Em caso de falha, failure01.json registra a posição e o estado da sessão isolada antes da restauração. Usar uma pasta nova por tentativa. O [perfil de diagnóstico](diagnostic_review01.json) passou em 280 s e concluiu a campanha. Foram 15 combates, 142 golpes pagos e quatro sem alvo no instante de contato. O perfil com layout combinado continua pendente.
