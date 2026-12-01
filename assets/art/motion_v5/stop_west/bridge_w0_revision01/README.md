# Ponte W0 — única revisão de orientação

21/10/2026. **Candidata estática entregue para parecer; não aprova terminal ou oito rotas.** Esta é a única revisão gratuita autorizada após o piloto retido. O [parecer do autor](AUTHOR_REVIEW.md) observa orientação intermediária mais clara, com limites no ombro/alça e na passagem final. W4, timing e controladores permanecem fora do escopo.

Workbench image ID **`ded926e6-9b4e-495c-a36a-eb35dc806e2b`**, derivado do retido `049086ca-5b51-4c2e-8710-823f9b5614b1`. Uma chamada de edição exata com quatro grupos guardados, sem geração AI: **0 incluídas/US$0, saldo841→841**. O PNG original baixado sem reencodificação tem SHA256 `5206fd130bcafbe85ec8db789d26783689ebcd10a24fc1a3af928ce41a6f057a`. `frames_original.png` tem o mesmo conteúdo; o GIF original é preview de uma pose, não animação.

## Desenho e proteção

`manual_recipe.json` guarda a decisão autoral de face/franja, nariz/bochecha/mandíbula, orelha e inserção pescoço/gola/ombro. `prepare_recipe.py` compila os valores esperados e novos para `changes.json`, sem pintar ou exportar imagem de personagem. Workbench foi o único rasterizador da edição. Não houve cluster idle copiado, arraste, escala, espelho, rotação de bitmap ou mudança de registro.

Contra o retido: **91 pixels alterados,87 recolorações opacas,4 remoções de alpha,0 adições**. Contra W0:216 alterações totais,45 adições de alpha e171 recolorações. Todos estão dentro dos558 pontos autorizados; os3538 protegidos continuam RGBA exatos de W0, inclusive exterior transparente. As linhas41..63, mãos/cuffs, faixa frontal inferior e antebraço baixo são literais. Paleta contratada, canvas64×64, pivô(32,60), registro(0,1) e escala-base56 mantidos.

`source_audit.json`, `delta_to_retained.json` e `delta_to_W0.json` permitem verificar cada diferença. A integridade não certifica orientação, anatomia ou fluidez. O piloto40 anterior e a máscara18 ficaram intactos; suas cópias de fonte e referências também. `receipt.json`, balances e `exports_manifest.json` preservam o recibo e os arquivos/URLs originais. O estado preparado anterior foi mantido em arquivos próprios antes de atualizar o estado de conclusão.

## Comparação

- `W0_revision_idle_native_1x/3x.png`: fontes e revisão nos mesmos pés de calibração, com registros literais.
- `W0_revision_idle_CPU47_1x/3x.png`: projeção diagnóstica CPU, escala47/56 e pés(48,25;88,25). Não é captura Main/Godot/GPU nem equivalência certificada do raster do motor.
- `retained_revision_idle_native_1x/3x.png`: comparação direta com a versão retida, sem reescrevê-la.
- `face_literal_references_12x.png`: W0/retido/revisão/idle, recorte nativo[x21..40,y14..27] ampliado nearest; não são novas poses ou pixel art reescalada para o jogo.

Originais `source_W0.png`, `source_retained.png`, `reference_idle.png`, `reference_W4.png` permanecem literais. A `.gdignore` mantém o lote fora da importação. Não foi editado `project.godot`, catálogo, launcher, runtime, registro normal ou backlog; não houve Godot, importação, GPU, controlador ou variante W4. Nenhuma terceira revisão está autorizada por este pacote.
