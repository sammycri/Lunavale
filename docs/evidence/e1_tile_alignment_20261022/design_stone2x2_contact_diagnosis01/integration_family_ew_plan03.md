# Integração proposta da próxima família E/W

22/10/2026. Plano de dados e validação; nenhum perfil, PNG, código ou pointer foi alterado nesta entrega. A montagem depende dos novos K3 corporais do motion_design e dos respectivos aceites. Não há ciclo candidato completo ainda.

## Base e limite da estática

Usar como base literal `assets/art/action_v6/mining_tile_contact01/profile_pending02.json`, SHA `a07158b4d2f99616b7927813706bf73de323761fd7fb76954c3c311a55594241`. A proposta02 está em `gesture_proposal02.json`, SHA `0500fa20c330f0f9d1af1f09a59aaddf1b73b0c4045eb1ede1e3cfb0c2a423fd`.

O root executou o ensaio estático: 742 verificações, 12 arenas, 30 PNGs e zero falhas de instrumentação; o relatório foi conferido por leitura em `test-results/tile-resource-20261022/ew_contact_static01/report.json`, SHA `b06dbd7ccb80d61fcdfa82e4e643d44a214838ac4ced39e1e630f46127d8f551`. São 12 controles K2, 12 corpos K3 literais e 6 composições E90, no mesmo instante lógico de 150 ms. Esse PASS não aprova contato artístico, arco, assentamento, cadência ou publicação. O parecer `qa_ew_proposal02_preflight.json` autorizou somente esse experimento. A revisão visual dos resultados e a liberação do novo K3 continuam dependências reais.

Atualização de coordenação recebida após essa leitura: QA independente, autor e root deram avaliação preliminar favorável às doze composições; o root autorizou os novos K3 gratuitos em `assets/art/action_v6/mining_ew_contact01/body/{right,left}/settle03`. A entrega/QA nativa desses corpos continua pendente. Na célula inferior da 2×2 a marca fica mais alta/interna que a ponta: a composição favorável não prova coincidência exata entre aresta física e feedback. Não alterar a face ou encaixar o gesto para eliminar essa diferença neste incremento.

## Alterações delimitadas no futuro perfil sibling

Preservar o perfil base e os atlases antigos. Criar um JSON novo, inicialmente `pending`, sem instalar o override dos testes no Main normal. O consumidor normal já usa `active_mining_family.resolve` em `scripts/main.gd:2156`; a fixture estática não faz parte desse caminho final.

| Campo | Próximo dado proposto | Dado preservado |
| --- | --- | --- |
| `directions.right.clip.frames[2].layers` | Camadas literais do antigo K3 E, crop `[192,0,64,64]` dos dois atlases atuais | Pixels, separação base/mãos e profundidades 0/20 |
| E K2 `sockets` | P `[36,40]`, S `[44,40]`, secundária ativa | Testemunhos reais de pele da proposta02 |
| E K2 `tool` | `right_canonical_east`, origem `[36,40]`, rotação `PI/2` | Visibilidade, depth 10, PNG e geometria do equipamento |
| `directions.left.clip.frames[2]` | Corpo e rig completos do antigo K3 W: P `[28,41]`, S `[20,41]`, origem `[28,41]`, rotação `-1.849095985800008`, `left_north_long` | Camadas literais crop `[192,0,64,64]`, profundidades e ferramenta |
| E/W `frames[3]` | Novo assentamento corporal, novas partições complementares e rig observado nesses pixels, após QA | Slot temporal K3 e ferramenta curta separada |
| E/W `clip.revision`, `dataset_id`, `review_status`, proveniência | Novas revisões/IDs de clip e estado `pending`; registrar antigo K3→novo K2 e novo corpo→K3 | As seis outras entradas de direção permanecem literais |

Copiar **a fonte/rig** do antigo K3 para K2, não seu `start_phase` ou seu papel antigo. O novo K2 tem `authored_key=contact`, início `140/475`, e K3 tem início `180/475` e papel de seguimento. O `contact_frame` permanece 2. O relógio E/W continua 475 ms, contato 140 ms, inícios 0/100/140/180/400 ms e durações 100/40/40/220/75 ms. O loader já exige essa agenda e a normaliza em `scripts/review/mining_family.gd:124`; não é necessário mudar helpers, seletores ou relógios.

O desenho indicativo do novo K3 prevê cabeça/tronco +1 px e braços/cuffs/palmas +2 px, reconstruindo pescoço, ombros e cintura com os pés expostos estáveis. Posições E `[36,42]/[44,42]` e W `[28,43]/[20,43]` são **alvos de autoria**, não sockets já certificados. O rig só poderá registrá-las se os novos PNGs mostrarem palmas reais e os gates de pega passarem. Não deslocar o sprite inteiro nem completar o quinto corpo com filler/idle ou repetição do novo K2.

Manter em cada clip: canvas `[64,64]`, pivot `[32,60]`, registro `[0,0]`, escala 56 e `rigid_trajectory=""`. Os `contact_native` canônicos E `[61.787234042553195,45.70212765957447]` e W `[2.21276595744681,45.70212765957447]` também ficam literais; não devem ser ajustados à pedra ou à nova aresta. 0/1/4, demais seis vistas, posição/pés do ator, alcance, seleção de célula, face dos minerais, sort, custo, força e efeitos lógicos não entram nesta alteração.

