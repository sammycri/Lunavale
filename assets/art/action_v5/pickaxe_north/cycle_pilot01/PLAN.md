# Piloto temporal N03 — plano antes da arte

**Estado atual após autoria/captura:** quatro poses0/0,08/0,20/0,28945 foram desenhadas e ficaram **RETIDAS** por cabelo/identidade.60checks de fonte,514preflight e572GPU,62fontes estáveis;56quadros em holds explícitos, sem ciclo. A API já foi liberada para esta bancada. **0,16 overhead continua não desenhada.** Consulte `README.md` e o parecer em `../evidence/cycle_pilot01_four/visual_review.md`. O texto abaixo preserva a proposta histórica anterior à execução; suas frases “sem job/PNG/API aguardando” não descrevem o estado atual.

**Atualização de escopo:** a coordenação não autorizou o lote51. A proposta atual é [preparação com secundária livre](SECONDARY_FREE.md), primeiro avaliando os quadros0/0,08/0,20, ainda sem jobs. A densidade abaixo fica preservada como estimativa anterior com duas pegas; a nova opção, seus intervalos e margens estão no complemento e prevalecem para o próximo gate.

Proposta de **um ciclo norte opt-in**, ainda sem execução de Workbench ou captura. A coordenação aceitou a N03 como insumo estático restrito. A nova matriz física independente passou794 verificações/29fontes/144gestos (108acertos e36fora), conforme `docs/evidence/e1_mineral_family_n03_input_20261021/`. A caixa útil atual é translacional2×3 e não gira com o bitmap; os tips/timings iguais explicam os contatos iguais aN02. Isso não valida cabo, mãos, corpo ou leitura temporal.

## Densidade proposta

Recomendo começar com **51 poses compostas no prefixo0..0,50**, cujas fases e intervalos estão em `sampling_plan.json → proposed_schedule.rows`. São células corporais que o sampler pode selecionar; não mudam0,42s, o relógio de jogo ou a duração do gesto. A retirada visita as mesmas células em ordem inversa pelo prefixo realmente alcançado. Não há51quadros adicionais de retorno, outra curva ou animação de ferramenta pintada por quadro.

Cada célula tem uma fase de desenho central e limites de seleção entre fases vizinhas. Os centros incluem0/0,08/0,16/0,20/0,35/0,45/0,50. A célula0,45 pode reutilizar os pixels aceitos de N03 se a revisão temporal não revelar problema novo. As outras fases têm mangas, punhos e palmas efetivamente desenhados nos grips daquele quadro. O adaptador **não** interpola sockets ou desloca mãos.

| Hipótese de cobertura | Células propostas | Maior limite de raster estimado |
| --- | --- | --- |
| Recomendação com teto de planejamento1,85px | 51 | 1,8281px |
| Alternativa com teto1,95px | 42 | 1,9331px |
| Alternativa colada no limite2px | 39 | 1,9837px |

Essas quantidades resultam de uma subdivisão conservadora, **não são mínimos matemáticos nem prova do Renderer real**. As alternativas deixam pouca margem; não recomendo iniciar por39. A ferramenta percorre cerca de39,56px de deslocamento acumulado das empunhaduras no prefixo, enquanto o corpo rasterizado usa54×54 e a ferramenta densidade47/56. Poucas poses causariam desencaixe mesmo com pixels isoladamente bons.

`plan_sampling.py` considera o arredondamento independente da origem corporal e da ferramenta em todas as frações possíveis dos pés. Os limites por intervalo usam10.001 amostras da curva, uma margem derivada da velocidade máxima e os extremos de floor/ceil. O teste é conservador e separa os máximos deX/Y; não certifica pintura, anatomia, suavidade ou pixels que ainda não existem. A validação final invocará `MiningPose.bind` e `SemanticRenderer.prepare` reais com os PNGs e sockets reais, inclusive nas fronteiras e origens fracionárias. Se falhar, a falha ficará registrada; não se afrouxará2px.

## Atuação corporal e neutro

O corpo não será idle com braços substituídos durante todo o gesto. O plano tem os seguintes marcos de atuação, com intermediárias autoradas quando necessárias para manter conexão e volume:

| Fase central | Intenção corporal |
| --- | --- |
| 0 e0,02 | Pronto neutro, cabeça alinhada, tronco sem lean, mãos segurando atrás do core onde a profundidade manda |
| 0,03/0,04/0,05/0,06/0,07 | Tronco e pescoço acompanham gradualmente a elevação; inclinação0,833/1,667/2,5/3,333/4,167px lógicos |
| 0,08 | Tronco chega ao lean máximo já autorizado5px; cabeça e gola mostram a elevação |
| 0,16 | Preparação alta, contorno de cabelo/pescoço/ombros transmite antecipação, sem mover pés |
| 0,20 | Entrada ativa com esforço corporal, sem salto de pivô/escala |
| 0,35 | Avanço do golpe; cabeça/torso acompanham a ação, braços conectados ao corpo real |
| 0,45 | Pose N03 existente como referência restrita, mesma anatomia/boots/core aceitos como insumo |
| 0,50 | Final do gesto vazio próximo; apoio firme, sem esconder a folga estreita do cabo |

