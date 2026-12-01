# Integração experimental da recuperação NE — preparação inerte

O builder `assets/art/action_v6/mining_northeast_lowered_pilot01/integration02/build_pending_profile01.py` está preparado, sem execução. Não existe perfil desta variante. A base é `integration01/profile_pending01.json`, SHA `d1143749253d4d2083448d912db10f96cf632d9f2bd37bb69d00427814bdd31c`.

O produtor usa as funções puras do builder anterior, fixado pelo SHA `d2182a578d46fc413d498e507f32741ad688870f42284cb7954a79e2bfdb24e6`. Somente uma futura invocação explícita do root o carrega, com `run_name` diferente de `__main__`; o produtor anterior não executa seu comando. Isso evita duplicar os validadores de caminho, hash, região e testemunhos. O helper integra o congelamento antes/depois do relatório próprio.

## Alteração permitida

- `source_handoff02.json → clip_patch_handoff02.json → observations02.json`, no mesmo assetroot, devem fixar a base d114 e receber um parecer atual com `approved_source_layers_and_experimental_rig=true`. O parecer corporal isolado não libera a montagem.
- Um atlas integral `atlas02/body_full.png`, 320 × 64. Os recortes K0, K1, K2 e K3 e suas observações ficam literais; nos quatro frames só muda `layers.path` e a referência correspondente nas observações. Cinco regiões distintas continuam obrigatórias.
- K4 usa a fonte nativa04 real, id `a77b3bd3-6a14-4111-91cb-9e4c1f8f16e8`, saída 0. O builder vincula input, receita e recibo e confere igualdade de PNG inteiro e RGBA com a fonte03 corporalmente aceita. Nenhum NPZ é recomposto.
- K4 mantém `authored_key=recover`, `start_phase` e os demais campos não visuais literais. As palmas são LEFT/far `[41,47]` `#fea15bff` e RIGHT/near `[47,43]` `#f8c17dff`, ambas visíveis e ativas. A ferramenta usa a projeção e rotação middle literais de K3, com nova origem na palma observada. Não herda a guia oculta `[22,38]`.
- As 68 definições de equipamento, o dataset `BL01105_northeast_lowered_pilot01`, as outras sete direções, pivô, registro, geometria de contato e escalas ficam literais. O fechamento é exatamente 45 fontes: 44 mantidas e o atlas02. Arquivos antigos não são apagados.

A prévia da ferramenta de autoria é **100 ms** por limitação da API; só aparece na proveniência. O jogo continua com **K4 de 75 ms**, gesto de **475 ms** e contato de **140 ms**. Não há novo alias, loader, relógio, trajetória ou encaixe no alvo.

## Execução futura, somente após os gates

O root poderá invocar o novo script com `--handoff-sha <SHA real do handoff02> --source-rig-qa <res://parecer real do atlas/rig> --qa-sha <SHA real>`. O destino padrão é um novo `integration02/profile_pending01.json` e seu audit; sobrescrever arquivos é recusado. Nenhum SHA futuro está preenchido. A família experimental planejada é `BL01105_mining_northeast_recovery_native01`, com estado pending.

Após montagem autorizada, o ensaio headless proposto é somente importação, precisão de 160 grupos (8 vistas × 4 tiers × 5 poses, nas alturas/origens já exercitadas pelo teste existente) e fluxo Main NE de **48 casos**: quatro tiers × 30/60/144 Hz × vazio/minério stone × catálogo registrado/normal. O oráculo de energia, HP, contato único e retorno continua o do harness congelado. Não repetir os 192 casos de materiais, pois dano, materiais e relógio não mudaram.

Estático GPU, ciclo, demais materiais, recursos grandes e família completa permanecem pendentes. O desenho de baixo nível e a igualdade de testemunhos RGBA não classificam pele por si só nem certificam contato artístico. Este arquivo não aprova publicação e não altera o pointer normal. O runner antigo que trava K4 não pode ser reutilizado sem um sibling cujo contrato trave K0–K3.
