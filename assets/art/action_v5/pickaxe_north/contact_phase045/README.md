# Pose N0,45 — registro/anatomia restritos, bloqueada para gesto

21/10/2026. **A legibilidade foi rejeitada pela coordenação.** Com o tronco/cabelo realmente inclinados, a composição Main deixa apenas5 pixels lógicos das cores de aço visíveis. O cabeçote lê como um fragmento estreito ao lado da cabeça. A pose, fontes e captura ficam preservadas como estudo estático de registro/anatomia; não é uma ação aprovada. Não deslocar mais o tronco para compensar nem trazer a ferramenta inteira para a frente.

## Autoria e fonte

Uma única pose foi desenhada no PixelLab Workbench gratuito, drawing`273ad429-bef0-43bf-a8aa-69fbeafc9cfc`. Os cinco exports são a mesma pose: `contact_body.png` completo, `contact_base.png` com tronco/cabelo/pernas, `contact_rear_arms.png` e as partes individuais `primary_arm.png`/`secondary_arm.png`. `layers_original.npz` preserva as três camadas originais do servidor. Não são cinco quadros ou novas direções.

O tronco, alça, gola, orelhas e cabelo foram redesenhados nas cores N originais, com ombros propostos+5 pixels lógicos X e inclinação real até os quadris fixos. Nenhuma fileira ou bloco idle foi deslocado/esticado; não há flip da vista E. As pernas/bootas de y44..63 são cópia literal **de todos os RGBA visíveis e do alpha**, sem mudança na posição. A fonte idle original permanece byte a byte em `source_idle.png`.

O Workbench normalizou o RGB invisível sob alpha0:1.037 posições da região inferior passam de`(1,3,7,0)` a`(0,0,0,0)`. Não se afirma igualdade desses canais invisíveis. O alpha e os243 pixels inferiores visíveis são idênticos; na captura, o recorte inferior da fonte e da nova pose também tem0 diferenças. O primeiro relatório que tratava RGB transparente como alteração visual está preservado em `body_audit_attempt01_transparent_rgb_and_skin_ramp.json`.

## Posição verdadeira e mãos

`pose_sample.json` foi obtido por `MiningStroke.sample` no N02 congelado, fase0,45 ×0,42 s. Ponta relativa aos pés`(0,-22,833332)`, rotação−20°, raio10,833332. A fase é uma amostra representativa próxima, **não um primeiro contato exato de QA**. Os primeiros contatos naturais informados pela coordenação ocorreram entre≈0,39641 e0,445731; esta única pose não deve ser usada para congelar todos eles.

| Cadeia | Ombro nativo proposto | Cotovelo do ramo N02 | Palma nativa real |
| --- | --- | --- | --- |
| Primária/esquerda | (29,957;31) | (28,360;37,834) | (36,702;40,789) |
| Secundária/direita | (45,957;31) | (44,808;38,980) | (38,153;36,004) |

As mangas, antebraços, cuffs e palmas são desenhos completos em camadas traseiras. Não são pontos de pele pintados sobre cabelo/costas. Os sockets encontram pele real nos PNGs individuais; a secundária encontra o tom de sombra do polegar`#AD5A2C`, não transparência. Ambos os sockets ficam sob alpha255 de tecido sólido no layer base, sem janela aberta para expor a pegada. As partes individuais permitem revisar as palmas embora ocultas na composição final.

O corpo continua com pivô autoral`(32,60)` e registro explícito`(0,2)`. O novo contrato semântico aplica o registro uma única vez; não foi usado pivô efetivo ou deslocamento externo do ator. As coordenadas nativas dos sockets subtraem o registro, como a fonte N02. Metadados canônicos M25 permanecem separados da ponta dinâmica desta pose.

## Prova estática

`../evidence/contact_phase045/contact_clean_1x.png` e `contact_guided_1x.png` mostram fonte idle, pose desarmada, Main/SemanticRenderer e contexto de cobre N. O recurso é desenhado antes do ator por seu apoio ao norte. A fila interna é ferramenta inteira−30 → braços/palmas−20 → torso/cabelo/base0. Não existe overlay final sobre mundo/UI ou recorte da ferramenta.

Na posição fracionária usada, o renderer mediu erro de primária0,41694 px, secundária0,39516 px e working edge contra `Stroke.sample`0,27667 px. O erro em relação ao M25 canônico é14,363 px, **intencional e não declarado zero**: esta é uma ponta próxima dinâmica. Não foi executado World, caminhada, solver, contato, LOS, dano ou ciclo.

O torso inclinado cobre mais metal que a referência idle usada na guia N02. Corpo e cobre têm0 pixels das três cores de aço; os campos Main armado e contexto têm5, medidos na captura limpa. Mesmo com grips/registro válidos, isso não demonstra um golpe reconhecível. A coordenação inspecionou1×/4× e confirmou o bloqueio de leitura. Não houve correção automática, nova pose ou ferramenta para mascarar o resultado.

O quadro ampliado4× é recorte nearest dos mesmos pixels1×. Ele encobre parte da ponta direita das legendas longas em y414/443; os quatro campos1×, dados e PNGs de origem permanecem íntegros. Essa limitação de apresentação não foi usada para recortar ou esconder a cabeça útil. Não houve recaptura cosmética.

## Auditoria e custo

13 verificações de fonte/layers passaram, incluindo palmas, cores e proteção inferior; os três PNGs de partes/base correspondem byte a byte aos arrays originais NPZ. O relatório inicial também omitira o tom autoral de sombra da pele na lista de teste, já documentado sem trocar pixels da arte. A fonte da ferramenta N permanece SHA`2a50f9d80daa2f573dae891c0884040ef7b446e605ec4e3fc9e4f8bfd26381b4`.

A estática Main e o preflight passaram sem erros/avisos;27 arquivos medidos ficaram idênticos antes/depois e com snapshots integrais. `project.godot`, N02, PNG N e manifest normal foram preservados. Somente o fixture em memória seleciona a candidata. Fonte completa SHA`070a24ddfcb25c67e6f8b5add3f4d735cc7d1db66280ec7d23931cd3119aa40e`.

Pedido, receita, ID, recibos e12 exports originais estão arquivados. Custo **0 incluídas/US$0**, saldo848→848. Nenhum modelo, compra, arte nova de ferramenta, ciclo ou publicação. A GPU encerrou e foi liberada após os dois PNGs.

O próximo trabalho autorizado é somente uma tabela numérica de visibilidade/IK usando esta pose real congelada como máscara corporal, sem nova arte/job. O estudo03 de raio4 continua descartado: as aproximações N atuais passaram no QA e não exigiram esse novo mínimo.
