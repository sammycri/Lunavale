# Projeção/anatomia O — diagnóstico sem nova arte

21/10/2026. **A diferença é de abertura do plano corporal; não encontrei prova clara de handedness invertida ou idle O igual à diagonal.** Walk/run mostram sobretudo perfil; idle O abre mais ombro/peito e deixa o braço próximo mais separado. É um giro em lugar plausível, mas precisa atuar no corpo. A ponte só de cabeça não o faz. Isso também não obriga a conservar o idle: padronizá-lo como perfil é uma decisão artística possível, com dependências próprias.

![Regiões e hipóteses anatômicas](annotated_projection_8x.png)

Resolvi os overlays normais v3→actions→v4→v5, substituindo o clip inteiro por estado/vista como ActorMotionCatalog. São24 quadros: idle O1, walk O8, run O8, dash O6 e idle SO1 como referência angular. As pranchas `sources_normal_native_1x/3x.png` mostram todos; `selected_literal_8x.png` mostra seis exemplos sem anotação. Não houve engine/GPU.

## O que as fontes sustentam

- **Idle O:** um olho/face lateral dominante, orelha e nuca do mesmo lado da locomoção; peito/ombro mais abertos e cuff/mão próximos mais afastados do eixo. O braço distante não tem cadeia independente legível; a faixa clara frontal não deve ser declarada uma segunda mão.
- **Walk O0/2 e demais adjacentes:** tronco estreito, manga próxima de perfil, variação de passada/braço. O braço distante fica parcialmente oculto. Não há indício inequívoco de troca anatômica direita/esquerda entre idle e walk.
- **Run O:** inclinação e contrabalanço; uma manga/antebraço recua e há um cluster frontal compatível com punho distante, mas sua articulação continua inferida. O arquivo se chama `hero/dash/left`, porém o catálogo v4 o resolve como **run**, não o dash atual.
- **Dash O v5:** família mais próxima do repouso3/4; seis quadros resolvidos. O último usa `source_frames/00.png`, fonte64×84 e **rect(0,10,64,64)**, registro(0,0), fase0,96. Seu alpha e todos os RGBA visíveis são exatos do idle O atual. Há3198 diferenças somente em RGB transparente; os PNGs não são byte iguais. A dependência está em `dash_idle_dependency.json`.
- **Idle SO:** mostra mais plano frontal, ambos os braços/cuffs separados e alça mais diagonal. O idle O não é a mesma vista diagonal. A continuidade de face/alça e das regiões próximas não prova lateridade anatômica absoluta quando o outro lado está oculto.

Na anotação, O?/P?/D? são hipóteses de ombro/profundidade, não juntas medidas. C/A apontam regiões visíveis de cuff/faixa; não são sockets. F1/F2 apontam botas: carga/apoio é leitura da sequência, não medição de contato3D. Os pontos não são uma máscara ou permissão de pintura. Os campos normais `hand` têm `hand_authored=false` e não foram usados como prova de palmas.

## Duas opções, sem execução

| Opção | O que resolve / limite | Alcance e revisão necessários somente O |
| --- | --- | --- |
| A: giro corporal até o idle existente | Anatomia plausível; preservar repouso3/4 exige ombros/peito/braço/pelve/botas acompanharem a face. Não é mais uma cabeça intermediária. | W0/W4 têm apoio próprio; prefixos0/4/5 e o início inverso idle→walk/run continuam a rever. Não basta acrescentar uma pose ao terminal W0. Idle e dash atuais podem permanecer, sem herdar aceite das novas pontes. |
| B: idle O mais alinhado ao perfil da locomoção | Pode reduzir a divergência de projeção nas entradas/saídas de walk/run; não resolve por si só passada/apoio. Não é uma correção comprovada de espelho/handedness. | Nova fonte idle O, bookend literal do dash O e revisão da recuperação6/7→00→idle, candidato/proveniência e emendas de todos os oito quadros walk/run. Também rever os retornos/fallbacks que realmente usam hero/idle/left. Não basta trocar o caminho do idle. |

**Recomendação:** não tratar o idle como bug de lateralidade confirmado. Antes de outra ponte, decidir se o repouso O deve manter a abertura3/4 atual ou conservar perfil. A evidência permite A como giro corporal real; B é coerente se a direção de arte escolher padronizar perfil, mas reabre uma recuperação de dash já aprovada. Não autorizo outra pose nem escolho compensação de registro para essa decisão. Nenhuma opção foi implementada.

`source_records.json` registra caminhos/SHA/rect/pivô/registros; `resolved_source_observation.json` documenta os catálogos lidos e seus hashes no intervalo da leitura. A primeira seleção ampliada omitiu o rect y10 do arquivo dash84px; ficou preservada como **INVALID**, corrigida nas pranchas finais. Nenhuma conclusão usa esse diagrama inicial. Fontes/índices anteriores intactos. Custo0; sem serviços, máscara de autoria, nova arte/job, Godot/import/GPU, catálogo, tempos ou projeto alterados.
