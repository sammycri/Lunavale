# Enxada NE×4: candidato para Main/input

Os três materiais próprios foram produzidos pelo Workbench gratuito sobre a ferramentaNE02 aceita. Cada um altera63 pixels metálicos pelos tons canônicos cobre/ferro/lunar; alpha, plano compacto da lâmina, pescoço, corte, contorno, cabo curto e pegas permanecem exatos. Os quatro tiers compartilham os mesmos11 quadros/atlases/rig/tempos do cicloNE02 aprovado:420ms, contatoK6 em210ms. Starter intacto; nenhum novo corpo.

- [Perfil candidato](../../../assets/art/action_v6/hoe_northeast_pose01/family_ne01/profile_pending01.json), [auditoria de materiais](../../../assets/art/action_v6/hoe_northeast_pose01/family_ne01/materials_audit01.json), [freeze](../../../assets/art/action_v6/hoe_northeast_pose01/family_ne01/source_freeze.json).
- [Novos materiais e receitas/recibos](../../../assets/art/action_v6/hoe_northeast_pose01/materials_ne01).
- [Harness opt-in](../../../tests/test_hoe_northeast_current.gd), [derivação](../../../assets/art/action_v6/hoe_northeast_pose01/family_ne01/harness_derivation01.json), [preparador](prepare_family01.py).

O harness deriva exatamente do W sucessor02 SHA256 `f91a4bdfbf25b8c994d4ab12e2901a38fda63bb87a426e9ee748da4d8d230460`. Só mudam direção/vetorNE, perfil/fontes/ID da vista e rótulos. Mantém endpoint10, matriz/oráculo de energia/efeitos, guardas de captura imutável, pausa/cancelamento/sem energia/solo prévio, fronteiras210/420 e comparação de saveJSON numérica exata, com chaves/tipos não numéricos preservados. Não muda Main/Game/Grid, não ajusta alvo/nearest e não reposiciona o ator depois do spawn inicial declarado.

Na arena válida, alvo é célula20,21 do canteiro próprio seco; NE usa spawn18,23 e aproximação por input até19,22, seguindo a mesma fórmula geométrica do harness ancestral. Vazio/incompatível usam floresta com alvo20,15. Qualquer falha da aproximação/efeito diagonal deve ser preservada e investigada como reprodução, sem trocar oráculo ou encaixar o herói no alvo.

## Execução pela coordenação

Importar somente os três novos PNGs `materials_ne01/{copper,iron,lunar}.png`. Atlases/cabo starter já importados no ciclo02. Headless completo36 casos/12 combinações, dois ciclos cada, sete guardas:

```text
--headless --path <pasta original do projeto> --script res://tests/test_hoe_northeast_current.gd -- --evidence-root=res://test-results/e1_hoe_ne_family_20261030/headless01/native
```

GPU somente válido,12 casos/todos os ritmos, em outro diretório novo:

```text
--path <pasta original do projeto> --script res://tests/test_hoe_northeast_current.gd -- --capture --conditions=valid --capture-rates=30,60,144 --evidence-root=res://test-results/e1_hoe_ne_family_20261030/gpu01/native
```

Não repetir vazio/incompatível emGPU. Relatórios `logic_result.json`/`capture_result.json`; viewports originais960×540 por atualização selecionada, sem redimensionamento/edição. Capturas por simulação não equivalem a playback medido em tempo real. Saves são privados e o manifest de ações é selecionado só em memória e restaurado.

Fonte dos materiais inspecionada em1×: mantém a pequena lâmina planaNE opaca, sem voltar à forma de pá/gota retida. Validação em Main e parecer dos quatro materiais no contexto real ainda pendentes. Três operações nativas gratuitas, zero geraçãoIA/US$0; nenhum Godot/janela executado pelo autor.

W×4, E/S/N, fontesNE aprovadas, normais, renderer, catálogos/pointers e backlog não foram alterados. Não há publicação normal antes de a família8×4 cumprir os critérios coordenados.
