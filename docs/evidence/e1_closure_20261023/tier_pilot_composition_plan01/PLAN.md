# Bancada de composição dos nove pilotos — desenho técnico para revisão

23/10/2026. **Somente planejamento e bindings propostos; nenhum código de bancada, loader, fixture ou perfil foi implementado.** Próxima prova: corpo aprovado com ferramentas E/S/N × starter/copper/iron/lunar. São12 painéis de comparação, não uma família8×4 ou aprovação dos tiers. O QA de materiais atual e a futura composição podem reter fontes; o manifesto da prova não converterá flags em aceites.

## Reuso e isolamento

Proponho dois arquivos novos, sujeitos à revisão da root: `tests/playtest_mining_tier_pilots.gd` e `tests/mining_tier_pilot_review_source.gd`. O primeiro herda `tests/playtest_starter_mining_family.gd` (`21c50040…ff0f4f`), sem modificar esse teste congelado. Reusa seus métodos `pin`, `bounded`, `refuse`, `sources_unchanged`, o `Actor` que chama **SemanticRenderer.draw**, e `Board` para relógio, teclado, pausa, repetição e stepping. Uma subclasse `PilotBoard` substitui somente desenho/layout/labels, `_ready` e posição dos botões. O `Actor` continua o compositor anterior, sem renderer alternativo ou pintura de sprites.

`run`, validação do manifesto e captura/report precisam métodos novos/override: a base fixa oito starters,960×540 e schema de captura antigo. Herdar sua validação ou relatório sem mudar esses contratos seria incorreto. Não ampliar a API do reader parcial starter que outro agente mantém, não alterar `mining_direction_review_source.gd`, SemanticRenderer, SemanticMotion ou catálogos. Uma nova preflight de fonte verificará a herança GDScript das classes internas antes da execução; se essa forma não for aceita pelo parser, a root revisará a estrutura antes de substituir por outra composição.

## Fontes e identidade: o corpo não vira um tier novo

O loader novo primeiro usa `Source.read` do fixture **starter original**, com seu hash/gate e master starter pinados. Isso preserva todas as recusas de fonte, PNGs corporais, clip/dataset corporal, cinco samples, relógio, sockets, palms, rotação, origem e profundidade. O starter de cada linha fica exatamente como veio desse reader.

Para um upgrade, criar uma cópia em memória do equipamento de cada chave. Somente `path`, `id` e `dataset_id` do equipamento mudam para o piloto correspondente; `tier`/`tier_index` e identidade do material pertencem explicitamente ao painel/registro do piloto. `view_id` corporal não muda. O `clip.dataset_id` permanece o do corpo starter: é identidade da animação, não declaração de material. `rect`, P/S, aresta factual, scale_height, working_polygon, presença/ausência de segmentos e seus valores devem permanecer equivalentes ao equipamento de origem. O loader decodifica só essa ferramenta com `Semantic.decode_equipment` e chama `Renderer.prepare` com o mesmo sample corporal, antes de disponibilizar o painel.

**Não** criar um fixture `tier=starter` apontando uma PNG copper/iron/lunar para enganar o reader antigo. O registro novo declara o tier real e dataset próprio da ferramenta, mantendo referência explícita ao fixture corporal. O resultado em memória contém `tier`, `tier_index`, `material_dataset_id`, `body_dataset_id`, `direction` e equipamento por chave separados. O relatório identifica os dois datasets; não escreve nem promove o fixture aprovado.

Os nove PNGs/NPZs/receitas/contratos vêm do `production_handoff01.json` (`d069eee2…6ce4`) e witness de integridade02 (`6f3392bd…1e8a`). A prova aceita fontes **em revisão**, porque a composição faz parte do julgamento delas; não exige um inexistente aceite final de material para abrir essa prova. A interface indica “pilotos de materiais em revisão”. Não herda o aceite master starter para upgrades e não afirma validar recursivamente toda a cadeia dos gates se isso não tiver sido feito.

## Painéis e relógio

