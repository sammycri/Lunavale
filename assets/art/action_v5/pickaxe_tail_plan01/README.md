# Cauda curta — quatro máscaras propostas

21/10/2026. Resposta ao cabo longo apontado por Sammy na E/G0. **Somente proposta, nenhuma pintura ou substituição de PNG.** W0 revision01 está fechado; a frente S fica suspensa e seu plano9 permanece literal.

![Máscaras propostas](masks_diagnostic_4x.png)

Cinza=RGBA protegido; vermelho=apagar; amarelo=acabamento da ponta. P/S/aresta são marcas diagnósticas, não pixels de jogo. `sources_literal_1x.png` mostra os originais, copiados byte a byte em `sources/`. Não é Main ou sprite corrigido.

| Vista | Canvas | P / S / aresta | Cauda atual¹ | Apagar | Tampa | Protegidos |
| --- | --- | --- | ---: | ---: | ---: | ---: |
| E/G0 | 40×56 | (14,32)/(14,24)/(24,9) | 21,00px | 76 | 10 | 2154 |
| N longa | 40×48 | (18,35)/(20,28)/(18,10) | 10,44px | 29 | 6 | 1885 |
| N média | 40×44 | (17,29)/(20,23)/(16,11) | 12,52px | 30 | 6 | 1724 |
| N curta | 40×40 | (14,22)/(17,18)/(13,11) | 13,60px | 34 | 4 | 1562 |

¹Projeção dos pixels opacos no eixo próprio `u=normalize(P−S)`, após o plano P. Não é comprimento3D calibrado. Na E, (14,53) é opaco e y54 é transparente. A metadata atual G0 usa P14,32/S14,24; o fixture estático histórico P14,40/S14,28 não foi alterado.

**Corte:** `t=dot(q−P,u)`. Remover alpha somente onde t>5. A faixa4≤t≤5 poderá receber acabamento autoral com a paleta original, recolorindo ou retirando cantos já opacos, sem acrescentar alpha. Manter ponta ligada ao cabo nessa faixa. São169 remoções previstas e26 pontos de acabamento; os7325 pixels restantes ficam RGBA literais.

Centros nominais a4,5px após P: E(14;36,5), longa(16,764;39,327), média(14,988;33,025), curta(11,3;25,6). Os últimos centros opacos permitidos ficam a5/4,945/4,919/5px. A borda quadrada do pixel pode ultrapassar essa medida até0,707px; largura e distância radial não são a medida longitudinal. Densidade47/56 e escala-base56 permanecem.

**Protegidos:** cabeçote/encaixe, trecho entre as duas mãos e até a aresta, vizinhança3×3 de P/S/aresta, canvas inteiro fora das duas máscaras, inclusive transparência. Não mudar anchors, P→aresta, geometria de trabalho, paleta, densidade, corpo ou transform. A tampa diagonal da curta tem só4 pontos: se não permitir acabamento natural, parar antes de ampliar a máscara.

Cada `*_mask.json` contém fonte/SHA, autoridade dos anchors/SHA, coordenadas/RGBA e scanlines inclusivas de remoção/tampa/proteção. `summary.json` reúne as quatro vistas. `preservation.json` confere os originais e índices anteriores. O script apenas lê fontes e desenha diagnóstico rotulado; não exporta ferramenta cortada.

**Próximo gate:** coordenação revisar as máscaras e liberar, se adequado, um único lote gratuito das quatro caudas em novas fontes. Depois, comparar E anterior/corrigida no mesmo G0, corpo/transform/pegadas literais,1×/4×/CPU47, para mostrar a proporção em contexto. Isso não aprova gesto, emenda ou ciclo.

Realizado: **0 chamadas remotas,0 incluídas/US$0**, sem consulta de saldo ou recibo de geração. Sem Godot/import/GPU/controller, edição de runtime/catálogos/backlog/project.godot ou estudo adicional S.
