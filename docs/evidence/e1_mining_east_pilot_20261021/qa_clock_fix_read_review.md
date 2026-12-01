# QA — correção das fronteiras do relógio

21/10/2026. Revisão de código/prova por leitura, **favorável à correção pontual**, sem execução de motor ou alteração de fontes por este QA. Resolve a prova lógica do desvio100/400ms registrado em [qa_capture01_30_60.md](qa_capture01_30_60.md); a confirmação visual da captura02 permanece pendente nesta passagem. Capture01 e a tentativaFull01 interrompida ficam como histórico, sem reescrever seus quadros.

| Arquivo congelado examinado | SHA256 |
| --- | --- |
| `scripts/main.gd` | `d889eb5885fc0565da5a14f9b071d803d029194e36321c95fc8049f674ac2364` |
| `scripts/review/mining_east_pilot.gd` | `796a7b67cb63835ae1be19b205e7230068416814452e9fd1778cc836aaa04ea9` |
| `tests/test_mining_east_pilot_boundaries.gd` | `9752f24a0f7efeae09097dedfa75ee4159b2d4946e78c6692e8cbe78aaa2662d` |
| `tests/test_mining_east_pilot.gd` | `d2d54ae3976b3b5be82ef25327b62bdab8d40c0c7b37bdf84ecbbed63f1f4ee4` |
| `tests/capture_mining_east_pilot.gd` | `c2d0b33d82dbd0a29a977626470f4f16daf8a175b890544f10beb17124311ae8` |
| [boundaries01/report.json](boundaries01/report.json) | `22a1e09b6ed362cb341da0bf1c06f087f7e6aabef579150f3314b31ef0fdba57` |

## Leitura do fix e regressão

`snap_elapsed` só normaliza valores a no máximo1ns das fronteiras literais0/100/140/180/400/475ms. Não arredonda todo o relógio, não interpola poses e não altera tempo longe desses limiares. Main aplica o helper somente à captura ativa do piloto; fase/chave e contato passam a usar esse tempo normalizado. A ausência de piloto conserva o caminho normal de `ActionDefinitions`420/210 e sua comparação anterior. Não vi mudança de API3, célula, LOS, transação, alvo, escala, rig ou dados de arte.

No endpoint475, o piloto também limpa eventual resíduo do timer da ferramenta; `attack_timer` só é zerado se já for≤1ns. Um bloqueio maior continua pertencendo ao estado anterior. O teste adversário atribui1s e verifica0,525s após475ms, evitando que a correção termine silenciosamente uma trava maior. Consumo do token segue antes dos callbacks. A normalização permite avanço de no máximo1ns junto à fronteira, explicitamente tratado como ruído numérico, não como novo alcance/antecipação perceptível.

## Prova independente lida

O novo teste calcula chaves/contato/fim esperados por valores literais e por índice inteiro/taxa, sem usar `Pilot.key_for_elapsed`, o timer de Main ou sua subtração como oráculo. Exercita Main real por InputEvents em vazio/minério nas taxas30/60/144 e checkpoints1µs antes/exatos100/140/180/400/475ms. A janela do helper tem testes separados±0,5ns e±2ns; valores2ns antes/depois e1µs antes ficam inalterados. A captura nova também recebe `action_step_index` e deriva seu esperado desse índice/taxa, em vez de comparar a chave com o próprio seletor de produção.

Li boundaries01: **1921 checks/264 amostras/0falhas**, perfil real `BL01105_E_reference_pilot01_raw02_rig01`, hashes estáveis e teardown liberado. Reconfirmei nos264 registros `actual_key==expected_key` e estado do token esperado; os hashes before/after também correspondem aos arquivos atuais. As amostras literais de minério mantêmHP3/energia100 em139,999ms, passamHP2/96 em140ms, conservam efeito único e chegam ao idle/timers0 em475ms. As fronteiras100/400 agora selecionamK1/K4 no próprio checkpoint, sem atualização adicional.

Li também flow_real02: **2839 checks/13casos/0falhas**, perfil real e hashes estáveis. Os logs persistidos `logic02.log`, `boundaries01.log` e `flow_real02.log` têm PASS291/0,1921/264/0 e2839/13/0, respectivamente, sem avisos/erros nos arquivos. Não reproduzi os runs; a evidência foi produzida pela coordenação. O teste lógico continua fixture, e o teste real de tempo não certifica anatomia/fluidez por contagem.

Não identifiquei bloqueador novo por leitura da correção. O achado lógico está resolvido nos cenários/limites declarados; concluir o gate temporal/visual exige ler os quadros afetados e timestamps da captura02, incluindo retorno e repetição, sem mudar as fontes artísticas ou retimar evidência antiga.

Posteriormente, a [revisão da captura02](qa_capture02_limited.md) confirmou todos os24 quadros alterados e vizinhos, com comparação independente dos1032 pares de PNGs. As fronteiras100/400 mudam de chave na própria amostra nas taxas30/60; a ressalva temporal fica encerrada no escopo documentado ali. Este relatório mantém o recorte/hashes do fix que levou à nova captura.
