# Semear S — duas poses próprias, revisão02

Piloto isolado para semear: mão direita pinça junto à bolsa/cintura, depois estende e abre a palma para soltar. Não usa picareta, arco de mineração, ferramenta fictícia, tiers ou ícone de inventário ampliado. O grão2×3 foi desenhado especificamente para apresentação no mundo. Nada deste piloto está vinculado ao jogo normal.

Fonte própria: `assets/art/motion_v3/hero/idle/down/00.png`. Cabeça/rosto, pescoço central, pés e mão esquerda permanecem literalmente iguais, descontando RGB sem alpha. O núcleo da bolsa continua literal na camada inferior e fica naturalmente oculto pelo braço na pose de soltar. A mão ativa tem pixels próprios, manga/cotovelo articulados e punho marcado. Canvas64×64, pivô32,60, registro0, densidade47/56 desde o início. O pequeno abaixamento de ombro de31 para32 sugere intenção para a frente sem deslocar rosto/pés. A revisão02 afina a borda da manga e reduz a palma aberta; a tentativa01 está preservada.

As fontes vêm exclusivamente do Workbench manual gratuito: stills01 `27676da1-cd94-4d59-96e7-b9604d9c2548`, revisão02 `cfb03f04-1e1e-4941-99c2-a29a71280380`, grão `50de07ff-74f5-41d6-8b5f-9180e4d4918f`. Nenhum job pago, modelo gerador ou pintura por Pillow. `export_stills02.py` só empacota arrays RGBA literais do NPZ em atlas.26 verificações locais passaram; este é resultado do autor, não aprovação independente.

Referência disponível foi consultada somente em leitura: recibo/atlas privado do farmer Stardew e começo do CIL `performBeginUsingTool` já extraído localmente. Isso sustenta a separação entre intenção, animação e ação nativa, mas **não demonstra uma animação específica de semear em Stardew**; não se alega correspondência quadro a quadro. As duas poses, paleta e grão são próprios de Lunavale e nenhum pixel da referência entrou nos arquivos.

## Revisão nativa pela coordenação

`tests/review_seed_south_stills.gd` é um compositor opt-in body-only. Não altera o sampler existente, nem inventa gear. Usa a mesma expressão canônica de retângulo de corpo de Main/Core, texturas realmente importadas, nearest, janela960×540, câmera/escala fixa, dois stills1× e detalhe3× dos pixels capturados da segunda pose. A linha mão→Q25 é guia diagnóstica; um grão separado mostra origem na palma. Nenhuma espécie, custo, inventário ou evento é simulado.

Executar pela coordenação com Godot do projeto, primeiro headless, depois GPU:

```
--path . --headless --script res://tests/review_seed_south_stills.gd -- --evidence-root=res://test-results/e1_seed_s_stills_20261030/headless01/native
--path . --script res://tests/review_seed_south_stills.gd -- --capture --evidence-root=res://test-results/e1_seed_s_stills_20261030/gpu01/native
```

Não executei engine ou compilei o script. A captura verifica foco contínuo e preserva viewport original; o relatório registra hashes antes/depois de normais, fixture, texturas e harness. Não é teste de Main, sampler, inputs, save, gameplay ou ciclo completo. O Core continua exigindo equipamento: após aprovação destas poses, a coordenação introduzirá `equipment_mode:none` explicitamente, mantendo ferramentas com equipamento obrigatório por padrão.

## Dependência seguinte

Somente após aprovação independente/nativa destes stills: autorar10–12 poses próprias com bookends idle e gesto pegar→pinçar→soltar160ms→recolher, duração320ms, sem nova lógica de plantio. As duas poses aprovadas deverão permanecer literais. Depois seguem as outras sete vistas e os gates funcionais em Main. Sem publicação parcial.
