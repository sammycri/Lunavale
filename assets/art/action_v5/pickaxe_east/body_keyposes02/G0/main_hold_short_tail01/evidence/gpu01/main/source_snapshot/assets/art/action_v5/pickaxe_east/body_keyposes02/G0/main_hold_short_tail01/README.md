# G0 com cauda curta — preparação do hold Main

**Preparado para revisão da coordenação; nenhuma execução Godot, importação, headless ou GPU.** A autorização atual cobre somente esta preparação e proveniência. Os scripts de execução exigem liberação explícita, além dos gates anteriores; não foram chamados.

O objetivo futuro é inspecionar um endpoint G0 estático `.433` no Main/compositor/ordem de mundo reais, com começo transacional `begin_free_tool_action(3)`, tier0 e `canonical_stroke`. O probe chama `super.motion_snapshot()`, registra a cópia original e seleciona somente `phase=.433`; os outros campos devem permanecer iguais. Não exercita relógio, input natural, dano, contato, intervalo, retirada, curva ou ciclo.

## Diff da fixture

`fixture.json` deriva da fixture G1 fechada, e `fixture_diff.json`/`.patch` registram todas as diferenças. As três primeiras entradas C1 em `0/.39/.40` são literalmente iguais à referência G1; a primeira é sentinel de captura, e `.39/.40` são a ponte exata. Não representam preparo ou cobertura de intervalo.

| Campo | G1 fechado | Novo hold G0 |
|---|---|---|
| Endpoint selecionado | `.451` | `.433` |
| Corpo/camadas do endpoint | G1/revision01 | G0/revision01 literal |
| Palma primária real | `(28,40)` | `(29,39)` |
| Palma secundária real | `(36,37)` | `(36,37)`, literal |
| Origem nativa fixa | `(28.092266082763672,39.547813415527344)` | `(28.765583038330078,38.648582458496094)` |
| PNG do equipamento tier0 | fonte antiga de cabo longo | `equipment/pickaxe_short_tail01/east.png` |

Dataset, rótulos e proveniência foram separados para este hold. Canvas 64, pivot `(32,60)`, registro `(0,0)`, densidade 56, altura 47, direção E, viewID `canonical_east`, anchors P `(14,32)`/S `(14,24)`/aresta `(24,9)`, working polygon e segmentos continuam literais. A hierarquia permanece cauda−10/core−1/braços0/ferramenta útil10/subconjunto frontal20. O G0 usa o core C1 literal e seus braços/palmas aprovados; nenhum pixel foi repintado ou copiado para inventar uma nova fonte.

O PNG curado tem SHA256 `744523ff5662e4f86061f6d92c19c74649e1ea528d3c28f460d4c19de66db215`, canvas 40×56, cópia byte a byte da revisão curta com QA favorável. `equipment/pickaxe_short_tail01/provenance.json` liga a fonte, índice de 85 arquivos e readback independente. O caminho longo permanece **somente como proveniência do perfil literal proposal02**. O contrato MiningVisual já existente deverá vincular a cópia do Stroke ao caminho curto capturado no equipment; o harness exige `committed.tool.path` curto, `profile_tool_path` original e equipamento resolvido curto. Não se altera perfil físico, chave, cabeça, grip, alcance ou cadência.

## Harness e guardas

`capture.gd`, `probe_main.gd`, `run_hold.py` e `run_import.py` foram derivados dos arquivos fechados de G1. O diff completo está em `harness_diff.patch`. Os dois novos scripts de preparo são Python; o relatório distingue inspeção de JSON/imagens e sintaxe Python de compilação GDScript, que ainda não ocorreu.

Foram preservadas as guardas de liberação, saída nova sem sobrescrever tentativa, importação nativa antes do baseline, console sem WARNING/ERROR, metadata/.ctex reais, texturas resolvidas atomicamente, foco, tolerância de 2 px, fontes antes/snapshot/depois, saves isolados e teardown. Além das mudanças de endpoint, foram acrescentadas verificações do SHA curto/caminho capturado e origem nativa literal. A importação futura observará os sete PNGs efetivamente usados pela fixture; as chaves de suporte usam caminhos relativos completos para distinguir `arms.png`/`hands_front.png` de C1 e G0. Nenhuma guarda foi relaxada.

Contextos futuros, iguais aos de G1: pés fixos `(700.25,696.25)`, limpo e cobre em feet+`(20,+6)`/`(20,−8)`. Não se move ator, ferramenta ou socket para caber no mineral. O harness só registra o preview/partição que Main produzir, sem injetar receipt de contato. Seriam 15 quadros fixos por contexto, total de 45; esse número é roteiro, não evidência já coletada.

Após leitura e liberação da coordenação, o protocolo previsto é: uma importação nativa com log e falha atômica em issue; baseline novo; headless do hold; somente passando, janela gráfica exclusiva. `run_hold.py` exige import01 aceita. Não existe `evidence/import01` nem tomada nesta preparação.

## Preservação

`prepared_fixture_audit.json` verificou 156 arquivos protegidos, incluindo os pacotes congelados de 30/85/5/13/4 arquivos, os quatro PNGs curados, referências G1 e `project.godot`, antes/depois sem diferenças. As sete imagens da fixture têm tamanho/bytes registrados e nenhum ancestral `.gdignore`; isso não é certificado de importação nativa. Apenas `evidence/.gdignore` foi criado nesta pasta nova para isolar futuros snapshots. Não se tocaram `.gdignore` antigos, PNGs, runtime, testes, catálogo ou projeto.

Custos: 0 poses novas, 0 Workbench/jobs/incluídas, US$0. O plano de 18 fontes e os estudos de cobertura continuam apenas propostas documentais; este hold não os adota.

udit_preparation.py concluiu 63 verificações Python/estáticas, sem falhas. Isso não compila GDScript e não substitui os gates nativos pendentes.
