# Estudo contínuo de cobertura ativa E — revisão 03

**Decisão proposta: reter a cronologia atual.** C1/G0/G1/C2/D2 não bastam para escolher uma única fonte por fase que funcione em todas as frações de posição. A falha nativa em `.4700` já foi demonstrada pelo QA; este estudo estende a análise para toda a janela `.4..7`, sem executar Godot.

O resultado útil é um intervalo de planejamento: **ao menos quatro fontes fixas adicionais** nas testemunhas construídas; **seis metas adicionais** fornecem uma cobertura geométrica suficiente no enclosure conservador adotado. Seis é o mínimo apenas dentro do pool pesquisado e desse enclosure; não é mínimo artístico ou matemático absoluto. Veja [PLAN.md](PLAN.md) e [BOUNDS.md](BOUNDS.md).

Sammy rejeitou a sobra longa do cabo. O PNG E antigo permanece literal como proveniência, mas **não recebe aceite visual da ferramenta inteira nem autorização de uso normal**. A revisão de cauda curta é coordenada à parte: cabeça, trecho útil, grips e aresta permanecem iguais; estas contas dependem dessas âncoras, não do cabo excedente. Não foi criado Main G0 nem nova arte com a cauda rejeitada.

## Fontes e método

- Fontes reais de palmas: fixtures e PNGs fechados de C1, G0, G1, C2 e D2. `result.json.real_fixed_source_poses` registra valores decodificados em float32 e amostras de pele opaca no PNG frontal; nenhuma coordenada virtual é apresentada como arte existente.
- Perfil literal `trajectory_proposal02/profile.gd`, revisão `pickaxe_e_keyposes02_c1_c2_d2_proposal02`. Os três nós ativos float32 vêm do relatório nativo fechado do QA, `.4/.5/.7`; rotação constante de 75°. Os hashes de perfil, relatório, fontes e núcleo observado constam em `result.json`.
- O princípio de `cycle_pilot01/certify_intervals.py` foi consultado; seu código e seus resultados antigos não foram alterados nem transferidos para este perfil.
- A partição usa as raízes analíticas das mudanças de `floor/ceil` de cada trecho linear, incluindo pequenas bandas fechadas nas raízes. As **66 células fechadas** cobrem todos os números reais de `.4` a `.7`. Não são 66 amostras e não se infere cobertura a partir do ponto médio.
- O enclosure inclui todas as frações de origem, sinais e empates de arredondamento, dentro de `|feet.x|, |feet.y| ≤ 8192`, mais o deslocamento admitido pela guarda física. As premissas numéricas e seus limites estão separados em [BOUNDS.md](BOUNDS.md).

## Reprodução

Na raiz do projeto:

```powershell
python assets/art/action_v5/pickaxe_east/body_keyposes02/active_coverage_study03/coverage.py
```

Usa apenas Python/Pillow, lê as fontes e grava `result.json` nesta pasta. Não importa o projeto, não executa Godot, não modifica PNGs e não chama Workbench. As duas tentativas preliminares preservam os scripts e relatórios exatos em `attempt01_integer_pool/` e `attempt02_quarter_pool/`; são arquivos históricos, não os entrypoints de reprodução.

`python assets/art/action_v5/pickaxe_east/body_keyposes02/active_coverage_study03/audit.py` repetiu 23 verificações de integridade/modelo, sem falhas. As 29 fontes observadas permanecem exatas, inclusive o índice G0 e `project.godot`. O pior limite de erro na cronologia geométrica proposta é `1.9323955507602857` px, já somadas as guardas; isso não é medição de mãos futuras nem teste nativo.

## Limites do parecer

O certificado é suficiente **sob o modelo aritmético explícito**, com guardas externas; não é verificação formal do compilador/binário Godot instalado. O limite inferior também é condicional a esses guardas. A recusa nativa `.4700`, independente deste modelo, continua preservada no dossiê do QA.

Uma palma-meta ainda precisa virar mão real, cuff, antebraço e manga legíveis; nenhuma nova anatomia é aprovada por passar estas equações. Não se provaram preparação, troca de mão, quina C1→C2→D2, impacto, oclusão, retirada, input ou cadência. O relógio, a retirada de 126 ms, as âncoras e a tolerância de 2 px foram mantidos.

Custos e execução: **0 Workbench, 0 jobs, 0 incluídas, US$0, 0 PNGs novos, 0 Godot/import/GPU**. `project.godot` permanece no SHA autorizado. Só arquivos próprios deste estudo foram gravados.
