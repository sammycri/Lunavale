# QA independente: família64 no controlador padrão, candidata

**Parecer favorável à candidata completa64 no caminho padrão do controlador.** Não é execução publicada: o teste instala o catálogo candidato em memória depois do arranque. A promoção normal fica condicionada à execução posterior em modo `production`, sem instalação/injeção, e às regressões pertinentes.

Conferi código do harness/helper, seletor/Main, relatórios reais e dois logs estritos. Headless02:22.030checks/0; WindowsGPU01:22.913/0. Ambos têm192casos finitos distintos:64identidades×30/60/144atualizações simuladas. São624observações estruturadas,2.022eventos de input e14.006updates por backend. As252fontes before/after e atuais no momento da revisão coincidem. A auditoria independente totaliza**4.004verificações/0**,433pins.

Cada entrada observa outra pose da corrida, chega à origem requerida por input e solta para a transição exata na fasezero. Caminho, retângulo, pivô e registro são literais; pés ficam fixos durante os ticks de parada e ao terminar; duração respeita quantização de um tick e retorna ao idle. `motion_transition_preview=false` e `allow_pending=false`: nenhuma seleção opt-in de fonte pendente ou estado `run_stop_review` foi usada.

Pausa/retomada, movimento, dash e picareta foram ensaiados nas8vistas por taxa, pela origem3; não todas as interrupções nas64origens. Há casos representativos por taxa de enxada/espada/rede, interação modal, colisão real com retângulo fixo, controle virtual, joypad sintético, troca de mapa porAPI e título pelaUI. A colisão não certifica todo cenário; InputEvents de toque/joypad não são hardware real. O teste de ferramenta prova prioridade/limpeza da parada, não a qualidade integral de mineração ou dano/recompensa.

**Leitura óptica:**176PNGs originais totalmente decodificados, hashes de arquivo/RGBA conferidos. Abri os176crops efetivos nas9pranchas nearest3× e10viewports originais completos. As24emendas ocupadas de60Hz (0/3/7 emcada vista) têm zero pixels diferentes. As imagens mostram entrada literal, idle original e substituição por movimento/dash/ferramenta sem nova sobreposição ou troca de rumo identificada. Pausa oculta o ator: congelamento é dado/asserção, não uma suposta visão por trás do modal. Nenhum filme contínuo das64foi inferido destas imagens esparsas.

A origem das32entradas históricas foi auditada separadamente668/0, com gates próprios. Os pareceres temporais individuais das32novas continuam vigentes; esta coleta não reaprova arte rejeitada nem substitui revisão de intermediários ausentes.

Isolamento registrado:3cenas, uma por taxa, arena seca declarada e resets pelaAPI pública porvista; nenhum ajuste direto de pés/fase/HP/energia para encaixar poses. Progresso/preferências próprios, override restaurado e3teardowns com `released=true`, `retained=[]` em cada backend. Não houve monitor externo de acesso a arquivos nem teste humano.

Recomendação: preparar promoção conjunta64 destes bytes; conferir modo normal seminjeção depois da mudança real e regressões. Outros cartões e conclusão deE1 permanecem independentes.

[Decisão, limites e cobertura](review01.json) · [Auditoria/pins/crops](technical01.json) · [Verificações](checks01.json).
