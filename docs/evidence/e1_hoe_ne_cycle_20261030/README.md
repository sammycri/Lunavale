# Enxada NE starter: ciclo02 para revisão

Onze poses próprias,420ms e contatoK6 iniciando em210ms: idle real, reunir as mãos, preparo aceito, levantar, descer, baixar a lâmina, contato aceito, puxar no chão, recolher, soltar e retornar ao idle real. Nenhum espelhamento W/E ou gesto de mineração. Ainda é fonte candidata; depende do compositor47 e parecer independente antes de tiers/Main/publicação.

- [Prancha nativa](../../../assets/art/action_v6/hoe_northeast_pose01/cycle_ne02/full.png), [GIF420ms](../../../assets/art/action_v6/hoe_northeast_pose01/cycle_ne02/animation.gif), [NPZ de camadas](../../../assets/art/action_v6/hoe_northeast_pose01/cycle_ne02/layers.npz).
- [Fixture opt-in](../../../assets/art/action_v6/hoe_northeast_pose01/rig_cycle02/fixture.json), três atlases880×64 literais de corpo/antebraço/palmas; ferramenta02 própria continua separada e rígida.
- [Galeria compacta47](../../../tests/review_hoe_northeast_cycle.gd), derivada da galeria de ciclo W sem alterar o arquivo original, renderer ou qualquer catálogo normal.
- [Plano de tempos/pegas](cycle02_rig.json), [receita01](cycle01_recipe.json), [revisão02](cycle02_changes.json), [receita02](cycle02_recipe.json), [testemunho nativo](../../../assets/art/action_v6/hoe_northeast_pose01/rig_cycle02/native_witness02.json).

Canvas80×64, pivot40,60, registro0,0, fonte56 e destino47. Durações30/40/40/40/30/30/40/40/50/40/40ms. PreparoK2 e contatoK6 preservam exatamente os três layers das duas poses aprovadas. Todos os418 pixels opacos da cabeça e137 dos pés permanecem literais em cada pose, com a translação de torso/cabeça declarada. Primeiro e último quadros preservam alpha e RGBA visível do idleNE original; o serviço normaliza RGB invisível de transparências.

A puxadaK7 move o conjunto rígido `[-2.474873734, +2.474873734]` pixels nativos ao longo do chão, em direção aos pés:3,5px. Duas pegas e duas palmas de pele efetivas existem em todos os oito quadros de ferramenta visível(K1–K8). Após recolher, K9 oculta a ferramenta, libera explicitamente a mão secundária e baixa a mão próxima; K10 é o idle original. K0/K9/K10 têm ferramenta oculta e secundária inativa. Isso evita afirmar uma segunda pega em uma mão já liberada.

Os layers corporais **se sobrepõem na ordem autoral**; não são uma partição sem overlap. As poses03 aceitas já têm129 pixels corpo/antebraço e47 corpo/palmas sobrepostos nas duas poses. A coordenação autorizou preservar essa ordem e recomposição exatas, em vez de redesenhar as fontes. Atlases são codificação literal das camadas nativas; o atlas corporal reúne braço distante e corpo na ordem original. Nenhum pixel da ferramenta foi incluído no corpo.

## Tentativas e custo

01, Workbench `d4af66ab-947d-444c-874f-7cc5629ab6ca`: inspeção mostrou que os nós das palmas intermediárias herdaram o default oculto da fonte estática. Preservado em `cycle_ne01`, sem aceite.

02, Workbench `e83b18a5-69dd-4112-9777-ccda1947157f`:13 alterações de visibilidade ativam somente essas palmas, sem deslocar braços, corpo, ferramenta, pegas, tempos ou poses aprovadas. Estado técnico do serviço `needs_visual_review`; a revisão artística independente do ciclo segue pendente.

Duas operações nativas gratuitas nesta etapa, zero geraçãoIA/US$0. A ferramenta02 aceita anteriormente permanece SHA256 `9b6c04106781d780921dc41a685c97e16f076d9a35a57998e8c658036f9c9236`. Fonte idleNE: SHA256 `506329335fc53c0d7464e34167c3c2d82c0ffdaaf55165a43392b1f87cf93240`. Receitas/recibos/tentativas preservados; nenhum Godot/janela executado pelo autor.

## Execução pela coordenação

Importar somente os três PNGs de `rig_cycle02`; ferramenta02 já importada. Em diretório novo:

```text
--headless --path <pasta original do projeto> --script res://tests/review_hoe_northeast_cycle.gd -- --evidence-root=res://test-results/e1_hoe_ne_cycle_20261030/headless01/native
```

GPU: retirar `--headless`, adicionar `--capture`, usar `res://test-results/e1_hoe_ne_cycle_20261030/gpu01/native` novo. Galeria desenha onze poses reais47 e grava seus recortes2× literais. Altura56 é somente preparação numérica. Os relógios30/60/144 no harness são amostragem de fase, não prova do controlador/Main ou fluidez em tempo real.

Julgar o arco e descida, corte planoNE, ambas as pegas, força/puxada no chão, recolhimento e transição para idle. Só após aceite do ciclo pela coordenação/QA ampliar os três materiais e preparar Main/input NE. W×4, E/S/N, originais estáticosNE, normais, renderer, helpers, pointers e backlog não foram alterados.
