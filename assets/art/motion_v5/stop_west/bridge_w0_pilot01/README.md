# W0 — único piloto de ponte, retido

21/10/2026. **Retido pela coordenação e pelo autor como ponte final.** Volume/altura evoluem, mas a fonte conserva o perfil e deixa rosto/orelha/franja/ombro mudarem principalmente no último corte para idle. Ver `coordination_review.md` e `AUTHOR_REVIEW.md`. Nenhuma segunda pintura, variante W4, controlador ou publicação foi executada.

O PixelLab Workbench gratuito aplicou uma única operação manual guardada: imagem `049086ca-5b51-4c2e-8710-823f9b5614b1`, derivada da inspeção literal W0 `cccb840c-581a-402d-be33-3a299bf8b931`. **0 incluídas/US$0; saldo841→841.** Não houve job de geração, compra ou fallback pago. `receipt.json` conserva o texto original do serviço e os exports públicos; as imagens de preview inline são identificadas como previews, não substituem o original.

`pilot_original.png` e `frames_original.png` são downloads originais sem reencodificação, SHA256 `a9df9994448b4297d4887a752a3010e62c6a1f4e336f322fa4c3de853fcf6f71`. `animation_original.gif` é apenas preview de uma pose, não prova de animação/fluidez. URLs/hashes estão em `exports_manifest.json`.

## Autoria e proteção

`manual_recipe.json` declara cores e clusters/linhas desenhados manualmente; `changes.json` contém178 atribuições com RGBA esperado/novo. O compilador `prepare_recipe.py` só prepara a decisão e as guardas, sem pintar ou escrever PNG de personagem. O único rasterizador da edição foi o Workbench. Não houve cópia da cabeça idle, morph, espelho, escala, arraste de bloco/canvas ou alteração de registro.

A [máscara aprovada](../bridge_mask_w0_plan01/PLAN.md) de558 pontos foi preservada byte a byte com seus18 arquivos. Os3538 pontos exteriores/protegidos mantiveram RGBA exato, inclusive transparência: mão/cuff, faixa frontal x26..31/y33..40, antebraço baixo x36..39/y36..40 e todas as linhas41..63. W0/idle/W4 normais e suas cópias são idênticos. O piloto usa64×64, pivô(32,60), registro(0,1), escala-base56 e paleta contratada.

`source_audit.json` e `delta_pixels.json` registram178 mudanças dentro da máscara:49 pixels de alpha adicionados,129 recolorações de pontos opacos,0 remoções,0 fora da máscara, sem erro de integridade. Esses dados não aprovam orientação, anatomia, peso ou gesto.

## Comparações entregues

- `W0_pilot_idle_native_1x/3x.png`: três chaves estáticas nos pés de calibração e registros originais.
- `W0_pilot_idle_CPU47_1x/3x.png`: diagnóstico por amostragem inversa CPU com escala47/56, pés fixos(48,25;88,25). Não é Main/Renderer/GPU nem equivalência certificada do raster da Godot.
- `head_collar_detail_native_1x/3x.png` e `face_literal_references_12x.png`: os mesmos pixels das fontes/candidato, sem redesenho.
- `W0_pilot_W4_diagnostic_1x/3x.png`: W4 somente como comparação; não é outra pose editada ou ponte compartilhada.

`source_W0.png`, `reference_idle.png` e `reference_W4.png` são cópias literais. Os nomes `request_prepared_original.json`/`ledger_prepared_original.json` preservam o estado antes do envio; os arquivos correntes e o recibo de conclusão identificam o resultado concluído e retido. `index.json` fecha este único piloto. A proposta seguinte fica separada, sem modificar esta fonte.

Zero Godot, importação, GPU, execução de controlador, catálogo, launcher, idle normal, projeto, runtime ou backlog alterados. A `.gdignore` mantém este pacote de autoria fora da importação. A estática não fecha o terminal nem as oito rotas; as lacunas de O0/O4/O5 e a autoria W4 continuam próprias.
