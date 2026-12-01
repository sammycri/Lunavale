# Campanha com a publicação 03 da rede e o layout da espada

O sucessor exige o Main normal 514a4e22 e o ponteiro aprovado da rede 3723cd9f. Ele verifica também o perfil referenciado 83346402, os mesmos bytes da vara, a mesma assinatura da espada e o layout privado A406. O ensaio recusa a execução enquanto existir a trava da transação da rede. O ponteiro precisa permanecer idêntico até o fim do teste.

A campanha diagnostic anterior chegou a 18/18, aos 12 pisos da história e ao primeiro combate do Abismo. A sequência, o planejador, as funções de combate, o uso de teclado e a restauração permanecem iguais neste sucessor. A combinação registra que os leitores da vara e da rede 03 foram carregados junto da espada e do layout no mesmo Main privado. A própria campanha prova o combate por teclado. O gesto e a captura da rede têm sua prova própria na bateria da publicação 03.

## Execução após promover a rede

1. Confirmar a conclusão da transação das 84 suítes, a ausência de test-results/net_retake03_publication.lock e o ponteiro ativo 3723cd9f. O runner recusa o ponteiro anterior e qualquer perfil além de layout.
2. Manter o planejador tests/campaign_sword_stance_planner01.gd e o helper scripts/combat_feedback_layout.gd com os bytes do [handoff 02](handoff02.md). Copiar tests/test_campaign_sword_layout_net03.gd.txt para tests/test_campaign_sword_layout_net03.gd preservando o SHA do [recibo](net03_campaign_rebind01.json).
3. Executar com o wrapper e a saída nova.

~~~powershell
python tools/run_scoped_candidate.py --godot $godot --script res://tests/test_campaign_sword_layout_net03.gd --output res://test-results/e1_campaign_sword_layout_net03/layout01 --mode headless --timeout 720 -- --profile=layout
~~~

A conclusão esperada registra passed, progress_restored, runtime_selection, 18 capítulos, os 12 pisos de história e o primeiro piso do Abismo. Os campos de fonte antes e depois precisam conferir. A campanha e o roteiro anteriores continuam disponíveis com seus hashes. O [sucessor passou](layout_net03_review01.json). As 15 lutas, os 3.368 eventos de entrada, os 142 golpes pagos e as quatro recusas no contato foram iguais à prova de diagnóstico. O ensaio restaurou o progresso e confirmou os quatro componentes selecionados no Main privado.

A falha de toque simultâneo segue em [registro separado](touch_scope_note01.md). O teste usa teclado e as fontes atuais de toque.
