# Ações modulares do protagonista — revisão 0.3

As imagens de `hero/swing_v3/` são os PNGs integrais retornados pelo PixelLab, copiados sem redesenho, recorte por pose ou alteração de proporção. São nove quadros por orientação: referência inicial e oito quadros temporais. Os canvases variam entre as orientações e permanecem constantes dentro de cada clipe. `tools/import_action_motion.py` preserva a URL observada ao lado de cada arquivo; o recibo integral fica em `action_receipt.json`.

## Seleção das fontes

- Personagem: `51ec39a9-5a3a-4f37-b30e-6d8c43e55e34`.
- Lote inicial, oito direções: `6201649a-07f7-4bda-a663-1a27c748ad4f`, `modular_tool_swing`.
- Sudeste substituído: `d8a88d4d-08df-4445-8947-fe1d1be0bc5c`, `modular_swing_se_empty`. O primeiro resultado tinha fragmentos cinza de objeto na mão e foi rejeitado.
- Leste substituído: `d6b056e5-f9cd-4967-89c1-a2844ff956a1`, `modular_swing_east_retry`. O primeiro ciclo não recuperava adequadamente a postura neutra. Uma tentativa intermediária (`3f893acf-07cb-4d85-b7e9-b0f32cee97a9`) falhou na conexão SSL do serviço e não gerou arte utilizável.

O prompt das substituições pediu mãos vazias, punho fechado, preparação, golpe para baixo e recuperação até a referência neutra, preservando roupa, bolsa e proporções. O resultado leste é um gesto de braço mais curto que o golpe frontal; a rotação do equipamento completa seu arco. Não há arma incorporada à imagem selecionada. As gerações usaram a franquia existente da conta, sem compras ou crédito monetário adicional. O livro de produção registra as solicitações e o saldo observado.

## Encaixes e tempo

`sockets_reviewed.json` contém as medições sul, noroeste, sudeste e sudoeste; `sockets_root.json` contém nordeste, norte, oeste e leste. São coordenadas de mão no canvas original, ângulo do equipamento e ordem de desenho. Mãos momentaneamente ocultas pelo corpo têm encaixe anatômico inferido e equipamento atrás do personagem; essa inferência fica registrada na revisão. Os detalhes foram inspecionados em renderizações nearest de 4× e 10× da Godot.

`tools/build_action_catalog.py` mede os arquivos em modo somente leitura e produz `actions.json`. A posição dos pés é registrada por metadados; o bitmap não é esticado. Cada clipe informa seu quadro de contato. O catálogo liga esse quadro à fase 0,5, mantendo o impacto da espada em 0,12 s e o das ferramentas em 0,21 s. A recuperação termina no repouso.

A rega usa a sequência de poses baixas `[0, 7, 6, 6, 6, 6, 7, 8]` do mesmo corpo. Inclinação, bico e gotas pertencem à camada do regador. O alvo é o centro do canteiro capturado no início da ação. A enxada e a picareta orientam a cabeça para o solo e reduzem a projeção do cabo conforme a perspectiva, mantendo a empunhadura na mão.

## Troca de aparência

As quatro famílias e quatro materiais estão em `../equipment_v3/equipment.json`. Para adicionar uma aparência, defina região, encaixe e altura do item. Não altere os quadros do corpo por material. `scripts/equipment_visuals.gd` carrega o item; `main.gd` posiciona sua empunhadura no encaixe autoral. Visual, nível e dano são capturados ao iniciar a ação e permanecem iguais até ela terminar.

A validação gráfica usa o renderizador real e mostra as quatro famílias nas oito orientações. A existência dos quadros e dos encaixes é coberta por testes; anatomia, legibilidade e continuidade exigem a inspeção das capturas e filmagens.

Vara e rede continuam camadas geométricas independentes: a vara usa a pose baixa de alcance, enquanto a rede acompanha o gesto do braço. Ambas usam o mesmo encaixe autoral da mão e sua ordem de profundidade. O corpo fica apoiado durante o uso; não foi acrescentado minigame à captura de insetos.

## Prompt integral do lote inicial

```text
Unarmed full-body overhead tool swing, one action from neutral to neutral. BOTH HANDS EMPTY, no weapon or object. Keep same direction as reference throughout. Stable feet ground position. Knees bend slightly, right arm raises above shoulder for anticipation, right fist grips imaginary handle, forceful downward-forward swing with torso follow-through, then straightens smoothly to EXACT neutral reference ending pose. Preserve anatomy, identity, clothing, body proportions. Clear visible hand to attach separate tool. Low top-down view, planted feet, not walking or punching. 8 frames: raise, raised, strike, contact forward-low, follow-through, recover, lower arm, exact neutral ending.
```

## Prompt integral da substituição leste

```text
EMPTY HANDS throughout. Single complete animation, EAST facing. A smooth downward chopping gesture with a visibly closed EMPTY fist. Raise one arm up beside the head, swing forearm DOWN and FORWARD, relax arm to side, return to the EXACT neutral ending reference. Feet remain planted in the same location. Slight knee bend, torso twist then straightens for recovery. Preserve all clothing and proportions, jacket and small brown satchel. Hand shows only skin fingers with absolutely nothing held, no grey or white objects protruding. No props, no accessories in hands, no visual effects. Finish upright, feet together, arms relaxed, matching neutral reference exactly. One anticipation-strike-recovery action.
```
