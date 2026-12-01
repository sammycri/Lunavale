# Revisão corporal legada e mouse — candidata76

**PASS: 87.391 verificações do índice26 original + 30 verificações adicionais.** Godot4.7.2 headless, sem avisos, com APPDATA/save privados. Nenhum runtime, teste do laboratório, ponteiro ou backlog foi editado.

Main: `76e1cd9497abd8f9de46abef7e77c5f7c4bccb6823b8c8c0256ec8de8b0f2818`.

- [Recibo e limites](receipt.json)
- [Resumo da matriz original, pins e24 casos antes falhos](family_flow_summary.json)
- [Fonte inerte da prova adicional](probe_review76_input.gd.txt)
- [Resultado adicional](probe_review76_input_result.json)
- [Saída da matriz](family_flow_stdout.txt) e [saída da prova](probe_stdout.txt)

## Resultado observado

O `tests/test_mining_family_flow.gd` original executou216 casos,24.848 quadros, a30/60/144. As24 falhas E/W da candidata13b desapareceram sem alterar o teste. A matriz preserva os casos de pausa, cancelamento, troca de slot/tier e `clear_mining_family_review` durante o preparo. Hashes antes/depois são iguais.

A bancada adicional usa Main e entradas reais de título, teclado, MouseMotion e MouseLeft. Apenas o cenário inicial é fixture declarada: pés `(789,688)`, pedra na célula `(25,21)`, mouse `(801,673)`. Esse ponto está na célula E, mas seu vetor a partir do herói é NE.

| Momento | Direção | Fonte/sort |
|---|---|---|
| Normal V4 | E | pilot_stone01; y691,5 |
| Revisão corporal legada | NE | kit nativo; y686,3214 |
| Clear durante preparo legado | NE, captura preservada | mesmo kit e sort |
| Após recolha | E | publicação V4 restaurada |
| Próximo clique | E, corpo V4 | publicação preservada |

O golpe legado gera exatamente um acerto/custo (HP20→19; energia100→96). Uma variante mineral explicitamente registrada continua prioritária durante a revisão corporal. Outro tamanho não registrado desse tipo é recusado, sem recuperar indevidamente a fonte pequena. O herói permanece na posição inicial.

## Reprodução

A matriz original rodou com `--evidence-root=res://test-results/mining_family_review76_agent01` no laboratório `test-results/e1_mining_broad84_lab01`. O relatório completo fica nessa pasta; seu SHA está no resumo. Para repetir, usar outra saída fresca e APPDATA privado:

```powershell
$godot = (Get-Command '*Godot*console.exe' | Select-Object -First 1 -ExpandProperty Source)
$env:APPDATA = "C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/test-results/review76_repeat_$PID"
New-Item -ItemType Directory -Force -Path $env:APPDATA | Out-Null
& $godot --headless --path test-results/e1_mining_broad84_lab01 --script res://tests/test_mining_family_flow.gd -- "--evidence-root=res://test-results/mining_family_review76_repeat_$PID"
```

Para a prova adicional, copiar apenas o `.gd.txt` para um `.gd` externo ao laboratório e chamar `--script` com esse caminho absoluto e `-- --output=<JSON absoluto exclusivo>`. A própria bancada exige o Main76 e verifica o hash novamente após a execução.

Uma repetição intermediária foi **inválida por defeito do harness**: leitura Python sem UTF-8 corrompeu o rótulo `Nova história`, impedindo a abertura da sessão. Não foi contada como aprovação. A fonte final usa UTF-8, contador real dos dois movimentos de mouse externos e passou novamente; o recibo conserva o diagnóstico e hash do log inválido.

Esta prova cobre a revisão corporal lógica V1 usada pelo teste original e o retorno à publicação V4. Não é aprovação artística, teste de dispositivo físico ou substituto da matriz de contato na superfície. A compatibilidade de publicação V1/V3 está no [recibo separado do sucessor índice29](../README_publication_v4.md).