## Fontes, equipamento e cinco corpos distintos

Preferir novos K3 em fontes sibling próprias de 64×64, com `body_base` e `hands_front` por vista. Isso mantém 0/1/4 e o antigo atlas fisicamente intactos. A união RGBA das duas partições deve reproduzir o novo corpo, sem perda, sobreposição ou recolor; a ordem de braços/cuffs precisa de leitura nativa, não apenas igualdade de máscaras.

Com esse arranjo, os 44 arquivos atualmente referenciados continuam necessários, e quatro novas camadas elevam o índice a 48 fontes. A contagem é consequência dessa montagem, não um número a preencher: o loader exige que `source_hashes` e `source_pixel_hashes` contenham exatamente os paths referenciados por camadas/equipamentos. PNGs brutos e recibos que não são renderizados ficam na proveniência/handoff, fora desses índices. Registrar SHA dos bytes e hash RGBA8 canônico com RGB zerado somente onde alpha=0, conforme `canonical_texture_hash` em `scripts/review/mining_family.gd:188`.

O `Source.read` atual permanece sem exceções: cada direção precisa de cinco regiões **e cinco rasters RGBA diferentes** (`tests/mining_family_review_source.gd:48`). E/W ficarão 0, 1, antigo3, novo3, 4, todos distintos. Nenhum perfil intermediário com K2/K3 corporalmente iguais deve ser montado para contornar esse gate.

Se E/W recebem novos `dataset_id`, atualizar somente a vinculação `equipment[tier][view_id].dataset_id` correspondente, porque o loader exige identidade com o clip. São `right_canonical_east` e os três views W já existentes (`left_canonical_east`, `left_north_long`, `left_north_middle`) nos quatro tiers. Os `view_id`, IDs de equipamento, paths/bytes, rects, grips, working_edge, segmentos, material/recolor, escala e demais campos geométricos permanecem literais. Marcar as novas vinculações como pendentes até a revisão; não editar as projeções das outras vistas. O `family_id` pode permanecer o identificador atual, com a revisão identificada pelo novo path/hash e proveniência, evitando alterar o contrato do catálogo.

## Ordem dos gates antes da matriz completa

1. **Arte e rig autorados:** QA lê os dois K3 novos nativos/ampliados, cadeia inteira cabeça→tronco→braços→palmas, apoio e ligação de costas/bolsa; depois partições/rig nos quatro tiers. A revisão visual das 30 estáticas precisa liberar a escolha E90/W literal. Nenhum passe numérico substitui esses dois aceites.
2. **Montagem completa opt-in:** novo sibling com oito vistas/quatro tiers e índices exatos. Comparação de dados e hashes prova que só os slots E/W 2/3, a revisão/proveniência e as vinculações de dataset previstas mudaram. `Source.read` prova cinco rasters distintos por clip; `Family.validate_profile` prova schema, fontes reais e preparação. Ambos devem passar sem ajuste de tolerância ou fallback.
3. **Precisão e composição focadas:** `tests/test_mining_family_precision.gd --family-profile=<novo>` cobre as cinco poses, oito vistas/quatro tiers, alturas 47/56 e frações/limiares finitos do raster; registrar os piores casos, sem chamar grade finita de prova universal. `tests/render_mining_family_static.gd --directions=right,left --tiers=starter,copper,iron,lunar --family-profile=<novo>` gera oito pranchas/80 amostras literais em 47/56 para palmas, equipamento e profundidade. K3 novo não recebe aceite por ser diferente em hash.
4. **Main real e ciclo:** sem a subclasse `ew_contact_static_main`, usar o novo perfil no Main normal de revisão. Primeiro quatro minerais 1×1 com `test_mining_family_flow.gd`, E/W, starter, 60 Hz e dois ciclos, lendo também K1→K2→K3→K4→idle/repetição. Para pedra 2×2 usar `test_large_stone_2x2_flow.gd` com o mesmo perfil/take02: esse harness aceita doze pares fixos, não um filtro E/W inexistente; os quatro pares E/W são o foco e os demais são controles. Reter PNGs completos/pré-encoder, intenção congelada, efeitos/HP/custo e a primeira amostra de contato. O gesto deve tocar o material aos 140 ms, não obter aprovação por tocar apenas depois, em K3.
5. **Ampliação:** depois desse ciclo favorável, expandir E/W aos quatro tiers e 30/60/144 Hz, vazio e minério e aos planos de profundidade realmente acessíveis. `ore_plus4/ore_plus8` são arenas iniciais declaradas e a relação de sort precisa ser medida; os top/bottom da 2×2 não provam por si só os dois branches. Os testes lógicos do fluxo incluem os limites 1 µs antes/exatos e guardas de cancelamento/pausa/snapshot. Só então executar a matriz completa acordada de oito vistas e os materiais/variantes correspondentes, documentando qualquer evidência reutilizada como reutilizada, sem chamá-la de recaptura.

Todos esses comandos são propostas para execução exclusiva do root em diretórios novos; nenhum foi executado nesta entrega. O teste de publicação com `--candidate-profile` só será pertinente quando todos os status necessários forem aprovados e o perfil completo estiver congelado. O pointer normal04, o JSON a071 e os experimentos anteriores permanecem intactos até uma publicação atômica expressamente conduzida pelo root. O ensaio E/W não conclui geração V2, migração de saves, outros tamanhos de recursos ou BL-012.03.
