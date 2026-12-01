# Candidata parcial — frente esquerda já existente no cobre

29/10/2026. **Proposta de apresentação para E inferior, não implementação nem aceite.** `is_gate:false`; `art_accepted:false`. Não resolveS/SE nem libera BL-007.08/BL-012.03 ou publicação.

Nos PNGsGPU reais E inferior, a cabeça da picareta encosta no contorno frontal/lateral esquerdo da rocha, enquanto a resposta amarela aparece no topo. Isso ocorre no [centro/perto emK2](GPU_review01/east_bottom_center_vs_collision_K2_3x.png), não depende de uma interseção escondida. A própria fonte take02 já desenha essa frente; não é necessário pintar ou inventar superfície para alcançá-la.

O [sidecar proposto](front_surface_candidate01.json) registra a faceta frontal esquerda da camadaNPZ `front`: RGBA `#515647ff`, descontando qualquer pixel coberto pela camada `top`. São310 pixels nativos, bbox inclusiva8,44..30,68. A inclusão mineral e as fissuras que sobrepõem essa mesma faceta continuam sendo material da frente, não a transformam em topo. O JSON contém spans exatos e o polígono original do segundo comando `front_planes` da receita de autoria; nenhuma coordenada foi desenhada em função da posição do golpe. O [emissor](build_front_surface_candidate01.py) só lê fontes e escreve metadados, sem produzir imagem.

A ancoragem é confrontável com o mesmo raster67/80, origem927,346, sem reancorar a rocha:

| ObservaçãoGPU | Aresta rígida real/world | Inversa no nativo | Pixel nativo/autoridade |
|---|---|---|---|
| E inferior centro, f00134 | 938.8214,389.0357 | 14.1151,51.3859 | (14,51): frente opaca#515647, topoalpha0 |
| E inferior primeira colisão, f00165 | 942.8214,389.0357 | 18.8912,51.3859 | (18,51): mesma frente opaca; o vizinho(19,51) também pertence à faceta |

Esses pontos correspondem à região frontal que leio em contato nos originais. O cálculo ajuda a localizar os pixels; não substitui a leituraGPU e não cria critério fino para dano. O ponto atual da faísca945.425,379.5 pertence à política de projeção/clamp no topo, separada do metal que está na frente.

Experimento mínimo possível: usar **somente para E inferior e esta entidade/superfície** um binding de apresentação que identifique o contato rígido observado na faceta frontal existente e emita ali a resposta, com a mesma transformação e ordenação. Não escolher o pixel conveniente mais próximo quando o metal estiver no vazio; não deslocar a cabeça ou usar uma faísca para encobrir um vão. Aresta, superfície e FX precisam ser vistos juntos emK2 antes de qualquer aceite. O protótipo deve registrar a origem da ancoragem e recusar inferir visibilidade apenas porque o ponto pertence à máscara.

PNG/NPZ/receita, face superior, apoio/centro, sort, fonte/rig/pegas/tempo da ferramenta, ator/minério, alvo lógico, ID/HP, custo e recompensa permanecem inalterados. O sidecar não substitui a variante ou catálogo normal e não acrescenta um teste de ponta fina à elegibilidade do dano. A proposta não é uma política geral de superfície paraN, diagonais, outros materiais/tamanhos ou tiers. Uma implementação isolada e sua revisão própria ainda precisam ser autorizadas pela coordenação.
