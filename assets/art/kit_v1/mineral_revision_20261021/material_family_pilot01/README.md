# Família mineral piloto01 — comparação visual, sem publicação

21/10/2026. Depois do piloto cobre03b com World/input, a coordenação autorizou exatamente uma primeira fonte autoral de pedra, ferro e cristal no Workbench, **0 incluídas/US$0**, cada massa própria. As receitas preparadas foram copiadas byte a byte e os pedidos/recibos/IDs preservados. Não houve modelo pago, variante por recoloração, edição posterior dos PNGs ou nova geometria.

| Material | Desenho original | Alpha nativo | Fonte SHA256 |
| --- | --- | --- | --- |
| Pedra | `fb7041ab-b846-4b93-a102-9229d20dfd28` | 34×25,570 pixels opacos | `71218977c1d545207bedc2811a9ede20826d73c052ffd846872ad422d12cd400` |
| Cobre03b preservado | `5a2a22ca-49a8-48d1-9f65-caf257085d3f` | 33×25,602 pixels opacos | `5bda28939ac24df4e23cefab0d03e39a2527521a5c18211a7de4f4f1ce74505c` |
| Ferro | `f089b950-8ab7-4557-8760-3c92224e8493` | 30×26,535 pixels opacos | `3b634e3151612a19233c32b5a9765601c62878c2a14d28d31b8a64cea3f501bd` |
| Cristal | `06c69b70-f24f-4d86-84df-3e4d11958284` | 31×29,591 pixels opacos | `6cc3ffdb2b449e29bd76147fd7b8ca5860bf50739ab58f65d4fb328acc6be9d0` |

Todos os originais têm canvas40×40 e alpha0/255. Paletas9/11/13 das novas fontes são descrição, não aprovação artística. `source_manifest.json` por material registra URL/export/bytes/hash/custo. Fontes originais e receitas01 não devem ser sobrescritas se houver revisão futura.

![Quatro candidatos em1×](evidence/family_1x.png)

Há versão sem rótulos (`family_unlabelled_1x.png`), fontes nativas conjuntas (`sources_1x.png`) e zoom nearest8× (`sources_8x.png`). `family_game_crops_1x.png` concatena recortes70×65 da captura real, incluindo herói47 e os quatro materiais no chão atual e no neutro; `family_game_crops_8x.png` amplia essa prancha inteira por nearest somente para inspeção. `inspection_composition.json` registra retângulos e ordem. Nenhum zoom é fonte do jogo e nenhum desenho foi ampliado no renderer para parecer melhor.

**Decisão da coordenação após ver as duas pranchas1× e fontes8×:** pedra01/cobre03b passam visualmente como amostras restritas; ferro01/cristal01 ficam retidos. Pedra e cobre distinguem massa/material em1×, sem aceite da mina inteira. O ferro tem marca emU na crista e faixa semicircular que evocam peça esculpida/bacia. Cristal tem identidade por cor/prismas, mas hastes finas verticais sobre host liso lembram pilares/candelabro. Terraço real está visível, sem ponta falsa. Foi autorizada UMA revisão gratuita de cada um em pasta nova `../material_family_pilot02/`, preservando estas fontes01; remover artefato emU/bacia, criar inclusões compactas e prismas chanfrados com inclinações distintas/planos naturais. Sem outro modelo, geometria ou publicação antes de nova revisão.

A bancada960×540 usa `Main.draw_character` real em47; texturas minerais usam a mesma matemática de retângulo/nearest/white/arredondamento de `Main.draw_mineral`, escala47/56 e registro visual constante(20,33). Chão/tint atuais da mina1 acima e neutro abaixo, sem arte nova de fundo. **Nenhum perfil novo foi criado, compilado, configurado ou instalado**; sem World, controlador, input, ferramenta, contato, save ou catálogo normal.28 fontes observadas iguais antes/depois, incluindo Main6044c3ee e project.godot do usuário. Console gráfico limpo; processo encerrado e GPU liberada. A importação não mudou essas fontes.

O primeiro pedido de ferro recebeu recusa explícita da ferramenta ocupada, sem drawing/job ID; `receipt_01.json` preserva essa resposta. Após concluir e preservar os outros dois, a mesma receita foi enviada sequencialmente uma vez, retornando o primeiro e único ferro. Não houve resultado incerto regenerado. `request_02_technical_retry.json`/`receipt_02_technical_retry.json` registram a diferença técnica, não uma segunda tentativa artística.

A invocação isolada `--check-only` no Node2D herdado do Main não inicializou o autoload Game e foi inválida como teste de runtime. O aviso foi preservado em `attempt01_check_only_autoload_limitation.txt`; seu exit0 não foi considerado sucesso. A abertura real do projeto com autoloads capturou normalmente sem corrigir/contornar o runtime compartilhado. Esse é o resultado técnico usado nesta evidência.

Custo adicional total0 incluídas/US$0. Kit permanece14/25 confirmadas,11 livres,0 pendentes. Ledger registra as derivações e a revisão visual pendente. Não houve publicação, metadata geométrica de pedra/ferro/cristal, etapa de dano/quebra/drops, chão/paredes E2, exportação ou suíte integral. A próxima ação depende do parecer explícito da coordenação sobre estas primeiras artes.
