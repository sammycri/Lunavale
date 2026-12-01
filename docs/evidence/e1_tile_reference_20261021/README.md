# Grade e interação por célula — incremento de E1

21/10/2026. Pesquisa e implementação própria no caminho normal. Full04 e Renderer03 concluídos, com aceite independente e da coordenação para BL-007.05. BL-007.04 e BL-012.03 retomam execução com seus critérios abertos. **E1 continua aberta e E2 não começou.**

- [Contrato de Lunavale](../../25_grade_e_interacao.md).
- [Mecânicas observadas na instalação autorizada](local_mechanics.md).
- [Construção visual: primeira inspeção](visual_construction.md) e [três atlas examinados posteriormente](visual_observation_addendum.md).
- [Diagnóstico do baseline e migração](current_system.md).
- [Parecer independente e limites](verification_review.md).

## Mudança entregue no fonte

Main normal usa grade32, seleção da célula vizinha em oito direções e ocupação explícita1×1/2×2. A picareta consulta a célula inteira no contato, com LOS e transação única; não precisa intersectar a face pequena do sprite. O gesto vazio continua livre. Movimento permanece contínuo, sem encaixar o herói no grid. O indicador mostra a mesma célula capturada pela ação. Solo compartilha essa seleção; espada, rede e pesca preservam seus domínios próprios.

Minerais bloqueiam todo seu footprint de chão, e a navegação reserva/libera todas as células da entidade. Casas, copas, troncos e arcos mantêm suas bases/vãos próprios. Recursos exteriores são centrados em células exclusivas; insetos recebem reparo inicial determinístico quando necessário. Remover minerais não rerrola IDs, materiais, posições, fases ou RNG na reconstrução dos sete contextos testados. Geração e arte de pedra grande2×2 ainda não foram publicadas.

QA identificou e a coordenação corrigiu três recusas ausentes: heading quase canônica, ID ativo duplicado e pacote slot/família adulterado. A ampliação do footprint também revelou recursos/insetos nascendo sobre células minerais; houve correção de produção, não retirada dessas verificações. O teste de flood agora escolhe uma âncora próxima válida quando800,800 estiver sólido; em Marsh o deslocamento observado foi16px. A fixture positiva de rede passou a declarar horário, espécie, LOS e distância realmente alcançável, sem mudar a rede do jogo.

## Verificação

| Rodada final focada | Resultado |
| --- | --- |
| [WorldGeometry03](test_world_geometry_03.log) | 1.066 verificações; sete exteriores e rotas/contatos/vãos |
| [TileTool03](test_tile_tool_flow_03.log) | 1.497 verificações,162 eventos,0 falhas; oito direções, duas frações,30/60/144Hz,2×2 lógico, sete reconstruções exteriores |
| [Integration03](test_integration_03.log) | 689 verificações;12 pisos, transições, combate, reconexão, pesca/rede |
| [Full04](full04.log), [índice do gate](full04_gate.json) | 55 suítes +importação,0 erros/avisos; campanha18/18,1.035 ações sem injetar progresso |
| [Renderer03](renderer03.log), [relatório](renderer03/gpu.json) | 1.509 checks,162 eventos,0 falhas; seis estados estáticos E/S/N, sem aprovação de ciclo |
| [ToolsInput04](test_tools_input_flow_04.log), [Net04](test_net_contact_04.log), [DungeonAccess04](test_dungeon_access_flow_04.log) | 204 /792 /34 checks;6970 eventos na prova de acesso |

[347 hashes antes](source_before_full04.json) e [depois da Full04](source_after_full04.json) são idênticos, incluindo código, testes, catálogos e configuração local preservada. Os mesmos347 hashes continuaram estáveis após Renderer03; seus sete hashes declarados também coincidem. [56 logs individuais](full04_gate.json) congelam importação +55 suítes. O sucesso final do runner foi observado no terminal com exit0; `Write-Host` usa stream de informação e não aparece no arquivo Tee2>&1, que termina no PASS de DungeonAccess. Cada log individual é fresco e contém sucesso, sem issues. Saves de testes são isolados. Não houve exportação. Após o fechamento dos estados, o verificador do backlog passou84 cartões/182 destinos locais, sem dependências cíclicas; a auditoria independente anterior verificou também os contratos e relatórios locais.

O runner tem55 suítes:54 anteriores +WorldGrid +TileTool −o estudo opt-in MiningStrokeFlow. Esse estudo exige a antiga face fina e foi aposentado expressamente após o novo requisito; seu arquivo permanece intacto. Primitivas de varredura/pose/visual/precisão continuam no gate. Não se ajustaram os resultados antigos para chamá-los de passes.

Capturas finais do indicador em arena inicial declarada: [E pronto](renderer03/stills/direction0_ready.png), [E contato](renderer03/stills/direction0_contact.png), [S pronto](renderer03/stills/direction2_ready.png), [S contato](renderer03/stills/direction2_contact.png), [N pronto](renderer03/stills/direction6_ready.png), [N contato](renderer03/stills/direction6_contact.png). Textos flutuantes “tic” podem permanecer entre fixtures; não são prova de dano extra. O renderer comprova somente o indicador/estado estático, sem aprovar esse cenário ou gesto legado.

## Tentativas preservadas

- [Full01](full01.log):11 falhas no estudo do contrato anterior; não é gate verde.
- [Full02](full02.log): interrompida para corrigir geração após [WorldGeometry01](test_world_geometry_01.log) apontar43 falhas; não é execução integral.
- [NativeMaterial01](test_native_material_flow_01.log): erro de compilação do helper; [02](test_native_material_flow_02.log) passou após acesso ao autoload em tempo de execução.
- [Integration02](test_integration_02.log): reteve falha na fixture positiva da rede;03 declara e verifica suas premissas físicas.
- [Full03](full03.log): fixture de ToolsInput mantinha minério a(4,36) de pés(800,700), isto é, duas células abaixo. Quatro verificações de força/recompensa falharam. [Diagnóstico preservado](full03_tools_input_failed.json); somente a colocação foi adaptada ao tile vizinho, com novos guards de ocupação/preview. Os checks de força/tier/recompensa/tempo foram preservados. ToolsInput04 e Full04 passaram depois. Entre os índices Before03/Before04, somente esse teste mudou; runtime permaneceu igual.
- [Renderer01](renderer01.log): checks técnicos passaram, mas READY exibia desenho em cache de arena anterior; retido visualmente. Renderer02 corrigiu essa invalidação e passou597 checks, ainda antes das correções finais de geração.

## Autoria e limites

Baseline anterior: `95d995872481a281367728cc13a5403e90096565`. REA foi usado em leitura estática delimitada da instalação1.6.15.24356, com verificações independentes dos bytes selecionados. Nenhum código, sprite, paleta ou mapa de Stardew foi incorporado ao projeto. Extrações e caches permanecem privados em `.local-checkpoints/stardew-reference/`, ignorados pelo Git. Instalação e saves da referência não foram alterados. O YouTube bloqueou o vídeo; não se afirma tê-lo assistido ou medido seu timing.

O estudo visual orienta peças próprias de piso, borda, canto, transição, fachada/telhado e passagens; não aprova a composição atual dos cenários. Pedra grande original/distribuição/save-load, desgaste, quebra, drops, combate e famílias completas de animação conservam seus cartões e dependências. Capturas de UI e testes lógicos não certificam fluidez artística, dispositivos móveis ou descoberta humana da mina.
