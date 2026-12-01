# BL-007.03 — ferramentas livres, revisão de 21/10/2026

**Parecer favorável ao contrato funcional testado, incluindo a correção dos indicadores.** O jogador inicia o gesto sem precisar reconhecer um alvo; a transação ocorre somente no contato, se a cena atual permitir. Falha de efeito termina o gesto e libera o movimento. Esta revisão não aprova a arte legada das ferramentas, a família completa de animações, os drops futuros da E2 ou a conclusão da E1.

## Execuções aceitas

| Execução | Resultado | Evidência |
| --- | --- | --- |
| Definições das oito famílias, incluindo seed .32s/contato .16s | 4.700 verificações | `action_contracts_attempt01.log` |
| Fluxo existente por teclado, novas expectativas conscientes | 202 verificações / 231 eventos | `test_tools_input_flow_attempt02.log`, `tools_final.json` |
| Contato agrícola/mineral, oito direções e revalidação atual | 626 verificações / 406 eventos | `test_work_contact_flow_attempt01.log`, `work_contact_final.json` |
| Novo fluxo livre, headless ampliado | 358 verificações | `free_tool_attempt03.log`, `free_attempt03_pass.json` |
| Novo fluxo livre, gráfico em 30/60/144 Hz | **3.200 verificações**, 462 eventos, 3.615 atualizações | `free_tool_gpu_attempt01.log`, `free_tool_gpu_latest.json` |
| Reteste gráfico dos indicadores em 30/60/144 Hz | **597 verificações**, 76 eventos, 662 atualizações | `preview_retake02_gpu_attempt01.log`, `preview_retake02/free_tool_gpu_latest.json` |

As execuções aceitas têm zero falhas. O auditor também confirmou ausência de `SCRIPT ERROR`, `ERROR`, `WARNING` e `FAIL` nos seis logs finais acima. Não houve execução das 46 suítes por este agente. Os números das rodadas gráficas incluem verificações de cadência e foco; não representam milhares de cenários independentes.

## Cobertura e mudança de expectativa

| Situação | Expectativa anterior | Contrato verificado agora |
| --- | --- | --- |
| Enxada, semente, regador ou picareta no vazio/incompatível | Recusar antes de animar | Iniciar timeline; sem efeito/custo indevido; recuperação finita |
| Vara em terra | Sem gesto utilizável | Lançamento vazio temporizado, sem sessão, minigame, peixe, energia ou RNG |
| Semeadura | Efeito imediato | Captura a semente inicial; planta uma vez no contato .16s; recuperação .32s |
| Mineral movido 1px ainda alcançável, substituído ou surgido durante antecipação | Entidade inicial vinculava o efeito | Cena atual consultada no Q capturado; único mineral compatível alcançável recebe o efeito |
| Revisão do snapshot de apresentação trocada | Vinculava autorização | Apresentação não autoriza a transação |
| Direção/slot/tier/habilidade/semente alterados após início | Risco de redirecionar/recalcular | Origem, direção, tier, força e semente capturados permanecem válidos; input oposto não move o ator durante o gesto |
| Fora de alcance, LOS bloqueada, família incompatível ou pacote adulterado | Recusar efeito | Preservar alcance/LOS/atomicidade; terminar o gesto mesmo com efeito recusado |
| Sem energia, sem semente ou recompensa sem espaço | Recusar efeito | Sem mutações parciais de HP, remoção, inventário, XP e energia |
| Repetição durante o bloqueio ou recuperação | Um efeito | Nenhuma recaptura/impacto/recompensa duplicada |
| Pausa, mapa e título | Vida útil coerente | Pausa congela; retomada produz um contato; mapa/título cancelam sem efeito tardio |

Espada conserva custo inicial de 5 no vazio; rede cobra somente sucesso. Os testes de esgotamento mineral verificam a **transação imediata legada no inventário**, com um minério e 8 XP. Não há prova de drops no chão, coleta física ou animação desses drops. O inventário cheio é um estado adversário explícito (`copper=1.000.000.000`), sem alegação de que seja alcançável pela campanha.

Os estados iniciais são calibrações declaradas: novo Game isolado, spawn/facing inicial e chão limpo. A remoção/introdução/reordenação de recursos, muro e alteração de pacote são adversários do teste. Não houve reposição do ator para fazer os novos contatos funcionarem. No teste existente de invalidação, deslocamento físico externo de 0,1px é um adversário explícito que deve recusar o contato; não é uma aproximação até o alvo.

## Imagens, cadência e correção de preview

A rodada ampla produziu 501/479/474 quadros em 30/60/144 Hz; o reteste produziu 92/87/87. Os seis filmes são 960×540 a 30fps. Dentro de cada caso, as amostras ficam separadas por um update em 30Hz, dois em 60Hz e quatro ou cinco em 144Hz. Há cortes explícitos entre calibrações iniciais, inclusive tempos iguais na troca de caso; não se afirma um percurso contínuo. Todos os 1.720 quadros gráficos registraram foco ativo. Encerramento de cena/áudio confirmado.

Filmes amplos: [30Hz](30/review.mp4), [60Hz](60/review.mp4), [144Hz](144/review.mp4). Sequências recortadas sem reescala: [30Hz](30/key_sequences_1x.png), [60Hz](60/key_sequences_1x.png), [144Hz](144/key_sequences_1x.png). Essas pranchas mostram troca de slot, introdução de alvo, pausa e cancelamento. Os recortes têm região fixa de tela e não reposicionam o personagem.

