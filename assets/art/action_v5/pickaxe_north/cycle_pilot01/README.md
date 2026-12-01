# N03 — quatro marcos retidos para identidade

Estado21/10: **RETIDO**, por parecer QA e coordenação. A cabeça neutra mantém tufos/mechas da fonte original; as inclinadas0,08/0,20/0,28945 mudam para massa arredondada e outro padrão de cabelo, perceptível em1×. Torso inclinado, apoio, palmas reais e secundária livre permanecem insumos úteis; não são um ciclo aprovado.

![Quatro marcos reais no Main](../evidence/cycle_pilot01_four/four_clean_1x.png)

Foram desenhadas apenas fases0/0,08/0,20/0,28945. **0,16 overhead não foi desenhada**, nem as51células sugeridas no planejamento. As receitas e quatro IDs originais estão em `poses/ledger.json`; nenhuma fonte antiga foi sobrescrita.0incluídas/US$0, saldo847→847.

O [parecer visual](../evidence/cycle_pilot01_four/visual_review.md) descreve a retenção e os riscos. O [filme diagnóstico](../evidence/cycle_pilot01_four/four_holds_review.mp4) apresenta56quadros/30fps de holds e reverso, sem intermediárias ou gesto0,42s. O Main real usa `semantic_action_pose`/`draw_semantic_action` e `MiningPose.bind`; não há cache alternativo de desenho.

Provas:60checks de fonte,514preflight,572GPU,80da auditoria de snapshots/crops;62fontes estáveis. Esses resultados verificam o recorte técnico, não aprovam anatomia, identidade ou fluidez. Em0,20/0,28945 o metal fica quase oculto; esse gate temporal não é resolvido pela futura correção de cabelo.

`PLAN.md`, `sampling_plan*.json` e `SECONDARY_FREE.md` preservam o histórico numérico. Os parágrafos sobre “sem PNG/API aguardando” pertencem à etapa de proposta, superada pela entrega dos quatro marcos. Abertura primária0,3006px nativos, dobra0,2483px e cabo0,331px do piso seguem explícitos. Falhas locais de harness foram preservadas sem alterar runtime, fonte ou tolerância.

Próximo passo é propor uma única correção gratuita pequena de identidade nas cabeças inclinadas. Nenhuma correção foi executada, nenhuma família normal publicada e nenhum lote51 autorizado.
