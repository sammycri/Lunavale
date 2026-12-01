# Ponte SE3 — fonte e seleção explícita

29/10/2026. Uma geração PixelLab `b5dd5f11-7493-476c-81de-5d76401fb91b`, seed903729, quatro gerados mais a entrada literal. Todos os cinco originais estão preservados em `raw01`, com URLs e SHA no `download01.json`. Nenhum sprite existente ou catálogo normal mudou.

Entrada: run3 SE próprio com seu registro literal `[0,2]`, aplicado no Workbench por cópia inteira, sem escala/pintura. Os 4.096 RGBA foram comparados com a transformação declarada. Idle final é a fonte própria com registro `[0,0]`. Não houve alinhamento por bbox, troca de pivô ou alteração de chão para adequar o resultado.

**Sequência completa retida pelo autor:** gerados2/3 reabrem uma passada e levam a face mais para frente, em vez de apenas recolher para o idle SE. Permanecem como rejeitados; não repetir automaticamente a geração. Custo: uma geração incluída, US$0; saldo anterior783. O único desenho Workbench executado foi registro gratuito; duas validações recusadas não renderizaram.

`selection01` é uma hipótese nova e explícita R3 → AI1 → AI4 → idle, 40/45/45/75ms. O primeiro e último quadros usam arquivos/metadados normais exatos. Os dois insumos AI têm registro zero porque o input já estava no referencial registrado. **A seleção não foi aceita artisticamente, não foi executada no controlador e não aumenta cobertura.** Deve confirmar recolha sem novo impulso, orientação facial contínua, apoio e volume; descartar se a passagem1→4 apenas esconder um movimento ausente. Não herda aceite de W ou dos NE/NW.

Próximo critério: revisão independente da seleção e de todos os cinco originais; só então eventual piloto `review_run_stop.gd` em `--direction=down_right`, entrada3. A proposta histórica SE3/SE7 que usava walk continua retida e intacta.
