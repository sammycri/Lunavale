# QA por leitura — consumidores visuais do piloto

21/10/2026. **Sem bloqueador concreto encontrado por leitura nos quatro arquivos congelados.** O gate de arte continua obrigatório antes de construir perfil/capturar as novas fontes; o primeiro lote está reprovado. Não executei Godot nem esses consumidores, não alterei código ou fontes e não produzi captura.

| Arquivo | SHA256 conferido |
| --- | --- |
| `tests/mining_east_review_source.gd` | `46a7725f0e9934a24cab8d0de04875d98caff103412329a6a0936e4405c97770` |
| `tests/capture_mining_east_pilot.gd` | `3b6d6ef70757192da152900a579db1195c22db0470aa8acbec83d7ab1697ecdc` |
| `tests/playtest_mining_east_pilot.gd` | `e90d81c9e05ae33848627b55bed82586416f291178ec25bf374669ec65af8a3b` |
| `tools/review-mining-east.ps1` | `36bc60d5df17ab54e7de6acb565ca4798c671b17ba29f9d3885012de8b9aaae5` |

Li junto o fluxo/driver/teardown examinados no [QA do harness](qa_harness_read_review.md). A coordenação informou `--check-only` bem-sucedido para capture/playtest; esta revisão não reproduziu nem certificou essa execução.

## Pontos conferidos

- O loader exige perfil explícito existente, cinco fontes principais/cinco hashes distintos e recusa marcação sintética ou caminho de idle. Depois Main valida o perfil completo e os hashes reais. Essa é higiene de entrada, não detecção artística: uma fonte rejeitada renomeada ou com outro hash não se torna aceita. O estado de arte ainda depende do gate humano/QA documentado.
- O consumidor de captura herda a arena e a aproximação por InputEvents do fluxo, com Main sem processamento automático e avanço explícito de simulação. Não escreve origem/facing depois do spawn declarado. Captura a viewport inteira por `get_image()` após redraw/frame_post_draw; não monta uma colagem para imitar gameplay.
- As emendas são regulares pelo fluxo lido: `_idle_frames` captura antes de avançar um passo; o primeiro frame da ação ocupa o próximo instante ainda não salvo. Quando a ação termina, o laço de ação sai sem salvar o endpoint; o idle seguinte salva esse instante uma única vez. Não vi duplicação de timestamp simulado na emenda por essa lógica. A regularidade concreta deve ser conferida no timeline produzido.
- São dois gestos por vazio/pedra×30/60/144, com idle antes/entre/depois. Contato é registrado ao Main consumir o token real, não por seleção manual de chave. Cada frame registra tempo simulado, wall timestamp, estado/fase, fonte corporal/equipamento, posição real/câmera e erros de pega do compositor. O relatório exige as cinco chaves em ordem nos passos regulares.
- `_frame` atualiza Main com delta0 para HUD/oclusão, sem avançar o relógio. Escrita de PNG e espera de render podem alongar wall time; o próprio relatório separa as taxas simuladas do tempo real. A inspeção contínua deve respeitar a taxa de cada caso, sem alegar vídeo140/475ms por timestamps de disco.
- Os consumidores isolam save porPID/tick e restauram override no fim, preservam hashes de runtime/perfil/PNGs/configuração e usam teardown comum. O launcher interativo devolve processamento normal à cena após a aproximação e conta apenas início de gestos; não apresenta essa contagem como conclusão ou fluidez aprovada.
- O PowerShell exige perfil `res://` existente dentro do projeto, resolve o executável e passa argumentos por array. O consumidor escolhido é específico da revisão; não altera o launcher ou catálogo normal.

## Limites do aceite posterior

Ainda é necessário conferir o resultado real do motor, logs, PNGs em1× e a sequência contínua. Nem cinco hashes distintos, asserts de contato ou erro de pega≤2px localizam palmas pintadas ou provam apoio/esforço. O capturador não contém um algoritmo de aprovação artística.

Os seis casos declaram uma aproximação leste e frações finitas. Não devem ser apresentados como prova de todas as origens, oito direções/tiers, câmera/dispositivos ou todas as relações de profundidade diante/atrás do minério. A aceitação da partição de mundo deve identificar quais ramos/contextos realmente aparecem nos frames; se faltar um dos contextos exigidos no [plano visual](qa_plan.md), essa evidência continua pendente. Não há autorização de publicar ou encerrar BL-011.05/E1 por esta revisão.

## Revisão posterior dos consumidores e galeria

Após mudanças autorizadas pela coordenação, reli capture/playtest e a nova galeria estática. Os hashes abaixo substituem os dois consumidores modificados na tabela anterior; a tabela inicial permanece como histórico do recorte então examinado. Loader e PowerShell continuam iguais.

| Arquivo na segunda leitura | SHA256 |
| --- | --- |
| `tests/capture_mining_east_pilot.gd` | `47b212460e004275bed768464f324f4c9e7b7da0228f5ab6edea917d8d6487a1` |
| `tests/playtest_mining_east_pilot.gd` | `da74f316e60e6a4f73acb6fc34c9066d92dbd6c20ee8710fbf68528cf323ec1c` |
| `tests/mining_east_static_gallery.gd` | `c249aa5455457e51083427c590e737feff9a36a37ae53386969f8ec0076f6ea0` |
| `tests/render_mining_east_static.gd` | `4d9531dbf42a1cd1e0954d0f0e9df0fa3dd20017ffc30276fb20a3c72d0a1f96` |

Capture agora declara **nove casos/18 tokens**, acrescentando por taxa uma arena de minério com offset inicial literal[-4,-4]pixels e a mesma aproximação por movimento. As antigas0,25/0,47/0,75 são frações de pixel, não de tile. Os dados passam a registrar `semantic_mining_layers`, plano sort do minério, relação entre esse plano e o herói, quantidades de comandos atrás/frente, destinos corporais e transformação de canvas/screenfeet. Há asserts separados para observar split/nosplit e ambas as relações de plano, sem deduzir cobertura só pelo nome do cenário. Isso corrige a lacuna de declaração de cobertura do recorte anterior; os resultados efetivos e a imagem ainda precisam ser conferidos após execução. As emendas e a proteção da origem continuam iguais.

O interativo acrescenta faixa persistente de revisão leste/progresso separado, instruções e aviso de outras direções usarem o gesto atual. Os controles da faixa ignoram mouse. Isso torna o escopo visível ao jogador do teste, sem colocar IDs/hashes/caminhos técnicos no fluxo.

A galeria usa o `SemanticRenderer` real para desenhar as mesmas cinco chaves em56px de referência e47px do jogo, com pés fixos de apresentação por coluna, viewport1100×600 e verificação dos bounds transformados da ferramenta/corpo. O corpo é amostrado em origemzero pelo perfil; depois o compositor recebe as posições fixas da galeria. Não há correção por alvo ou por posição de gameplay. A redução47/56 e a transformação rígida do equipamento continuam literais. PNG/relatório e hashes são preservados. Esse consumidor só produz inspeção estática: não é Main, contato, relógio, input ou ciclo. Não encontrei bloqueador concreto adicional por leitura dessas revisões; não executei motor ou captura.