A coordenação encontrou dois refinamentos após a tomada ampla. Seus bytes originais e o resultado funcional foram preservados. O reteste separado usa somente a correção de desenho documentada em `preview_correction.diff`: incluir seed, usar família/seed capturados e consultar `mining_preview(active_work_intent)`, sem modificar física, alcance, cobrança ou timeline.

Na semeadura, os 27 quadros ativos da tomada original tinham **zero** pixels do ponto dourado no Q. Os 27 do reteste, incluindo troca da hotbar de seed para picareta, têm **12 pixels** do ponto no Q e contorno visível do canteiro. Conferência em tamanho nativo: [30Hz](preview_retake02/30/preview_active_1x.png), [60Hz](preview_retake02/60/preview_active_1x.png), [144Hz](preview_retake02/144/preview_active_1x.png). Filmes corrigidos: [30Hz](preview_retake02/30/review.mp4), [60Hz](preview_retake02/60/review.mp4), [144Hz](preview_retake02/144/review.mp4).

A picareta começa sem preview de mineral e o recurso é introduzido após o início; o contato válido e o preview no Q são observáveis. A tentativa de direção oposta usa input real, mas **facing continua DOWN durante o gesto**. Isso demonstra resistência ao comando oposto. A prevenção de preview por uma direção efetivamente alterada foi confirmada pela leitura do argumento capturado no código; não se atribui à filmagem uma alteração de facing que não ocorreu. As animações e poses antigas que aparecem nesses testes funcionais continuam fora do aceite artístico.

## Fontes e limites da evidência

Cada rodada gráfica coletou **302 hashes antes e depois**, todos idênticos dentro da respectiva execução. Os 20 arquivos textuais acompanhados foram copiados byte a byte em `source_snapshot/` e `preview_retake02/source_snapshot/`. Os PNGs usados têm seus hashes nos relatórios; as fontes normais continuam no projeto. Ambos incluem `ActorMotionCatalog` e o overlay normal de oito dashs `assets/art/motion_v5/catalog.json`, SHA `384465f2637753704e01e54e339ae10153546c32a3ce30f8d455012a66fbaed6`.

Main amplo: `1ff81d971c0f3b906b86af701772d4d13a8be6e8bbeccc04bb9404982162a062`. Main do reteste: `6044c3ee295e119725aa5fa4876489f2edf8a974765e27a83da21f8f19149def`. A mudança deliberada está no diff e não invalida a rodada anterior. O harness do reteste apenas adiciona seleção de casos e diretório separado; a origem está em seu próprio snapshot.

`project.godot` contém alteração local do usuário e foi somente lido/copied como evidência: SHA `5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06` igual nas duas rodadas. Não foi restaurado nem editado pelo QA. Saves usam diretórios `user://free_tool_<pid>_<microtime>`, são removidos ao final e não acessam o progresso pessoal.

O teste de contato ganhou apenas uma mensagem de assertion após sua execução. `work_contact_run_source_hashmatched.gd` reconstrói a versão executada pela troca reversa dessa mensagem e confere exatamente o SHA registrado, `a34b62ca67ec23266f5c113435ada93da571919034ce889f2346e8688233f35f`. `conclusion_test_sources/` contém as versões finais dos três testes existentes. O log puro de definições antecede somente a clarificação textual de que a vara normal e o lançamento vazio pertencem a caminhos distintos; suas verificações não mudaram.

`audit_evidence.py` verifica os registros congelados, hashes de snapshots, dimensões de todos os PNGs, cadência, foco, metadados dos MP4 e pontos da semeadura. `audit.json` guarda o resultado. `index.json` é um índice da conclusão, incluindo PNGs locais ignorados pelo Git; não inventa um baseline global anterior. Os PNGs brutos permanecem localmente em `*/frames/`; filmes, montagens, relatórios, snapshots e hashes são os artefatos preservados para revisão.

## Tentativas preservadas

- `test_tools_input_flow_attempt01.log` / `tools_attempt01_*`: 16 expectativas antigas de recusa de gesto perto de recursos manuais. Corrigidas conscientemente; rodada 02 aceita.
- `test_free_tool_flow_attempt01.log` / `free_attempt01_*`: harness inválido ao reiniciar pelo título sem confirmar a substituição de seu próprio save isolado. Corrigido pelo diálogo real, sem bypass; não é PASS.
- `free_tool_attempt02.log` / `free_attempt02_*`: 307 verificações da versão inicial, aceita naquele escopo menor. A rodada 03 amplia atomicidade/recompensa.
- `free_tool_gpu_attempt01.log`: tomada ampla válida, com ausência conhecida do marcador de seed. Mantida, sem sobrescrita, e complementada pelo reteste 02.

Não houve execução de PCK/export, dispositivos móveis/Web, teste humano, campanha completa ou aprovação das famílias artísticas neste dossiê. Esses gates continuam próprios.

O ponteiro transitório `free_tool_latest.json` foi sobrescrito pelo runner antes do checkpoint e recuperado como alias do relatório aceito03; os bytes anteriores do ponteiro não foram recuperados. [Registro da coordenação](runner_output_recovery.md) preserva o índice anterior e distingue os relatórios aceitos intactos dessa saída transitória.