São12 marcos de core, não um limite que obrigue repetir corpo incompatível entre eles. Intermediárias corporais precisam ser desenhadas se as transições ou a conexão aos braços exigirem. O desenho articula pescoço, torso, ombros, mangas e palmas; não traduz o bitmap inteiro nem reposiciona os pés. O apoio inferior já preservado44..63 será mantido neste primeiro piloto; a atuação vem da parte superior e dos braços. O pivô continua(32,60), registro(0,2), canvas64×64 e escala47/56.

Ao retornar, o core percorre os mesmos estados até o pronto neutro da fase0. O encerramento pelo Main deve mostrar a passagem para idle sem pop. Esse resultado só poderá ser aceito assistindo ao ciclo real; a semelhança de uma pose não prova a emenda.

## Falha encontrada no plano de inclinação

Uma primeira proposta linear de lean0→5 até0,08 foi **rejeitada numericamente**:317amostras entre0,0106 e0,0264 colocam o punho direito dentro do raio mínimo da cadeia original (comprimentos de braço/antebraço diferentes). O relatório bruto fica em `sampling_plan_attempt01_linear_torso.json`. Não se alteraram comprimentos ou tolerâncias.

A única continuação estudada mantém o tronco neutro até0,02 enquanto as mãos iniciam a elevação, depois o faz acompanhar até5px em0,08. Não há aumento de lean ou ajuste por minério. Essa continuação não falha nas10.001 amostras nominais, mas a abertura neutra tem **somente0,3006px nativos de folga no braço esquerdo**; o direito mantém mínimo0,9543px em0,20. Portanto a abertura é **restrita e depende de revisão anatômica do desenho real**. Não é autorização para esticar braço, inventar ombro fora do torso ou aceitar uma extensão artificial porque um número passou.

Recomendo revisar os desenhos de risco0/0,16/0,45 antes de completar o preenchimento intermediário. A fase0 é o primeiro bloqueador potencial; se o pronto neutro não funcionar com a cadeia real, a coordenação decide nova hipótese antes de completar51células. Nenhuma busca adicional de lean/ângulos foi feita para obter aprovação.

## Fonte, profundidade e receita proposta

Receita gratuita de autoria exata no Workbench, ainda **não enviada**. Ferramenta N original integral e anchors imutáveis. Cada pose terá pelo menos core e braços/palmas traseiros em canvas64×64 comum, mais exports individuais de cada braço para provar as palmas mesmo quando ocultas. Todos os pixels opacos do corpo bloqueiam naturalmente as partes atrás deles. Sem pele sobre cabelo/costas ou transparência para abrir janela.

O padrão inicial é ferramenta−30 → braços/palmas−20 → core0, igual à estática restrita. Se uma fase exigir passagem real de profundidade, ela precisa de partições autoradas do mesmo bitmap integral, sem descartar/duplicar pixels, e palmas na camada correta; não se traz a ferramenta inteira à frente para ganhar leitura. Nesta vista o minério ao norte passa antes do ator inteiro. A preparação precisa emergir acima/lateral da cabeça; ocultação próxima pode ser breve e legítima, mas não se aceitará um golpe inteiro escondido.

`authoring_plan.json` registra essa estrutura e o custo, sem inventar recibo/ID. Os12 marcos de core são intenções para desenho, não scripts que deslocam o bitmap. Paleta/identidade vêm da fonte N e da N03 existentes. Fundo neutro e chão atual serão ambos mantidos para avaliar leitura; não se criará um fundo que disfarce falhas.

## Integração e verificação após liberação

O contrato de coordenação está em `rig_adapter_contract.md`. `clip.rigid_trajectory` deve corresponder exatamente a `north_candidate03_small_descending_turn_fullprefix042`. `MiningPose.bind` só alterará origem/rotação da ferramenta capturada; PNG, corpo e sockets reais ficam intocados. Main usa `MiningStroke.visual_time` para avanço, sustentação após toque e retirada do prefixo, sem relógio paralelo ou draw alternativo.

A captura só começa após a API estável ser liberada. Preflight com a implementação real deve testar todos os intervalos, extremos de raster/fronteiras e avanço/retorno em0,42s. Em seguida, um piloto gráfico Main em30/60/144: vazio completo até0,50, contatos naturais representativos da matriz e volta ao neutro; palco neutro e contexto atual com oclusão correta. Interrupções usarão o toque capturado real, não um preset apresentado como input. Snapshots/hashes antes/depois, sequência contínua1× e cortes consecutivos sustentarão a revisão independente.

Permanecem abertos: anatomia neutra com margem0,3006px, cabo a0,331px do piso no fim ativo, reconhecimento do cabeçote em movimento, continuidade de volume/cabelo/ombros e emendas. Nenhum check desta proposta certifica esses resultados ainda.

**Custo proposto:0 gerações incluídas/US$0. Nenhum job, reserva de saldo, PNG novo, ciclo ou captura executado nesta etapa.** A densidade e a abertura restrita aguardam aceite da coordenação antes da execução da arte. Sem outras direções/tiers ou publicação normal.
