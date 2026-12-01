# Rega S/W — dois ciclos starter de fonte

Entrega de autoria, **aguardando importação/execução da coordenação e revisão artística independente**. Não há Main individual, materiais adicionais, rega real, alteração de catálogos normais ou publicação.

As quatro poses próprias do lote anterior foram aceitas em `e1_watering_sw_stills_20261030/independent_stills_review01/review01.json`, hash `286f3c19…`. Os ciclos preservam literalmente todas as seis camadas de preparar em K4 e de inclinar/regar em K6/K7, incluindo projeções, pegas, roupa, cabelo, bolsa e pés. K0/K11 compõem exatamente os pixels visíveis do idleDown/idleLeft corrente. Canvas64×64, pivô32,60, registro0,0, densidade56→47 desde a fonte.

## Relógio e gesto

Doze chaves em `0,30,70,110,140,170,210,250,290,330,370,400ms`; duração total420ms. K0 é repouso; K1 alcança a cintura; K2/K3 elevam/aproximam o regador; K4 é o preparar aprovado; K5 inicia a inclinação; K6/K7 são o regar aprovado; K8/K9 erguem e recolhem o recipiente; K10 retorna as mãos e guarda a ferramenta; K11 é o repouso exato. Tool visível e apoio ativo somente K2..K9. Os endpoints têm ferramenta oculta e apoio inativo.

Água apenas no intervalo semiaberto **210..290ms**, K6/K7. S conserva o plano frontal e abaixo do corpo; W conserva o plano distante antes de todas as camadas. Bico elevado e chão Q25 são pontos separados; não se deslocou herói, bico ou alvo para tornar gotas visíveis. O fluxo é apresentação da galeria, sem evento de gameplay ou alteração de solo.

W usa o corpo idleLeft e mão direita anatômica distante na alça superior; a mão esquerda próxima sustenta a base. A aproximação/recolhimento é lateral na altura da cintura, preservando os pés. Não é espelho de E. S usa a perspectiva frontal encurtada aprovada. As duas projeções originais por vista são suficientes para a pequena inclinação; não foi criada uma projeção intermediária artificial, rotação dinâmica, recorte de alfa ou esticamento.

## Fontes e histórico

- Workbench manual gratuito01: `f3fa26cc-4f57-41bb-b944-1c9eacf34555`, arquivos `cycle01/`. Recusado pelo exportador: a mão de apoio W K2 cobria a região dos pés ao baixar o regador. O export deixou S `rig_cycle01` e W `rig_cycle01` parcial, preservados e fora do ensaio final.
- Workbench manual gratuito02: `345b750f-8f04-4edd-879f-bc249ca6af3b`, arquivos finais `cycle02/`. Corrige somente o trajeto W; S e as bases W de cabeça/corpo permanecem literais01.
- Fonte final para engine: `assets/art/action_v6/watering_{south,west}_pose01/rig_cycle02/fixture.json` e seis atlas corporais por vista. Os regadores continuam nos atlas separados aprovados `rig_stills02/tool_atlas.png`.
- `native_receipt01.json`/`native_receipt02.json` fixam URL/hash/bytes de exports. `export_cycle02.py` faz apenas concatenação literal de arrays NPZ em PNG e metadados. Nenhuma pintura local ou geração paga.

`source_checks02.json`: 188 verificações literais, sem falhas. `preflight01.json`: 200 verificações de fonte/procedência e F32, sem falhas; 144 composições de 24 chaves ×3 origens ×2 alturas. Pegas ativas previstas: máximos0.919091/0.913199px, tolerância normal2px. Essas contagens não substituem o gate óptico nativo.

## Ensaio de fonte pela coordenação

Harness `tests/review_watering_south_west_cycles01.gd`: valida esquema de camadas/equipamento/clock/timeline/flags antes dos decoders, texturas com cache forte, compositor normal sem alterações. Exercita as 144 composições, limites1µs antes de todas as chaves e amostragem pura de fases30/60/144Hz. **Isso não executa Main, simula input, garante FPS ou constitui filme temporal do controlador.**

GPU: galeria1280×960 com todas as24 chaves em47px, crops literais nearest2×/4× por vista e quatro diagnósticos claramente separados sem corpo/cabeça. A amostra nativa de fluxo respeita a oclusão física; ausência de gotas por oclusão não autoriza desenhá-las acima da cabeça. Captura guarda foco, pin antes/depois, nenhuma escrita em save pessoal. CLI em `handoff01.json`; root executa engine em diretórios novos.

O freeze pequeno e explícito inclui os novos insumos, ferramentas/poses aprovadas, idles, catálogos e dependências transitivas dos três leitores, além de Main966/Game/renderer/manifesto/projeto/E/N protegidos. O gate ainda é **somente ciclos S/W starter de fonte**. Materiais dependem do aceite independente posterior; a matriz conjunta precede qualquer publicação.
