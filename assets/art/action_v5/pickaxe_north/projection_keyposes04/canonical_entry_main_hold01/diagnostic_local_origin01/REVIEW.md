# Diagnóstico D — reconstrução local de origem não fecha a emenda

**A hipótese `Stroke.origin=ZERO` no cálculo visual não resolve a incompatibilidade com a D autoral fixa.** Nas mesmas438 origens, o bind atual diverge10 vezes; a reconstrução local diverge15, mantém as10 anteriores e introduz5 novas. Não deve ser promovida para MiningPose a partir deste resultado.

O diagnóstico foi executado apenas em script isolado, headless, no checkpoint `321d3ceebf2071bd9030fb110bd94d0e074449b3`. Foram58 fontes iguais antes/snapshot/depois, sem warnings ou erros. `attempt01/` preserva código, fontes, log, auditoria e os438 registros. Vetores, retângulos e matrizes estão como arrays numéricos com `JSON.stringify(..., full_precision=true)`, sem a abreviação das strings de Vector2 do probe anterior. `summary.json` confere que os10 índices atuais reproduzem exatamente o endpoint01 congelado.

A alternativa fez somente isto: duplicou o mesmo Stroke, trocou a origem da cópia por ZERO, chamou `Stroke.sample` nessa cópia e atribuiu `pivot-registration+local_sample.origin/SCALE` à origem visual de uma cópia da pose. Rotação, working tip e dados físicos vieram da amostra mundial original. Sockets, pixels, registro(0,2), PNG, perfil, relógio e âncoras ficaram intactos. Houve zero mutações do Stroke/amostra mundial e zero diferenças na working tip retida. Não foi executado solver de colisão nem Main/GPU.

| Comparação com a autoria fixa | Bind atual | Reconstrução local |
| --- | --- | --- |
| Casos com comandos efetivos diferentes | 10/438 | 15/438 |
| Casos anteriores resolvidos | — | 0 |
| Novas divergências | — | 5 |
| ΔY nativo na origem mundial(0,0) | +0,0000019073486328125 | +0,0000019073486328125 |

Na origem zero, `tool.origin.y` autoral decodificada é **24,96019172668457**; as duas reconstruções resultam **24,960193634033203**. Portanto já há uma diferença local antes de qualquer cancelamento entre origem mundial e feet. A versão local remove a variação de sua origem nativa conforme feet, mas converge para esse valor distinto da autoria. Nos limiares observados, a diferença é suficiente para mudar1px no destino efetivo. Nenhum epsilon foi usado: a comparação mantém os campos literais e a Transform2D efetiva exata, como o guard corrente.

Os10 casos anteriores são95/100/105/110/115 e331/336/341/346/351. As5 novas divergências são212/217/222/227/232, nas proximidades de origem(200,4685;200,2298). Exemplo novo, caso212: feet **(200,46755981445312;200,22982788085938)**; origem desenhada autoral e atual **(200,172)**, proposta local **(200,173)**. Exemplo mantido, caso95: feet **(0,46756431460380554;0,2298412322998047)**; autoria **(0,−28)**, atual e local **(0,−27)**.

Conclusão restrita: a subtração mundial participa da variação de precisão, mas não é a única diferença numérica neste contrato. A avaliação seguinte precisa distinguir reconstrução/quantização local e representação da origem autoral fixa antes de escolher uma alteração de runtime. Não ajustei a origem de autoria por feet, não alterei a D ou o perfil e não flexibilizei a emenda. O hold Main continua retido.
