# NW — diagnóstico focal do contato na pedra 2×1

22/10/2026. **Causa reutilizável do gesto NW; não corrigir a pedra para esconder o vão.** A fonte 2×1 continua nativa aceita. A superfície baixa/ombro direito expõe um problema também presente nos quatro pequenos centralizados. Os relatórios e aceites históricos permanecem intactos; esta contraprova exige reabrir somente o contato NW. Minha leitura anterior em pranchas 1× não foi suficiente para certificar esse encontro fino.

Li `qa_stone2x1_Main01_review.md/json`, os focos literais [K2](qa_stone2x1_NW_diagnosis01/c0_K2_f21_12x.png) e [K3](qa_stone2x1_NW_diagnosis01/c0_K3_f23_12x.png), as dez pranchas NW anteriores e 40 PNGs originais (K2/K3 dos dois ciclos). Reconfirmei seus hashes/RGBA pré-encoder e que corpos, pegas e ferramenta NW são literalmente os mesmos do perfil aprovado `ee1f568d33f54f604706c5166a4db2dd8d72247128293ba2239be197ef598867`.

| Superfície, starter/60 Hz | K2, primeiro quadro150ms | K3, primeiro quadro183,333ms |
| --- | --- | --- |
| Stone1×1 centralizada | √10 ≈3,162px | 1px adjacente |
| Copper1×1 centralizada | √10 ≈3,162px | 1px adjacente |
| Iron1×1 centralizada | √5 ≈2,236px | 1px adjacente |
| Crystal1×1 centralizada | √10 ≈3,162px | 1px adjacente |
| Quatro pequenos antigos `kit_v1`, cada um | 1px adjacente | 1px adjacente |
| Stone2×2 take02 | 1px adjacente | 1px adjacente |
| Stone2×1 take01 | 5px, grama no vão | 1px adjacente |

São distâncias entre centros de **pixels efetivamente observados**, incluindo rampa metálica e todo contorno nativo da cabeça/pescoço, reconhecidos pelo UV inverso da ferramenta real; paletas minerais disjuntas e retângulos reais do Main. Ambos os ciclos repetem cada valor. Não é somente `working_edge` nem um aceite automático por distância. A cabeça ocupa exatamente o mesmo bbox de tela K2 `[460,263,476,273]` e K3 `[459,266,473,277]` nos dez datasets; mudam as superfícies. Na 2×1, o par mais próximo K2 é `(461,273)`/`(461,278)`; na stone1×1 é `(461,273)`/`(460,276)`. Coroas antigas mais altas e a 2×2 encostam na parte superior/lateral do cabeçote, sem excluir o defeito nos volumes baixos.

Origem reproduzível: `test-results/tile-resource-20261022/ew01_full_{registered,normal}_{stone,copper,iron,crystal}_capture60/timeline.json`, caso `up_left_starter_60_ore`; `ew01_large_capture60`, caso `northwest_corner`; `rectangle01_2x1_capture60`, caso `2x1_northwest_corner`. Quadros21/23/56/58, nas pastas respectivas. O relatório 2×1 tem SHA256 `b27a2ff0b8e0bf12c169d51232a4c4dc5847270d40e9170e4a97150683abb9d9`; PNG21 `4edb6f46d0368377a77dadfa76cfb032bcb2ab9362ef1b87921f056a67d27d4f`, PNG23 `0103337b1d35209d2edf88d2bc07f9b4bc8502867891277c609eadcee1a8c867`.

## Pré-composição factual e proposta mínima

Usar **oldK3 literal como candidato a contato K2**, antes de autorar pixels. Essa composição já alcança as dez superfícies no instante em que hoje aparece como K3. Fonte própria `assets/art/action_v6/mining_family01/body/up_left/raw01/03.png`, SHA256 `d464afd03b191be98c92b21c56775ed0bbdf8768fbb6780037ffa8ffd65be1b9`: 884px, partições800+84, palmas/cuffs reais. Os dois atlases `body/up_left/layers/{body_base,hands_front}.png`, crop `[192,0,64,64]`, registro0/pivô32,60/canvas64/escala56 permanecem literais.

| Rig literal proposto para o ensaio K2 | Valor |
| --- | --- |
| Primária real | `(22,30)`, pele `#fea15bff` |
| Secundária | Inativa/oculta; não fabricar pega |
| Ferramenta curta existente | `up_left_north_middle`,40×44; P17,29/S20,23; pixels/âncoras/segmentos/todos os tiers intactos |
| Origem / giro / plano | `(22,30)` / −50° / depth−10 |

No caso2×1, K2 atual tem origem861,682/giro−45° e aresta ideal≈849,724/671,911; oldK3 usa origem861,685/giro−50° e aresta≈848,888/675,932: desce≈4,021world. Isso explica a oportunidade; a prova principal continua sendo o metal real adjacente nos PNGs. O evento fica140ms e a duração475ms; primeiro quadro amostrado150ms não é o relógio do efeito.

Root deve primeiro testar essa composição literal em K2, nos mesmos atores/alvos/fontes/frações, incluindo a nova1×2, confrontando contato/faísca/rosto/pega e oclusão. **Não publique K2 e K3 duplicados.** Se o piloto estático passar, autorar novo K3 de assentamento distinto: flexão conectada de cabeça/tronco/cintura e antebraço/punho, apoio/botas fixos, bolsa ligada; hipótese inicial corpo+1px/antebraço+1–2px, não translação integral. A nova palma só será registrada onde a nova pele existir. Preservar identidade/paleta, sem inventar a mão distante. Partições complementares, NativeQA, precisão47/56, ciclos/contato30/60/144 e matriz afetada permanecem necessários. Quadros0/1/4, sete outras vistas, equipamentos, fontes minerais, alvo, ator, altura e relógio não mudam para esse reparo.

Nenhum desenho, operação PixelLab, PNG analítico, perfil, consumidor, Godot ou backlog alterado nesta tarefa. Custo e novas operações de arte: zero. Diagnóstico/proposta não aprovam a correção nem sobrescrevem os aceites anteriores.