Viewport nativo proposto **960×800**, com quatro colunas (starter/copper/iron/lunar) × três linhas (E/S/N). Reusa a geometria segura dos painéis antigos:240×245; origem `(col×240,row×245)`, chão local206, ator1× emx54 e2× emx164. Isso preserva a área vertical já usada para ferramentas levantadas, sem comprimir a pose2× para caber. Três linhas terminam em735; controles ficam emy738 e rodapé emy794. As legendas de direção/tier, K/ms e contato ficam no topo, sem4× da ferramenta sobre texto.

Cada painel tem ator/corpo nominal47px no zoom1 e a mesma composição ampliada2×. N mantém equipamento48×64 e E/S40×56, sem fit de bbox. O layout reaproveita o desenho idle da bancada starter como referência comum; não altera idle ou escala corporal para favorecer material.

Relógio comum475ms; o índice de chave usa os `key_starts` individuais que `Source.read` devolve. E/N usam0/100/140/180/400ms; S0/150/190/230/400ms. Portanto um instante200ms pode ser K3 emE/N eK2 emS, exatamente como o gesto aprovado. Capturar1idle +2ciclos×(ticks0..29 +6ticks de repouso) =73PNGs,60Hz, mais timeline por painel. Em cada direção os quatro tiers precisam ter a mesma chave, samples e transição para idle em todos os ticks. K2/K3 podem repetir equipamento conforme a própria fonte, nunca o corpo por conveniência.

## Entrada segura, captura e recibo

CLI proposta: manifesto+SHA explícitos; `--validate-only` para pins/contratos sem criar Board; captura somente com `--capture-cycle --evidence-root=res://test-results/<nova-pasta>`. Opções desconhecidas/duplicadas, saída existente/fora do limite e presença de `..` devem recusar. Validar tudo antes de instanciar/popular/mostrar a bancada:12 pares únicos na ordem exata, três fixtures/gates, master, produção/witness/contratos,9PNG SHA/dimensões e45 registros de equipamento. PNGs são lidas de bytes e usadas como ImageTexture, como no source atual; sem depender de imports ausentes dos PNGs recém-baixados.

Congelar todos os scripts envolvidos, manifesto, fixtures/gates/contratos/receitas e PNGs antes de capturar. Em cada strike e no final conferir os hashes. Cada PNG deve ter SHA, hash dos bytes de imagem antes da codificação e igualdade do readback decodificado; registrar formato/dimensão, frame/tick/tempo/ciclo, direção/tier/datasets/K, contato e foco. **Foco falso interrompe a coorte imediatamente com relatório abortado e sem aceite**, em vez de apenas anotar e continuar. Preservar os arquivos já produzidos para diagnóstico, sem reutilizar essa pasta numa repetição.

Snapshot byte a byte dos novos scripts/manifesto e dos scripts herdados. A captura usa somente a bancada, sem Main, progresso, catálogo global, tool intent, HP, saves ou integração. Não aprova combate/mineração, área de efeito, hardware óptico escondido, toque/mobile, matrizes ou publicação.

## Recusas e critérios antes da captura

Validar números JSON por tipo numérico finito/integral e valor, sem comparação Array[int]/Array[float] ou truncamento permissivo. Negativas propostas, somente em arquivos sintéticos próprios: tier/direção duplicado/ausente ou extra;W/diagonal não autorizados; PNG/hash/contrato incompatível; copper apresentado como starter; tentativa de alterar corpo/clock/P/S/rect/aresta/segmentos (inclusive adicionar segmentosN); ID/material_dataset trocado; cor/alpha/hardware diferente do witness; gate starter de fixture diverso; dimensãoN esticada; output existente; perda de foco. A prova de integridade dos9 rasters pode ser reutilizada se os bytes forem exatamente os pinados, com essa limitação explícita; o novo loader ainda deve verificar a ligação real por chave.

Saída desta etapa futura: fonte revisada/parse, preflight positivo/negativo e captura conjunta comparável que permita decidir a leitura dos nove materiais com corpo. O aceite artístico precisa de outro agente/root. Nenhum próximo render, expansão de vistas, perfil completo ou consumo em produção está autorizado por este planejamento.
