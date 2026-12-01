# SE: quatro materiais, fonte e Main opt-in

Sucessor isolado do Main SE starter aprovado. Reutiliza literalmente as cinco poses SE e os quatro atlas de ferramentas do perfil publicado. Nenhum PNG, geracao ou recoloracao novo. O cache altera apenas a identidade de dataset da copia de equipamento em memoria para compor com o corpo SE; geometrias, pegas, segmentos, densidade e alpha permanecem literais. O corpo e o relogio475/190 nao mudam.

`mining_se_materials_source01.gd` segue o cache S4 aceito, com as cinco vistas `se_*`, projecao/rotacao SE e regiao de cabeca [88,10,13,9]. As quatro paletas RGBA foram conferidas no atlas real:64pixels metalicos em cada mascara nativa; os3pixels de madeira dentro da regiao ficam excluidos. As quatro silhuetas e todos os pixels nao metalicos do atlas sao identicos ao starter. Isso demonstra equivalencia de fonte, nao aprova anatomia GPU ou contato global.

`review_main_r2_se_materials01.gd` herda diretamente o Main SE01. As seis funcoes de R2, admissao/binding e factory World, alem de `resolve_resource_hit`, continuam literais no antecessor. Somente apresentacao/material/head definition e snapshot sao estendidos. O material vem de `active_work_intent.tier`, conferido contra `action_equipment_tier`; trocar slot ou melhorar Game.equipment durante a acao so afeta o proximo gesto. O witness K2 e preparado no proprio evento antes da remocao nativa e apenas escolhe a posicao da faisca. Nenhum alpha entra na elegibilidade ou no dano.

O harness herda navegacao e controles R2 do starter e preserva seus nove casos logicos, estendendo a quatro niveis reais. A matriz completa tem36casos (4materiais x3posicoes naturais x30/60/144),24hits e12negados. GPU fica explicitamente em12casos60Hz,384originais960x540,29amostras ativas mais3repousos por caso. Os passos sao de simulacao fixa, nao uma medida de FPS real.

Todos os niveis sao obtidos por `Game.grant_reward` privado para financiar e `Game.upgrade` publico para consumir os custos reais; nao ha atribuicao direta de nivel. Ha57upgrades na matriz completa,21na opcao somente60Hz. Cada material testa pausa/retomada, slot e upgrade no meio da acao (ou limite lunar), proximo gesto capturando a nova selecao e cancelamento sem custo. O calculo de custo preserva a regeneracao nativa. Os controles completos de binding/pointer/sequence/mapa/titulo/novo jogo do starter executam para cada tier, em slots privados de guard separados, preservando os36saves de evento.

A pedra original permanece com HP2. Starter causa1dano e fica parcial; cobre/ferro/lunar permitidos causam forca2/3/4 e depletam, dando exatamente1cobre e8XP e liberando colisao/navegacao dos4tiles. Apos remocao nao se mede contato optico contra uma pedra fantasma; o evento fresco anterior permanece no registro FX. O cenario negado continua0dano/0custo/0recompensa/0FX.

Root executa, da pasta original:

```text
--path . --headless --script res://tests/test_r2_se_materials_main01.gd -- --evidence-root=res://test-results/e1_mining_se_materials_20261030/headless01/native
--path . --script res://tests/test_r2_se_materials_main01.gd -- --capture --only-60 --evidence-root=res://test-results/e1_mining_se_materials_20261030/gpu01/native
```

Nao ha novos PNGs para importar. Autor nao executou engine/compilador/janela. O recibo estatico cobre as20combinacoes fonte/gear e12equivalencias algebricas K2, sem chama-las de prepares nativos. O proximo gate exige nativo e QA independente de outra pessoa/agente, incluindo cabos/pegas, materiais, FX antes da deplecao, ausencia da pedra depois, repouso, custo, recompensas e lifecycle.

Sucesso de hit logico sem witness optico continua sem fault injection; o caminho herdado invoca o mesmo dano e usa INF somente para omitir FX. Nenhuma aprovacao das outras sete vistas, alcance global, familia8x4, publicacao normal ou conclusao E1 decorre deste pacote.
