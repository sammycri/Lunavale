# C1/G1/C2: viabilidade nativa discreta, 21/10/2026

**A cadeia global ainda não está fechada.** G1 reduz substancialmente a lacuna entre C1 e C2, mas as amostras .432/.433/.434 não têm uma única pose que passe em todos os56 contextos predefinidos. Escolher outra pose conforme a origem esconderia essa limitação. Nenhum clip, cronograma, PNG, socket, limite ou catálogo foi alterado.

A tentativa aceita é `attempt02/`: **82.518 verificações de integridade,16.968 avaliações,zero falhas de contrato,zero erros/avisos;87 fontes antes/snapshot/depois idênticas**. As9.639 recusas `detached_grip` são o resultado de viabilidade observado, não falhas a eliminar do harness;7.329 avaliações passaram pelo Renderer e resolver nativos. O binder aceitou todos os contextos válidos. O número de verificações não certifica a cadeia ou sua qualidade artística.

## Protocolo e fontes literais

`observe.gd` usa os scripts reais MiningPose, MiningStroke, SemanticMotion, SemanticRenderer e WorkIntent, perfil literal `body_keyposes02/trajectory_proposal02/profile.gd`. A duração .42, nós ativos .40/.50/.70, trajetória, rotação, anchors e ferramenta são os mesmos. Nenhuma consulta de alvo, IK, alcance adaptativo ou seleção por material participa.

As três estáticas são decodificadas pelo SemanticMotion real:

| Pose | Documento fonte | Frame/fase de seleção | Palma P nativa | Palma S nativa |
|---|---|---|---|---|
| C1 | `body_keyposes02/G1/main_hold01/fixture.json` |2 / .40 |30,37 |37.7274055481,34.9294471741 |
| G1 | mesmo fixture |3 / .451 |28,40 |36,37 |
| C2 | `body_keyposes02/C2/main_hold01/fixture.json` |0 / .50 |26.2593460083,41.9957084656 |33.9867515564,39.9251556396 |

Todos os valores acima são os Vector2 realmente decodificados; não foram recalculados por pés. Floors/rounds dos dois sockets são pixels opacos de pele nas camadas frontais originais, com RGBA registrado em `result.json/source_audit`. As nove camadas e a ferramenta40×56 são Texture2D nativas importadas, carregadas via ResourceLoader e verificadas pelo resolver real. Bytes PNG, `.import` e `.ctex` usados estão nos snapshots. Não se executou importação, editor, Canvas, Main ou GPU nesta prova.

Cada avaliação duplica a estática selecionada e muda **somente o contexto de consulta** `phase` e o vínculo `rigid_trajectory` para a revisão literal do perfil. C2 tinha esse vínculo vazio no hold estático; o observador o fornece explicitamente para chamar o binder. Não se fabrica um raw clip ou intervalo de autoria. O binder escreve o transform rígido da ferramenta como previsto; layers, sockets, pivô e registro permanecem iguais à fonte em todas as avaliações. O `working_tip` é comparado exatamente à amostra mundial original do Stroke, e o Stroke não pode ser mutado.

A grade foi fixada antes dos resultados:101 fases inteiras em milésimos .400..500 inclusivas, por .001;8 origens e7 deslocamentos de pés, total56 contextos/fase/pose. As origens incluem zero, coordenadas negativas, fracionárias, vizinhas dos limiares de arredondamento E e os pés700.25,696.25 do hold G1. Os deslocamentos são zero,±.009 em cada eixo e(.006,.006)/(−.006,.006). Não se pesquisaram origens favoráveis. `result.json` contém a lista exata e `analysis02/contexts_float32.json` explicita a quantização de soma em Vector2. O binder verifica a guarda radial original .01 em cada contexto; não se aplica compensação extra ao corpo.

## Resultado das amostras

“Global” nesta tabela significa: **a mesma pose passou nos56 contextos predefinidos naquela amostra**, não toda posição possível ou intervalo contínuo.

| Pose/conjunto | Amostras globais favoráveis | Quantidade |
|---|---|---:|
| C1 |.400 até .431, por .001 |32 |
| G1 |.435 até .471, por .001 |37 |
| C2 |.467 até .500, por .001 |34 |
| G1 e C2 simultaneamente |.467/.468/.469/.470/.471 |5 |
| Nenhuma pose global |.432/.433/.434 |3 |

Sem G1, C1+C2 deixam35 amostras globais descobertas, .432..466. G1 cobre32 dessas35; é um insumo útil e não uma solução completa. A união que permitisse selecionar pose por contexto cobre101/101 amostras, mas essa regra dependente da origem **não foi autorizada nem implementada**.

Testemunhas nativas em fase .433, pés sem deslocamento e tolerância original2px:

| Origem | C1: erro P / S, resultado | G1: erro P / S, resultado | C2 |
|---|---|---|---|
|200.178558349609,200.803558349609 |2.212579489 /2.240600109, recusa |.838525474 /.118747659, passa |recusa |
|700.25,696.25 |.841431975 /.863294721, passa |2.225561619 /1.465648651, recusa |recusa |

As mesmas contagens aparecem nas três amostras descobertas: C1 passa42/56, G1 passa49/56 e C2 passa0/56. Na origem zero C1 e G1 passam na fase .433; medir só esse ponto teria escondido o problema. Em .435 G1 passa56/56. Em .467..471 existe sobreposição global G1/C2, útil para uma futura decisão temporal, ainda sem definir corte de frames.

## Rastreabilidade, tentativas e limites

- `attempt01/` foi preservada como **inválida tecnicamente**: completou16.968 avaliações sem falhas de contrato e com fontes estáveis, mas a leitura diagnóstica `Image.load_from_file` emitiu três avisos de exportação. O único ajuste no observador foi ler os mesmos bytes via `load_png_from_buffer`; não houve mudança de PNG, binder ou aceitação. Sua fonte anterior está no snapshot.
- `attempt02/` é a execução limpa. `invocation.json` contém HEAD no início e linha de comando; `sources_before.json`, cópias em `source_snapshot/payload/` e `sources_after.json` formam o baseline real desta execução. `.gdignore` está acima do payload que contém `project.godot`.
- `analysis02/phase_coverage.csv` enumera todas as101 amostras e contagens. `transition_witnesses.json` preserva exemplos das fronteiras, `worst_context_each_pose_phase.json` contém o pior contexto por pose/fase; `summary.json` registra a definição e os conjuntos. `analyze.py` apenas lê a execução aceita; não roda Godot.
- `index.json` fecha estes arquivos por SHA256. Os índices históricos dos endpoints/artes não foram reescritos. `project.godot`, scripts e fontes normais permanecem intactos.

Parecer independente: **viabilidade parcial favorável a G1; cadeia C1→G1→C2 retida**. Resolver as três amostras descobertas exige decisão de autoria/rig antes de chamar essa ponte de completa; este observador não autoriza repintar uma palma, aumentar tolerância, escolher por origem ou retimar a ação.

São amostras finitas. Nem os32/37/34 pontos nem a sobreposição provam continuidade, todos os arredondamentos mundiais, anatomia entre poses, leitura temporal de45–126ms, extração, contato/LOS/dano, camada do minério, input, tier ou direção adicional. A aceitação anterior do hold G1 é somente endpoint e não se amplia por esta medição. Não há publicação nem aceite de família/ciclo.
