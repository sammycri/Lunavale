# Parada E / pose 2 — piloto para revisão

Estado: **fonte bruta parcialmente rejeitada; candidata de reseleção em bancada, aguardando root/QA**. Não há publicação de catálogo, aceite de controlador, outra pose ou direção nesta entrega.

Job `7649f934-3a69-4dd8-8402-57b19cebc37f`, grupo `c8c4e9a6-8461-42c1-9d30-a9d9f1611a91`. Recibo e conclusão confirmam **1 incluída, US$0**, canvas64×80, uma referência e oito poses animadas. Saldo compartilhado antes/depois853→852; a atribuição do custo vem do recibo do job. Ledger separado de parada:2/5 consumidas,0 reservadas. Nenhum outro trabalho foi enviado.

## Fontes e seleção

As nove imagens em `source_frames/` são downloads intactos, com URLs/hashes em `downloads.json` e `derivation_audit.json`. A referência gerada0 coincide exatamente em alpha e RGBA visível com o frame original de corrida E/2 após retirar a margem transparente comum de8px. O final gerado8 tem1 diferença de alpha e135 pixels RGBA visíveis diferentes do idle original; foi preservado e não substitui a saída original.

O conjunto bruto3–6 volta a abrir uma passada depois do assentamento inicial. Esses quadros permanecem preservados e não estão aprovados. A candidata usa:

1. Dicionário completo da corrida original E/2, incluindo bitmap64×64, rect, pivô e registro `(0,1)`.
2. Fontes geradas1 e2, que recolhem a perna estendida e baixam o braço.
3. Fonte7, já próxima do apoio neutro, sem passar pela nova passada3–6.
4. Dicionário completo do idle original E, registro `(0,0)`.

Os três intermediários têm o mesmo recorte `(0,8,64,64)`, pivô `(32,60)` e registro `(0,0)`, na densidade56→47. Margens fora do recorte são transparentes em todos os nove arquivos. **Nenhum pixel, membro, escala ou offset por quadro foi alterado.** A entrada herda o registro original; os intermediários não tentam esconder diferenças por recentralização. A revisão precisa decidir a naturalidade da transferência de apoio, movimento da cabeça e ligação de7 ao idle original.

`candidate.json` registra duração0,18s, fases `[0;0,16;0,36;0,64;0,88]`, cobertura de origem somente `run/right/2` e estado pendente. `reference_contract.json` preserva as referências reais e hashes usados no pedido. O pedido não depende apenas de descrever verbalmente a pose correta: as duas imagens originais foram enviadas.

## Bancada entregue

`assets/art/motion_v5/evidence/stop_east_pose2/` contém `review.mp4`,180PNG/6s/30fps, `strip_1x.png`, `seam_24_35_1x.png`, `result.json` e `snapshot_report.json`. Main.draw_character e o sampler real desenham o corpo em47px; o close3× amplia os mesmos pixels lógicos por nearest. Posição fracionária fixa `(250,25;350,25)`; a fase é fornecida pela bancada. Não há entrada de teclado, deslocamento físico nem seleção real de soltura nesse filme.

Os quadros26/27 apresentam corrida.source2 e entrada idêntica. O miolo de assentamento aparece em28–31 e idle original em32–35. O filme não passa pelos quadros brutos3–6. O parecer autoral é que a reseleção remove a segunda passada; **não é aceite independente da animação**.

Quinze fontes coincidem antes/depois e foram copiadas byte a byte para `source_snapshot/`; todas as nove fontes remotas continuam com seus hashes originais. O overlay normal de dash `motion_v5/catalog.json` e o `project.godot` modificado localmente pelo usuário permaneceram idênticos durante a bancada. SHA-256 do filme: `c83dad83fd090796a73a53eea3a8e3e7cad0ec42e9710247fd3a3a83b2b198f5`.

Após root/QA revisarem a candidata em1×, o próximo gate é controlador/entrada E/2 nas três taxas, sem emprestar o gesto a outras poses. Nenhuma ponte em massa ou geração adicional está autorizada por este piloto.

`pickaxe_e_proposal.md` é somente proposta técnica/custo para BL-011.02, dependente do aceite BL-007.03. Não reserva orçamento, não gera picareta e não amplia o escopo desta entrega.
