# Backlog de produção de Lunavale

Atualizado em **06/12/2026**. E0, E1 e entrega técnica da E2 encerradas. A E1 tem 28 de 28 cartões concluídos. Por decisão de Sammy, os aceites pendentes de E1 e E2 ficam na E7. Responsável pela coordenação: agente principal, com Sammy como responsável pelo produto e pela avaliação da experiência pretendida.

## Situação atual e objetivo

**E10 concluída.** A campanha normal usa [nove trilhas originais, 55 efeitos e 29 gravações de ambiente e fauna](evidence/e10_sonorizacao/producao.md). A mixagem acompanha local, horário, clima e interações. O retorno ao título encerra o áudio da partida. O resultado inclui gravações comparáveis e verificação dos pacotes Windows e Web, com passagem pelo navegador.

**E9 concluída.** A [interface está ativa na campanha normal](evidence/e9_interface/README.md), inclusive ao iniciar pelo comando padrão do Godot. A análise do congelamento identificou a espera circular na preparação de paisagens, reproduziu o defeito e validou a correção. As provas de imagem, gesto e persistência abrangem a HUD, mochila, lojas, casa, moradores, diário, cartografia e opções. A aprovação técnica se baseia na experiência observada em jogo e nos resultados reproduzidos. Os aceites humanos e os aparelhos físicos já adiados permanecem na E7. [Direção permanente](27_direcao_permanente.md) · [Critérios e dependências](#e9--interface-e-estabilidade) · [Comparar imagens](evidence/e9_interface/levantamento/galeria.html) · [Assistir ao percurso](evidence/e9_interface/filme/cinco_para_a_praca.mp4).

**E8 concluída em 05/12/2026.** Os cartões BL-105 a BL-113 e seus desdobramentos entregaram a pesquisa jogada, as cinco festas novas e a revisão de paisagem para a câmera superior. Tudo está disponível na campanha que abre com `.\tools\play.ps1`. A [jornada final](evidence/e8_festivais/longevidade/README.md) chegou à manhã 112 após 18 visitas. Os aceites humanos e físicos da E7 conservam sua situação. [Guia de jogo e resultados](evidence/e8_festivais/entrega/README.md) · [Curta de 2 min 10 s](evidence/e8_festivais/entrega/filme/um-ano-de-festas.mp4) · [Critérios](#e8--festas-e-paisagem-de-lunavale)

**E4 concluída com 15 de 15 cartões.** A prévia da expansão reúne campanha, Aurora, Abismo, santuários e os sistemas de vida livre. Os dois percursos regressivos partiram de Nova história e chegaram ao Abismo após os 18 capítulos. Os playtests específicos do Abismo e da economia estão na E7. [Fechamento da alpha](#bl-047-encerrar-a-alpha-de-conteúdo-e-sistemas)

**E5 concluída, 6 de 6 cartões.** Sammy aprovou a candidata `0.8.0-beta.1` em 24/11/2026. As sessões humanas de campanha, vida livre e acessibilidade estão no BL-048.01 na E7. [Aceite e regressões da beta](evidence/e5_bl053_beta/README.md)

**E6 concluída, 3 de 3 cartões.** A RC4 da `0.8.0-beta.1` passou em Windows, Linux no WSL2, Chrome e Android emulado. O ZIP macOS e o PCK de auditoria iOS foram inspecionados. Sammy transferiu os testes em Mac, Android físico e iPhone para BL-054.01, BL-055.01 e BL-055.02 na E7. [Guia de distribuição](26_distribuicao.md) · [Fechamento e inventário da RC4](evidence/e6_distribuicao/README.md)

**E7 com 48 de 58 cartões concluídos.** As duas partidas de vinte dias chegaram à manhã 21. A última revisão corrigiu a aceitação involuntária do pedido de Célia e as pistas da Casa das Marés. A reprise de Lunavale preservou os vinte saves, e uma regressão separada chegou ao Abismo após os dezoito capítulos. A Aurora recebeu três novos encontros em BL-101. O BL-102 levou a coleção a 16 peixes em três habitats e abriu o poço no terceiro piso da Aurora. O BL-103 corrigiu a mira e a repetição do trabalho, o retorno da espada e da rede e o lançamento da vara. O BL-104 integrou a paisagem em camadas e um prólogo de 3min26s, da tarde com o pai diante do computador herdado até a volta para casa. Dez cartões cobrem sessões com jogadores, parecer artístico e validação em Mac, Android físico e iPhone. [Comparação dos jogos](evidence/e7_comparativo_20_dias/comparacao.md) · [Diário e reprise de Lunavale](evidence/e7_comparativo_20_dias/lunavale/diario.md) · [Sessões de aceite](evidence/e7_rodada_final/README.md)

**E3 concluída com 10 de 10 cartões.** Os exteriores, interiores e 24 moradores estão integrados à prévia. O BL-028 fechou os 18 capítulos em uma partida partindo de Nova história, com as aquisições, o combate, as restaurações e o pós-jogo registrados no mesmo save. O BL-031 integrou os quatro festivais com atividades jogáveis, agenda e recorrência anual. O BL-032 confirmou a continuidade em duas partidas completas, com ordens de exploração distintas. [Campanha completa](evidence/e3_bl028_campanha01/README.md)

No fechamento da E1, o jogo normal recebeu Save5, grade de 32 px, gestos livres, dash em oito vistas e 64 paradas da corrida. A espada foi integrada em oito direções e quatro níveis após a bateria de 84 suítes. A publicação da mineração da E1 incluiu o aviso de quebra e a compatibilidade com reservas retangulares de um Save5 experimental. A descoberta humana da mina está programada na E7. [Publicação da E1](evidence/e1_mining_promotion_20261120/README.md) · [Prévia histórica do cobre 2×2](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined10/README.md) · [Fechamento da E1](evidence/e1_closure_20261030/critical_path02.md)

<details>
<summary>Evidências dos incrementos normais e pilotos de30/10</summary>

**Registro de 30/10:** E0 encerrada, E1 em execução, E2 não iniciada. No jogo normal estão Save5, a mineração8×4 de24/10, a enxada8×4, dash8, roupa frontal e64 paradas da corrida. **A semeadura completa8 também foi aceita no jogo normal**, após matriz192casos/73guardas,1992 capturas, revisão independente e importação+82suítes sem falhas; ver [fechamento do incremento](evidence/e1_seed_publication_20261030/final_gate01.json). A bateria atual ampliou esse resultado para84suítes após a integração completa da rega. As configurações pessoais e o gerador V1 foram preservados.

Os [regadores8×4 passaram no Main privado](evidence/e1_watering_family32_Main_20261030/independent_Main_review01/review01.json), com288 casos lógicos/48 capturados e99 grupos de guarda. O [suporte de produção foi aprovado](evidence/e1_watering_normal_support_20261030/independent_support_review02/review02.json), assim como a [proposta inativa do Main](evidence/e1_watering_publication_20261030/Main_preparation01/independent_proposal_review01/review02.json); a família completa foi instalada pela [transação protegida](evidence/e1_watering_publication_20261030/activation_preparation01/activation_receipt01.json). O loader normal passou23809 verificações; as matrizes normais288/48casos e99guardas passaram sem falhas. A [publicação completa da rega foi concluída](evidence/e1_watering_publication_20261030/final_gate01.json): importação+84suítes aprovadas,6860fontes estáveis e27estadosglobais restaurados. O comando padrão aponta para84; preflight real e inversa da troca do encaminhador passaram. Não se afirma segunda execução84 pelo comando padrão. O novo K2 sudoeste da picareta permanece aceito no ensaio restrito, mas o ciclo SW5 foi retido na revisão temporal integrada: poses isoladas não certificavam fluidez. BL-007.08 continua aberto: o piloto E/W de vizinhança simétrica recebeu aceite restrito; a coleta starter8 integrada passou tecnicamente, mas tem cinco centros com vãos e N oculto indeterminado. A bolsa/alça das duas novas transições SW recebeu [correção e aceite de fonte](evidence/e1_mining_sw_bridge_stills_20261030/independent_stills_review03/review03.json):212/234 verificações nativas,4PNG,73 fontes conferidas e nenhuma alteração fora das máscaras. O [ciclo SW8 recebeu aceite temporal restrito](evidence/e1_mining_sw8_20261030/independent_Main_review01/review01.json),3822 verificações independentes sem falhas após9casos lógicos/3capturados e96PNG. A retirada começa360ms para aparecer também a30Hz; fonte histórica370, K2 e475/190 permanecem preservados. O vão central4,1231px e o contato das demais vistas continuam abertos; não houve publicação normal da mineração nova. Novos minérios e mudanças de alcance permanecem fora do jogo normal. Corte, vara, rede, contato/minerais, revisão conjunta, pipeline e descoberta humana da mina ainda impedem concluir E1.

</details>

**E0 fechou o diagnóstico e os contratos. E1 fechou a base funcional no fonte 0.7.0-e1-dev.** O playtest de Sammy identificou cenário incoerente, ações e ferramentas com falhas, moradores sem vida convincente, conversa por menus genéricos e ausência de acesso percebido às dungeons. Esses relatos abrem trabalho; os resultados antigos não os encerram. O [gate documentado de E0](evidence/2026-10-20_e0_gate.json) preserva causas, donos, recuperação e contratos. A fatia vertical será validada na E2.

| Frente atual | Resultado disponível | Próximo critério ainda aberto |
| --- | --- | --- |
| BL-007.03 | Gesto livre ativo no jogo normal | Manter a garantia nas novas famílias |
| BL-007.05 | Concluído: grade32, vizinho8, ocupação1×1/2×2 e indicador normais | [55 suítes, renderer e revisão independente](evidence/e1_tile_reference_20261021/README.md) |
| BL-007.04 | Concluído: aproximação por input, 388 casos e quatro materiais | Mineração entregue em BL-011.05, com o retículo de chão revisto em BL-011.04 |
| BL-011.05 | Concluído. Família revisada 8×4 publicada. Passaram 948 golpes, 84 suítes e 59 verificações de combate. [Recibo de publicação](evidence/e1_mining_promotion_20261120/local_publication_receipt01.json) | Preservar a grade, os contatos e os tiers nas ampliações da mina. |
| BL-007.06 | Concluído: feedback limpo entre mapas/sessões, preservado na pausa | Aviso, pausa e transição revisados em BL-011.04 |
| BL-007.07 | Concluído: célula explícita por mouse/toque no jogo normal | Manter captura/GUI/emulação nas novas famílias |
| BL-011.02 | Concluído. As sete famílias passaram na rota e o novo visual do regador foi ligado por metadados. [Critérios](evidence/e1_tool_metadata_variant_20261120/BL-011.02-checklist01.md) | Revisão conjunta concluída em BL-011.04. |
| BL-011.04 e BL-011 | Concluídos. Revisão conjunta das sete ferramentas, locomoção e HUD no Main da candidata. [Recibo](evidence/e1_pipeline_release_handoff_20261120/sealed_route_receipt01.json) | Preservar a cobertura na integração normal. |
| BL-011.03 | Concluído: dash8, roupaS e64 paradas normais;80 suítes/QA final | [Preservar fontes e contratos aprovados](evidence/e1_runstop64_20261030/independent_release80_QA01/review01.json) |
| BL-007.08 | Concluído. Mira por célula e contato revisado ativos no jogo normal. [Regressão de contato](evidence/e1_mining_promotion_20261120/copper_948_76e1_receipt01.json) | Preservar o contrato na ampliação de BL-019. |
| BL-007.09 | Concluído. Espada em oito direções e quatro tiers no jogo normal, com campanha e toque verificados. [Publicação](evidence/e1_sword_full_gate/local_sword_release01.json) | Preservar combate, oclusão e trocas nas novas áreas. |
| BL-007.10 | Concluído. A rede revisada está ativa nas oito direções. A [cena normal passou em 24 ensaios no bosque](evidence/e1_net_vertical_retake/normal_forest01/receipt01.json). | Manter captura e gestos nas regressões da revisão conjunta. |
| BL-012.03 | Concluído. Cobre 1×1 e 2×2 passaram no mesmo piso, com HP e remoção preservados ao continuar. [Prova do kit](evidence/e1_kit_adoption_20261120/minerals01/receipt.json) | Desgaste e quebra entram em BL-019. |
| BL-009.03 e BL-009 | Playtest de descoberta transferido para E7. | Observar ponto de partida, pistas usadas, entrada e volta à superfície. |
| BL-014 | Concluído. Remontagem independente do lote de arte e animação, com geometria e fontes verificadas. [Handoff](evidence/e1_pipeline_handoff_20261120/README.md) | Aplicar o contrato aos kits da fatia E2. |

**Avanço posterior de 11/11:** Os pilotos de mineração [sudoeste](evidence/e1_mining_SW_fixed_gesture_20261111/root_review01.json) e [sul](evidence/e1_mining_S_fixed_anchor_20261111/root_review01.json) fecharam o primeiro acerto e o acerto junto à colisão no cobre1×1 e2×2. O sudoeste exigiu uma âncora no contorno da própria cabeça metálica depois de um primeiro vão medido de2,2px. A [espada8×4](evidence/e1_sword_family32_Main_20261111/root_review01.json) passou no controlador privado, com 192 casos lógicos, 64 capturados e contato nos 32 acertos revisados. O texto e a barra que cobrem o herói continuam em BL-011.04. A [rede W/SW](evidence/e1_net_w_sw_vertical_20261112/root_review01.json) passou no bosque. As [três vistas de costas](evidence/e1_net_north_vertical_20261112/rear_cycle01/root_review01.json) passaram nos percursos privados. O sucessor da mira central norte alinhou a aproximação pelo input e passou a30/60Hz. A família de rede tem prova privada das oito vistas. A [vara com soltura traseira](evidence/e1_rod_rear_release_bridge_20261111/root_review03.json) passou nas oito vistas em privado. A [vara no Main real](evidence/e1_rod_normal_support_20261111/root_rehearsal_review02.json) passou em16 percursos temporários e24 capturas, com restauração exata. A bateria completa de84 continua pendente. A [ponte da espada](evidence/e1_sword_normal_support_20261111/author_bridge_review02.json) reproduziu as poses e contatos em ensaio inativo.

**Avanço de 11/11:** A [âncora no chanfro SE](evidence/e1_mining_SE_bevel_20261111/review01.json) fechou o primeiro acerto e o acerto junto à colisão no cobre1×1 e2×2, em18 casos lógicos e seis capturas. O gesto no vazio continua livre. Na amostra1×1, o ponteiro fora de alcance preservou o pedido sem cobrar energia, e os três passos ao longo da pedra com o tile ainda selecionado mantiveram contato. Restam as outras vistas, materiais e rotas, além do ciclo completo de mineração. Na [comparação das outras vistas](evidence/e1_mining_SE_bevel_20261111/other_views_feasibility01.json), nenhum ponto no aço da pose sudoeste arquivada serviu nas três aproximações. No norte o metal ficou oculto e a amostra permaneceu indeterminada. A [espada S×4](evidence/e1_sword_S_materials_Main_20261111/root_review01.json) passou no controlador privado. As [seis vistas restantes da vara](evidence/e1_rod_diagonal_source_20261111/root_source_review01.json) passaram como fonte. A [família de oito vistas](evidence/e1_rod_family_Main_20261111/root_review01.json) passou no controlador privado com 96 sessões lógicas, 32 gestos secos e 144 capturas. A [pose intermediária de soltura](evidence/e1_rod_release_bridge_20261111/root_review02.json) melhorou W/S/SE/SW e passou na família privada. A transição das vistas de costas continua em revisão. A [rede E/S](evidence/e1_net_e_s_vertical_20261112/root_review01.json) passou nos percursos privados de captura. O [ciclo SE alinhado](evidence/e1_net_e_s_vertical_20261112/se_axis_cycle01/root_review01.json) trouxe o aro para a diagonal dos pés e passou nos ensaios privados a30/60Hz. Faltam as cinco outras vistas e a revisão conjunta de mira.

**Retomada —11/11:** O [checkpoint local0099d004](evidence/e1_tools_checkpoint_20261031/SourceAndContact19_final01/attempt01/handoff19.json) preserva3771 caminhos recuperáveis. O [ensaio privado da vara S](evidence/e1_resume_20261111/review01.json) aceitou lançamento, espera e gesto no vazio. A [fonte da saída S](evidence/e1_rod_s_exit_20261102/root_source_review01.json) também passou, e seu controlador completou27 casos lógicos e8 guardas. A rodada gráfica inicial perdeu foco. A [repetição com foco](evidence/e1_rod_s_exit_Main_20261111/root_review01.json) passou com nove percursos e oito guardas, completando o ensaio privado da saída S. A [vara W](evidence/e1_rod_west_source_20261111/root_native_review01.json) avançou como fonte de lançamento e recolhimento. Das seis novas vistas da [espada com quatro materiais](evidence/e1_sword_remaining6_20261111/root_native_review01.json), cinco passaram na revisão de fonte. A primeira versão norte foi retida por leitura da lâmina e movimento da mão. O [sucessor norte](evidence/e1_sword_remaining6_20261111/root_north_review03.json) passou como fonte nos quatro materiais. O contato em combate permanece pendente. A rede foi reaberta nos cartões BL-007.10 e BL-011.02 após feedback de movimento e proporção. A expansão foi suspensa. O [novo piloto SE](evidence/e1_net_se_vertical_20261111/root_source_review01.json) passou na bancada de fonte; a [prévia](evidence/e1_net_se_vertical_20261111/preview_ritmo01.gif) mostra a descida e a escala. O [ensaio no bosque](evidence/e1_net_se_vertical_20261111/root_controller_review01.json) verificou erro no vazio, reposicionamento e captura nativa pela nova abertura a60Hz. O [sucessor de cadência](evidence/e1_net_se_vertical_20261111/root_controller_review02.json) manteve a captura a30/60Hz e mostrou os quatro momentos da descida. A [prévia no bosque](evidence/e1_net_se_vertical_20261111/preview_bosque02.gif) corresponde à captura de30Hz. O piloto serve de referência para revisar malha e mira nas demais vistas antes do aceite conjunto. Na mineração, a [postura SE revisada](evidence/e1_mining_SE_fixed_gesture_20261031/root_context_review01/review01.json) encostou em duas aproximações e manteve um vão de5px na mais distante. O [ensaio com a âncora na cabeça metálica](evidence/e1_mining_head_cell_20261111/review01.json) verificou os mesmos pontos: gesto no vazio sem custo na primeira posição e contato visível com o cobre2×2 nas outras duas. Na [primeira entrada no tile do cobre](evidence/e1_mining_head_cell_20261111/boundary_60.json), um ensaio lógico de60Hz encontrou 1px de vão apesar do dano. O domínio continua em revisão, assim como o cobre1×1, demais vistas, materiais e rotas.

**Próximas frentes —31/10:**

- **Mineração:** [Point25 v02](evidence/e1_point25_selection_proposal_20261030/coordination_acceptance02.json) passou6914controles nativos e385de revisão independente, apenas como dados. Ponto lógico e foco ficam no tile inteiro, com esforço16,51–33,49; ponteiro sem testemunha recusa efeito sem redirecionar dano. Preserva01/4falhas,473casos válidos e4recuperações. As três amostras distantes foram retidas; [a última](evidence/e1_mining_domain_feasibility_20261030/stance_source_root_review01/review01.json) ainda parecia suspensa. [Proporções da referência](evidence/e1_mining_proportions_audit_20261030/analysis01/note01.md) orientaram a alternativa, sem copiar arte nem provar anatomia. Consumidor04 lógico aceito; falta compatibilizar alcance/projeção, anatomia e contato, sem mudar a regra normal.
- **Espada:** [E×4 aceito no Main privado](evidence/e1_sword_E_materials_Main_20261030/coordination_acceptance01.json), CPU12239/0 eGPU02 5868/0,36/12casos,4grupos e112PNG, composto com [E0 nas quatro espécies](evidence/e1_melee_species_Main_20261030/coordination_acceptance01.json). A GPU01 ficou retida por exigir vermelho nas fases brancas corretas do blink;02 corrigiu só o oráculo/registro, mantendo Main e artes. O [ciclo S próprio foi aceito como fonte para ensaio](evidence/e1_sword_s_cycle_20261030/root_source_review01/review01.json),825/974controles e31PNG, assim como seu [volume lógico próprio](evidence/e1_sword_s_contact_20261030/pure01/root_review01/review01.json),468controles/0 e41casos. [A integração S foi aceita no Main privado](evidence/e1_sword_s_Main_20261030/root_review02/review01.json): CPU5035/0 eGPU2641/0,30/10casos,6guardas e82PNG, com ciclo contínuo e retorno ao repouso revisados; [A fonte S×4 completa também passou](evidence/e1_sword_S_materials_20261031/root_review02/review01.json), CPU600/0 eGPU756/0,108preparos/36composições/39PNG. Quinze texturas de materiais preservam todos os corpos/pegas/relógio; a primeira GPU ficou retida por legenda sobreposta ao recorte2×, corrigida só na bancada. Main com upgrades S e outras seis vistas continuam abertos; sem publicação.
- **Rede:** [contato da abertura E aprovado no incremento privado](evidence/e1_net_opening_Main_20261030/root_Main_review02/review02.json),10468/5963controles,33/11casos,8guardas e144PNG. O [legado foi retido](evidence/e1_net_e_Main_20261030/root_contact_review01/review01.json) por capturar perto dos pés e atrás do herói. A [abordagem delimitada no bosque intacto passou](evidence/e1_net_natural_approach_20261030/root_review02/review02.json): CPU1592/0 eGPU1611/0,9imagens,233passos60Hz. Primeiro erro perto dos pés não cobra; depois há recuo por input e captura pela boca. Não é prova de facilidade humana/global. O [ciclo S passou como fonte para ensaio](evidence/e1_net_s_cycle_20261030/root_source_review01/review01.json),421/510controles e15PNG, e o [polígono próprio da boca S](evidence/e1_net_s_opening_contract_20261030/root_review02/review02.json) passou503controles/0. A primeira captura do ciclo perdeu foco e ficou retida; o teste puro inicial exigia zero absoluto em um diagnóstico, corrigido só no oráculo. [Integração e fluência S no controlador aceitas no incremento privado](evidence/e1_net_ES_Main_20261030/root_review01/review01.json): CPU15432/0, GPU8430/0,36/12casos,10guardas e164PNG. Sequência contínua de recolha e retorno revisada; outras seis vistas e revisão conjunta de alcance ainda abertas. A expansão de fontes pode seguir; publicação continua condicionada à família completa.
- **Vara:** [lançamento/espera E aceitos no Main privado](evidence/e1_rod_e_Main_20261030/root_Main_review01/review01.json),37816/11228controles,12/4casos,7guardas e95PNG. A saída inclui nove percursos sem salto de cancelamentos precoces para hold. Fonte01 ficou retida na emendaL→N; [sucessor M/N2](evidence/e1_rod_e_exit_20261030/root_source_review02/review02.json) foi aceito somente como hipótese offline para galeria nativa. O [source leste foi aceito na galeria nativa](evidence/e1_rod_e_exit_20261030/root_native_source_review04/review04.json): CPU03 1473/0 e GPU04 1784/0,41PNG/32desenhos. A falha GPU03 ficou preservada;04 corrige somente a expectativa do diagnóstico terminal sem comandos. Os nove percursos e as emendas/frações/tint foram revisados. O [recolhimento temporal E/inicial passou no Main privado](evidence/e1_rod_e_exit_Main_20261030/root_review01/review01.json): CPU4379/0 em27casos, GPU2973/0 em9casos,8grupos e152PNG. Estado visual limitado, pausa e interrupções preservam os resultados nativos. [As oito poses do lançamento da vara S receberam aceite independente como fontes](evidence/e1_rod_s_family_20261031/independent_source_review01/review01.json),67controles/0, com mãos/vara separadas e perspectiva própria. Ainda dependem de playback nativo, recolhimento e Main. Faltam outras seis vistas da vara e integração completa; vara usa somente tier0 no catálogo atual; cooldown350 continua nativo e não é animação de recolhimento.


**Consumidor Point25 aceito somente como lógica privada:** o [parecer de integração](evidence/e1_point25_consumer_20261030/root_logic_review03/review03.json) reúne399controles/0,27casos ocupados e guardas de ponteiro aceito/recusado, vazio, ocupante/LOS atuais, pausa, cancelamento e Save5/Continuar. O plano próprio não falsifica WorkIntent3. As falhas anteriores ficaram preservadas; duas comparações do save foram diagnosticadas como int→float nativo, sem perda de valores, e substituídas por comparação estrita de contagens com contraprovas. A [revisão do envelope humano](evidence/e1_point25_consumer_20261030/anatomy_envelope01/independent_paper_review01/review01.json) levou a novos apoios e uma correção de identidade da cabeça; [near02/far03 passaram na galeria nativa como duas fontes estáticas](evidence/e1_point25_se_anatomy_stills_20261030/root_review02/review01.json), CPU107/0 eGPU213/0,9PNG em três origens fracionárias. A primeira GPU foi retida por câmera aplicada antes da entrada da SubViewport na árvore; sucessor02 corrigiu apenas a bancada. Ainda não há minério, ciclo ou aceite de contato. A [proposta finita de nove variantes por vista](evidence/e1_point25_source_variants_20261030/proposal01.md) passou como protótipo de dados em2160geometrias/72slots e recebeu [revisão independente de dados71/0](evidence/e1_point25_source_variants_20261030/independent_data_review01/review01.json). Ela declara um ponto de apresentação Q no mesmo núcleo da célula, sem alterar seleção/efeito ou deformar corpos. Sem aceite de contato, domínio artístico contínuo ou normal.

Nenhuma família parcial desta rodada foi publicada no jogo normal. Kit mineral, revisão conjunta, pipeline e descoberta humana mantêm suas dependências.

O checkpoint local `9e343578` preserva fontes e ensaios privados fechados de espada, rede, vara e Point25, inclusive tentativas retidas: [3432 caminhos recuperáveis](evidence/e1_tools_checkpoint_20261030/SourceAndContact18_final01/attempt01/handoff18.json), cinco pacotes reabertos e [2000 fontes brutas conferidas com os objetos Git](evidence/e1_tools_checkpoint_20261030/SourceAndContact18_final01/git_blob_verify18.json). A abordagem natural02 da rede, o novo consumidor Point25 e a espada S são incrementos posteriores, ainda fora desse corte. Configuração pessoal preservada; nenhuma publicação normal herdada do checkpoint.

<details>
<summary>Histórico de execução e gates anteriores</summary>

**Registro intermediário preservado desta rodada:** **Próximas frentes —30/10:** o [piloto privado de espada E/inicial/slime](evidence/e1_melee_contact_contract_20261030/pilot01/coordination_acceptance04.json) passou após corrigir a precisão do contato e o cancelamento do efeito entre mapas; outras vistas, materiais e espécies ainda precisam de validação. A mineração segue o [plano de apresentação pela célula](evidence/e1_cell_presentation_plan_20261030/coordination_acceptance01.json), aceito somente como dados: as duas amostras humanas distantes foram retidas por anatomia ([primeira](evidence/e1_mining_domain_feasibility_20261030/far_source_root_review01/review01.json), [segunda](evidence/e1_mining_domain_feasibility_20261030/far_source_root_review02/review02.json)). O apoio precisa ser revisto antes de mais fontes; camadas de pernas separadas não corrigem a leitura suspensa do composto. O [ciclo leste da rede](evidence/e1_net_e_cycle_20261030/root_native_source_review01/review01.json) passou no motor como fonte, com411/500verificações,27preparações e15PNG; o próximo gate é a captura real no Main. O [ciclo leste da vara](evidence/e1_rod_e_cycle_20261030/root_native_source_review01/review01.json) também passou como fonte:536/542 verificações,48 preparações e3PNG integrais inspecionados. O [Main da vara foi aceito no incremento de lançamento/espera](evidence/e1_rod_e_Main_20261030/root_Main_review01/review01.json),37816/11228controles,12/4casos,7guardas e95PNG: saída/recolhimento continuam abertos, inclusive cancelamentos durante o lançamento. O Main da rede foi retido por captura remota e passa ao contrato BL-007.10 antes de expansão. A [espada E com quatro materiais foi aceita como fonte](evidence/e1_sword_E_materials_20261030/coordination_acceptance01.json),36composições e39PNG; ainda sem Main/dano de tiers ou outras vistas. Nenhuma família parcial foi publicada no jogo normal.

Os registros abaixo preservam o estado no momento de cada ensaio. O resumo e a tabela acima informam a situação atual; um aceite histórico não encerra defeitos posteriores.

Registro intermediário preservado de30/10:

**Próximas frentes30/10, após a publicação da rega:** espada E/starter passou18casos lógicos/6capturados e9guardas na tentativa06; a [revisão independente2485/0](evidence/e1_sword_e_Main_20261030/independent_Main_review01/review01.json) aprovou integração/atuação temporal, mas reteve contato visual: raio75 e exceção traseira30 do combate legado excedem o corte mostrado. BL-007.09 tratará o contrato antes da expansão da espada; fonte e gameplay normal permanecem separados. Tentativas anteriores e correções de fixtures estão em [recovery06](evidence/e1_sword_e_Main_20261030/recovery06/receipt06.json), sem alterações em Main/Game. O novo contato SE05 passou4327controles lógicos/1906gráficos,9/3casos e15PNG, mas a [revisão contextual](evidence/e1_mining_se_contact_presentation_20261030/root_native_contact_review01/review01.json) reteve as três posições originais por vãos15,2643/6,0828/4,4721px; próximo passo é avaliar postura/projeção útil antes de novos ciclos, sem deslocar personagem ou minério. Rede e vara receberam aceite nativo de duas poses próprias ([rede](evidence/e1_net_e_stills_20261030/root_native_source_review01/review01.json),105/143 verificações e5PNG; [vara](evidence/e1_rod_e_stills_20261030/root_native_source_review01/review01.json),175/182 verificações,24preparações e3PNG com12compostos). Ciclos E/starter em autoria após esses gates; sem integração/publicação parcial. A vara preservará a pesca real e o input fresco da boia; seu cooldown350ms não será apresentado como um estado de recolhimento que ainda não existe.

**Fechamento30/10 da semeadura:** [aceite do incremento normal](evidence/e1_seed_publication_20261030/final_gate01.json), [QA do Main](evidence/e1_seed_publication_20261030/independent_normal_review01/review01.json) e [QA final82](evidence/e1_seed_publication_20261030/independent_release82_review01/review01.json) concluídos. A importação e82suítes passaram,6629 fontes ficaram estáveis,24 entradas em22 journals foram restauradas e os27 estados globais protegidos permaneceram iguais. O encaminhamento padrão mudou só o nome do sucessor: inversa literal, AST e preflight real aceitos; não se afirma uma segunda execução82 pelo comando padrão. O [K2 SW](evidence/e1_mining_sw_Main_20261030/independent_Main_review02/review02.json) mantém aceite restrito,2893QA/0, antes do ciclo/tiers. Water32 preservou perfil644c e93PNG: o leitor02 corrigiu a duração autoritativa da timeline e a bancada03 corrigiu uma inicialização tipada que abortava a GPU02. Novos ensaios passaram31324 controles lógicos e32301 gráficos,2400composições,400provas de cabeça/400de pés/64costuras e88PNG; revisão independente de fonte ainda pendente. Tentativas anteriores continuam retidas. Não encerra BL-011.02, BL-007.08 ou E1.

**Gates de fonte30/10 posteriores ao checkpoint Seed8:** Water32 recebeu [QA independente9945/0](evidence/e1_watering_diagonal_materials_20261030/independent_source32_review03/review03.json),181pins,12novos atlas e32pares aceitos como fonte; libera uma integração compartilhada, sem aprovar custo/solo/tier/Save no Main. O [SW5 starter recebeu QA404/0](evidence/e1_mining_sw_cycle_20261030/independent_source_cycle01/review01.json),221controles lógicos/233gráficos,15composições e4PNG: K2 literal03, K0/K4 normais64 e três poses ativas96, pegas/anatomia/endpoints aceitos. O ensaio do ciclo no Main aguardará a prova E/W do contrato simétrico, para não repetir a bateria sobre um veto R2 que está sendo substituído. A [decisão de contrato](evidence/e1_R2_cell_reference_20261030/coordination_decision02.md) não muda o jogo normal por si. O checkpoint local b3f7e50f preserva970blobs conferidos e arquivos recuperáveis da semeadura; [recibo Git](evidence/e1_tools_checkpoint_20261030/seed8_SWK2_waterdiags12/git_blob_verify12.json). Nenhuma nova exportação ou etapaE2.

**Incremento30/10, contrato e integração em autoria:** o [piloto E/W neighbor8](evidence/e1_neighbor8_EW_20261030/independent_Main_review01/review01.json) foi aceito em1867QA/0 após6casos funcionais(2520/0) e2capturados(1136/0,10PNG), mesmos centros e pedra: HP2→1/custo4/evento único. A recusa R2 original fica preservada como contexto separado da admissão nova. FX anterior ainda está retido; não é aceite de alcance global. Próximo composto isolado:8starters/3posições, SW5 e witness de apresentação, antes de tiers/rotas extras. Para rega, [diagnóstico nativo72](evidence/e1_watering_family32_Main_20261030/target_cell_probe01/handoff01.json) encontrou32pontos Q25 fora da célula capturada; o [contrato de aterrissagem](evidence/e1_watering_family32_Main_20261030/target_cell_probe01/landing_decision01.md) recebeu [QA512/0](evidence/e1_watering_family32_Main_20261030/independent_landing_review01/review01.json). O adaptador real passou576/0:72destinos internos,48ajustados/24literais, corpo/equipamento/fontes preservados. O [complemento de raster](evidence/e1_watering_family32_Main_20261030/target_cell_probe01/landing_raster_addendum02.md) exige provar água realmente no bloco, pois a última gota antiga pode parar antes do endpoint. Main32 em autoria, sem publicação. O [plano de espadaE](evidence/e1_sword_e_plan_20261030/coordination_acceptance01.json) libera somente duas poses próprias após o handoff de rega. Checkpointa482b0f1 preserva243blobs de fonte Water32/SW5 aceitos; [recibo](evidence/e1_tools_checkpoint_20261030/Water32_SW5_source13/git_blob_verify13.json). E1 continua aberta.

**Gates integrados30/10:** [Water32 privado aprovado](evidence/e1_watering_family32_Main_20261030/independent_Main_review01/review01.json),438487QA/0:headless02=490500/0 em288casos/99guardas eGPU03=138280/0 em48casos/99guardas,1217originais,236chegadas no bloco e8revelações de solo por passo real. Headless01 reteve8guardas de borda cujo input cruzava OwnCell; sucessor02 preserva o alvo declarado/tolerância local. GPU02 ficou em quarentena por foco e seletor sem reveal_after;03 confirma foco estável antes da história e captura de revelação, sem desativar a pausa nativa. Normal Main d942 e93PNG intactos. [Plano normal](evidence/e1_watering_normal_support_20261030/plan01/plan01.md) aprovado pela coordenação: leitor rígido, backend já produtivo, pointer8×4 atômico e ponte antes de ativar.

[R3starter8 recebeu aceite técnico de coleta](evidence/e1_neighbor8_all8_starter_20261030/independent_Main_review01/review01.json),15077QA/0,72casos lógicos e24capturados/201PNG. Não aprova a família visual: cinco centros continuam com vãos(S2/SE8,6023/NE7,0711/NW4,1231/SW4,1231px); Noculto é indeterminado. O cicloSW foi retido em96readbacks reais das três ações60Hz: idle sem ferramenta0–133ms, preparo só150ms antes do contato190 e retorno direto400ms. R3-SW-TEMP01/02 exigem atuação inicial e recolhimento próprios, mantendo475/190ms e K2; sem retiming, deslocar ator/alvo ou alfa autorizar dano. O [parecer local da referência](evidence/e1_pickaxe_reference_point_20261030/opinion01/opinion01.md) confirma queQ25 é escolha de Lunavale e não uma distância visual comprovada de Stardew.

[EspadaE K1/K2 aceita como fonte](evidence/e1_sword_e_stills_20261030/independent_source_review04/review04.json):50pins/18preparações,229checks headless e259GPU, braço/palma/arma separados, cabo curto e lâmina legível. Correções de vetorJSON, marcador opaco e viewport da galeria preservam PNGs; poses isoladas não certificam ciclo/combate/tiers. Próximo piloto de corte exige continuidade corporal e Main antes das outras vistas. O checkpointeb27140b preserva401blobs de E/W/probes/planos; [recibo](evidence/e1_tools_checkpoint_20261030/EW_water_probes_sword_plan14/git_blob_verify14.json). E1 continua aberta; nenhuma exportação ou E2.

Referência histórica concluída no checkout normal antes da promoção Save5: importação e 70 suítes canônicas de 24/10 concluídas e aceitas no [gate final](evidence/e1_closure_20261024/full_family_matrix_QA01/RELEASE_gate01.json), com 729 fontes protegidas estáveis. A [Full05 do alinhamento](evidence/e1_tile_alignment_20261022/full05_gate.json) e sua [QA independente](evidence/e1_tile_alignment_20261022/qa_full05_review.md) permanecem evidência histórica da família anterior ee1, superada pela família completa publicada em 24/10. As reaberturas NW e N/NE/NW e as correções E/S continuam rastreáveis nos cartões; seus bloqueios de mineração foram encerrados pelo gate atual. Os novos minerais centralizados, tamanhos maiores, gerador V2 e enxada parcial não foram publicados por esta operação. [Full04](evidence/e1_tile_alignment_20261022/full04_gate.json) e regressões anteriores mantêm seus escopos históricos. Restam em E1 as outras famílias de ações, kit/cenário, revisão mineral e integração visual; as64 paradas receberam sua publicação posterior de30/10. E2 não foi iniciada. A campanha80 isolada posterior recebeu QA975/0 e foi promovida; a repetição canônica80 no checkout normal também concluiu sem falhas. O gate independente pós-promoção aprovou esse incremento em 1.770 verificações/0, conforme o resumo corrente.

A sessão `./tools/play.ps1 -AnimationReview` permite experimentar as64 paradas aprovadas; abertura, isolamento e restauração após a publicação passaram em headless/Windows. O registro intermediário42 preservou as32 definições anteriores e acrescentou dez NE/NW, depois superadas pela cobertura64 descrita no resumo corrente. Os [gates NE](evidence/e1_ne_remaining4_20261029/independent_visual_QA01/review01.md) e [NW](evidence/e1_nw_remaining6_20261029/independent_visual_QA01/review01.md) delimitam os aceites de atuação. O jogo normal já usa a mineração completa aprovada em 24/10; demais ações parciais e minerais novos continuam experimentais. Os registros cronológicos abaixo preservam o escopo de cada aceite.

As paradas norte completaram as oito entradas aceitas, incluindo as [N3/N7 anteriores](evidence/e1_north_stop3_7_coordination_20261021.md). A [sessão24](evidence/e1_animation_session/current24_20261021/README.md) passou em headless/Windows com226 fontes estáveis,35 JSONs e progresso separado. As fontes literais e os dossiês anteriores permanecem preservados. Esse avanço não publica paradas parciais no catálogo normal.

As [NE3/NE7](evidence/e1_northeast_stop3_7_coordination_20261021.md) receberam aceite posterior no controlador, elevando a cobertura a26/64. A [sessão26](evidence/e1_animation_session/current26_20261021/README.md) passou em headless/Windows,233 fontes estáveis/37 JSONs, com os mesmos controles e isolamento. As outras38 entradas e a revisão do conjunto mantêm E1 aberta.

**Nova decisão de produto, 21/10/2026:** mundo em tiles iguais, pedra pequena1×1/grande2×2 e efeito da ferramenta pela célula mirada inteira. A [análise local da referência](evidence/e1_tile_reference_20261021/README.md) e o [contrato próprio de grade](25_grade_e_interacao.md) substituem a antiga exigência de ponta fina cruzando face do sprite. BL-007.05 concluiu a base; BL-007.04 concluiu a prova de aproximação no incremento posterior. BL-012.03 mantém produção/integração próprias abertas. Planos T1/18 fontes e estudos de varredura ficam preservados; a nova autoria depende do gesto recalibrado em BL-011.05. O vídeo ficou bloqueado pelo YouTube; não foi assistido. Instalação usada em leitura estática, sem copiar código/artes/mapas para Lunavale.

**Decisão de produto posterior,21/10/2026:** Sammy pediu substituir nossa animação de mineração por uma animação igual à de Stardew Valley. BL-011.05/E1 registra a equivalência de movimento, sequência e ritmo; sprites, personagem, ferramenta e código de Lunavale continuam próprios. A consulta da instalação autorizada passa a orientar definições importantes de interação, animação, câmera e construção de cenário. Registrar versão/hash, contexto observado e diferenças escolhidas; uma inferência ou leitura estática não equivale a gameplay observado. Os relatórios são evidência e design, não um segundo backlog. Não recomeçar estudos quando a referência já estiver documentada e válida; reinspecionar quando faltar a medida ou mudar a versão. O gate de aproximação BL-007.04 precede autoria/publicação da nova mineração.

O objetivo é um RPG de ação e vida rural em Godot, original e coerente com a história de Lunavale: cuidar da casa e da terra, pertencer à comunidade, explorar mistérios e reconstruir relações entre pessoas, natureza e criação. Combate em tempo real, corrida ao segurar Shift, transições de mapas pelo movimento, ferramentas substituíveis, pesca de boia e captura direta de insetos continuam requisitos. Os 24 moradores precisam de identidade e comportamento próprios.

Este é o **único registro de prioridades, dependências e conclusão do trabalho futuro**. Os documentos de mundo e sistemas detalham o design; as revisões anteriores preservam o histórico. Em conflitos sobre o estado atual, o relato de falha permanece aberto até reprodução e verificação no jogo normal. Um teste de catálogo, uma captura preparada ou a existência de código não significam experiência aprovada.

Nesta execução foram investigadas e corrigidas regras de ferramentas, contato das ações e travessia das dungeons. A entrada recebeu sinalização e um blockout funcional de caverna; isso não é o kit artístico definitivo. Há evidências de entrada pelo título, retorno e salvar/continuar em slot isolado. BL-010 e BL-013 concluíram direção pequena e perfil de câmera/escala/contato, liberando BL-011 e BL-012. O kit piloto foi integrado e aprovado; animações continuam em execução e o encaixe visual das ferramentas exige seus próprios pilotos. As divergências gráficas de despacho e área segura foram corrigidas e verificadas em BL-013.01. Não houve exportação.

Retomada em 20/10/2026 após desligamento do computador: checkpoint local `c67967f` preserva o aceite de BL-013; alterações posteriores foram conferidas no disco. Três frentes retomaram os arquivos preservados. Resultados remotos de enxada e rocha foram recuperados pelos IDs existentes, sem duplicar gerações; fontes rejeitadas continuam como rejeitadas. Logs interrompidos não contam como teste concluído. QA refez contato, integração dos 12 pisos e campanha no perfil mineral provisório; o perfil novo exige outra rodada. O playtest humano de descoberta continua aguardando Sammy, sem nova cobrança de resposta.

Novo checkpoint local `fe6a462` preserva intenção de trabalho, perfis nativos, fontes e pilotos em produção; sete arquivos críticos foram comparados byte a byte com os objetos Git, incluindo PNGs e filmes. Não é um gate de E1 nem uma alegação de regressão integral verde. Novas verificações e rejeições continuam registradas abaixo e nos lotes; não houve push ou exportação.

Retomada atual: o checkpoint local `26947ff` preservou o kit integrado, pilotos E, leitores e a rodada integral anterior de 43 suítes. A coordenação recuperou os trabalhos remotos restantes sem duplicar gerações e executou pilotos técnicos de enxada S/N e dash nas sete vistas seguintes. A parada da corrida ganhou seleção por cobertura autoral exata e um piloto E/pose 6. Os novos ciclos completos aguardam revisão independente; os agentes de animação, arte e QA atingiram o limite de uso da conta, sem entregar esses pareceres. A coordenação prossegue com integração, evidências e regressões, preservando os gates. E1 continua aberta e E2 não foi iniciada.

O leitor de texturas distingue PNG original no desenvolvimento e recurso importado em template; a [revisão independente](evidence/e1_imported_reader_review/README.md) conferiu 60 verificações reais, sem exportar ou certificar PCK/dispositivos. A [sessão separada de animação](evidence/e1_animation_session/README.md) permite experimentar os candidatos com o controlador normal e informa sua cobertura; montagem e isolamento passaram em headless e no backend gráfico. A descoberta humana da dungeon continua aguardando o teste já combinado, sem nova cobrança. A [regressão integral de20/10,46 suítes](evidence/e1_final_regressions_46/README.md) terminou sem erros/avisos, com 154 fontes estáveis antes/depois, incluindo campanha 18/18, integração/mineração dos 12 pisos, movimento e acesso. Isso não encerra a aprovação artística nem E1.

Retorno de Sammy em 21/10/2026: **conseguiu entrar na mina**. Relatou combate ruim/inimigos só caminhando, ferramentas dependentes de reconhecer alvo, minérios feios sem desgaste/quebra e recompensas sem cair no chão, além de arte ruim na mina. A entrada está confirmada por relato humano; descoberta sem dicas e retorno ainda não foram descritos. O checkpoint `01df26c` preserva a entrega anterior; sua regressão não aprova esses novos critérios. A consulta atual de limites permite trabalho e as três frentes foram retomadas. BL-007.03 trata uso livre em E1; BL-012 foi reaberto no padrão mineral com BL-012.03. BL-019 prova em E2 combate, mineração, recompensas no chão e primeiro piso coerente; BL-033/034/038 ampliam o padrão em E4. Não adiar essas provas iniciais para o polimento de E5.

Entrega atual de21/10/2026: BL-007.03 concluído com revisão independente de gesto livre, contato e indicadores; BL-011.02 iniciou piloto próprio de picareta E. Dash8 com poses próprias está publicado no jogo normal. O checkpoint local `c0edaad` preserva código, fontes e evidências;12 arquivos críticos foram comparados byte a byte. A rodada integrada nova de48 suítes tem tentativa inicial preservada, com seis assertions antigas de vínculo de alvo no teste espacial; o reteste corrente usa a intenção capturada sem enfraquecer dano/custo/loot. Não é ainda um gate de E1. A revisão mineral rejeitou dois Pixen; a rocha autoral03b segue para avaliação física restrita, sem substituir o kit normal.

Regressão integrada anterior de21/10/2026: [48 suítes aceitas](evidence/e1_regressions_48_20261021_retake04/README.md),174 fontes estáveis, sem erros/avisos. Campanha18/18, input e contato de ferramentas, dash normal e acesso passaram. Três tentativas anteriores preservam expectativas antigas e correções somente nos roteiros de teste; não zerar cooldown para fazê-los passar. A saída padrão de FreeTool foi isolada em test-results para não sobrescrever evidências. Novos minerais não pertencem ao kit normal desta rodada.

Verificação corrente: [50 suítes aceitas](evidence/e1_regressions_50_20261021/README.md),186 fontes estáveis, sem erros/avisos, após as mudanças de trajetória, registro e seleção do dataset. A [revisão independente do registro](evidence/e1_semantic_registration_review_20261021/README.md) encontrou e retestou a troca silenciosa para o rig antigo quando um registro selecionado era inválido; o roteamento foi corrigido. O checkpoint `5e0a39f` preserva as entregas anteriores, com15 arquivos críticos comparados byte a byte. Os aceites artísticos, pipeline e descoberta humana mantêm E1 aberta; E2 não começou.

Após essa rodada, o [adaptador entre corpo e trajetória](evidence/e1_mining_pose_adapter_review_20261021/README.md) passou 110 casos próprios e 84 observações independentes com o resolvedor nativo. Uma falha de tipos identificada pelo QA foi corrigida, com tentativas preservadas. O adaptador não altera palmas para fazer uma PNG passar: o compositor continua recusando desencaixe. A [nova regressão integral de 51 suítes](evidence/e1_regressions_51_20261021/README.md) passou, sem erros/avisos, com 192 fontes estáveis antes/depois; inclui o adaptador e seus consumidores em Main. Isso não aprova a animação corporal ou publica os candidatos. O checkpoint `25569b1` preserva a rodada50 e todas as solturas E aceitas, com 17 arquivos críticos conferidos byte a byte.

O checkpoint local `160ea48` preserva o adaptador, a revisão independente com tentativas separadas, a regressão de 51 suítes e a revisão estática E/0,20 número 03. Treze arquivos críticos foram comparados byte a byte com os objetos Git; a configuração local do projeto permanece intacta. As quatro novas poses N estão em uma frente posterior de autoria/revisão e não fazem parte desse aceite.

O checkpoint local `81019f8` preserva o preparo E, a correção estática N/0,08, as duas tentativas S retidas e o controle técnico do harness por direção. Doze arquivos críticos foram comparados byte a byte com Git; configuração local de Sammy intacta. Os ciclos E/N completos ainda estão em autoria e não foram aprovados ou publicados por esse checkpoint.

Verificação posterior: a [validação dos recortes reais](evidence/e1_semantic_source_bounds_20261021/README.md) corrigiu o aceite silencioso de uma textura menor que sua região declarada. Resolução e desenho recusam o conjunto inteiro antes de qualquer camada; âncoras, fases e geometria permanecem. A [regressão integral atual de 51 suítes](evidence/e1_regressions_51_20261021_renderer_bounds/README.md) passou sem erros/avisos com 196 fontes estáveis. É prova funcional headless; revisão dos ciclos e continuidade de roupa continuam abertas e E2 não começou.

Checkpoint local `aabac46`: correção do compositor, regressão integral atual e auditoria da roupa preservadas;12 arquivos críticos comparados byte a byte com Git. A configuração local do projeto mantém o hash anterior, sem restauração. Ciclos de ferramentas e correções da roupa continuam em lotes posteriores, com seus próprios aceites.

Checkpoint local `b5a0d86`: roupa S publicada e ciclos E39/N47 retidos preservados;17 arquivos críticos comparados byte a byte com Git, incluindo PNGs/filmes. Configuração local de Sammy intacta. Caches de importação e quadros brutos contínuos permanecem locais/reconstruíveis; fontes selecionadas, metadados, filmes e pranchas estão versionados. Novas keyposes são um lote posterior, sem aceite herdado.

Checkpoint local `9e49dcc`: parada S7 aceita na sessão de revisão, cobertura de nove entradas, três fontes corporais E e projeções estáticas N preservadas;13 arquivos críticos comparados byte a byte com Git. Paradas e novas picaretas continuam fora do catálogo normal. A proposta S3 passou à prova no controlador, ainda sem aceite ou aumento de cobertura.

Checkpoint local `031f81c`: correções corporais C1/D2 aceitas estaticamente e sonda N04 retida preservadas;13 arquivos críticos comparados byte a byte com Git, configuração local intacta. Os holds E e a inclusão posterior de S3 têm seus próprios registros abaixo; esse checkpoint não os inclui.

Checkpoint local `c705347`: S3/launcher10, holds E estáticos e sonda geométrica01 retida preservados;14 arquivos críticos comparados byte a byte com Git. O lote de seis paradas, C2, nova caminhada e corpos manuais N pertencem à entrega posterior; configuração local de Sammy intacta.

Checkpoint local `38c4614`: as16 paradas E/S da sessão de revisão, C2/Main, holds N e a nova caminhada E estão preservados;15 arquivos críticos foram comparados byte a byte com Git. A implementação seguinte do contrato visual não faz parte desse checkpoint. A configuração local de Sammy permanece intacta.

Última regressão integral concluída: [54 suítes aceitas](evidence/e1_regressions_54_20261021_native_rig/README.md),213 fontes estáveis, campanha18/18 e nenhum erro/aviso nos consoles das suítes. Inclui captura visual por ação e a correção da origem nativa/compensação, com teste independente de precisão. Usa o launcher18; ampliações posteriores da sessão têm sua própria prova. A rodada não aprova os ciclos corporais nem encerra E1. A importação não tinha console exposto pelo runner anterior; o [isolamento de evidências e a nova guarda de avisos](evidence/e1_import_evidence_isolation_20261021/README.md) têm verificação posterior própria.

Checkpoint local `3ab3fe3`: rig nativo, regressão54, holds L/D e sessão24 preservados;20 arquivos críticos comparados byte a byte com os objetos Git. A configuração local de Sammy mantém o hash anterior e não foi incluída nas alterações do projeto. G1 e o estudo oeste posteriores têm gates próprios, sem aceite herdado desse checkpoint.

Checkpoint local `bc9dcf6`: G1 estática/Main, viabilidade nativa, isolamento da importação e estudos S/O preservados;20 arquivos críticos comparados byte a byte, incluindo recursos importados somente dos snapshots. G0 e os pilotos posteriores continuam em revisão própria. Nenhum push, exportação ou alteração da configuração local.

Checkpoint local `9453210`: corpo G0 estático, estudos/revisões O, fontes diagonais, NE3/NE7 e launcher26 preservados;20 arquivos críticos byte a byte com Git, incluindo PNG, filme e recurso nativo arquivado. Também preserva o plano do cabo curto; as fontes corrigidas posteriores têm seu próprio gate. Configuração local intacta, sem push/exportação ou encerramento de E1.

Checkpoint local `321d3ce`: contrato visual, regressão53 e D norte estática preservados;17 arquivos críticos comparados byte a byte com Git. A configuração local de Sammy continua intacta. A prova posterior de D em438 origens foi retida por dez mudanças reais de1px na emenda; a investigação de precisão tem suas próprias fontes e não invalida retroativamente o escopo funcional daquela regressão.

**Retomada autônoma de30/10 — encaixe entre repouso e ações:** a revisão independente da rega [Main02](evidence/e1_watering_e_Main_20261030/independent_Main_review01/review01.json) reteve um salto de1px na amostragem do corpo, embora a mecânica e a identidade da fonte estivessem corretas. A correção candidata usa recorte fixo64×64 sem redesenhar ou redimensionar PNGs, com [normalizador revisado](evidence/e1_canvas_sampling_20261030/independent_normalizer_review01/review01.json). O [Main03 da rega](evidence/e1_watering_e_Main_20261030/source03/handoff03.json) acrescenta seis origens fracionárias e recebeu [aceite independente](evidence/e1_watering_e_Main_20261030/independent_Main_review03/review01.json) com66 comparações corporais idênticas. A enxada [completa preparada01](evidence/e1_hoe_full_family_20261030/independent_candidate_QA01/review01.json) foi substituída pelos sucessores normalizados03/04 e recebeu os novos gates conjuntos/produção descritos no resumo; as provas antigas continuam históricas. A investigação norte mede a ordem real das operações antes de alterar o compositor. E1 continua aberta; nenhuma aceitação parcial libera E2.

</details>

## Regras de produção

1. Resolver primeiro incertezas que podem invalidar outras entregas: versão executada, acesso, comandos, câmera, escala, direção de arte e contratos entre sistemas.
2. Provar o ciclo completo em uma pequena área antes de produzir os sete mapas e 24 moradores em massa.
3. Arte, animação, level design, narrativa, som, interface e programação trabalham sobre a mesma experiência jogável. Cada lote entra no motor antes de liberar o seguinte.
4. Produção avança por critérios observáveis. Quantidade de arquivos, de frames, de testes ou de falas não substitui qualidade.
5. Bugs de perda de progresso, acesso ou ações essenciais interrompem o lote afetado. Trabalhos independentes podem continuar sem integrar sobre uma base quebrada.
6. O pedido atual prioriza desenvolvimento. Exportações e empacotamento ficam em uma etapa futura, depois da qualidade do projeto-fonte e da retomada dessa etapa com Sammy.

O fluxo adotado combina pré-produção, prova de produção em uma fatia vertical, expansão, alpha, beta e preparação de lançamento. É uma adaptação ao projeto, sem importar prazos de outros estúdios. Referências de processo: [ciclo de produção da Unity](https://learn.unity.com/tutorial/the-real-time-production-cycle?uv=2021.3) e [exemplo de cronograma com protótipo, fatias, alpha e beta](https://connect-prd-cdn.unity.com/20191017/1db91452-3c83-492b-a4d3-a7decd26aafd/Production%20%2B%20Marketing%20Schedule.pdf). A engine de Lunavale continua Godot.

## Como ler e atualizar o backlog

**Prioridades:** P0 bloqueia investigação ou uso básico e exige triagem imediata; P1 é obrigatório para estabilizar e provar a experiência; P2 é produção obrigatória na etapa indicada; P3 é escopo condicionado a uma decisão de produto. P2 não significa opcional. A prioridade não permite saltar dependências ou os critérios de passagem de etapa.

**Estados:** Triagem, Planejado, Pronto, Em execução, Em revisão, Concluído, Reaberto e Bloqueado. Só usar Pronto quando o escopo e os insumos estiverem claros e as dependências concluídas. Bloqueado exige registrar motivo, responsável por desbloquear e próxima ação. Reaberto preserva evidências anteriores e registra o novo defeito.

**Conclusão:** todos os critérios do cartão, integração no projeto, revisão de outro responsável, teste pelo caminho normal, evidência rastreável e regressões relevantes aprovadas. Aceitação visual exige movimento no cenário e análise de composição, não apenas atlas. Um relato de falha ainda sem reprodução continua em Triagem; não pode virar Concluído por falta de reprodução.

Cada cartão abaixo tem um dono de integração, dependências e condição de encerramento. O dono não executa tudo sozinho: ele recebe e valida entregas das especialidades. IDs identificam o trabalho; **a ordem de execução vem das dependências e etapas**, não do número do cartão. Épicos devem virar subtarefas pequenas, com sufixos estáveis como BL-023.01, **aqui**, antes de entrar em execução. Não criar listas concorrentes em conversas ou novos relatórios.

BL-001 a BL-003 são investigações: concluir o diagnóstico não equivale a corrigir o defeito. A falha original permanece vinculada às correções e ao reteste da fatia. E0 libera o trabalho de correção quando há reprodução/causa e dono; E1 não passa com comandos ou acesso essencial ainda quebrados.

Ao mudar um cartão, atualizar seu estado e acrescentar na própria seção: data, o que mudou, evidência, verificador e defeitos remanescentes. Preservar IDs; cancelamentos precisam de justificativa e tratamento das dependências. Não usar percentuais de conclusão sem uma base mensurável. Datas e capacidade serão estimadas depois da primeira fatia, medindo retrabalho e velocidade real por lote.

Executar `./tools/check_backlog.ps1` após alterar a fila. O verificador confere metadados, IDs, campos de aceite, referências locais e dependências sem ciclos. Ele não aprova qualidade artística ou viabilidade de um cartão.

## Etapas e critérios para avançar

| Etapa | Finalidade | Cartões | Critério de passagem |
|---|---|---|---|
| E0 Revalidar o protótipo | Identificar o que o jogador realmente executa e reproduzir os bloqueios | BL-001 a BL-006 | Relatos rastreados, cenário de reprodução seguro, escopo e contratos registrados; nenhuma falha essencial sem dono |
| E1 Estabilizar e definir a produção | Ações confiáveis, câmera, direção de arte e pipeline pequeno | BL-007, BL-008, BL-009.01, BL-009.02 e BL-010 a BL-014 | Comandos e acesso essencial funcionando; padrão visual e kit piloto funcionando juntos no motor |
| E2 Provar a experiência | Uma fatia vertical de fazenda, vila e primeira incursão | BL-015 a BL-022.02 | Percurso técnico integrado, retorno seguro, correções da candidata retestadas e evidências registradas |
| E3 Produzir mundo e narrativa | Expandir mapas, elenco, rotinas, diálogos e campanha em lotes | BL-023 a BL-032 | Todo o mundo narrativo acessível e conectado, sem atendentes genéricos substituindo pessoas |
| E4 Completar os sistemas e conteúdo | Dungeons, combate, progressão, vida rural e coleções | BL-033 a BL-047 | Alpha completa: todas as funcionalidades do escopo principal integradas, nenhum trecho essencial substituído por painel provisório |
| E5 Refinar e validar | Diversão, ritmo, acessibilidade, desempenho e resistência | BL-048 a BL-053 | Beta: conteúdo estável, defeitos críticos encerrados e qualidade comprovada por playtests |
| E6 Preparar entrega multiplataforma | Empacotar a versão aprovada e verificar sua operação nos ambientes disponíveis | BL-054 a BL-056 | Windows, Linux no WSL2, Web e Android emulado com sessão registrada. Dados macOS e iOS auditados. Pacotes e documentação correspondem à versão verificada |
| E7 Revisão final e escopo condicionado | Refinar ambiente, interface, interação, narrativa e combate. Observar os playtests e concluir a validação nativa. | BL-057 a BL-079, BL-009.03, BL-009, BL-022.03, BL-022.04, BL-034.01, BL-045.01, BL-048.01, BL-054.01, BL-055.01 e BL-055.02 | Refinamentos integrados e revalidados. Campanha, vida livre, descoberta, fatia, Abismo e economia observados. Parecer artístico registrado e alvos da primeira versão validados. |

Depois de E2, frentes de E3 e E4 podem trabalhar em paralelo quando as dependências de seus cartões permitirem. O critério de alpha exige os dois conjuntos; terminar narrativa não dispensa dungeons, e terminar combate não dispensa moradores e mundo.

Em 23/11/2026, Sammy transferiu o playtest e o parecer artístico da fatia para BL-022.03 e BL-022.04 na E7. Os cartões de expansão continuam dependendo da entrega técnica BL-022. O playtest da incursão BL-019 permanece independente.

Em 24/11/2026, Sammy adiou o playtest de variedade e escolhas do Abismo. A sessão passa para BL-034.01 na E7. BL-044 e BL-047 dependem da implementação validada em BL-034.

Em 24/11/2026, Sammy adiou o playtest dos caminhos econômicos para BL-045.01 na E7. BL-046 e BL-047 dependem da economia integrada e da validação técnica de BL-045.

Em 24/11/2026, Sammy transferiu os testes de Mac, Android físico e iPhone para a E7. Os três cartões dependem do pacote verificado em E6 e continuam obrigatórios para o aceite de distribuição da primeira versão.

Adendo de 21/10/2026 ao gate E1: BL-007.03 (gesto livre), BL-007.04 (aproximação e trajetória real da picareta) e BL-012.03 (revisão mineral) são obrigatórios. A aprovação histórica dos cartões-base não dispensa os requisitos recebidos no playtest; revisar BL-011.04 no comportamento atual antes de avançar E2.

Os cartões de escopo condicionado da E7 seguem as decisões de BL-006. BL-006 registra, ainda em E0, cada item como incluído na versão-alvo, adiado para versão futura ou fora do escopo, com justificativa. Itens incluídos entram nas dependências dos marcos afetados antes da execução; contratos arquiteturais e requisitos de plataforma são definidos em E1. BL-057 a BL-059 detalham ou implementam essa decisão. Por decisão de Sammy em 20/11/2026, o playtest específico de descoberta (BL-009.03) e seu aceite (BL-009) passam para E7. Os marcos de travessia e sinalização em BL-009.01 e BL-009.02 sustentam as dependências técnicas da fatia.

```mermaid
flowchart LR
 E0["E0 Revalidação"] --> E1["E1 Base e direção"]
 E1 --> E2["E2 Fatia vertical"]
 E2 --> E3["E3 Mundo e narrativa"]
 E2 --> E4["E4 Sistemas e dungeons"]
 E3 --> E5["E5 Refinamento e beta"]
 E4 --> E5
 E5 --> E6["E6 Multiplataforma"]
 E6 --> E7["E7 Revisão final e escopo condicionado"]
```

## Relatos que precisam permanecer rastreáveis

| Relato ou risco | Tratamento no backlog | Situação da evidência |
|---|---|---|
| Cenário ruim, assets reaproveitados com ângulos incompatíveis | BL-010, BL-012, BL-015, BL-023, BL-049 | Relato de Sammy; auditoria de capturas identifica mistura de perspectivas e densidades de pixel |
| Ferramentas com animações bugadas e ações incompletas | BL-003, BL-007, BL-011, BL-016, BL-019 | Regras de alvo e contato corrigidas na parcela BL-007.01/02; alcance visual insuficiente confirmado, ainda aberto em BL-011 |
| NPCs parecem estátuas | BL-018, BL-024, BL-025, BL-026 | Código usa destinos únicos por faixa e pausa por proximidade; experiência de ciclo de vida não validada |
| Conversa por menu padrão, sem imersão | BL-017, BL-027, BL-028 | Painel genérico e seleção simples de falas identificados no código |
| Sammy não encontrou as dungeons | BL-001, BL-002, BL-009, BL-019, BL-033 | Esclarecimento do jogador confirma falta de descoberta; não confirma softlock. Portais automáticos e orientação integrados; reconhecimento humano sem ajuda ainda pendente |
| Testes verdes tratados como produto pronto | BL-004, BL-022, BL-048.01, BL-053 | Relatório anterior comprova uma rota automatizada; não comprova clareza, diversão ou aprovação artística |
| Expansão gera retrabalho e assets desconexos | BL-005, BL-010, BL-012, BL-014 | Corrigir com contratos, amostra integrada, lotes pequenos e revisão de outra especialidade |
| Ferramenta não executa gesto sem minério/alvo reconhecido | BL-007.03, BL-011.02/04, BL-016, BL-019 | Pedido de 21/10: separar início do gesto de elegibilidade do efeito; regra obrigatória em E1 para todas as ferramentas |
| Encostar no minério deixa a picareta perto demais para acertar | BL-007.04, BL-011.02/04, BL-012.03 | Reprodução por caminhada normal: HP3→3 junto à base; contato anterior exigia recuar17,14px. Contrato de trajetória e usabilidade aberto antes de produzir mais poses dependentes |
| Inimigos só caminham e combate é ruim | BL-019, BL-038, BL-048.01 | Primeiro encontro precisa provar antecipação/ataque/recuperação/reação/morte em E2; elenco completo e guardiões em E4 |
| Minérios feios, sem fragilização/quebra e sem itens no chão | BL-012.03, BL-019, BL-019.01, BL-033, BL-034 | Padrão mineral reavaliado em E1; desgaste/quebra e ciclo de loot completos na fatia E2, depois expansão |
| Arte da mina ruim | BL-019, BL-022, BL-033, BL-034, BL-049 | Primeiro piso com qualidade de produção em E2; biomas/pisos e procedural em E4; E5 refina um padrão já aprovado |

### Achados da auditoria de 20 de outubro

Primeiro houve leitura de código/documentação e inspeção de capturas históricas. Depois, três frentes executaram a investigação e as correções abaixo. Não houve nova campanha humana nem reconstrução exata da sessão original de Sammy. A tabela preserva os achados anteriores às correções; o estado corrente está nos cartões e nas evidências do lote.

| Achado confirmado na base | Referência | Consequência para o plano |
|---|---|---|
| Mina normal exige `talk_rony`; perto da entrada, ainda requer interação e botão de confirmação | [main.gd](../scripts/main.gd), função `show_mine_entry`, e [world.gd](../scripts/world.gd), marcador `mine` | BL-002 investiga a falha; BL-009 uniformiza orientação/travessia; BL-019 retesta acesso e retorno |
| O bot de campanha escreve a posição do herói por `world.move_actor` a 157 px/s e emite `Button.pressed`; o controlador normal tem outras velocidades/restrições | [test_campaign.gd](../tests/test_campaign.gd), `_walk`/`_click`; [main.gd](../scripts/main.gd), movimento e ferramentas | Preservar o teste lógico, mas criar prova com entrada normal, sem escrita de posição ou chamada direta da transição |
| Fora do canteiro fixo, sementes/regador podem cair na busca de recursos; a resposta de ação agrícola nem sempre distingue rejeição de sucesso | [main.gd](../scripts/main.gd), `use_tool`, `collect_resource` e contato agrícola | BL-003 especifica ferramenta × alvo × estado; BL-007 impede efeitos/sons incompatíveis com a ferramenta escolhida |
| NPC tem um destino por fase, para ao chegar e é congelado a 65 px do herói mesmo sem conversa; o desenho seleciona apenas walk/idle | [npc_routine.gd](../scripts/npc_routine.gd), planos; [main.gd](../scripts/main.gd), `update_npcs` e desenho dos moradores | Navegação não basta; BL-018 precisa de tarefas, objetos, interrupção intencional e retomada |
| Abrir a ficha registra `Game.talk`; as falas comuns são escolhidas por dia e capítulo, sem contexto de atividade | [main.gd](../scripts/main.gd), `show_npc`; [game_state.gd](../scripts/game_state.gd), `talk` | BL-017/027 registram o evento no momento narrativo correto, com seleção contextual |
| Capturas históricas mostram oficina diagonal ao lado de casas quase frontais e galinheiro com pixel mais grosso que casa/árvores | [praça](../test-results/outdoors/town.png), [fazenda](../test-results/outdoors/farm.png), capturas de 27/09 | Evidência visual de incompatibilidade, não prova de uma execução nova; BL-010 classifica/rejeita a família e BL-012/015 reconstrói a amostra |
| Corrida e dash modernos apontam para os mesmos frames; o rig de ferramentas usa rotação/escala de um sprite por variante | `assets/art/motion_v4/PROVENANCE.md`, [equipment_visuals.gd](../scripts/equipment_visuals.gd) e desenho em [main.gd](../scripts/main.gd) | BL-011 exige gesto de dash próprio e ações semânticas; isso ainda não confirma a causa do bug específico de ferramenta |
| A versão do gerador não integra o save; piso é reconstruído, e estados parciais de dano não ficam preservados | [dungeon_generator.gd](../scripts/dungeon_generator.gd), [game_state.gd](../scripts/game_state.gd) e reconstrução em [main.gd](../scripts/main.gd) | BL-008/034 definem o contrato de expedição antes de expandir conteúdo |

Artefatos antigos de exportação podem coexistir com o fonte atual e têm referência de versão 0.1 no preset. **Qual caminho Sammy executou ainda não foi registrado.** Divergência entre artefato e fonte é hipótese a verificar em BL-001, sem atribuir a ela o bloqueio relatado.

O esclarecimento de Sammy foi: “Eu nem achei as dungeons no jogo”. Portanto, BL-002 trata falta de leitura e orientação da entrada. O teste anterior à correção também registrou que caminhar na entrada não dava orientação nem atravessava após Rony; a interação antiga por E/menu não foi demonstrada impossível. A versão atual acrescenta caverna, trilhos, nome, placas e condição de abertura visíveis, além da travessia por movimento. O teste automático conhece o destino: ele valida a passagem, não a descoberta humana.

## Coordenação dos agentes

| Frente | Entrega para a seguinte | Verificação obrigatória |
|---|---|---|
| Direção e produção | Objetivo do lote, cartões, referências e limites | Escopo contribui para o ciclo e não contorna um bloqueio |
| Narrativa e design | Contexto, objetivos, falas, eventos, horários e requisitos espaciais | Personagem, missão e região têm função na história |
| Arte e animação | Kit e clipes com pivôs, contatos, metadados e origem | Câmera, escala, paleta e movimento combinam com a cena-alvo |
| Level design e mundo | Layout, caminhos, entradas, interiores e volumes de contato | Fluxo legível, escala funcional, passagem por arcos/atrás de casas e árvores |
| Engenharia e gameplay | Regras, estados, persistência, comandos e integração | Visual corresponde ao efeito, transações consistentes e recuperação segura |
| QA e experiência | Reprodução, sessão normal, vídeo, defeitos e regressões | Verifica o que o jogador consegue fazer sem auxílio interno |

Com quatro agentes simultâneos, usar **um coordenador/integrador e até três frentes**. Na base: engenharia, arte e QA; na fatia: mundo, narrativa/NPC e QA, com integração central. Alternar frentes conforme o caminho crítico. Não manter agentes produzindo lotes que dependem de decisões abertas.

Antes de delegar, registrar os IDs, arquivos sob responsabilidade, interfaces, insumos e teste esperado. Um arquivo compartilhado tem um único editor por lote. Entregas seguem contrato comum; mudanças de contrato voltam ao coordenador antes de afetar outra frente. A integração acontece em pequenos incrementos; nenhum agente declara uma etapa concluída sozinho.

O handoff de arte inclui ID, câmera, tamanho lógico, densidade, paleta, pivô nos pés, área de contato, ponto de empunhadura, oclusão, frames/FPS/direções, fonte e custo de geração. O handoff narrativo inclui pré-condições, prioridade da fala, local, efeito e interrupção. O handoff técnico inclui API/eventos, persistência e erros recuperáveis. QA recebe tudo isso junto com um percurso normal de reprodução.

## Primeira sequência de execução

1. Iniciar BL-001 e rastrear BL-002 e BL-003 na mesma versão identificada.
2. Em paralelo, preparar BL-004, BL-005 e BL-006 com os achados dos três agentes.
3. Tratar as causas confirmadas em BL-007, BL-009.01 e BL-009.02; elaborar BL-010 antes de gerar novos lotes. Usar blockout quando a arte ainda estiver em revisão.
4. Integrar o kit piloto, as ferramentas e a pequena rota; avançar E2 somente quando a base responder corretamente.
5. Encerrar a validação técnica de BL-022 e ampliar mundo e conteúdo conforme o grafo de dependências. Registrar o playtest da fatia e o parecer artístico em BL-022.03 e BL-022.04 na E7.

Essa sequência continua vigente. As parcelas de correção liberadas nesta execução dependem de diagnósticos e contratos específicos concluídos; os épicos completos continuam abertos. Desdobrar dependências evita que a sessão histórica ainda desconhecida impeça corrigir uma falha já reproduzida no fonte, sem dispensar os critérios de E0/E1.

## E0 Revalidação do protótipo

### BL-001 Identificar a versão e reproduzir a sessão do jogador

Etapa: E0 | Prioridade: P0 | Estado: Concluído | Responsável: QA e engenharia

Depende de: nenhum.

Entrega: identificar executável/projeto, forma de abertura, versão do motor, origem do save e sequência do playtest. Reproduzir tanto uma partida nova quanto uma retomada em cópias isoladas. Não atribuir o problema a uma versão antiga sem evidência.

Concluído quando: uma sessão normal desde o título está registrada com versão identificável; os cinco relatos de Sammy têm passos, resultado esperado/observado e vínculo com cartões; saves pessoais estão preservados. Divergências entre F5, play.ps1 e artefatos distribuídos estão explicadas ou registradas como bloqueio.

Registro 20/10/2026, diagnóstico encerrado: [matriz dos cinco relatos](evidence/2026-10-20_e0_reproduction_matrix.md) registra fonte/motor, Novo/Continuar, passos, observações e donos. Verificadores: QA e coordenação. O contexto histórico é desconhecido e limita apenas a reconstrução daquela sessão; não foi usado para negar relatos ou inferir executável antigo. A descoberta foi esclarecida por Sammy. Os defeitos de experiência permanecem nos cartões de correção/produção e exigem seus próprios aceites.

### BL-001.01 Identificar o fonte e preparar uma sessão controlada

Etapa: E0 | Prioridade: P0 | Estado: Concluído | Responsável: QA e coordenação

Depende de: nenhum.

Entrega: versão, motor, hashes e origem do lançamento controlado, título → novo jogo e título → continuar em slot exclusivo.

Concluído quando: o percurso usa eventos de entrada, registra origem/fixtures/limites e não acessa saves pessoais.

Registro 20/10/2026: Godot 4.7.2; fonte identificado no título como 0.6.1-e0. [Baseline](evidence/2026-10-20_e0_baseline.json) e [percurso de entrada](evidence/2026-10-20_dungeon_input.md). Verificador: QA; revisão da integração pelo coordenador. Não identifica qual executável/save Sammy usou no playtest original.

### BL-001.02 Rastrear a sessão histórica e os demais relatos

Etapa: E0 | Prioridade: P1 | Estado: Concluído | Responsável: QA e produto

Depende de: BL-001.01.

Entrega: preservar a distinção entre relatos de experiência, reprodução controlada e sessão original; obter caminho/save quando houver evidência e completar a reprodução dos relatos de NPC, diálogo e cenário.

Concluído quando: contexto original identificado ou sua ausência explicitamente tratada no diagnóstico de cada relato; nenhum defeito é encerrado por falta de informação.

Registro 20/10/2026, triagem encerrada: os cinco relatos têm reprodução controlada, resultado esperado/observado e responsáveis na [matriz E0](evidence/2026-10-20_e0_reproduction_matrix.md). Caminho/save histórico permanecem desconhecidos e estão explicitamente separados das observações novas. Próxima ação de experiência é descoberta em BL-009.03/019, composição em BL-010/015 e moradores/diálogo em BL-017/018. Verificador: coordenação; nenhum relato encerrado por ausência de contexto.

### BL-002 Diagnosticar o bloqueio de acesso à primeira dungeon

Etapa: E0 | Prioridade: P0 | Estado: Concluído | Responsável: Gameplay

Depende de: BL-001.01.

Entrega: investigar caminho físico, percepção da entrada, seleção de interação, estado de missão, foco dos menus e transição para a Mina da Aurora. Distinguir bloqueio de código, bloqueio narrativo e falta de orientação.

Concluído quando: o diagnóstico distingue falha de acesso, orientação e condição narrativa no fonte identificado; uma causa de falha de descoberta é observável e concorda com o esclarecimento do jogador. Não é necessário inferir o executável histórico para diagnosticar ausência de orientação. A correção fica em BL-007/009; o relato de experiência só é encerrado após o percurso normal de BL-019, em partida nova e save compatível.

Registro 20/10/2026: diagnóstico concluído, não aceitação do relato. A entrada anterior era um arco genérico, com E/menu obrigatório e sem orientação ao caminhar. O [antes/depois com entrada real](evidence/2026-10-20_dungeon_input.md) separa esses defeitos da permissão narrativa `talk_rony`. Verificadores: QA e coordenador. BL-009.03/019 seguem abertos para descoberta humana e versão artística final.

### BL-003 Reproduzir falhas de ações e ferramentas

Etapa: E0 | Prioridade: P0 | Estado: Concluído | Responsável: Engenharia e animação

Depende de: BL-001.01.

Entrega: matriz de enxada, sementes, regador, picareta, espada, vara e rede; movimento/idle/corrida/dash, oito direções, mouse/teclado/controle, troca rápida, pausa e transição de mapa. Registrar o defeito exato antes de escolher uma técnica de correção.

Concluído quando: cada ação tem resultado observável e reprodução; bugs de sprite, empunhadura, alvo, timing, input e efeito estão separados; falhas essenciais seguem para BL-007 e falhas visuais para BL-011, com vídeos curtos e contexto.

Registro 20/10/2026, diagnóstico concluído: [auditoria em movimento](evidence/2026-10-20_e0_motion_audit.md) e [índice verificado](evidence/e0_motion_audit_index.json) cobrem oito direções, 30/60/144 atualizações, trocas, pausa, teclado/mouse e eventos de controle sintéticos. Verificadores: animação e coordenação, com quadros contínuos, medições e fontes. Dash/corrida compartilhados, gesto de rega reutilizado, contato agrícola e timing da rede têm causas/donos em BL-007/011. O controle físico não estava disponível; esse limite é registrado, não uma certificação de dispositivo. A auditoria conclui diagnóstico, não aprovação das animações.

### BL-003.01 Isolar as falhas confirmadas das ferramentas

Etapa: E0 | Prioridade: P0 | Estado: Concluído | Responsável: Engenharia, animação e QA

Depende de: BL-001.01.

Entrega: reprodução de ferramenta × alvo × estado, timing de contato, cancelamento e separação do defeito visual.

Concluído quando: cada falha confirmada tem caso anterior, regra esperada, correção atribuída e teste de regressão independente.

Registro 20/10/2026: semente/regador alcançavam a coleta de recursos, ferramentas incompatíveis colhiam e contatos recusados podiam receber feedback de sucesso. Corrigidos em BL-007.01/02. No golpe para baixo, a mão fica a cerca de 41 px do alvo, mas o desenho alcança cerca de 28–29 px: defeito de pose/empunhadura permanece BL-011. [Matriz e handoff](evidence/2026-10-20_tools_and_handoff.md). Verificadores: engenharia, animação e QA; capturas revistas pelo coordenador.

### BL-003.02 Completar a auditoria audiovisual e de dispositivos

Etapa: E0 | Prioridade: P1 | Estado: Concluído | Responsável: QA e animação

Depende de: BL-003.01.

Entrega: vídeos contínuos com oito direções, andar para baixo, corrida, dash, trocas, mouse/teclado e controle físico; classificar defeitos restantes com contexto.

Concluído quando: a matriz completa do épico foi revista em movimento e os dispositivos efetivamente testados estão identificados; ausência de hardware permanece explícita.

Registro 20/10/2026: [quatro vídeos e pranchas indexadas](evidence/2026-10-20_e0_motion_audit.md); headless 174 verificações por taxa, GPU 30/144 Hz 174 cada. Primeira tentativa GPU60 tem duas falhas do cursor do harness, preservadas, e suplemento corrigido 30/30; não contar tentativa falha como PASS. Fontes de gameplay idênticas aos 24 testes anteriores. Nenhum controle físico conectado, vídeos silenciosos e sem medição de desempenho; a revisão sonora/física e aprovação humana permanecem nos seus cartões. Verificador: coordenação após revisão de evidência e causa do harness.

### BL-004 Tornar as evidências de qualidade rastreáveis

Etapa: E0 | Prioridade: P1 | Estado: Concluído | Responsável: QA

Depende de: BL-001.01.

Entrega: distinguir teste unitário, teste integrado com fixture, percurso automatizado, sessão humana e avaliação artística. Registrar versão, entrada usada, save isolado, instruções recebidas e limitações.

Concluído quando: nenhum relatório usa contagem de testes para encerrar um defeito de experiência; o acesso da dungeon é verificado pelo caminho normal; um conjunto pequeno de evidências de marco é preservado no versionamento, sem depender apenas de test-results/ e logs ignorados. Roteiros e arquivos gerados têm vínculo com o cartão.

Registro 20/10/2026: parcela local concluída em BL-004.01. Arquivos duráveis estão em docs/evidence, fora de test-results, mas o projeto continua sem arquivos rastreados no Git; evidência selecionada ainda precisa entrar no versionamento. Não há commit/publicação implícitos.

Registro 20/10/2026, versionamento concluído: fontes, documentos, seleção de JSONs, PNGs e vídeos preservados no commit local `2df87f74e33aae9b64f7de6d0de68a17c4e5df0a`, branch `codex/e0-e1-foundation`; sem push/publicação. 45 arquivos críticos comparados byte a byte com objetos Git, inclusive vídeos; [gate E0](evidence/2026-10-20_e0_gate.json). Os ZIPs anteriores continuam recuperáveis. A evidência não depende apenas de logs ignorados.

### BL-004.01 Preservar evidências locais do lote de acesso e ferramentas

Etapa: E0 | Prioridade: P1 | Estado: Concluído | Responsável: QA

Depende de: BL-001.01, BL-003.01, BL-002.

Entrega: baseline, comparação antes/depois, percurso de entrada, matriz de ferramentas e capturas nativas com fixtures/limites.

Concluído quando: evidências selecionadas sobrevivem aos logs temporários; lógica, input automatizado e revisão visual não são apresentados como sessão humana.

Registro 20/10/2026: [percurso](evidence/2026-10-20_dungeon_input.md), [handoff](evidence/2026-10-20_tools_and_handoff.md), [capturas/fixtures](evidence/e0_review.json) e [24 suítes finais sem erros/avisos](evidence/2026-10-20_regressions.json). Verificadores: agentes QA/mundo e coordenador; ainda sem vídeo ou aprovação humana. O runner passou a rejeitar avisos; encerramento das cenas aguarda liberação dos recursos para eliminar leaks intermitentes de teste.

### BL-005 Estabelecer baseline e contratos de integração

Etapa: E0 | Prioridade: P1 | Estado: Concluído | Responsável: Coordenação e engenharia

Depende de: BL-001.01.

Entrega: baseline recuperável do projeto, autoria por arquivo, contratos de entidade/ação/diálogo/mapa/asset e limite de trabalho simultâneo. Há arquivos ainda sem rastreamento no Git; tratar isso como risco de recuperação, sem criar push ou publicação automática.

Concluído quando: é possível recuperar um marco local, integrar uma entrega e desfazê-la sem perder trabalho alheio; cada frente sabe quais dados fornece e recebe; main.gd não recebe edições concorrentes. Nenhuma mudança de API chega como surpresa à integração.

Registro 20/10/2026, contratos integrados: BL-005.01/02/03 concluídos; [contratos globais 1.0](22_escopo_e_contratos.md) definem campos, APIs/adaptadores, erros, cancelamentos, persistência, arte e responsáveis. Revisores: coordenação e QA independente. Recuperação por ZIP/CRC e propriedade exclusiva de arquivos foram verificadas; a seleção de fonte/evidências segue para o marco Git local de BL-004, sem push/publicação. Contratos E2 são especificação, não implementação de NPC/diálogo.

### BL-005.01 Preservar um marco local recuperável

Etapa: E0 | Prioridade: P1 | Estado: Concluído | Responsável: Coordenação

Depende de: BL-001.01.

Entrega: cópia anterior às mudanças de runtime, fontes de recuperação e assets inalterados, com integridade e instrução de restauração em pasta separada.

Concluído quando: arquivos compactados são legíveis/verificados, têm hashes registrados e podem reconstruir o marco sem tocar saves ou sobrescrever a cópia em trabalho.

Registro 20/10/2026: snapshots em .local-checkpoints; [integridade e recuperação](evidence/2026-10-20_recovery.md). Verificadores: coordenador por leitura completa dos arquivos ZIP e agente de mundo por hashes/referências dos arquivos recuperáveis. É recuperação local, sem redundância externa ou histórico Git.

### BL-005.02 Estabelecer contratos e propriedade do lote E0

Etapa: E0 | Prioridade: P1 | Estado: Concluído | Responsável: Coordenação e engenharia

Depende de: BL-001.01, BL-003.01, BL-002.

Entrega: contrato puro de elegibilidade da ferramenta, transação no contato, portal/permissão/latch, persistência preservada e um editor por arquivo.

Concluído quando: programação, animação e QA integram APIs documentadas, revisam o resultado alheio e não editam runtime concorrentemente.

Registro 20/10/2026: runtime integrado pelo coordenador; política por animação/engenharia; input por QA e mundo. [Contrato e limites](evidence/2026-10-20_tools_and_handoff.md). Sem novos IDs persistentes de itens/NPCs ou schema de save; IDs locais de portais foram adicionados. A caverna usa desenho provisório no motor, sem novo lote de assets. Verificador: coordenador e revisão independente QA/mundo.

### BL-005.03 Completar os contratos para a produção da fatia

Etapa: E0 | Prioridade: P1 | Estado: Concluído | Responsável: Coordenação e especialidades

Depende de: BL-005.02, BL-006.

Entrega: contratos de entidade/NPC, diálogo contextual, atividade/agenda, evento narrativo e handoff visual ligados ao escopo; registrar evolução/migração.

Concluído quando: cada frente da fatia recebe campos, eventos, erros e responsabilidades claros antes de produzir lotes. Não equivale a concluir arte/câmera de E1.

Registro 20/10/2026: [documento 22, seções 6–8](22_escopo_e_contratos.md), oito famílias de contratos, 18 marcos e 65 verificações documentais. Autoria de design/narrativa; revisão independente QA; aceite da coordenação. Entidade, atividade/viagem, diálogo causal, evento, portal, persistência e handoff visual têm campos/resultado/erro/recuperação e adaptadores. A evolução v4 prevista para E1 preserva leitura v1/v2/v3 e separa incompatibilidade do gerador de save futuro. Não obriga uma reescrita abstrata do controlador nem afirma que os novos sistemas foram implementados.

### BL-006 Fixar o escopo de produto e o percurso narrativo

Etapa: E0 | Prioridade: P1 | Estado: Concluído | Responsável: Design e narrativa

Depende de: BL-001.01.

Entrega: contrato do jogo solo, pilares de experiência, mapa de progressão e promessas de lançamento. Vincular cada sistema à história, preservar computador da infância, Rony, Clóvis, Lume e a Raiz-Mãe. Definir também o contrato inicial dos padrões de combate/arenas com BL-019. Registrar metas de sessão como hipóteses de playtest.

Concluído quando: o ciclo cuidado → vínculo → exploração → retorno tem objetivos e exemplos jogáveis; os 18 marcos têm requisitos e rotas de recuperação; romance/co-op/consoles estão classificados como incluídos, adiados ou fora do escopo, com justificativa, sem apagar a origem do pedido ou anunciar implementação. Se co-op entrar na entrega, autoridade, identidade e relógio entram nos contratos da base e BL-057 passa a ser requisito da alpha. Os alvos desktop/Web/mobile e eventuais consoles estão definidos com seus requisitos externos; não adiar decisão arquitetural de rede ou plataforma até o fim do jogo solo.

Registro 20/10/2026, fechamento de escopo: [contrato e 18 marcos](22_escopo_e_contratos.md), seções 1–5, e [rastro de fontes/predicados](evidence/2026-10-20_e0_story_trace.json). Verificador: coordenação, confrontando história, código e campanha automatizada existente. Decisão operacional revisável: versão inicial solo desktop Windows/Linux/macOS + Web; mobile, co-op, romance e consoles em versões futuras condicionadas, preservando a origem e sem atribuir aprovação expressa ao usuário. As perguntas opcionais ainda não tiveram resposta. Esses alvos são requisitos futuros, não plataformas certificadas. Metas de duração são hipóteses; desvios de encenação de Rony/Clóvis/santuários/Núcleo permanecem na produção da fatia e campanha.

Adendo 20/10/2026, após resposta de Sammy: solo primeiro; cooperativo e romance em expansão. **Desktop, Web, Android e iOS obrigatórios na primeira versão.** Substitui a hipótese mobile anterior sem alterar a evidência histórica de E0. [Contrato 1.1](22_escopo_e_contratos.md) inclui toque, área segura e suspensão na base/fatia; BL-013.01 cria o insumo de tela/entrada, BL-008 protege persistência e BL-022/050/051/055 comprovam o percurso e os aparelhos antes da entrega. Exportações continuam em E6.

Adendo 24/11/2026. A decisão de plataforma permanece. BL-054.01, BL-055.01 e BL-055.02 passam a registrar as provas nativas em Mac, Android físico e iPhone na E7. O pacote da E6 é a base para esses testes.

## E1 Base funcional e direção de produção

Fechamento em 20/11/2026 com 28 de 28 cartões concluídos. As evidências de funcionamento das ações, acesso à mina, direção visual e pipeline estão no [registro de fechamento](evidence/e1_closure_20261030/critical_path02.md). O playtest específico de descoberta foi transferido para a E7.

### BL-007 Corrigir o contrato entre entrada ação e efeito

Etapa: E1 | Prioridade: P0 | Estado: Concluído | Responsável: Engenharia

Depende de: BL-003, BL-005.

Entrega: estabilizar estados de movimento, corrida, dash, uso de ferramenta, ataque, mira e interação. Extrair responsabilidades do controlador apenas onde isso melhora propriedade e teste; preservar sistemas funcionais durante a mudança.

Concluído quando: comandos não se perdem nem duplicam efeitos; contato acontece no frame correto; trocar equipamento não muda o corpo da animação; ferramenta errada/alvo inválido não consomem nem concedem recursos ou som de sucesso. Cancelamentos, pausa, menus e mudança de mapa deixam o jogador controlável. Repetir a matriz de BL-003 e incluir regressões dos defeitos encontrados.

Registro 20/10/2026: correções específicas concluídas nas parcelas abaixo, liberadas pelos respectivos diagnósticos/contratos. O épico aguarda a matriz completa de BL-003 e os contratos de BL-005; não libera sozinho direção artística nem expansão.

Registro 20/10/2026, contrato funcional encerrado: ActionDefinitions fixa sete famílias, durações, contato, cancelamentos e snapshot; recurso é reencontrado por ID no contato, sem guardar referência mutável. Rede captura em 0,16 s, cobra somente sucesso e cancela no mapa/título; slot, direção e tier não alteram ação ativa. [Evidência de ações](evidence/2026-10-20_e1_action_contracts.json) e [rede](evidence/2026-10-20_e1_net_contact.json): 4.141 verificações puras, 789 de rede em 30/60/144 Hz, 931 de movimento, 202 de entrada e 400 de integração, sem falhas. Verificador independente: animação, com revisão/integração da coordenação. Não encerra os defeitos de gesto/encaixe em BL-011 nem capacidade/persistência em BL-008. Libera BL-008; câmera e produção artística ainda aguardam BL-010.

### BL-007.01 Corrigir elegibilidade de ferramentas e resposta da ação

Etapa: E1 | Prioridade: P0 | Estado: Concluído | Responsável: Engenharia

Depende de: BL-003.01, BL-005.02.

Entrega: política única para agricultura/recursos e resultado explícito de sucesso/recusa; picareta para minério, E para coleta manual/colheita, sem fallback entre ações incompatíveis.

Concluído quando: alvo/ferramenta incorretos não mudam energia, inventário ou terreno e não dão som de sucesso; fixtures de recusa e sucesso passam pela entrada do jogo.

Registro 20/10/2026: ToolActionRules + farm_action_result integrados; [matriz independente](evidence/2026-10-20_tools_and_handoff.md). Verificadores: engenharia/animação, QA/mundo e coordenador. Encaixe da imagem da ferramenta permanece BL-011.

### BL-007.02 Tornar o contato único e cancelável

Etapa: E1 | Prioridade: P0 | Estado: Concluído | Responsável: Engenharia e QA

Depende de: BL-007.01.

Entrega: alvo/direção/tier congelados por ação, revalidação no contato, cobrança de mineração somente no contato; pausa, menu e mudança de mapa não aplicam efeito atrasado.

Concluído quando: repetição não duplica dano/custo, cancelamento não cobra ação inexistente e a matriz de teclado/mouse comprova as situações de borda.

Registro 20/10/2026: contato/cancelamento verificados em tests/test_tools_input_flow.gd e test_integration.gd. Verificador: QA/mundo, revisão do coordenador. Capacidade extrema de inventário ainda é dívida BL-008/045; não foi apresentada como resolvida.

### BL-007.03 Permitir gestos livres e resolver efeitos pelo contato

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Gameplay e QA

Depende de: BL-007, BL-013.

Entrega: separar início da ação de existência/elegibilidade do alvo em todas as ferramentas. Durante a jogabilidade, o comando inicia o gesto no vazio ou diante de alvo incompatível, respeitando estados/cooldowns da família. Capturar origem, direção, família e tier; resolver entidades/superfícies compatíveis somente pelo alcance/volume físico no marco de contato. Minério próximo ou selecionado não é pré-condição para levantar a picareta; não autoapontar nem esticar a ferramenta para encontrá-lo. Preservar as sessões próprias da vara e as regras reais de plantio/rega/rede.

Concluído quando: teclado/mouse/controle/toque usam a mesma regra; cada família tem casos no vazio, alvo incompatível, alvo dentro/fora do alcance e bloqueio físico. Vazio mostra o gesto sem prêmio, dano, XP, crédito de missão ou som de impacto falso; custos/cooldowns de cada família permanecem explícitos. Contato é único, com seleção determinística dentro do volume e nenhum efeito por mera proximidade. Troca de slot/tier/direção, pausa e mapa não reescrevem ou duplicam o gesto. Fonte, prova visual e revisão de QA atualizam as expectativas antigas que recusavam o início por falta de alvo.

Registro 21/10/2026: requisito de produto recebido após a entrada de Sammy na mina. Os aceites anteriores de BL-007/01/02 preservam seu escopo histórico de elegibilidade e atomicidade; não comprovam liberdade de gesto. Este cartão adicional é obrigatório para a saída de E1 e para os pilotos finais de BL-011, sem invalidar por si só medições artísticas de fontes congeladas.

Aceite 21/10/2026: coordenação conferiu o [parecer independente](evidence/e1_free_tool_20261021/README.md), os indicadores em1× e os limites das tomadas. 4.700 verificações de definições, 202 de input, 626 de contato, 358 de uso livre, 3.200 gráficas e 597 no reteste dos indicadores passaram. A intenção capturada governa contato e apresentação; semeadura é temporizada e a vara em terra encerra um lançamento vazio. Troca de direção por input foi resistida durante o gesto; não se afirma que a filmagem alterou o facing. Não aprova a arte legada, a família completa de animações ou drops no chão; estes mantêm seus gates próprios. Liberou BL-011.02 nesse escopo; o defeito posterior de aproximação está em BL-007.04.

### BL-007.04 Tornar o golpe de mineração utilizável junto à base

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Gameplay, animação e QA

Depende de: BL-007.03, BL-013, BL-007.05.

Entrega: provar que uma aproximação normal à pedra permite atingir a célula mostrada pelo indicador. Preservar gesto livre, origem/direção/tier capturados, equipamento rígido, LOS/barreiras e efeito único; a célula lógica inteira autoriza o efeito, sem exigir cruzamento exato da ponta com uma face pequena. Corpo/pegadas/impacto devem comunicar essa intenção, sem reposicionar ator ou procurar outro alvo. O contrato de 25_grade_e_interacao.md substitui a seleção física anterior.

Concluído quando: caminhada por input até o footprint, diferentes frações da posição, oito direções e quatro materiais mantêm o tile mostrado como alvo do único contato. Célula fora do alcance lógico, parede/quina/água e alvo incompatível não recebem efeito; recursos introduzidos/removidos/movidos, pausa, mapa, baixa energia e capacidade não duplicam nem adiam prêmios. 30/60/144 atualizações e delta atravessando o evento mantêm resultados. Revisão independente aceita funcionalidade e leitura do indicador antes de liberar a autoria dependente; peso, pegadas, fluidez e famílias completas continuam em BL-011.02/04. As provas antigas abaixo permanecem vinculadas ao contrato físico anterior e não certificam a regra nova.

Histórico da retomada após BL-007.05: a seleção por tile e o indicador receberam aceite funcional independente. Este cartão permaneceu aberto para ampliar a prova de aproximação por caminhada até encostar no footprint, nas oito direções/quatro materiais. As arenas fracionárias e o caso de pressão frontal já passaram; não reclassificar essa combinação como aceite completo da experiência.

Mudança de contrato21/10/2026: grade adjacente em oito direções, Q25 somente apresentação, ocupação1×1/2×2 e colisão mineral de chão pelo footprint completo. Novas implementações e testes estão em BL-007.05. Não ampliar cabeçote invisível nem continuar produzindo poses para satisfazer a face física que deixou de governar o dano.

Registro21/10/2026: [aproximação natural observada](evidence/e1_copper03b_natural_approach_20261021/README.md) parou o ator em(799,938;705,050), olhando para cima; gesto executado, HP3→3 e energia100→100. Q25 fixo colocou a cabeça13,16px além da face; o contato anterior usava origem17,14px mais distante. As48 suítes verdes anteriores preservam seu escopo, mas não cobriam essa abordagem. Coordenação bloqueou novas gerações dependentes, solicitou pareceres de animação/QA e mantém os perfis minerais em revisão. Não aumentar volume invisível, reduzir base artificialmente ou aprovar usabilidade com origens calculadas para obter acerto.

Investigação21/10/2026: [animação](../assets/art/action_v5/pickaxe_east/trajectory_feasibility/README.md) e [QA](evidence/e1_copper03b_natural_approach_20261021/solution_review.md) recomendam investigar descida perto→longe e recuperação inerte. Primitiva de retângulo contínuo por triângulos recebeu [reteste independente favorável](evidence/e1_copper03b_natural_approach_20261021/sweep_primitive_review/SAT04_RETEST.md):61 verificações, incluindo tangência no fim, faixa rasa e partições temporais. A regra candidata aceita contato de fronteiras dos mesmos volumes fechados, sem aumentar a cabeça; baseline Q25 continua intacta. Hipótese E usa ponta(16,-13)/150°→(25,-12)/100°, pausa na fase realmente atingida e extração pelo prefixo percorrido.133 verificações headless do gancho opt-in passaram com caminhada até a base, alcance/LOS, snapshot, capacidade, pausa/mapa e dt0,5. Guia gráfica e revisão integrada em andamento; corpo, outras vistas, quatro materiais e ativação normal continuam pendentes. Tentativas numéricas/fixture incorretos estão preservadas, sem alegar que passaram.

Complemento de 21/10/2026: o [piloto restrito E](evidence/e1_mining_stroke_candidate_20261021/README.md) alcançou 170 verificações headless e 1.124 gráficas, com 324 quadros e 17 fontes congeladas. A revisão descobriu e corrigiu previsão confundida com impacto e [LOS parcial dependente do update](evidence/e1_mining_stroke_partial_los_20261021/refined03/README.md); o caso agora coincide exatamente em 30/60/144 Hz e dt0,5. Visibilidade usa malha autoral fixa de até 0,25 pixel, com essa aproximação explícita. Regressões focadas do caminho normal: uso livre358, contato626 e movimento958 passaram; não se apresenta a rodada histórica48 como reteste integral desta fonte. A guia sobreposta usa corpo neutro só como escala. Revisão gráfica independente em andamento; não há publicação da hipótese E ou desbloqueio das outras vistas.

Revisão seguinte de 21/10/2026: a guia anterior acertava de perto, mas quase não se movia antes/depois do contato. A hipótese02 acrescenta preparação inerte e retirada até a pose inicial, mantendo ponta, ferramenta e contato no mesmo percurso. O [parecer independente de pilot05](evidence/e1_mining_stroke_candidate_20261021/pilot05/independent_temporal_review.md) é favorável à guia temporal: 170 verificações headless, 1.124 gráficas, 324 quadros e 17 fontes congeladas. A janela ativa é 0,084–0,210 s; o caso de LOS parcial desta revisão toca em 0,14025 s nas três taxas e na consulta inteira. Não comparar esse tempo com a fixture antiga como se fossem a mesma curva. Corpo, pegadas e oclusão continuam pendentes; preparação com a mão distante livre está em estudo visual. QA prepara caminhada real E com os quatro perfis e arte prepara a vista própria N; as demais direções e a ativação normal continuam bloqueadas pelos critérios acima.

Prova posterior de 21/10/2026: a [matriz E dos quatro perfis](evidence/e1_mineral_family_e_input_20261021/README.md) recebeu aceite restrito:794 verificações/144 gestos headless e1.556 verificações/16 gestos gráficos,733 quadros. Caminhada, custo e contato únicos passaram, incluindo as lanes±2,5 no headless. O limite exercitado é interior e realmente caminhado, com margens0,527–3,933px, não a última origem válida subpixel. Hipótese03 muda somente a rotação do preparo para30°, evitando cauda abaixo do chão; [guia com oclusão E](../assets/art/action_v5/pickaxe_east/evidence/rig_guide03/README.md) preserva corpo antigo apenas como referência. Fonte N e guia própria são insumos, sem contato N aprovado. QA investiga agora as aproximações reais N antes de produzir corpo dependente.

Contrato do preparo revisado: subida acima do plano de trabalho pode ultrapassar25 visualmente, mas todos os nós/segmentos ativos mantêm alcance e semiplano. QA reproduziu uma fuga numérica nas fronteiras aproximadas e confirmou a [correção exata](evidence/e1_mining_inert_preparation_review_20261021/README.md): perfis adversariais recusados, HP/custo/prêmio intactos.158 verificações puras e177 de input atuais passaram pela coordenação; os filmes anteriores permanecem vinculados às suas fontes, sem relabelar versões. Nenhum desses aceites publica a trajetória normal ou conclui BL-007.04.

A [matriz N real](evidence/e1_mineral_family_n_input_20261021/README.md) passou794 verificações/144 gestos com os quatro perfis, três lanes e três taxas,29 fontes congeladas. A hipótese de falha natural em r8 não se reproduziu: primeiro toque veio entre fases0,39641–0,44573, raios11,075–13,870. O estudo alternativo de menor raio foi encerrado sem adoção. Ainda não é prova de corpo/oclusão N ou fronteira subpixel; poses corporais mínimas E/N estão em autoria antes da expansão.

Encerramento21/10/2026 no contrato de tiles: [Full14 e renderer](evidence/e1_natural_approach_feedback_20261021/README.md),58 suítes+importação/353 fontes estáveis. Aproximação por input em388 casos:192 centrais,192 tangentes e4 delta0,5;316 primeiros acertos e72 células vazias respeitadas, seguidas de72 reorientações por tecla real.8.935 checks funcionais e8.941 gráficos passaram, sem mover origem ou magnetizar pedra. A coordenação aceita a funcionalidade e leitura do indicador conforme os pareceres independentes; contornoN sobre o corpo fica retido em BL-011.04. Libera a autoria dependente, sem aprovar atuação ou arte.

### BL-007.05 Unificar grade ocupação e intenção por célula

Etapa: E1 | Prioridade: P0 | Estado: Concluído | Responsável: Gameplay, mundo e QA

Depende de: BL-007.03, BL-008, BL-013.

Entrega: implementar o [contrato de grade](25_grade_e_interacao.md) no caminho normal: módulo32 único, tile vizinho8 a partir dos pés, footprint1×1/2×2 com origem top-left, efeito mineral por célula e indicador correspondente. Movimento continua contínuo e troncos/pilares/portais preservam suas bases. Recursos normais1×1 alinhados, navegação reserva/libera todas as células e IDs/transações existentes continuam autoritativos.

Concluído quando: testes puros e input real demonstram bordas/frações/negativos, oito direções, quatro células endereçando o mesmo2×2, gesto vazio, alcance lógico, LOS/quinas/água, metadados/IDs ambíguos recusados, evento/custo únicos e cancelamentos. Quatro materiais, doze pisos, campanha e persistência passam na fonte nova sem relaxar HP/energia/recompensa. Indicador conferido no renderer e revisão independente aceita o incremento. Suporte lógico2×2 não equivale a arte grande ou distribuição pronta: isso fica em BL-012.03 com versionamento do gerador/save. Sem exportações ou uso de arte/código copiados da referência.

Registro21/10/2026: [pesquisa primária local e implementação](evidence/e1_tile_reference_20261021/README.md), incluindo REA estático e parsers delimitados sobre cópia autorizada. Código de Lunavale é próprio; nenhum jogo/save da referência executado. Três problemas de revalidação identificados por QA foram corrigidos: heading quase canônica inválida, identidade duplicada e slot/família adulterados. Aceite da coordenação após [parecer independente](evidence/e1_tile_reference_20261021/verification_review.md): Full04 passou55 suítes e importação sem issues,347 fontes estáveis; campanha18/18 sem injetar progresso, quatro materiais e12pisos. Renderer03 passou1509 checks/162eventos e seis stills coerentes. Full01/02/03 falhas/interrupção e retakes estão preservados com seus escopos. Fechamento somente da seleção/ocupação/efeito/indicador; não publica arte grande ou ciclo novo. Liberou BL-007.04 e BL-012.03; E1 continua aberta.

### BL-007.06 Limpar feedback de mundo ao mudar contexto

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Gameplay e QA

Depende de: BL-007.05, BL-008, BL-013.

Entrega: reproduzir por input o feedback de uma ação e impedir que textos/partículas do mapa ou sessão anterior apareçam ao mudar região, iniciar história ou continuar um save. Preservar pausa e feedback legítimo no mesmo contexto; nenhuma limpeza pode cobrar outra ação, alterar HP ou repetir recompensas.

Concluído quando: reprodução anterior e reteste posterior distinguem contexto real de simples fechamento de menu; golpe por input cria o feedback e a transição real o encerra. Pausa conserva o relógio; recuperação do mesmo gesto não gera outro impacto. Novo jogo/reload não recuperam efeitos da sessão antiga. Testes isolados, fontes e revisão independente ficam registrados; não antecipa o aceite de animação/cenário em BL-011.04.

Origem: textos “tic” remanescentes nas arenas Renderer03 de BL-007.05 e fonte com particles de1,2s sem limpeza em set_region. A observação da arena não foi reclassificada como playtest humano; investigar e corrigir em escopo independente com pré-requisitos concluídos.

Encerramento21/10/2026: [provas e revisão cruzada](evidence/e1_natural_approach_feedback_20261021/feedback_cross_review.md),177 checks/136 eventos/0 na fonte final do Full14. Golpe real cria o texto; saída farm→town em30/60/144Hz, título/Continuar, reload e nova história limpam contextos. Pausa/mapa cancelado conservam o feedback; recuperação/expiração não repetem transação. Coordenação aceita o escopo funcional após revisão e gate58/353; aparência segue em BL-011.04.

### BL-007.07 Selecionar célula de trabalho pelo mouse e toque

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Gameplay, interface e QA

Depende de: BL-007.05, BL-008, BL-013.

Entrega: permitir apontar explicitamente uma célula vizinha para enxada, sementes, regador e picareta, com indicador anterior ao clique. A escolha depende de posição/alcance, nunca de procurar recursos. Teclado, controle e botão virtual conservam a direção em oito setores; movimento limpa a mira anterior. Célula própria ou distante recorre à direção, conforme a elegibilidade/fallback da referência autorizada, com escala própria. A intenção é congelada até o contato; mouse/toque posterior não reescreve o gesto ativo. Espada, rede e vara mantêm seus domínios.

Concluído quando: teste puro recusa metadados forjados/não finitos e input real comprova hover/clique, quatro materiais, solo e30/60/144Hz, incluindo as duas calibrações diagonais do estudo anterior. Vazio, parede, alvo removido/movido não provocam autoaim nem custo indevido. Toque no mundo funciona sem emulação; mouse emulado tardio não repete ação após a recuperação. GUI e controles virtuais não atingem o mundo. Movimento, dash, interrupção/menu, título e viagem limpam a seleção transiente; save e recompensas mantêm atomicidade. Revisão independente e regressão ficam vinculadas às fontes.

Origem21/10/2026: a aproximação tangente pode encostar lateralmente no minério enquanto a direção aponta a célula diagonal vazia. Isso não autoriza magnetizar a pedra tocada. A [pesquisa de seleção local](evidence/e1_tile_reference_20261021/local_mechanics.md) documenta elegibilidade do cursor e fallback direcional; BL-007.04 cobre caminhada/teclado e este cartão cobre a escolha explícita adicional. O protocolo de execução e as falhas ficam em evidência própria, sem reclassificar o teste inicial como bug confirmado do runtime.

Encerramento21/10/2026: [evidência final e parecer independente](evidence/e1_natural_approach_feedback_20261021/README.md),API3 ativa normalmente.4.267 checks puros,400 de input e406 no renderer passaram;48 casos principais de mouse usam quatro fontes reais/duas calibrações/três taxas. Posição do próprio evento, GUI, emulação tardia incluindo Motion e separação da orientação idle da rede foram corrigidas sem relaxar testes. Rede792 e toque83 repetidos em headless/janela nativa; Full14 passou58 suítes+import,353 fontes estáveis. Coordenação aceita funcionalidade/indicadores, sem certificação de aparelho ou arte.

### BL-007.08 Compatibilizar a célula anunciada com o gesto e o impacto visual

**Decisão corrente31/10:** o [próximo piloto usará alcance semântico fixo por vista](evidence/e1_mining_cell_presentation_recommendation_20261031/coordination_decision01.md), derivado do gesto próprio, com célula inteira e gesto livre. A [medição de oito perfis e aproximações reais](evidence/e1_mining_cell_presentation_recommendation_20261031/recommendation01.json) mostrou alturas8,5–13 e faces distintas: −12 não é universal; nove bandas incluem posições dentro do minério. Não produzir72corpos. A pose far03 ainda tem déficit na aproximação real; revisar uma única SE articulada antes de ampliar. Não se exige ponta fina exata sobre o topo em toda fração abstrata, mas vãos grandes/faíscas remotas continuam reprovados. Point25 e experimentos anteriores são preservados; regra normal, colisão e dependências permanecem intactas até validar a alternativa.

**Decisão sistêmica30/10:** a [contraprova de domínio](evidence/e1_mining_domain_feasibility_20261030/analysis01/note01.md) mostra que uma cabeça pequena com pose fixa não cobre todas as frações de vizinho8; alongar o cabo não resolve a largura transversal necessária. É prova de uma configuração de chão livre admitida, sem alegar navegação nos extremos do seed82424. A coordenação escolheu [apresentação capturada pela célula, primeiro em dados/envelope](evidence/e1_mining_domain_feasibility_20261030/coordination_decision02.md): preserva célula inteira/gesto livre e não consulta ocupante/alfa para escolher o plano. Retira somente a exigência experimental incompatível de uma pose fixa por vista para todo o domínio. Não muda alcance/HP/WorldGrid/WorkIntent normais, não autoriza uma faísca remota nem certifica anatomia. O [módulo puro recebeu aceite de dados](evidence/e1_cell_presentation_plan_20261030/coordination_acceptance01.json),3646verificações nativas e421independentes, com192estados/96ponteiros/576comparações de tier. A primeira fonte distante foi retida por anatomia antes de migração ou comparação com minério; próximo gate é um esquema humano apoiado, depois fonte/rig no motor antes de ampliar. Receita B fica sem geração e não é solução global aprovada.

Decisão de coordenação30/10: o [próximo piloto seguirá a vizinhança simétrica de células](evidence/e1_R2_cell_reference_20261030/coordination_decision02.md), retirando somente o veto experimental corpo→célula2 do R2. Primeiro provar os dois centros E/W conservados e as recusas nativas; depois confrontar as demais vistas. É decisão para um candidato isolado, sem mudança normal ou aceite visual presumido.

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Gameplay, animação, arte e QA

Depende de: BL-007.04, BL-007.05, BL-007.07, BL-011.05, BL-013.

Entrega: corrigir em piloto isolado a divergência entre posições válidas para atingir uma célula e a apresentação da ferramenta sobre o novo minério. Preservar gesto livre no vazio, autoridade da célula inteira, ID/HP único, equipamento rígido, pegas coerentes e registro centralizado da arte dentro da reserva. Explicitar o contrato escolhido de distância, superfície visível e origem dos efeitos antes de expandir fontes ou alterar o jogo normal. Não resolver apenas um caso aproximando o ator/alvo ou mudando a face do teste; não alongar/deformar a picareta, procurar recursos para iniciar o gesto ou usar K3 para justificar um efeito em K2.

Concluído quando: prova por input cobre centro do acesso, aproximação até colisão e demais frações elegíveis de posição, incluindo bordas e diagonais, nos tamanhos/materiais afetados. Indicador, golpe e feedback comunicam a mesma ação no marco de contato; metal não golpeia o vazio enquanto a faísca aparece sobre outra superfície. Pontos ocultos têm oclusão legítima registrada, sem certificar contato invisível. Recompensas, custos, cancelamento, salvar/continuar e efeito único permanecem corretos em 30/60/144 Hz. Qualquer mudança de rig, gesto ou alcance compartilhado exige nova validação das combinações afetadas antes de publicação; uma bancada ou seis extremos isolados não aprovam o domínio contínuo. Coordenação e revisões independentes aceitam fontes, funcionalidade e composição. O cartão libera a retomada de BL-012.03; não encerra os demais critérios de E1.

Origem 29/10/2026: [captura GPU01 e revisão independente](evidence/e1_copper2x2_20261029/runtime_art_QA01/GPU_review01/review01.md) encontraram vãos em S/diagonais/E/W superiores, faíscas afastadas em E/W inferiores e contato oculto nas duas aproximações N. Os 1.092 originais passaram integridade; a falha visual é real. O [diagnóstico causal](evidence/e1_copper2x2_20261029/approach_probe01/README.md) separa posição do ator, massa do cobre e seleção de efeito. A [consulta local da referência](evidence/e1_copper2x2_20261029/reference_affordance01/diagnosis01.md) distingue seleção lógica de ferramenta renderizada; não fornece uma escala mágica para o nosso rig. A família publicada não mudou: os aceites anteriores preservam seus escopos, sem aprovar antecipadamente o cobre2×2. O diagnóstico de seis condições tem `is_gate:false`, 1.733 verificações/0, e não dispensa retestar a posição distante que falhou.

Experimento posterior29/10: a [resposta na frente existente do cobre](evidence/e1_copper2x2_20261029/front_feedback_experiment01/root_review01/optical01.md) recebeu parecer da coordenação limitado às duas posições E inferior, starter60, em subclass opt-in. Nativos1.965/2.901 sem falhas;186 PNGs/readbacks e104 fontes conferidos. Os124 quadros S/SE ficaram RGBA idênticos ao diagnóstico retido; apenas20 frames durante a vida dos efeitos E diferem. Isso resolve somente o ponto frontal demonstrado e não libera alcance, fontes, outras vistas ou publicação. Três tentativas de preload com erro foram preservadas antes do sucessor correto; nenhum código normal foi alterado. A fonte corporal S está em autoria manual: dois ensaios AI foram retidos por pegas/pés e ferramenta inventada.

Atualização29/10: a correção experimental da faísca frontal E passou em dois pontos com camada/superfície legítima, sem mudar dano/pose/célula; é prova opt-in restrita. A pose Smanual03 recebeu aceite corporal estático e foi capturada em duas posições×4tiers,150 verificações/0. A [revisão contextual independente](evidence/e1_s_authored_context_20261029/independent_context_review01/review01.md) reteve o contato central nos quatro tiers; a primeira colisão melhora a borda mas não prova faixa/ciclo/Main. Guias cobrem parte das solas/palmas e impedem certificar apoio nesse still. Não ampliar esse corpo como solução aprovada; a correção sistêmica de alcance/apresentação segue aberta, sem alteração normal.

Progresso30/10: o [ciclo S5 de fonte](evidence/e1_mining_s_cycle_20261030/independent_source_cycle01/review01.json) recebeu aceite restrito para o ensaio completo no Main:475/190ms, K2 preservado, K3 com rebote e K4 idle. A adaptação de nomes StringName do equipamento foi confirmada e corrigida sem mexer em arte/rig; tentativa anterior preservada. O [estudo do contato gráfico](evidence/e1_contact_fx_witness_20261030/proof01.md) distingue área comum de tangência de canto; o protótipo de faísca usa contato fechado apenas para apresentação, mantendo autoridade de dano/custo na célula e sem deslocar ferramenta ou minério. Essas provas não concluem faixa, UI, efeitos em todas as vistas ou família32; R8 e novos corpos continuam fora do jogo normal. O ensaio S5 completo no Main passou9 casos funcionais em30/60/144 e3 capturas60Hz (96PNG), com pausa/mapa/título; [revisão visual do ciclo](evidence/e1_s_authored_cycle_20261030/independent_Main_cycle_review01/review01.json) favorável nas três posições. A [QA independente dos efeitos](evidence/e1_contact_fx_witness_20261030/independent_Main_review01/review01.json) aceitou os quatro pontos starter amostrados, incluindo tangência de canto explicitamente sem área; não aprova domínio contínuo nem tiers. A [composição S5+efeito](evidence/e1_s5_fx_combined_20261030/README.md) passou9 casos lógicos e3 capturados (3167/1328 verificações,0 falhas) e recebeu [aceite independente restrito](evidence/e1_s5_fx_combined_20261030/independent_combined_review01/review01.json). A [expansão S×4](evidence/e1_s5_materials_20261030/source01/handoff01.json) passou36 casos funcionais e12 capturados (13207/5611 verificações,0 falhas), com material do desenho e witness vinculados ao mesmo tier capturado. Upgrade/troca de slot, HP2 removido naturalmente nos tiers1–3, recompensa única e16 registros de lifecycle estão cobertos; QA final em andamento. O novo snapshot inclui166 pins e a base transitiva00cc antes/depois, sanando essa lacuna neste lote. A pose de contato SE está em autoria própria, sem alterar o alcance normal. As limitações de faixa, vértice sem área, pin transitivo ausente no snapshot nativo anterior e loaderDEV permanecem declaradas; não publicar antes da cobertura afetada completa.


Diagnóstico posterior30/10: a [revisão das oito vistas R2](evidence/e1_mining_r2_8views_20261030/independent_diagnostic_review02/review02.json) validou a coleta em1103 verificações independentes, com235 fontes atuais e229 anteriores preservadas. As72 ações executadas fizeram48 acertos/24 recusas; as24 capturas fizeram16/8,120 PNGs e foco válido. O gesto continua livre, HP2→1 e custo4 ocorrem uma vez quando elegível. SW ainda apresenta vão visível5,83/4,12px e conserva o plano legado12px acima do Q25 real; corrigir corpo/pegas/rig próprios no chão antes de expandir ciclo/tiers. N oculta65/65 pixels da cabeça da picareta pelo corpo: medida de vão indisponível, sem prova de contato visível e sem forçar ferramenta à frente. E/W centrais tocam visualmente, mas são recusados pelo R2; essa divergência inversa também impede publicar a hipótese global. Quatro acessos cardinais e12 aproximações rápidas continuam pendentes. Nenhum alcance, World ou minério novo foi publicado.

Registro30/10, contato SE ainda retido: a [revisão independente do Main](evidence/e1_mining_se_contact_20261030/independent_Main_still_review01/review01.json) confirmou vão de5px na primeira posição elegível pelo R8 e contato real apenas junto à colisão. A pose SE02 é legível nesse contato, sem aceite de ciclo/faixa contínua. A [comparação R0/R1/R2/R4/R8](evidence/e1_mining_se_contact_20261030/spatial_rule_readonly01/README.md) não aprovou uma regra global: R1 impede alcançar S/E nos endpoints medidos, R4 ainda deixa vão SE, e R2 precisa tolerar o último subpasso físico. A [hipótese de aproximação por prefixo livre](evidence/e1_partial_step_motion_20261030/README.md) passou somente no ensaio sintético; World/Main normais permanecem intactos. Próximo gate: navegação real e contatos com a mesma célula, preservando ocupação, gesto livre, Q25 e dano por célula inteira. Não publicar raio menor isoladamente nem alongar a arte para encobrir o problema.

Atualização corrente30/10: a [alternativa Point25 v02](evidence/e1_point25_selection_proposal_20261030/coordination_acceptance02.json) recebeu aceite restrito de dados,6914/0 nativos e385/0 independentes. Seleção escalar pelo ponto25, foco clamp(P), mesma vista8 e ponteiro sem testemunha com efeito nulo; esquema novo sem falsificar WorkIntent3. A falha01 de remainder em quatro subnormais foi preservada e corrigida por floor escalar direto. As [três fontes distantes retidas](evidence/e1_mining_domain_feasibility_20261030/stance_source_root_review01/review01.json) não provam impossibilidade anatômica. Antes de mais arte: planejar consumidor opt-in e avaliar atuação no envelope proposto16,51–33,49, mantendo normal e famílias agrícolas intactos.

Na [prova das quatro vistas publicadas](evidence/e1_mining_published_four_20261111/README.md), as diagonais NE/NW fecharam contato no cobre 1×1. O primeiro acerto de E/W e das diagonais sobre 2×2 deixou vãos entre 1 e 5,66 px. Os seis casos foram retidos e mantêm dano e gasto registrados separadamente. A próxima comparação vai medir a aproximação inteira até a colisão e manter o gesto livre no vazio.

O [piloto norte pelo ombro](evidence/e1_mining_N_occlusion_20261111/README.md) deixou de esconder o aço atrás da nuca nos cinco contextos arquivados. Os três quadros novos mantêm cabeça, pés e ferramenta rígida e reduzem o deslocamento da mão nos dois lados do impacto. A sobreposição medida de 12 a 35 pixels no cobre 2×2 pertence à recomposição offline. A admissão da célula, o efeito no quadro de contato, a saída para repouso e as rotas de cobre 1×1 e 2×2 ainda precisam de prova no controlador.

O [ensaio norte no controlador atual](evidence/e1_mining_N_occlusion_20261111/native_north_review02.json) passou na coluna esquerda do cobre 2×2 a 60 Hz, com nove capturas. O cobre 1×1 na colisão e a coluna direita do 2×2 no primeiro acerto ainda deixam 4,47 px de vão. O dano, o custo e o gesto livre passaram nas posições medidas. No leste, a [varredura](evidence/e1_mining_published_four_20261111/east_scan_review01.json) cobriu 127 posições em seis trajetórias e descartou trocar só a âncora entre os 71 pontos metálicos. As duas vistas ainda exigem revisão da pose de contato.

**Mineração em bancada.** A [pose norte com inclinação](evidence/e1_mining_N_lean_20261111/native_full_review01.json) passou nos três percursos de cobre 1×1 e 2×2 em 30, 60 e 144 Hz, incluindo prova gráfica a 60 Hz. O [leste com três poses por posição no tile](evidence/e1_mining_E_lane_20261111/native_east_60hz01.json) passou em seis percursos a 60 Hz nos dois tamanhos. A [faixa alta leste](evidence/e1_mining_E_lane_20261111/native_high_2x2_gpu01.json) passou no primeiro acerto e junto à colisão em imagem. A [matriz norte de cobre, ferro e lunar](evidence/e1_mining_N_lean_20261111/tiers01/native_matrix01.json) passou a 30, 60 e 144 Hz em três rotas, com 54 depleções e nove retornos pelo save. No [teste novo da fileira superior leste](evidence/e1_mining_E_lane_20261111/native_top_holdout01.json), o minério foi selecionado antes do contato nas três alturas medidas. Na versão anterior, a faixa alta ainda tinha 2,24 px de vão junto à colisão. A [faceta revisada](evidence/e1_mining_E_lane_20261111/copper_upper_face01/native_color03.json) fechou as 19 seleções da fileira superior em 63 posições por caminhada real. A fileira inferior manteve os vãos anteriores, incluindo um toque antes da seleção. Na [sonda geométrica da faixa superior](evidence/e1_mining_E_lane_20261111/copper_upper_face01/color_review02/east_crown_continuity01.json), ainda restam 88 seleções com vão e 184 toques antes da seleção em 5.952 posições da regra em três faixas. A prova indica quais bordas medir no Godot. A [varredura Oeste](evidence/e1_mining_published_four_20261111/west_scan01/native_west_faces02.json) mediu 191 passos no 1×1 e nas duas fileiras do 2×2. Foram 36 posições selecionadas com vão, incluindo duas rotas que chegaram à colisão sem contato visível. A [pose oeste privada](evidence/e1_mining_published_four_20261111/west_scan01/pose02/native_west_grounded01.json) refez os mesmos 191 passos no Godot. Restaram nove seleções com vão e dois toques antes da seleção. Os nove pontos de colisão fecharam com seleção e contato. A face da rocha 2×2 e as bordas de seleção seguem abertas.

A [varredura leste das bordas e emendas](evidence/e1_mining_E_lane_20261111/copper_upper_face01/native_remaining01.md) mediu 465 passos em 22 percursos. Cinco posições iniciais foram bloqueadas pela geometria do mapa. Restam nove seleções com vão e 14 toques do aço sem seleção da célula. Na borda superior, pequenas mudanças de posição deslocam o ponto de mira para a célula vazia acima, enquanto o aço ainda toca o minério. A faceta continua em bancada. A [pose oeste com as duas faces do cobre](evidence/e1_mining_published_four_20261111/west_scan01/pose02/bilateral03/native_west_bilateral_touch01.json) passou em nove percursos e 191 posições a 60 Hz. Houve contato nos 36 passos admitidos do cobre 2×2, com dois toques sem admissão entre os três recortes. Dois golpes reais junto à colisão consumiram 4 de energia cada, reduziram o HP de 2 para 1 e produziram um efeito cada. A candidata segue em bancada para resolver o desencontro entre seleção e contato antes da expansão. A [aproximação pareada](evidence/e1_mining_E_lane_20261111/seam_selector01/README.md) repetiu a mesma pose e posição relativa em pedras 1×1 e 2×2. Nas três posições oeste, o aço tocou a pequena e deixou de 2 a 2,83 px na grande, com a célula da pedra menor contida na reserva maior. Nessa amostra, escolher outra célula só pela posição do herói não consegue separar o contato das duas artes. A revisão segue no encaixe da pose com a face de cada tamanho. O [novo piloto oeste](evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/native_west_contact01.json) ajustou os dois contornos e o registro visual de K2. A mira e o contato coincidiram nas 197 posições testadas a 60 Hz, com dois golpes reais e um efeito por golpe. A seleção, a ocupação e os pés permaneceram iguais aos da amostra anterior. A [prova do ciclo oeste](evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/continuous01/native_west_cycles01.json) comparou 186 quadros a 60 Hz e três posições próximas. A variante com apoio fixo preservou a sola e as pegas, com dois acertos e um gesto livre no instante de impacto. O tier inicial passou. No [piloto leste](evidence/e1_mining_E_lane_20261111/seam_selector01/east_contact_pilot01/native_east_contact01.json), o contato coincidiu com a seleção nas 597 posições medidas, com cinco inícios fisicamente bloqueados preservados como lacunas de cobertura. O [ciclo leste](evidence/e1_mining_E_lane_20261111/seam_selector01/east_contact_pilot01/east_ramp_native01.json) passou em 62 quadros do cobre 1×1, com um acerto de custo 4 e um gesto livre sem custo. Os pilotos ainda dependem da validação dos quatro tiers, das demais posições em movimento, dos tamanhos restantes e da composição completa antes da publicação.

A bancada oeste repetiu as 197 posições com as mesmas artes de cobre 1×1 e 2×2 do piloto leste e a picareta inicial com pés apoiados. Nas 57 seleções houve contato com o contorno. Nas 140 posições sem seleção também não houve contato. Dois golpes junto à colisão causaram dano. A matriz oeste com quatro níveis passou em 36 casos, com 24 acertos e 12 erros sem custo. A repetição dos 36 casos com a arte comum manteve os mesmos apoios e efeitos. A matriz leste passou em 72 casos com os quatro níveis, dois tamanhos e três cadências, com 48 depleções e oito testes de Continuar. O novo cobre e as poses ainda precisam do aceite da composição completa antes da publicação. [Arte comum](evidence/e1_mining_E_lane_20261111/seam_selector01/shared_copper01/receipt01.json) · [Matriz oeste com arte comum](evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/continuous01/planted01/tiers01/shared01/native_west_shared_tiers01.json) · [Matriz leste](evidence/e1_mining_E_lane_20261111/seam_selector01/east_tiers01/native_east_tier_matrix01.json)

O mesmo cobre 1×1 e 2×2 passou em 36 ciclos norte com os quatro níveis e 24 impactos. Permanecem seis posições em que a projeção do quadro de impacto toca antes da seleção. No sudeste, os 12 acertos com o cobre comum passaram. O 2×2 tinha contato antecipado em três balanços livres. O sucessor deslocou as mãos e a picareta juntas no gesto livre e conservou a pose do acerto. As duas reservas passaram em 18 ações e 146 observações de aproximação e deslizamento. O teste confirmou a mesma célula, dano, custo e efeito nos acertos. O ciclo do 2×2 também passou em três gestos em janela, com 93 quadros conferidos. [Piloto sudeste](evidence/e1_mining_SE_bevel_20261111/common_art01/phase02/README.md) No sul e no sudoeste o diagnóstico confirmado também encontrou contato antecipado. A pose sudoeste com as solas fixas e mãos e ferramenta deslocadas juntas passou em 18 casos e seis capturas no quadro de impacto. O sucessor de oito poses passou em seis ciclos gráficos nos dois tamanhos, com preparação e recolha visíveis em 186 quadros. A candidata sul com apoio fixo passou em 90 gestos nos dois tamanhos e cinco faixas, incluindo 36 gestos de confirmação a ±3 px. O impacto usa uma descida adicional de 1 px quando a ação já tem um alvo admitido. Seis ciclos gráficos mostraram a empunhadura e confirmaram que a passagem da preparação ao golpe ainda pede uma pose intermediária. [Sul](evidence/e1_mining_s_contact_20261112/README.md) No noroeste, a arte comum fechou o vão histórico de 1,414 px na primeira seleção 2×2. A varredura de 203 passos encontrou 15 contatos antecipados e outro vão de 2 px numa célula já admitida. O golpe real no ponto tirou 1 HP e gastou 4 de energia, sem marca de impacto. O novo ajuste fechou esse golpe e preservou as 203 posições de entrada. Os retestes laterais reproduziram dois outros golpes com vão na faixa −7 px, de 4,47 px no 1×1 e 7,28 px no 2×2. Os pré-toques ainda precisam de correção. [Diagnóstico noroeste](evidence/e1_mining_published_four_20261111/northwest_shared01/README.md) · [Piloto e contraprovas](evidence/e1_mining_published_four_20261111/northwest_shared01/alignment01/README.md) No nordeste, o primeiro golpe admitido no cobre 2×2 causou dano e consumiu energia com vão de 4,24 px e sem marca. Na colisão o impacto fechou. As 77 aproximações e os 22 passos de deslizamento conservaram a classificação visual entre as duas artes. A nova projeção nordeste fechou o vão inicial. A revisão do deslizamento confirmou 24 ações e 16 acertos com contato e uma marca, incluindo dois golpes reais nos pontos que antes tinham vão. As capturas posteriores confirmaram o ciclo em 186 quadros nas faces oeste e sul. Continuam pendentes seis contatos antecipados no deslizamento sul, além da expansão aos níveis aprimorados. [Diagnóstico nordeste](evidence/e1_mining_published_four_20261111/northeast_shared01/native_ne_common01.json) · [Piloto](evidence/e1_mining_published_four_20261111/northeast_shared01/fix01/README.md) A captura oeste dos três níveis aprimorados conferiu os apoios nas três posições 1×1. [Norte](evidence/e1_mining_N_lean_20261111/shared01/README.md) · [Sudeste](evidence/e1_mining_SE_bevel_20261111/common_art01/README.md) · [Sul e sudoeste](evidence/e1_mining_s_sw_shared_20261112/README.md) · [Oeste](evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/continuous01/planted01/tiers01/shared01/visual01/capture_receipt01.json)

No [ensaio conjunto de sul, sudeste e sudoeste](evidence/e1_mining_joint_scene_20261112/receipt01.json), dois percursos passaram pelo mesmo controlador e mapa em ordens diferentes. Os seis acertos deixaram marca, os seis gestos livres ficaram sem custo e as duas depleções entregaram recompensa. Os primeiros percursos encontraram dois vãos. Fecharam com 1 px a mais na descida visual do sul e 1 px no sudoeste quando a célula já admite o golpe. A [matriz sul no mesmo controlador](evidence/e1_mining_joint_scene_20261112/tier_receipt01.json) passou 216 gestos com os quatro níveis no cobre 1×1 e 2×2. A [captura do sul com cobre, ferro e lunar](evidence/e1_mining_joint_scene_20261112/south_tiers_graphics01.json) passou no 2×2 com o ajuste conjunto. A captura revelou o aviso sobre o herói após a quebra. O [ensaio privado de reposicionamento](evidence/e1_mining_joint_scene_20261112/mineral_notice01/README.md) cobre essa correção em BL-011.04. A transição intermediária do sul e a revisão conjunta das oito vistas continuam pendentes.

Os pilotos privados [norte](evidence/e1_mining_N_lean_20261111/shared01/free_pose01/native_north_free01.json), [nordeste](evidence/e1_mining_published_four_20261111/northeast_shared01/fix01/free04/native_ne_free04.json) e [noroeste](evidence/e1_mining_published_four_20261111/northwest_shared01/branch02/native_northwest_branch02.json) separaram a leitura de gesto livre e acerto nas rotas testadas. O norte preservou os 24 acertos dos quatro níveis, o nordeste preservou 40 acertos da picareta inicial e o noroeste fechou os dois vãos reproduzidos na faixa de −7 px. A [rodada nordeste com cobre, ferro e lunar](evidence/e1_mining_published_four_20261111/northeast_shared01/fix01/tiers01/native_ne_tiers01.json) passou 36 gestos no 2×2 a 60 Hz. Os 24 acertos deixaram marca e os 12 gestos livres ficaram sem custo. As revisões de movimento dessas três correções, os níveis do noroeste e a prova dos níveis nordeste no 1×1 seguem pendentes.

A [captura norte de ciclo completo](evidence/e1_mining_N_lean_20261111/shared01/free_pose01/visual01/capture01/windup_receipt01.json) revelou aço sobre o minério nas poses de preparação de um golpe livre. A [nova preparação](evidence/e1_mining_N_lean_20261111/shared01/free_pose01/windup01/README.md) mantém a picareta ao lado do ombro e zerou a sobreposição nos 66 quadros de gesto livre capturados com a inicial no cobre 1×1 e 2×2. Os quatro acertos da captura mantiveram contato e efeito. A [matriz de níveis do nordeste](evidence/e1_mining_published_four_20261111/northeast_shared01/fix01/tiers_clock01/README.md) passou 153 ações a 30, 60 e 144 Hz no 1×1 e 2×2. A [matriz de níveis do noroeste](evidence/e1_mining_published_four_20261111/northwest_shared01/branch02/tiers01/README.md) passou 72 gestos nos dois tamanhos, incluindo −7 e +7 px. A [captura nordeste no 2×2](evidence/e1_mining_published_four_20261111/northeast_shared01/fix01/visual01/capture_south01/windup_gpu01.json) confirmou aço sobre a rocha em K0/K1 do gesto livre, com 25 e 18 pixels. O quadro K2 continuou separado. A [captura noroeste com a inicial](evidence/e1_mining_published_four_20261111/northwest_shared01/branch02/tiers01/visual01/capture02/receipt01.json) confirmou o acerto em −7 px e encontrou 15/18 pixels de aço sobre o cobre 2×2 durante o recolhimento K3/K4 de um golpe livre em +7 px. Essas capturas definiram os pontos de preparação e recolhimento que precisavam de correção. A [matriz sudeste dos quatro níveis](evidence/e1_mining_SE_bevel_20261111/common_art01/phase02/tiers01/README.md) passou 72 gestos nos dois tamanhos a 30, 60 e 144 Hz. Os 48 acertos preservaram o ponto de efeito e as 36 quebras entregaram a recompensa uma vez. A lunar passou 93 quadros no 2×2 com três ciclos completos. O [percurso conjunto com troca de nível](evidence/e1_mining_SE_bevel_20261111/common_art01/phase02/tiers01/joint01/README.md) passou em 48 gestos no mesmo controlador. Cobre, ferro e lunar foram comprados durante a sessão antes de voltar à pedra restante. Os 36 gestos de controle conservaram célula, pés e efeito. A [correção do recolhimento noroeste](evidence/e1_mining_published_four_20261111/northwest_shared01/branch02/tiers01/visual01/recovery01/README.md) passou 96 gestos com os quatro níveis. Na captura da inicial, a sobreposição do livre +7 caiu de 15/18 para zero em K3/K4 e o acerto −7 manteve a marca. O [percurso com quatro vistas](evidence/e1_mining_joint_scene_20261112/north01/README.md) integrou a preparação norte a sul, sudeste e sudoeste. As duas ordens passaram 16 gestos e preservaram os 12 gestos de controle. O [percurso das oito direções](evidence/e1_mining_joint_scene_20261112/all01/README.md) passou 32 gestos em duas ordens com a picareta inicial. Um avanço visual de 1 px no acerto oeste 2×2 fechou o vão que apareceu na primeira ordem, mantendo pés, célula, dano, energia e recompensa. A primeira captura revelou o personagem invisível em alguns golpes por omissão da cor e da opacidade na delegação noroeste. O adaptador foi corrigido antes da nova captura. A [preparação nordeste revisada](evidence/e1_mining_published_four_20261111/northeast_shared01/fix01/visual01/windup02/README.md) passou 36 ações nos quatro níveis. Nas duas capturas da inicial, K0/K1 mantiveram 16 pixels de aço visível e zero sobre a pedra. O teste conferiu o desenho do personagem em todos os quadros ativos após a primeira tentativa revelar um defeito de renderização.

As capturas corrigidas das oito direções da picareta inicial passaram nas duas ordens a 60 Hz, com 992 quadros, herói visível e 32 gestos completos. O aviso de minério ainda cruza o herói no sul e no oeste em parte da ordem padrão. O contato nos níveis melhorados e a leitura conjunta do aviso continuam em validação. [Ordem padrão](evidence/e1_mining_joint_scene_20261112/all01/visual01/receipt01.json) · [Ordem alternada](evidence/e1_mining_joint_scene_20261112/all01/visual02/receipt01.json)

A [matriz sudoeste](evidence/e1_mining_joint_scene_20261112/southwest_tiers01/README.md) passou 72 gestos sem janela nos quatro níveis, a 30, 60 e 144 Hz. Os 48 acertos conservaram a célula, os pés e a marca de impacto. O percurso conjunto com os níveis melhorados e sua revisão gráfica continuam em validação.

O [percurso dos quatro níveis](evidence/e1_mining_joint_scene_20261112/all01/tiers01/README.md) passou em 128 gestos nas duas ordens do primeiro piso, com 64 acertos, 64 gestos livres e 48 quebras. A picareta foi melhorada pela compra nativa. O ajuste sul incluiu o efeito no registro conjunto dos níveis melhorados. A [auditoria N/NE](evidence/e1_mining_joint_scene_20261112/all01/follow01/ne_n_tiers_audit01/README.md) confirmou 24 gestos nos dois tamanhos, com texturas próprias em 120 chaves. A [revisão gráfica sudoeste](evidence/e1_mining_joint_scene_20261112/southwest_tiers01/visual01/README.md) verificou 558 quadros de cobre, ferro e lunar nos dois tamanhos. A [repetição do relógio](evidence/e1_mining_joint_scene_20261112/all01/tiers01/rates01/README.md) passou também a 30 e 144 Hz durante os gestos, com 128 ações em cada frequência. A [integração no controlador normal](evidence/e1_mining_joint_scene_20261112/all01/tiers01/production_transition01.md), a ampliação de posições e os demais materiais de minério seguem em execução.

O [ensaio pelo controlador base](evidence/e1_mining_frame_integration_20261112/README.md) ligou dados assinados de N/S/SE/SW ao Main e ao World normal em uma cena privada. Passaram 64 gestos nos quatro níveis, nos dois tamanhos de cobre, e oito retomadas por Continuar. A [captura lunar](evidence/e1_mining_frame_integration_20261112/native01/receipt01.json) registrou 248 quadros. O [leste](evidence/e1_mining_joint_scene_20261112/all01/tiers01/pose_export02/README.md) já tem a projeção das três faixas validada fora do jogo. O cartão ainda exige as outras quatro vistas na cena normal, a prova das posições e materiais afetados e a ativação atômica.

O [leste no controlador base](evidence/e1_mining_frame_integration_20261112/east01/README.md) reproduziu 67.600 poses do compositor assinado. As três faixas passaram em 48 gestos no cobre 1×1 e 2×2 e em 186 quadros da lunar. As cinco direções juntas passaram em 80 gestos. As [variantes do oeste](evidence/e1_mining_joint_scene_20261112/all01/tiers01/pose_export01/samples/west01/README.md) confirmaram que o ajuste de 1 px depende da testemunha visual da superfície e da postura. O [noroeste](evidence/e1_mining_joint_scene_20261112/all01/tiers01/pose_export03/README.md) já tem dados de corpo e rotação para os quatro níveis. O [oeste integrado](evidence/e1_mining_frame_integration_20261112/west01/README.md) confirmou o ajuste de 1 px na posição original nos quatro níveis. O [noroeste integrado](evidence/e1_mining_frame_integration_20261112/northwest01/README.md) repetiu as duas posições que exigem inclinação, com 124 quadros lunares em janela.

O [ensaio conjunto no controlador base](evidence/e1_mining_frame_integration_20261112/combined01/README.md) passou nas oito direções e nos quatro níveis. Foram 128 gestos, 64 acertos, 48 quebras, oito retornos por Continuar e 620 quadros em janela com os avisos e as barras. As [rodadas de 30 e 144 Hz](evidence/e1_mining_frame_integration_20261112/rates01/README.md) repetiram os 128 gestos por frequência com as mesmas células, marcas e transações. A prova nordeste isolou a mudança de profundidade da cabeça antes e depois da quebra. Seis acertos diagonais reproduziram o efeito em uma atualização que saltou a pose visível de impacto. Ainda falta cobrir posições intermediárias, geometrias e materiais fora do cobre ensaiado e validar o seletor em conjunto.

O [reteste oeste](evidence/e1_mining_frame_integration_20261112/west_gap02/visual01/receipt01.json) fechou o vão na célula (30, 11) com 2 px, sem deslocar os pés. A inicial conservou 1 HP e a lunar quebrou o depósito. Na borda da mesma célula, o [recorte específico de manga](evidence/e1_mining_frame_integration_20261112/west_gap03/README.md) fechou a segunda folga com 3 px líquidos. O corpo usa esse recorte somente no quadro de impacto que precisa desse deslocamento. Passaram 40 gestos nos quatro níveis e 124 quadros em janela com a inicial e a lunar. As outras frações da aproximação continuam em revisão.

O [carregador da família completa](evidence/e1_mining_frame_integration_20261112/bundle01/README.md) montou 32 pares, conferiu 40 máscaras metálicas e recusou 23 pacotes incompletos ou incompatíveis sem devolver dados parciais. A prova usa o caminho isolado de ensaio. O [despacho privado](evidence/e1_mining_frame_integration_20261112/bundle01/catalog01/README.md) preservou os leitores v1/v3 e o [ensaio de instalação conjunta no Main](evidence/e1_mining_frame_integration_20261112/bundle01/main01/README.md) passou em 128 gestos. O catálogo normal e seu ponteiro continuam na seleção v3.

A [varredura por entrada](evidence/e1_mining_frame_integration_20261112/continuous01/README.md) percorreu 1.491 posições com o cobre de teste. Encontrou 32 vãos entre 693 golpes admitidos e repetiu cinco por teclado com dano, custo e nenhuma marca. As sobreposições da ferramenta antes do impacto ficaram registradas para revisão gráfica. A faixa sul −7 do 2×2 ficou bloqueada. O [ensaio paralelo com cobre autoral](evidence/e1_mining_frame_integration_20261112/bundle01/authored01/main01/README.md) preservou as transações dos 128 gestos e encontrou 15 acertos sem marca no 2×2 em oeste, sul, sudoeste e noroeste. Esses casos mantêm BL-007.08 aberto.

O [ajuste sudeste 1×1](evidence/e1_mining_frame_integration_20261112/southeast01/README.md) fechou os cinco vãos nas duas artes e nos quatro níveis, em 40 acertos. As duas posições extremas passaram a 30, 60 e 144 Hz, e as capturas verificaram a descida e a recolha. A varredura do sudeste revelou 14 posições sem marca por nível no cobre autoral 2×2, com a mesma composição antes e depois do ajuste 1×1. O [diagnóstico dos 15 acertos do percurso anterior](evidence/e1_mining_frame_integration_20261112/bundle01/authored01/main01/diagnosis01/README.md) confirmou vãos de aço visível em oeste, sul, sudoeste e noroeste. O [novo recorte sul](evidence/e1_mining_frame_integration_20261112/south01/README.md) fechou a folga de 5 px no cobre autoral 2×2, nas posições exatas dos quatro níveis. As 16 sessões preservaram as transações e os controles de 1×1 e da arte anterior. A varredura sul completa e os demais casos do 2×2 seguem em execução.

O [ajuste sudoeste 2×2](evidence/e1_mining_frame_integration_20261112/southwest01/README.md) fechou o vão padrão no cobre autoral e o vão na borda da célula nas duas artes, nos quatro níveis. A picareta e as palmas descem juntas 1 px. Na borda, o observador encontra o contato do aço dentro da célula capturada. Foram 48 gestos por teclado, 24 retomadas e 186 quadros em janela. No [percurso conjunto](evidence/e1_mining_frame_integration_20261112/bundle01/follow02/README.md), 256 gestos preservaram seleção, custo, dano e recompensas. Oito dos 15 acertos sem marca das rotas autorais passaram a exibir contato. Naquela rodada ainda ficaram quatro no oeste e três no noroeste.

A [varredura do sul 2×2](evidence/e1_mining_frame_integration_20261112/south01/continuous01/README.md) achou 111 golpes admitidos por nível. O recorte fecha 38 dos 61 vãos de cada nível. Antes das extensões ficaram 15 na célula (17, 20) e oito na (18, 20). O [estudo da célula esquerda](evidence/e1_mining_frame_integration_20261112/south01/continuous01/left02/README.md) fechou os 60 vãos com a picareta e as palmas avançando 4 px à direita e 3 px para baixo. O [ensaio por teclado e em janela](evidence/e1_mining_frame_integration_20261112/south01/continuous01/left02/native01/receipt01.json) confirmou os dois extremos com os quatro níveis. O [recorte direito](evidence/e1_mining_frame_integration_20261112/south01/continuous01/right02/README.md) refez a ligação das palmas no impacto e passou nos mesmos controles. A [varredura conjunta do sul](evidence/e1_mining_frame_integration_20261112/south01/continuous01/live02/native02/receipt01.json) confirmou contato nos 444 golpes admitidos, sem perder marcas existentes nem antecipar contato. O resultado cobre a reserva autoral de teste. A varredura do sudeste 2×2, as outras faixas e o kit dos demais minérios continuam em aberto.

A [instalação conjunta com oeste e noroeste](evidence/e1_mining_frame_integration_20261112/bundle01/follow02/native03/receipt01.json) fechou os sete vãos restantes do percurso arquivado. Em 256 gestos, os 128 acertos tiveram marca. Outros 992 quadros foram verificados em janela. A [repetição a 30 e 144 Hz](evidence/e1_mining_frame_integration_20261112/bundle01/follow02/rates01/receipt01.json) conservou os resultados em mais 512 gestos. Os ensaios focais de [oeste](evidence/e1_mining_frame_integration_20261112/west_gap04/README.md) e [noroeste](evidence/e1_mining_frame_integration_20261112/northwest01/README.md) confirmaram as posturas e os controles adicionais. A [bancada sudeste 2×2](evidence/e1_mining_frame_integration_20261112/southeast01/large02/README.md) encontrou uma correção para 40 dos 56 vãos em raster. Os outros 16 precisam de recortes dos antebraços. A [cópia isolada no Godot](evidence/e1_mining_frame_integration_20261112/southeast01/large02/native01/receipt01.json) confirmou os 40 reparos por teclado, 268 acertos preservados e os 16 vãos que pedem recorte. Os [dois recortes integrados](evidence/e1_mining_frame_integration_20261112/southeast01/large02/live01/native01/receipt01.json) fecharam esses 16 vãos. Todos os 324 golpes admitidos na varredura sudeste 2×2 tiveram contato. A [regressão](evidence/e1_mining_frame_integration_20261112/southeast01/large02/live01/regressions01/receipt01.json) preservou 1.080 posições do 1×1 e 256 gestos das rotas conjuntas. A captura revelou antebraços retos e pele exposta demais. As [mangas revisadas](evidence/e1_mining_frame_integration_20261112/southeast01/large02/cuffs02/README.md) reduziram essa exposição e repetiram a [prova de 324 contatos](evidence/e1_mining_frame_integration_20261112/southeast01/large02/live01/native02/receipt01.json), com 62 novos quadros em janela. As demais faixas precedem a publicação.

A [varredura norte](evidence/e1_mining_frame_integration_20261112/north01/README.md) mediu 960 posições no cobre 1×1 e 2×2. Duas posturas por tamanho tiveram vão em todos os níveis e nas duas artes. O primeiro vão de cada rota foi repetido com seleção e dano corretos, sem marca. O próximo ensaio preserva a preparação de costas e cobre os alcances em sentidos opostos nas duas reservas.

A [varredura das faixas leste, oeste e sudoeste](evidence/e1_mining_frame_integration_20261112/continuous01/joint03/README.md) mediu 3.027 posições. No leste, todos os golpes admitidos nessas faixas tocaram. No sudoeste, os [novos alcances](evidence/e1_mining_frame_integration_20261112/southwest01/continuous02/README.md) fecharam os 136 vãos medidos, preservaram 824 acertos e repetiram 62 quadros em janela. No oeste, o [ajuste do cobre 2×2](evidence/e1_mining_frame_integration_20261112/west_gap04/continuous01/README.md) fechou os cinco vãos por nível na célula (18, 20). O [recolhimento](evidence/e1_mining_frame_integration_20261112/west_gap04/continuous01/recovery01/README.md) eliminou o salto de 9,9 px da mão na troca de pose. A [instalação no controlador de ensaio](evidence/e1_mining_frame_integration_20261112/west_gap04/continuous01/recovery01/joint01/native01/receipt01.json) passou 12 sessões por teclado e 156 quadros em janela. Os [256 gestos da regressão](evidence/e1_mining_frame_integration_20261112/bundle01/follow02/west_reach01/receipt01.json) mantiveram as 128 marcas e as mesmas transações.

O [alcance norte integrado](evidence/e1_mining_frame_integration_20261112/north01/pose01/README.md) fechou os 32 vãos das quatro posturas medidas. O 2×2 passou a usar a preparação curta nesses acertos e o 1×1 ajusta o aço em 1 px no impacto. Os 688 acertos anteriores e 240 gestos livres ficaram iguais. As duas reservas passaram por teclado nos três relógios e em 62 quadros em janela.

O [alcance noroeste de borda](evidence/e1_mining_frame_integration_20261112/northwest01/w03_reach01/README.md) passou em 840 golpes no controlador conjunto, com três alcances, quatro níveis, dois contornos e 20 vizinhos preservados. A primeira captura mostrou que a preparação se afastava da borda inferior esquerda. Na célula frontal (30, 11), o [novo giro](evidence/e1_mining_frame_integration_20261112/northwest01/w03_reach01/front01/README.md) fechou os 14 vãos nos quatro níveis. A prova conjunta repetiu 1.128 golpes a 30, 60 e 144 Hz e as capturas focadas mostraram as duas mãos no cabo nos extremos. O [nordeste integrado](evidence/e1_mining_frame_integration_20261112/northeast01/continuous02/reach01/recovery01/README.md) fechou as seis posturas medidas e verificou a continuidade do recolhimento. Os apoios projetados sem opção de impacto seguem em revisão por aproximação. As [rotas conjuntas](evidence/e1_mining_frame_integration_20261112/bundle01/follow02/northwest_front01/receipt01.json) preservaram os 256 gestos anteriores.

A classificação nordeste repetiu 106 apoios projetados no piso 1. A colisão do cobre 2×2 bloqueou 18 posições. O suplemento corrigiu os 88 apoios que chegam à célula (17, 3): 72 com recortes de mão e 16 com giro adicional de 2°. As capturas da lunar confirmaram que o aço continua visível no mesmo quadro quando a pedra quebra. O controlador conjunto repetiu os apoios e a rota anterior nos quatro níveis. [Classificação](evidence/e1_mining_frame_integration_20261112/northeast01/continuous02/reach01/attainability01/README.md) · [Piloto e integração](evidence/e1_mining_frame_integration_20261112/northeast01/continuous02/reach01/attainability01/pilot01/README.md)

A preparação noroeste inferior esquerda ficou mais vertical e ganhou uma descida visível antes do impacto. Os 840 golpes da integração repetiram as marcas e transações da prova anterior. A matriz conjunta de 768 gestos passou a 30, 60 e 144 Hz nas oito vistas e nos quatro níveis. O jogo normal passou em 64 casos com o perfil publicado. [Revisão noroeste](evidence/e1_mining_frame_integration_20261112/northwest01/w03_reach01/direction01/README.md) · [Matriz e prova normal](evidence/e1_mining_frame_integration_20261112/bundle01/follow02/README.md)

A varredura de ferro e cristal 1×1 confirmou o vão sul na faixa +7 e pré-toques durante a preparação nordeste. O ajuste sul corrigiu oito vãos nos quatro níveis e manteve os 120 gestos livres sem transação. As capturas mostram contato com a inicial e quebra com a lunar. O pré-toque nordeste da cabeça da picareta ainda exige revisão de punho e trajetória. [Aproximações, reteste sul e diagnóstico nordeste](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/README.md)

A [matriz de aproximação 1×1](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/corridors01/README.md) percorreu 384 rotas por teclado até o primeiro bloqueio do próprio depósito. Registrou 3.728 contatos e 412 vãos visíveis no quadro de impacto, em 4.140 posições selecionadas. O leste +7 concentrou 64 vãos nos quatro materiais. Na [visada do cristal nordeste −7](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/sight_corner01/README.md), a amostragem perdeu duas interseções com a quina de um ferro vizinho e bloqueou só o passo intermediário. A [revisão noroeste](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northwest_shaft01/README.md) distinguiu projeção do cabo de pré-toque da cabeça. O [piloto inicial de punho nordeste](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/wrist_pilot01/README.md) ficou retido pela transição até o impacto. O [quadro intermediário do sucessor](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/wrist_bridge02/README.md) eliminou o pré-toque em 28 casos e preservou o impacto nas capturas. A integração precisa repetir as demais rotas e manter a sequência de cobre 2×2. O [piloto sudoeste 1×1](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/southwest_reach01/README.md) corrigiu os 64 vãos dessa vista em quatro materiais e preservou 4.076 testemunhos da matriz. Ferro inicial e cristal lunar passaram em janela com dano e marca únicos.

A [candidata conjunta](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined01/README.md) reuniu leste, sudoeste e visada. Recuperou 128 contatos, bloqueou oito golpes através do ferro vizinho e manteve 3.852 contatos em 4.132 posições admitidas. Restam 280 vãos. O cobre 2×2 repetiu os 64 impactos e o piso misto preservou as cinco tentativas após Continuar. As 69 transações da campanha coincidiram com a candidata anterior. A [primeira integração nordeste](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/wrist_integration01/README.md) ficou retida por desvios de empunhadura ou pré-toque fora da prova focal.

A [segunda rodada conjunta](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined02/README.md) recuperou 36 contatos sul e 24 oeste. Restam 220 vãos de impacto na matriz 1×1. O oeste passou em janela com dano e marca únicos. O [atlas de preparação nordeste](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/wrist_integration03/README.md) corrigiu, em bancada separada, 104 pré-toques de cobre, ferro e cristal e 52 de pedra. O [piloto sudeste](evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/README.md) recuperou separadamente os 84 impactos da vista, com quatro transações por teclado e oito replays 2×2. A revisão em janela e a integração continuam pendentes.

A [quarta rodada conjunta](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined04/README.md) integrou os 84 impactos sudeste, 156 correções de preparação nordeste e 64 impactos noroeste. A matriz fica com 72 vãos, todos em K2 nordeste. Sudeste e noroeste passaram em três golpes em janela. A campanha da terceira rodada manteve os 12 pisos e as 69 transações. O cobre 2×2 e o piso misto passaram na quarta rodada. No [diagnóstico K2 nordeste](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_diagnosis01/README.md), o maior ajuste exige uma pose de recolhimento para manter a ligação das mãos e o arco.

A [quinta rodada conjunta](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined05/README.md) fechou os 72 vãos nordeste e zerou a matriz de 60 Hz. A 30 Hz houve 2.092 contatos em 2.092 posições. As frações adicionais de 144 Hz expuseram 92 vãos em 9.496 posições. A campanha repetiu as 69 transações nos 12 pisos. O [laudo em janela do nordeste](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_recovery01/graphics01/README.md) reteve o recorte do braço e da perna traseira no ferro. A correção visual e o gate conjunto continuam abertos. A [varredura de duas sementes adicionais](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/seed_sweep01/README.md) expôs 612 vãos 1×1 na quarta rodada, dos quais a quinta fechou 240 no nordeste. No cobre 2×2 houve 620 vãos e 308 marcas na célula vizinha. Em 288 dessas marcas havia contato na célula selecionada. As outras 20 exigem ajuste de pose.

A [sexta rodada conjunta](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined06/README.md) recuperou 48 contatos a 144 Hz, incluindo 16 por vértice sudeste. Restam 44 vãos nessa matriz. As duas sementes 1×1 passaram de 612 para 316 vãos, e o recorte nordeste passou em janela no ferro. A marca de cobre 2×2 fica restrita à célula escolhida. O reteste da campanha está em execução e a candidata segue em bancada.

A [sétima rodada conjunta](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined07/README.md) fechou os 44 vãos restantes da matriz de referência. Passaram 2.092 contatos a 30 Hz, 4.132 a 60 Hz e 9.496 a 144 Hz. Cobre e pedra noroeste passaram em janela, com marca na célula e recompensa ao quebrar a pedra. Nas duas sementes adicionais, restam 216 vãos de 1×1 e 608 posições sem marca de cobre 2×2. Os três pilotos seguintes passaram separadamente e aguardam integração. A [campanha desta rodada](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined07/campaign01/receipt01.json) passou nos 18 capítulos, com 69 transações nos 12 pisos. O jogo normal mantém a família publicada.

A [oitava rodada](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined08/README.md) recuperou 24 contatos 1×1 e 128 marcas 2×2 nas duas sementes, com as posições e marcas anteriores preservadas. Restam 192 vãos 1×1 e 480 posições sem marca no cobre 2×2. O piso misto após Continuar passou em 707 verificações. A [campanha](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined08/campaign01/receipt01.json) repetiu as 69 transações dos 12 pisos e preservou os registros de Salvar e Continuar. O [piloto sul 2×2](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/southern_fractional01/k2_only02/README.md) recuperou outras 32 marcas em cópia privada e passou em janela.

A [nona rodada](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined09/README.md) fechou 124 vãos de 1×1 ao norte e 160 vãos de cobre 2×2. Restam 68 e 320, respectivamente, nas duas sementes. A matriz de referência manteve todos os contatos e o piso misto após Continuar passou em 737 verificações. O noroeste direito 2×2 e o sudeste 1×1 passaram em bancadas isoladas e aguardam integração.

Retomada em 20/11. A [prévia jogável da décima rodada](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined10/README.md) abre no cobre 2×2 com progresso separado. A rodada recuperou 28 contatos de 1×1 e 88 de 2×2, com os 15.720 contatos de referência preservados. A [integração seguinte](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined11/README.md) recuperou mais 216 contatos nos casos focados das duas sementes. As [últimas 32 lacunas de 1×1](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined12/receipt01.json) fecharam na integração. O [sudoeste 2×2](evidence/e1_mining_frame_integration_20261112/southwest01/seed_copper02/README.md) fechou os últimos 24 casos em prova separada, com 24 golpes pagos e as 544 marcas anteriores preservadas. A [família completa](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined12/final_holdout_receipt01.json) preservou as marcas anteriores da amostra final. O [ensaio pela cena normal em cópia isolada](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined12/release_rehearsal_receipt01.json) validou a seleção v4, dois golpes com marca e custo nas reservas 1×1 e 2×2 e a continuidade pelo Save5. A campanha pelo caminho normal encontrou uma perda de alcance no piso 1. Em (1072, 464), a picareta para ao sul na célula do personagem, embora o jogo atual aceite a pedra na célula (33, 15). A [comparação nativa da mira](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined12/release_cell_center_receipt01.json) mostrou cinco diferenças a partir do mesmo centro, inclusive com o ponteiro centralizado. Na [candidata com seleção pela grade](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined12/canonical_mining_native_receipt01.json), teclado e mouse escolheram os oito vizinhos esperados. O golpe ao sul consumiu 4 de energia, reduziu o cobre de 2 para 1 HP e manteve o alvo mesmo após mover o mouse. A ponta ainda ficou aquém do cobre nessa posição. O próximo aceite é completar o arco visual mantendo a célula escolhida e a mesma empunhadura. A [campanha diagnóstica](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined12/release_campaign_authored_diagnostic01.json) terminou 18 capítulos e 69 golpes com um percurso adaptado à seleção anterior. A ativação na pasta principal permanece pendente.

A correção sul fechou o vão visual de 3 px no cobre 1×1. Os 24 golpes por teclado e mouse passaram nos quatro níveis a 30, 60 e 144 Hz, com uma marca e custo de 4 de energia por golpe. Nas quatro diagonais, 12 golpes em depósitos gerados também tiveram contato visível. A mira da picareta V4 agora orienta o golpe pela célula quando a entrada vem do mouse ou do toque. Havia 52 divergências de direção em 120 posições acessíveis de ponteiro. Com o ajuste, as 120 mantiveram a vista da célula, sem mudar a seleção nem o resultado da enxada. Mouse e toque simulado confirmaram uma marca, dano e custo únicos na regressão sul. [Sul](evidence/e1_mining_frame_integration_20261112/south01/canonical_contact01/README.md) · [Diagonais](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined12/canonical_mining_diagonals_receipt01.json) · [Mira e contato juntos](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/pointer_heading01/pointer_heading_receipt01.json) · [Revisão da recolha sul em movimento](evidence/e1_mining_frame_integration_20261112/south01/canonical_contact01/review_motion01/README.md)

O ensaio em quatro pisos procedurais cobriu as oito vistas e os quatro níveis em depósitos 1×1. Os 32 golpes passaram em dano e custo. Em 30, a ponta encontrou o depósito e o efeito apareceu na célula certa. O cristal do piso 10 ainda tem dois vãos com a picareta lunar, 5,83 px no sudeste e 2 px no sudoeste. [Matriz de 32 golpes](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined12/canonical_mining_family32_receipt01.json)

A correção dos dois contatos da lunar usa o punho já desenhado no sudeste e move a ferramenta e as mãos juntas no sudoeste. A matriz repetiu 32 golpes com 32 marcas. Os 30 casos anteriores conservaram os mesmos resultados. Os dois gestos também passaram em outros cristais de uma segunda semente, com empunhadura contínua e retorno à pose de recolha original. [Repetição da família e empunhadura](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined12/canonical_mining_crystal_grip_receipt01.json)

A campanha automatizada com a mira pela grade, o contato sul e os dois ajustes do cristal completou os 18 capítulos, os 12 pisos da mina e o primeiro combate no Abismo das Memórias. O save isolado foi restaurado e o perfil normal ficou intacto. [Campanha completa](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/pointer_heading01/grid_campaign_receipt01.json)

No cobre autoral 2×2 gerado, o ensaio percorreu as quatro células. Os 20 golpes passaram em HP e custo. O ajuste de pulso no nordeste de (30, 12) preservou as 15 marcas antigas e repetiu a nova marca nos quatro níveis. A amostra principal ficou com 16 de 20 marcas. Naquela rodada ficaram sul e sudeste em (30, 11), nordeste em (29, 12) e noroeste em (30, 12), com vãos que exigem alcance adicional. [Laudo do cobre 2×2](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/rectangular_copper01/README.md) As pedras autorais 2×1 e 1×2 passaram em 16 golpes nos quatro níveis, a 60 Hz, com centro na reserva e marca na célula escolhida. O ensaio registrou as fontes em memória e reaproveitou o clipe profundo ao sul da 2×1. Cobriu o sul da 2×1 e o leste da 1×2 em arena privada. [Laudo das pedras retangulares](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/rectangular_stone01/README.md)

A pose sul de maior alcance tocou a célula (30, 11) do cobre 2×2 e preservou o lado esquerdo. Passaram oito golpes em teclado, com as duas células e os quatro níveis. A revisão offline confirmou as duas mãos ligadas ao corpo no contato e na recolha, com o apoio dos pés e as dimensões da picareta preservados. [Pose e revisão em movimento](evidence/e1_mining_rectangles_south_20261120/README.md)

Juntos, os ajustes sul e nordeste elevaram a amostra do cobre 2×2 de 15 para 17 marcas em 20 golpes, com as 15 posições anteriores preservadas. Restam o sudeste em (30, 11), o nordeste em (29, 12) e o noroeste em (30, 12). A candidata está em validação privada. [Ensaio dos dois ajustes juntos](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/rectangular_copper01/copper_south_ne_receipt01.json)

Na mesma reserva, as três correções passaram juntas. As 20 aproximações já percorridas foram repetidas nos quatro níveis a 30, 60 e 144 Hz. Os 240 golpes tiveram dano, custo único e marca na célula escolhida. As 204 marcas que já existiam ficaram nas mesmas posições. A amostra fixa usou os apoios registrados em caminhada e isolou a cadência de ação. [Matriz integrada de 240 golpes](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/rectangular_copper01/copper_rate_combined_receipt01.json)

A candidata reuniu os ajustes nas três direções e o apoio sul encontrado na caminhada a 144 Hz. O ensaio do cobre 2×2 somou 948 golpes com marca na célula escolhida. Foram 240 nos apoios da caminhada a 60 Hz, 240 nos apoios da caminhada a 144 Hz e 468 nas variações de até 2 px em torno dos três contatos. Cada grupo usou os quatro níveis e repetiu o golpe a 30, 60 e 144 Hz. A regressão de minérios 1×1 manteve as 32 marcas nas mesmas posições. O escopo do 2×2 é a reserva gerada examinada. A publicação aguarda a revisão visual integrada e as regressões da família. [Recibo final da amostra](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/rectangular_copper01/copper_completed_sample_receipt01.json)

**Fechamento em 20/11.** A revisão independente confirmou a célula, o custo e o contato dos 948 golpes da candidata nos quatro níveis e a 30, 60 e 144 Hz. A cópia privada passou pela importação padrão e exibiu os oito ângulos em escala de jogo. Aproximações por teclado até a colisão no cobre 2×2 e na pedra 1×1 produziram marca dentro da célula nos quatro níveis. Gesto vazio, oclusão de alvo, cancelamento, quebra, recompensa única e Salvar/Continuar passaram nos três relógios. A coordenação aceita o contrato do piloto e libera BL-012.03. [Importação e composição](evidence/e1_mining_release_verification_20261120/README.md) · [Parecer independente](evidence/e1_mining_release_verification_20261120/independent_contact_review01.md) · [Auditoria e controles](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/contract_final01/mining_integrated_contract_receipt01.json) · [Aproximação até colisão](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/contract_final01/mining_contact_edge_receipt01.json)

### BL-007.09 Alinhar o volume de ataque corpo a corpo à apresentação

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Gameplay, animação e QA

Depende de: BL-007.03, BL-007.05, BL-013.

Entrega: definir e provar um contrato próprio de volume de corte e volume vulnerável dos inimigos, coerente com a espada e o feedback apresentados. A revisão do piloto E encontrou acertos a distância e atrás do personagem pela regra legada de raio75/proximidade30. Consultar a referência autorizada para separar área lógica de dano e desenho; não copiar código/arte, esticar lâmina, ajustar ator/inimigo para passar ou usar pixels transparentes como autoridade. Preservar340ms, evento único120ms, custo5 ao iniciar, direção/tier/dano capturados, LOS, recuo e transações de recompensa. Qualquer mudança de alcance é explícita, com proposta e validação próprias antes de integração normal.

Concluído quando: piloto por input demonstra alcance frontal, lateral, traseiro, contato próximo, bordas e tamanhos de inimigos, inclusive posições atuais de IA, paredes e quinas; captura distingue posição anterior ao recuo e consequência posterior. Gesto livre, custo no vazio, pausa/cancelamento,30/60/144Hz e delta atravessando o evento, troca de equipamento e prêmio único preservados. Revisão independente aceita a regra e sua leitura visual antes de expandir a família da espada; domínio afetado completo e regressão precedem publicação. Animações de ataque dos monstros, balanceamento e profundidade do combate continuam nas fases E2/E4 já previstas.

Origem30/10: [QA do piloto espadaE](evidence/e1_sword_e_Main_20261030/independent_Main_review01/review01.json),2485 controles sem falhas técnicas, com retenções SWORD-E-NATIVE-CONTACT-READABILITY-01/02. O teste aprovou a preservação do legado, não sua qualidade. Este cartão não reabre fontes corporais aceitas nem aprova outras vistas; BL-011.04 e a fatia de combate exigirão este contrato resolvido.

Progresso30/10: o [piloto candidato](evidence/e1_melee_contact_contract_20261030/pilot01/decision01.json) troca explicitamente75/30 por cápsulaE própria e corpo lógico do slime, mantendo120/340ms, custo5, IA e recibos. Versão01 passou36casos/10guardas lógicos e12casos/479capturas, mas a revisão independente reproduziu ponto de impacto1ULP fora do corpo mundial em fração específica. O sucessor02 usa um único referencial mundial, passou9069controles lógicos/5029gráficos e os mesmos36/12casos/10guardas, porém contraprovas independentes ainda encontraram14 divergências de fronteira por arredondamento intermediário. Ambas as tentativas e12 erros separados de reconstituição das fixtures do QA permanecem preservados; não são gates de publicação. O [sucessor03 recebeu aceite geométrico independente](evidence/e1_melee_contact_contract_20261030/independent_geometry_review01/review03.json):227controles/41oráculos racionais sem divergências, dados da cápsula/corpo preservados e precisão escalar maior nos cálculos intermediários. Main03 passou9087/5047controles lógicos/gráficos,36/12casos,10guardas e479PNG; a revisão encontrou um efeito de acerto sobrevivendo ao cancelamento por mapa, sem captura anterior desse instante. O [sucessor visual04 recebeu aceite independente](evidence/e1_melee_contact_contract_20261030/independent_Main_review01/review04.json):9092controles lógicos,36casos/10guardas e regressão gráfica focal480/0 com controle03,6originais/6ROIs. Os12pixels do efeito cancelado antigo desapareceram no sucessor, com fundo local igual; não se afirma nova bateria479 de04. A [coordenação aceitou o incremento privado E/starter/slime](evidence/e1_melee_contact_contract_20261030/pilot01/coordination_acceptance04.json), mantendo outras vistas/materiais/espécies, produção e publicação abertos. A [galeria dos seis frames do slime](evidence/e1_melee_slime_body_20261030/handoff01.json) passou tecnicamente e permite revisar o envelope estável; ela não certifica contorno exato de cada squash/folha. Nenhum ataque ou perfil novo foi publicado no Main normal.

Atualização corrente30/10: [E/inicial nas quatro espécies](evidence/e1_melee_species_Main_20261030/coordination_acceptance01.json) e [E×4 no controlador](evidence/e1_sword_E_materials_Main_20261030/coordination_acceptance01.json) receberam aceites privados por evidências compostas. A primeira GPU do E×4 teve quatro falhas do oráculo sempre-vermelho; a segunda preservou Main/observador/fontes e validou as fases nativas. CPU01 e sua inversa mantêm12239/0 lógicos; GPU02 fez5868/0,12casos/4grupos/112PNG. Ainda faltam sete vistas, extração de runtime com efeitos limitados e publicação da família completa.

**Compatibilidade da espada.** A [ponte privada](evidence/e1_sword_rod_net_bridge_20261112/smoke_review01.json) executou espada no controlador que já seleciona vara e rede. A [bancada do layout combinado](evidence/e1_sword_rod_net_bridge_20261112/layout_smoke04_review01.json) passou em sete casos. Na [primeira regressão privada da espada](evidence/e1_sword_rod_net_bridge_20261112/regression_native01.zip), os 219 controles de entrada passaram. O [reteste](evidence/e1_sword_rod_net_bridge_20261112/regression_followup01.json) confirmou o bloqueio pela linha de visão com o obstáculo no mapa correto. Na campanha, o jogador automatizado iniciou 102 de 108 golpes pagos fora da lâmina e perdeu no capítulo 5 de 18. A [retomada focal do piso 2](evidence/e1_campaign_sword_floor2_20261112/headless_review01.json) derrotou os dois slimes restantes com quatro golpes por teclado, quatro acertos e dois recibos. O percurso começou na entrada gerada do piso. A [campanha automatizada com combate por teclado](evidence/e1_campaign_sword_input_20261112/diagnostic_review01.json) passou os 18 capítulos, 12 pisos da história, entrega a Rony e o primeiro piso do Abismo no perfil de diagnóstico. Foram 142 golpes pagos e quatro sem alvo no instante de contato. A [campanha com o layout e a rede 03](evidence/e1_campaign_sword_input_20261112/layout_net03_review01.json) repetiu os 18 capítulos com as mesmas 15 lutas e os mesmos resultados de contato. Um [ensaio temporário pela cena normal](evidence/e1_sword_local_rehearsal_20261112/scene_native02.json) selecionou espada, layout, vara e rede pelos leitores normais e passou os sete cenários, com 10 capturas. A [campanha pela seleção normal](evidence/e1_campaign_sword_input_20261112/normal_scene_touch_native01.json) completou os 18 capítulos, 12 pisos da história, primeiro piso do Abismo e entrega a Rony. Os 142 golpes pagos e quatro contatos sem alvo repetiram a execução privada. O ensaio restaurou os arquivos do jogo e o progresso isolado. Os [retestes de integração](evidence/e1_sword_full_gate/focal_consumers01_02.json) atualizaram a referência do Main no leitor de teste da rede e passaram nas cinco suítes. A [prova gráfica de toque com espada](evidence/e1_sword_local_rehearsal_20261112/sword_touch_native01.json) confirmou que só o segundo dedo inicia um golpe e que soltar os dedos não repete o custo. A [família completa entrou no jogo normal](evidence/e1_sword_full_gate/local_sword_release01.json) após 84 suítes e a restauração dos 31 relatórios protegidos. O teste gráfico depois da instalação passou 308 verificações em sete cenários, com dez capturas. O golpe resolve pelo volume da lâmina aos 120 ms, preserva o custo único de 5 de energia e bloqueia dano através de paredes. A revisão da legibilidade de todas as famílias continua em BL-011.04.

### BL-007.10 Alinhar a captura de insetos à abertura da rede

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Gameplay, animação e QA

Depende de: BL-007.03, BL-007.05, BL-013.

Entrega: substituir explicitamente a seleção legada de raio68/proximidade12 por um contrato próprio que corresponda à abertura apresentada. Sem minigame, captura pelo cabo, alfa como autoridade ou inseto recolhido atrás do personagem por exceção de distância. Preservar gesto livre,320ms, contato único160ms, recuperação360ms, pré-checagem3, custo3 apenas no acerto, posição/espécie atuais, capacidade e remoção idempotente. Direção/tier/região permanecem capturados; revisão de volume e desempate deve ser explícita antes de integração.

Concluído quando: positivos junto à abertura, limites, vazio, insetos próximos demais/distantes/laterais/traseiros, movimento atual, LOS, nearest/empates e ciclo de vida passam em30/60/144 e delta atravessando contato; imagem mostra desaparecimento junto da boca. Fonte, vistas/materiais da família e revisão independente aceitos antes de publicação completa. Erro não cobra energia; pausa/mapa/título/troca não duplicam captura. Avaliar a facilidade de posicionamento, sem ampliar raio silenciosamente para salvar fixtures antigas.

Origem30/10: o [piloto Main legado da rede](evidence/e1_net_e_Main_20261030/root_contact_review01/review01.json) passou8870/5298controles,27/9casos e8guardas,129PNG, mas foi retido visualmente: front24/side6/behind6 desaparecem longe da abertura. A [proposta independente](evidence/e1_net_e_Main_20261030/opening_contract_review01/proposal01.md) e a [decisão de protótipo puro](evidence/e1_net_e_Main_20261030/opening_contract_review01/coordination_decision01.md) usam abertura10/corpo3 no evento160 e nearest até a boca. Até front60 do lote antigo fica fora; não inflar o perfil para preservá-lo. Ainda não há aceite de helper, Main novo, demais vistas/tiers ou publicação normal.

Atualização corrente30/10: o [helper puro365/0](evidence/e1_net_opening_contract_20261030/coordination_acceptance01.json) e o [Main privado novo](evidence/e1_net_opening_Main_20261030/root_Main_review02/review02.json) foram aceitos somente no incremento E/inicial. Novos positivos desaparecem junto da boca; quatro sucessos remotos legados viram recusas explícitas. Nativo10468/5963,33/11casos,8guardas e144PNG; fonte e cauda de transação preservadas. A [abordagem por input no bosque intacto recebeu aceite delimitado](evidence/e1_net_natural_approach_20261030/root_review02/review02.json),1592/1611controles e9PNG. A sonda confirmou que o desenho nativo adicionava apenas stable_index nos29props;02 verifica tipo/ordem e compara todos os demais campos intactos. O teste anterior permanece falho/preservado. Expansão de fontes pode seguir; facilidade humana/global, demais vistas/tiers e publicação permanecem abertas.

Atualização11/11: o feedback reabriu a animação de toda a família. No [ensaio W/SE/SW](evidence/e1_resume_20261111/review01.json), a distância da mão à boca no contato SE/SW chega a46,35px, contra46,16px de altura visível do herói em repouso. A nova ação desce a boca suavemente por cima do inseto, como encaixar a rede numa estaca vertical. O [piloto SE de fonte](evidence/e1_net_se_vertical_20261111/root_source_review01.json) reduziu a distância mão–boca para23,15px, com apoio do corpo e recolha. Recalibrar a captura pela nova boca e verificar aproximação, malha e fluência no bosque antes de expandir.

Revisão do gesto da rede: elevar o aro acima do inseto e abaixá-lo suavemente, como quem passa o aro por cima de uma estaca vertical. A preparação com cotovelo flexionado, a empunhadura contínua, o apoio do corpo e a proporção do cabo entram no aceite das oito vistas. A [comparação da versão privada](evidence/e1_net_descent_review/README.md) indicou prioridade para S/SE/SW e revisão da preparação E/W. Conferir em animação a 1×/2× e validar captura e erro no bosque. Qualquer mudança no aro no momento do contato exige rever junto a área de captura. A publicação da rede depende deste aceite e das regressões da família completa.

O [novo ciclo combinado](evidence/e1_net_descent_review/combined_candidate01/gesto_2x.gif) traz cinco preparações altas e preserva as três de costas. A abertura e o tempo de contato foram preservados nas oito vistas. A [prova no bosque](evidence/e1_net_descent_review/combined_candidate01/native_summary01.json) passou em 24 percursos a 30/60 Hz, com 152 capturas. A bancada do perfil conferiu a cadência a 30/60/144 Hz e as 88 texturas importadas. A publicação ainda depende de integração e regressões com o controlador normal. O aviso de captura sobre o herói foi registrado em BL-011.04.

O [controlador candidato](evidence/e1_net_normal_support_20261112/main_smoke_review02.json) passou o ensaio em memória no sul e no norte, em quatro percursos e 40 capturas adicionais. O sul validou a nova preparação; o norte validou a captura no eixo com o código da vara presente. Próximo passo é validar a seleção no jogo normal e executar as regressões.

O [ensaio com os dois seletores normais](evidence/e1_net_normal_support_20261112/combined_rehearsal01.md) passou no lago e no bosque, incluindo troca durante recuperação, pausa e restauração de progresso. A primeira rodada das cinco regressões da rede parou no teste de movimento por erro na construção de uma lista tipada.

O [reteste das cinco regressões](evidence/e1_net_normal_support_20261112/combined_changed5_review02.json) passou com os dois perfis selecionados, incluindo toque, movimento, integração, atalhos e captura no aro a 30/60/144 Hz. A [auditoria completa](evidence/e1_net_normal_support_20261112/rod_net84_independent_review01.json) conferiu as 84 suítes e a restauração das 31 saídas protegidas. O [gate de ativação](evidence/e1_net_normal_support_20261112/local_release_gate01.json) confirma a rede e a vara selecionadas no jogo normal. O aviso de captura sobre o herói segue em BL-011.04.

**Reabertura por feedback de Sammy.** O gesto de captura deve descer o aro suavemente sobre o inseto, como se a abertura passasse por uma estaca vertical. No [piloto sudeste](evidence/e1_net_vertical_retake/README.md), braço, mão e ferramenta foram redesenhados juntos. A distância mão–aro no contato passou de 24,80 a 21,05 px e o polígono acompanhou a nova boca. A captura real e os gestos sem acerto passaram a 30, 60 e 144 Hz. O [piloto norte](evidence/e1_net_north_flow_20261112/native_review01.json) também passou a 30, 60 e 144 Hz com elevação e recolha revistas e abertura preservada. O [piloto sul](evidence/e1_net_south_short_20261112/handoff01.md) usa o aro menor, a flexão do quadril e o apoio dos dois pés. Passou a 30, 60 e 144 Hz. As três vistas passaram a 60 Hz no [mesmo perfil privado](evidence/e1_net_vertical_retake/combined_receipt02.json). As cinco vistas seguintes completaram a [família 03](evidence/e1_net_vertical_retake/combined_receipt03.json). As 24 execuções no bosque passaram em 7.112 verificações, com 162 originais gráficos. O [ensaio temporário da ativação](evidence/e1_net_retake_release_20261112/native_changed5_receipt01.json) passou as cinco suítes afetadas e restaurou o ponteiro e os 31 relatórios. A [primeira execução integral](evidence/e1_net_retake_release_20261112/full84_attempt01_review.json) passou as 84 suítes e foi retida pelo arquivo da bancada normal criado durante o ensaio. O [reteste integral](evidence/e1_net_retake_release_20261112/local_release_gate03.json) passou as 84 com fontes estáveis e 31 relatórios restaurados. O seletor normal passou em S e N com 442 verificações, 40 capturas e progresso isolado. A família 03 entrou com a bateria v12 e continua ativa no comando padrão após a correção do toque. A [prévia em movimento](evidence/e1_net_vertical_retake/family03/gesto_2x.gif) e a [trajetória autorada](evidence/e1_net_vertical_retake/family03/trajectory.json) mostram a descida em todas as vistas. Na projeção em tela, o centro do aro desce entre 26,86 e 41,12 px no mesmo eixo horizontal, da pose alta ao contato. O aviso de captura segue em BL-011.04.

**Critério de animação confirmado no reteste.** Erguer o aro, alinhar a abertura acima do inseto e baixar a rede suavemente, como se ela encaixasse numa estaca vertical. A mão conduz o cabo, o cotovelo acompanha a descida e a captura ocorre quando a abertura envolve o alvo. A proporção da rede e a fluidez da preparação e do recolhimento devem ser conferidas no ciclo inteiro a 1× e 2×. Na família ativa, as poses de descida mantêm o aro na mesma coluna até o contato, com a altura diminuindo em cada pose. O [reteste na cena normal](evidence/e1_net_vertical_retake/normal_forest01/descent_recheck01.json) passou as oito direções a 30, 60 e 144 Hz, com 24 capturas, 24 tentativas fora do aro e 96 gestos no vazio.

O ensaio no bosque confirmou o gesto na cena normal em oito direções a 30, 60 e 144 Hz. Em cada percurso, o aro desceu sobre o alvo, o inseto dentro da abertura foi registrado uma vez, e o gesto no vazio ou ao lado do inseto ficou sem custo. O registro aparece na interface sem texto flutuante sobre o herói. Foram 6.780 verificações e 24 capturas de insetos, com progresso isolado. A avaliação em movimento usa a prévia gráfica da mesma família. [Relatório da cena normal](evidence/e1_net_vertical_retake/normal_forest01/receipt01.json) · [Prévia 2×](evidence/e1_net_vertical_retake/family03/gesto_2x.gif)

A [revisão em janela da rede no jogo normal](evidence/e1_net_vertical_retake/normal_forest01/visual01/receipt01.json) verificou 162 imagens nas oito direções a 30 Hz. O aro é elevado, desce sobre o inseto e volta para perto do corpo. O [reteste após o feedback](evidence/e1_net_vertical_retake/normal_forest01/playback01/playback_receipt01.json) passou 6.780 verificações no mesmo controlador. As imagens estão disponíveis [no ritmo do jogo](evidence/e1_net_vertical_retake/normal_forest01/playback01/rede_ritmo_do_jogo_2x.gif) e [em câmera lenta](evidence/e1_net_vertical_retake/normal_forest01/visual01/rede_no_bosque_2x.gif). A família ativa pode ser testada com `./tools/play.ps1` na pasta principal do projeto. A cópia isolada de persistência `e1-save5-consumers` antecede essa animação.

O reteste do gesto de estaca na versão principal repetiu as 6.780 verificações. Em todas as direções, a mão conduz o cabo enquanto o aro desce sobre o mesmo ponto até envolver o inseto. No contato, a distância da mão ao centro do aro varia de 12,78 a 21,79 px para um herói de 47 px. A prévia em janela usa o mesmo perfil validado e a reprodução no ritmo do jogo é idêntica à registrada. [Medição da trajetória](evidence/e1_net_vertical_retake/family03/trajectory.json) · [Prévia e reteste no bosque](evidence/e1_net_vertical_retake/normal_forest01/playback01/playback_receipt01.json)

### BL-008 Proteger persistência e identidade da sessão

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Engenharia

Depende de: BL-001, BL-005, BL-007.

Entrega: preservar saves v1/v2/v3 e preparar evolução de inventário, NPCs e dungeons com IDs estáveis. Mostrar versão da sessão em diagnóstico acessível, sem termos internos no fluxo comum.

Concluído quando: novo jogo, continuar, backup e falha de escrita são recuperáveis; nenhum save de teste toca o perfil do jogador; mudanças de gerador não aplicam deltas ao objeto errado; não há perda de item ou progresso após ações, portas ou derrota.

Registro 20/10/2026: salvar/continuar no piso 2 está coberto pelo novo percurso, sem mudar schema v3. A revisão também identificou risco preexistente: coleta/mineração pode remover o recurso e cobrar energia antes de verificar falha de Game.add em pilha cheia; dinheiro de baú não usa o mesmo limite. Tratar com BL-045, incluindo transação/capacidade, antes de encerrar persistência. Verificador: QA; nenhuma correção desse caso alegada neste lote.

Registro 20/10/2026, encerramento funcional: save v4 preserva leitura v1/v2/v3, identidade/HP/remoção por piso e recuperação de gerador sem reaplicar deltas; versões futuras não são substituídas por backups antigos. Recursos, guardião, pesca/rede, galinha e circuito usam commits completos. Recompensas inevitáveis sem capacidade ficam guardadas e são consultadas/recolhidas pela mochila. [Entrega e limites](evidence/2026-10-20_e1_base_funcional.md), [32 suítes r1](evidence/2026-10-20_e1_functional_regressions_r1.json), [recursos](evidence/2026-10-20_e1_resources.json) e [save r1](evidence/2026-10-20_e1_save_v4.json). Revisão cruzada: QA/coordenação; fluxo de loot com64 eventos, acesso com6.938 eventos e18/18 marcos lógicos passaram. Revisão adicional corrigiu dívida com recibo máximo durante recuperação: chave arquivada passa a tamanho fixo por hash; reteste de save164 e recursos252 passou. Notificações de foco/suspensão e falha de escrita têm17 verificações isoladas. Nenhuma prova em aparelho/exportação é atribuída a este cartão; sistemas futuros ampliam schema mediante seus próprios contratos.

### BL-009.01 Atravessar dungeons pelo movimento e retornar com segurança

Etapa: E1 | Prioridade: P0 | Estado: Concluído | Responsável: Gameplay e QA

Depende de: BL-002, BL-005.02, BL-007.02.

Entrega: entrada, descida/ascensão por volumes físicos, permissões narrativas, cooldown/latches e retorno sem ciclo de teleporte; elevador continua escolha opcional por interação.

Concluído quando: título → Rony → mina → piso 2 → salvar/continuar → superfície passa com entrada normal sem posição/flags injetadas; chegar na escada não causa retorno imediato.

Registro 20/10/2026: [percurso e condições](evidence/2026-10-20_dungeon_input.md). Verificador: QA, revisão independente de latch pelo coordenador; regressão cobre sair/reentrar durante cooldown. Partida de teste isolada; não valida descoberta humana.

### BL-009.02 Dar forma e orientação funcional à entrada

Etapa: E1 | Prioridade: P0 | Estado: Concluído | Responsável: Mundo e engenharia

Depende de: BL-002, BL-005.02.

Entrega: blockout de caverna com boca escura, pilares, trilhos, luz, nome e caminho; bloqueio comunica Rony/condição de forma consistente com colisão; placas em Lunavale e Pedra Clara.

Concluído quando: marco, aviso e colisão correspondem; herói aparece na aproximação e a passagem aberta funciona sem E. Registrar que o blockout precisa de arte final na fatia.

Registro 20/10/2026: [capturas e fixtures](evidence/e0_review.json); oclusão da aproximação corrigida após revisão. Verificadores: mundo e coordenador. Não houve geração de arte nem aprovação artística do conjunto; a composição final depende de BL-010/012/013/015.

### BL-010 Definir a direção artística de Lunavale

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Direção de arte

Depende de: BL-005, BL-006.

Entrega: guia com câmera top-down oblíqua coerente, faces visíveis, escala do herói, densidade de pixel, materiais, paleta, luz, vegetação, arquitetura e composição. Definir o ângulo por referências e cena-alvo; não escolher graus arbitrários ou misturar isometria com vista frontal.

Concluído quando: uma prancha e uma cena com herói, duas construções, árvore, arco, água, solo e objeto interativo parecem do mesmo jogo a 1×; direção revisada por responsável distinto da geração e comparada ao gosto de Sammy. O acervo antigo está classificado entre compatível, retrabalhar e substituir, com evidências. Reutilização incompatível não é aceita por conveniência.

Registro20/10/2026: [piloto e triagem](23_direcao_e_piloto.md) aceitos por QA independente e coordenação, comparando as capturas reais de Miaupocalipse. Casa/oficina frontais, árvore ornamental, arco, solo/água e poço operável em bancada isolada formam uma direção coerente.149 verificações geométricas e percurso contínuo27,1s/813 quadros, sem saltos de posição após o spawn. Manifest SHA330b047c184e7cc860375ac6aee750aed952c2cba9cbea4ff5a0d4b938bc813f; fontes/derivações/rejeições/receitas e custo79 incluídas/US$0 preservados. Parecer não aprova o cenário global nem árvore madura. Herói ainda se oculta por completo no telhado/copa, escala47/56 é candidata e o filme não encosta na margem: limites explícitos para BL-013, antes de liberar animação/kit. Não há aprovação artística expressa de Sammy atribuída ao parecer dos agentes.

### BL-011 Refazer e estabilizar animações do herói e ferramentas

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Animação e gameplay

Depende de: BL-003, BL-007, BL-010, BL-013.

Entrega: idle, andar, corrida, dash e ações nas oito direções, com corpo, ferramenta e efeitos coordenados. Padronizar mãos, pivô nos pés, pontos de contato e camadas da arma atrás/à frente do corpo. Compartilhar movimento entre variantes da mesma família; corte, golpe pesado, verter, lançar/recolher e baixar o aro da rede sobre o inseto precisam de gestos adequados, sem forçar todos a um único golpe. Integrar primeiro um piloto lateral e outro frontal/traseiro difícil, com ferramenta e alvo reais; só depois completar direções e tiers.

Concluído quando: ciclos mostram apoio, passagem, apoio oposto e emenda contínua, com volume estável e transição natural para repouso; não há pernas presas abertas, deslizamento, saltos de escala, ferramenta solta, empunhadura invertida ou contato fora do alvo. Não usar reescala por quadro para disfarçar desenho inconsistente. Variantes e tiers de uma família compartilham a ação com a ferramenta correta. Dash é reconhecível pelo corpo sem depender só de rastro e velocidade. Rever em vídeo contínuo, 1×, oito direções, trocas, pausa e 30/60/144 atualizações. O sistema permite nova arma da família sem redesenhar toda a ação do herói.

Aceite em 20/11/2026 após BL-011.04. O parecer de locomoção verificou alternância de apoio, escala e retorno ao repouso nas oito direções. Em 20.290 verificações e seis vídeos 1×, a amostra cobriu caminhada, corrida, parada, dash, pausa e colisão a 30, 60 e 144 Hz. O dash comunica impulso e recuperação pelo corpo. A 30 Hz, uma pose intermediária de 24 ms na recuperação pode passar entre quadros. As 64 paradas publicadas mantêm suas fontes, e as ações e variantes cumprem os testes do controlador integrado. [Locomoção](evidence/e1_locomotion_closure_20261120/README.md) · [Parecer de coordenação](evidence/e1_locomotion_closure_20261120/review_coordination01.md) · [Revisão das ações](evidence/e1_joint_tool_route_20261112/integrated_review01/README.md)

Registro 20/10/2026: alcance desenhado de enxada/picareta inferior à distância mão→alvo no golpe para baixo. Correção funcional de BL-007 não resolve o encaixe. Próxima execução deve definir pose, empunhadura e contato no piloto, depois de câmera/direção; não esticar o bitmap a cada quadro como remendo. [Diagnóstico e captura](evidence/2026-10-20_tools_and_handoff.md).

### BL-011.01 Fixar intenção e provar o gesto piloto com contato

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Animação e gameplay

Depende de: BL-003, BL-007, BL-010, BL-013.

Entrega: intenção imutável para trabalho de solo e mineração, direção em oito setores, origem, região, família e tier. Pelo contrato posterior de grade, a célula é vizinha da célula dos pés; o ponto a25 unidades serve à apresentação. Picareta captura a intenção da célula e revalida seu ocupante no contato, sem autoapontar para outro recurso. Integrar enxada E e depois S/N, corpo desarmado, duas mãos e ferramenta separada com vistas autorais. Vara, espada e rede conservam seus domínios de alcance e varredura.

Concluído quando: preview e efeito usam a mesma intenção; piloto E aprovado no motor antes de S/N e ambos antes das outras direções. Ponto útil da enxada comunica o trabalho; no contrato posterior de grade, a picareta afeta o ocupante da célula indicada, e a superfície fornece somente apresentação. Os registros anteriores abaixo conservam seu contrato e fontes históricos. Troca de tier/slot não altera golpe ativo; cancelamento/alvo removido não redireciona o contato. Não há reescala por quadro ou reposicionamento do herói para encaixar a arte. Verificador: QA distinto da geração, com vídeo1× e fonte/hash/custo.

Registro 20/10/2026, intenção funcional: `WorkIntent` captura origem, direção, região, família, tier e sequência; solo e mineração usam o mesmo ponto de trabalho no preview e contato. Mineração captura ID e face, sem redirecionamento, e cancela se a origem mudar além de 0,01 unidade. [Rodada independente](evidence/e1_work_contact/README.md): 620 verificações de contato e 406 eventos em 30/60/144 atualizações, integração dos 12 pisos e campanha 18/18; fontes estáveis. O planejador do teste recebeu uma correção de navegação para sair de uma célula arredondada inválida por caminhada real. Não houve relaxamento da geometria do jogo. Esses resultados usam o perfil mineral provisório e não aprovam o encaixe artístico.

Registro 20/10/2026, piloto artístico: o primeiro corpo E foi rejeitado por gesto de soco e giro frontal; o piloto por esqueleto seguinte foi rejeitado por ferramenta e terra embutidas no corpo. Ambos e seus recibos foram preservados em `assets/art/action_v5/hoe_east/`. Nova tentativa de mãos vazias permanece no piloto E. Compositor rígido e camadas passaram verificações geométricas, mas nenhum clip corporal novo está aprovado no jogo; S/N e o lote completo continuam dependentes deste aceite.

Registro 20/10/2026, aceite do piloto E inicial: [QA independente no Main](evidence/e1_hoe_east_input/README.md) passou 227 verificações lógicas e 735 gráficas, 251 quadros limpos e nove contatos em 30/60/144 atualizações. Erro máximo da lâmina 0,6621px lógico; mãos 0,7705/0,7584px. Duas mãos, haste rígida, antecipação atrás do corpo e retorno neutro receberam parecer favorável e aceite da coordenação. A tomada anterior com cadência inválida permanece excluída da prova temporal; deslocamentos entre casos foram caminhados com entrada e os cortes estão declarados. Libera somente pilotos S/N, com vistas próprias; orçamento local ampliado a24 incluídas totais,9 consumidas, US$0. Não publica a família: apenas E/tier0 foi produzido.

Registro 20/10/2026, ciclos S/N: contatos isolados receberam parecer independente favorável antes de gerar os corpos completos. Os dois ciclos de 15 poses foram recuperados por seus IDs; fontes intactas, recorte transparente constante por vista, ferramenta rígida e mãos frontais extraídas pelo Workbench sem repintura. [Pilotos S/N no Main](evidence/e1_hoe_direction_input/README.md) passaram 227 verificações lógicas e 735 gráficas por vista, 251 quadros e nove contatos em cada, com entrada real em 30/60/144 atualizações. Erro máximo da lâmina S/N: 0,5292/0,5266px lógico. Fontes antes/depois estáveis e snapshots exatos preservados. Orçamento de ações: 21 de 24 incluídas consumidas, US$0. A coordenação inspecionou as pranchas; a revisão independente de anatomia, sequência e controlador dos ciclos completos continua pendente. BL-011.01 passa a Em revisão; outras direções, tiers e BL-011.02 aguardam esse aceite. A picareta real S/N ainda precisa de autoria e piloto próprio na expansão das famílias em BL-011.02; a prova geométrica da ordenação não a substitui.

Registro 21/10/2026, encerramento dos pilotos: [QA independente S/N](evidence/e1_hoe_sn_independent_20261021/README.md) conferiu as seis sequências 1×, 18 contatos, anatomia/pegas/oclusão e máscaras exatas, 613 arquivos indexados e fontes históricas completas S36/36 e N35/35. Parecer favorável, conferido e aceito pela coordenação. Com E aprovado anteriormente, encerra a intenção/pilotos iniciais deste cartão e libera sua dependência artística. O novo uso livre de ferramenta continua obrigatório em BL-007.03, agora dependência própria de BL-011.02/04. Este aceite não apresenta filmes antigos como runtime novo, não publica a família parcial nem encerra BL-011/E1.

### BL-011.02 Completar ações semânticas e equipamento substituível

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Animação e gameplay

Depende de: BL-007.03, BL-007.04, BL-011.01, BL-011.05.

Entrega: completar oito direções de cavar/puxar, golpe pesado, corte, verter, lançar/segurar/recolher e baixar o aro da rede sobre o inseto; camadas corporais, mãos e ferramenta coordenadas. Materiais preservam geometria canônica e compartilham corpo por família.

Concluído quando: todas as famílias usam gesto adequado e marcos temporais reais; uma variante nova é integrada por metadados sem redesenhar corpo. Frente/costas/diagonais não invertem empunhadura ou escondem contato essencial. As abordagens verdadeiras da picareta permitem explorar os12 pisos por mineração progressiva; um teste de distância isolado não substitui caminhada, tile indicado e efeito único. O gesto comunica peso e impacto sem tornar novamente a face pequena uma condição de dano. Ausência de clip é explícita e não recupera silenciosamente o golpe genérico.

**Progressão nos 12 pisos.** A campanha normal completou os 18 capítulos com 69 golpes por teclado, 54 depósitos esgotados, 11 descidas por movimento e três melhorias pagas. Salvar e Continuar preservaram a lunar, os 432 XP e os estados dos pisos. A campanha com a picareta revisada repetiu as mesmas transações e encontrou contato em todos os 33 golpes com o cobre autoral. Os 36 golpes em ferro e cristal ainda dependem das superfícies de contato. [Campanha normal](evidence/e1_mining_progression_20261112/README.md) · [Campanha candidata](evidence/e1_mining_progression_20261112/candidate01/receipt01.json)

O ensaio com as superfícies de ferro e cristal registrou as 69 marcas da mesma campanha e preservou célula, dano, custo, recompensa e persistência. A cobertura de ferro e cristal nesse percurso é norte, leste e oeste. No Bosque, a pedra 1×1 teve quatro impactos efetivos e oito aproximações com contato verificado antes da transação. As outras cinco vistas de ferro e cristal seguem em teste. [Recibo da ampliação](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/receipt01.json)

A instalação conjunta com os últimos ajustes de cobre repetiu as 69 marcas e as mesmas transações nos 12 pisos. As fontes de ferro e cristal foram usadas nos depósitos 1×1 do gerador normal. [Campanha conjunta](evidence/e1_mining_progression_20261112/candidate_five_surfaces01/receipt01.json)

**Situação corrente —30/10:** enxada8×4, semeadura8 e rega8×4 estão no jogo normal, com seus gates completos. Espada E/inicial/slime recebeu aceite privado de contrato/integração; rede E tem ciclo de fonte nativo aceito; vara E tem duas poses iniciais nativas e o ciclo está em autoria. Os demais corpos/vistas/materiais e a saída/recolhimento da vara continuam abertos. O cooldown de350ms existente não será chamado de animação de recolher sem fonte/estado visual próprio. Famílias incompletas permanecem fora do catálogo normal.

**Registro intermediário30/10:** enxada completa8×4 publicada no jogo normal, aceita pela [QA conjunta](evidence/e1_hoe_full_northaligned_20261030/independent_family_QA01/review01.json) e pela [revisão da rota normal](evidence/e1_hoe_publication_20261030/independent_production_review01/review01.json). Candidato e produção passaram288 casos funcionais,32 capturados e sete guardas cada; a rota normal não injeta candidato e preserva os mesmos pixels. O [gate final](evidence/e1_hoe_publication_20261030/independent_final_gate01/review01.json) encerrou a publicação da enxada após80 regressões/972 fontes e restauração correta da prévia nos dois modos. RegaE×4 recebeu [aceite integrado Main05](evidence/e1_watering_e_Main_20261030/independent_Main_E4_review05/review01.json):36 casos/36 guardas e12 casos capturados,264 comparações corporais sem diferença; a confirmação real de nova jornada foi incorporada ao teste, sem apagar saves. SemeaduraS recebeu [aceite integrado Main04](evidence/e1_seed_s_integration_20261030/independent_Main_review04/review01.json):24 casos/8 guardas,11 poses320/160, corpo sem equipamento. Sem estoque o gesto continua livre mas não mostra grão; a última semente segue visível até aterrissar e só então aparece a muda, preservando registro/consumo nativos aos160ms. As [duas poses próprias de regaN](evidence/e1_watering_n_20261030/independent_stills_review03/review01.json) passaram147/151 verificações nativas e revisão óptica27/0, liberando somente seu ciclo; fonte canônica desde o início e fluxo atrás da cabeça/corpo. As [duas poses de semearE](evidence/e1_seed_e_20261030/independent_stills_review01/review01.json) passaram20/24 verificações nativas e revisão independente111/0, liberando somente seu ciclo. Os ciclos de fonte [Nrega16 poses](evidence/e1_watering_n_cycle_20261030/independent_cycle_review01/review01.json) e [Esemear11 poses](evidence/e1_seed_e_cycle_20261030/independent_cycle_review01/review01.json) receberam aceite independente, liberando seus pilotos Main. Na regaN o fluxo está totalmente oculto por corpo/cabeça: contadores não provam água visível; a leitura da atuação e do solo molhado precisa passar no cenário. A primeira captura do cicloEsemear tinha retângulos brancos apesar do PASS numérico; a revisão visual a reprovou, e o sucessor02 preserva as texturas até o desenho terminar, com457 verificações e sprites reais revistos. A [integração semearE](evidence/e1_seed_e_integration_20261030/independent_Main_review01/review01.json) foi depois aceita599/0:24 casos/8 guardas,215 capturas, última semente/estoque vazio/muda/repouso conferidos, sem salto corporal isolado. Com os aceites posteriores do N03 de rega e N02 de semeadura há8/32 pares de rega e3/8 vistas de semeadura como candidatos integrados aceitos; nenhuma família parcial publicada. O [MainN01 da rega foi retido](evidence/e1_watering_n_Main_20261030/independent_Main_review01/review01.json): mecânica,292 pares de solo seco/molhado por taxa, rig e repouso favoráveis; o efeito antigo contact_marks desenha pixels cianos sobre cabelo depois dos atores. Não expandir materiais antes de corrigir essa ordenação. A [extração neutra do hook de planos](evidence/e1_contact_mark_planes_20261030/independent_default_review01/review01.json), Main966649bc, passou49 verificações independentes e3170 focais, com primitivo literal/defaultforeground e relatórios restaurados. Esse aceite não corrige sozinho o regador. O [sucessor N02](evidence/e1_watering_n_Main_20261030/independent_Main_review02/review01.json) foi depois aprovado214/0 após19565 controles funcionais e14121 capturados: classifica somente water como chão;82 comparações de196 pontos da cabeça têm zero alterações e as nove contraprovas antigas continuam reprovando. Os19 snapshots de contato e765 passos de energia são literais ao01, com153 registros ainda contendo marcas: o efeito não foi suprimido. Solo/gesto/repouso permanecem favoráveis. Esse aceite liberou quatro materiaisN. A [fonte N4](evidence/e1_watering_n_materials_20261030/independent_source_review01/review01.json) passou165 controles independentes e384 poses/64 cartões, seguida do [aceite MainN4](evidence/e1_watering_n_Main_20261030/independent_Main_N4_review03/review01.json):36 casos funcionais,12 válidos capturados,40 guardas,24 origens fracionárias e três confirmações de nova jornada. A revisão268/0 conferiu1832 PNGs,328 comparações da cabeça e264 de repouso sem diferença,76 crops starter literais ao N02 e76 snapshots de marcas com posição/vida/tipo preservados. Continua sem outras seis vistas ou publicação parcial. As [duas poses próprias de semearN](evidence/e1_seed_n_20261030/independent_stills_review01/review01.json) receberam aceite90/0 após48/52 verificações nativas, liberando somente o ciclo, sem edição de S/E. O [ciclo N de semeadura](evidence/e1_seed_n_cycle_20261030/independent_cycle_review01/review01.json) recebeu aceite123/0 após1159/1172 verificações nativas, com11 chaves e oclusão real do grão. Seu [Main02 foi aceito](evidence/e1_seed_n_integration_20261030/independent_Main_review01/review01.json) em661 verificações independentes:24 casos/9 guardas,11479 verificações funcionais e12950 na repetição gráfica com foco válido,249 PNGs e243 comparações da cabeça sem alteração. O guard de caminhada precede o de título e usa48 inputs reais, expondo a muda antes ocultada pelo corpo sem mudar Game.plots. A primeira captura perdeu foco e permanece retida; não foi convertida em aceite. Os [ciclos NE/NW](evidence/e1_seed_ne_nw_cycle_20261030/independent_cycle_review01/review01.json) passaram1503 verificações independentes e1159/1173 nativas por vista, liberando somente a futura composição da família. Seis vistas de rega e cinco integrações de semeadura continuam abertas; as demais famílias e o gate conjunto permanecem necessários. O [inventário restante](evidence/e1_actions_remaining_20261030/inventory01/inventory01.md) mantém as outras vistas de rega/semeadura e os pilotos de corte/pesca/rede abertos. Não declarar E1 concluída pela entrega de uma família.

Incremento30/10, integração completa de semeadura: o [gate Main8](evidence/e1_seed_family8_20261030/independent_Main_review04/review04.json) aprovou76565 verificações independentes,89604 funcionais e101372 gráficas,192 casos/73 guardas,1992 PNGs e1944 comparações de cabeça sem diferença. O mapeamento nominal de direções foi corrigido no teste; o probe de cabeça NE/NW voltou à máscara0..26 já aprovada, preservando as tentativas falhas e sem editar a arte. Um pixel de diferença auxiliar foi identificado como indicador de canteiro visto pela borda transparente, sem alteração corporal. O [suporte de produção](evidence/e1_seed_production_loader_20261030/independent_support_review01/review01.json) recebeu aceite251/0 após13754 controles nativos/6768 poses idênticas ao candidato; valida originais no desenvolvimento e recursos importados no helper, sem alegar PCK ou exportação. A [ativação controlada](evidence/e1_seed_publication_20261030/activation01/receipt01.json) instala a família inteira de oito vistas e45 PNGs, com Main d942b4fa;138 métodos anteriores são literais e sete recebem somente integração da apresentação de sementes. Game/Save5, World e as outras ferramentas conservam seus contratos. A matriz normal192/73 e o gate de regressão estão pendentes; este registro não declara publicação aceita ou E1 encerrada.

Incremento30/10, novas fontes: os [quatro ciclos diagonais de rega](evidence/e1_watering_diagonals_cycle_20261030/independent_cycle_review01/review01.json) receberam aceite2988/0 após3746/3875 controles nativos,288 composições por rodada e48 poses revistas. Cabeças, pés diagnósticos e bookends não divergem;104 células RGBA comprovam os aliases de atlas sem novo desenho. Libera12 materiais diagonais e posterior família32, sem aceite Main. A [nova postura SW03 de mineração](evidence/e1_mining_sw_contact_20261030/independent_source_review03/review03.json) recebeu aceite266/0 depois de corrigir a anatomia02, antes retida como busto sem pernas. O novo apoio tem duas botas e cadeias de pernas legíveis; rig/ferramenta/Q25 preservados. Seu MainK2 passou9 casos funcionais e3 capturados,3631/1530 controles, mas aguarda QA; ciclo, tiers e alcance global continuam abertos. O [checkpoint d655c6eb](evidence/e1_tools_checkpoint_20261030/actions_and_mining_diagnostic11/curated_sources11.json) preserva606 blobs e300 nativos curados, anterior a essa ativação.

Incremento30/10, família de semeadura e regadores: os [três ciclos W/SE/SW](evidence/e1_seed_w_se_sw_cycle_20261030/independent_cycle_review01/review01.json) receberam aceite554/0 após896/910 verificações nativas por vista,33 poses revistas e idles/K0/K10 idênticos no quadro real. Com S/E/N/NE/NW já aceitos, há oito ciclos de fonte; isso não significa oito vistas integradas. O leitor comum body-only está em validação diferencial, sem equipamento fictício ou publicação. A [fonte conjunta S/W de rega×4](evidence/e1_watering_sw_materials_20261030/independent_source_review01/review01.json) recebeu aceite337/0 após7095/7139 verificações nativas,576 composições e96 cartões: oito bookends RGBA sem diferença, seis atlas novos com formas/paletas e rigs literais. Agora há16 pares de fonte de rega aceitos, dos quais somente E/N×4 têm aceite Main; oito poses diagonais novas foram capturadas e aguardam revisão antes de seus ciclos/tiers.

Incremento30/10, ciclos de regaS/W: as duas poses de cada vista passaram revisão296/0. A captura dos ciclos passou1780/1789 controles numéricos, mas a [revisão óptica](evidence/e1_watering_sw_cycle_20261030/independent_cycle_review01/review02.json) reteve S por10 pixels diferentes entre K11 e o repouso, apesar de fontes RGBA idênticas. A [sonda de atlas/destino](evidence/e1_watering_sw_cycle_20261030/idle_atlas_probe01/handoff01.json) isolou a diferença à combinação rect704/destino1; reutilizar o recorte K0 eliminou o erro nos dois destinos. O [sucessor S03/W02](evidence/e1_watering_sw_cycle_20261030/independent_successor_review03/review03.json) recebeu aceite independente126/0 após1780 verificações funcionais e1795 gráficas, com quatro comparações integrais54×54 sem diferença. A única mudança de fonte são seis valores rect.x de704 para0; PNGs, W, pegas, relógios e Core intactos. O erro de sintaxe da galeria02 ficou preservado; a03 passou check-only e ambos os nativos. Libera produzir S/W quatro materiais na fonte, sem publicação ou aceite temporal Main. Nenhum desses resultados altera as oito combinações E/N integradas aceitas ou libera o gate conjunto.

Incremento30/10, enxada completa: [QA conjunta](evidence/e1_hoe_full_northaligned_20261030/independent_family_QA01/review01.json) favorável a32 combinações; [ponte04](evidence/e1_hoe_publication_20261030/independent_release_bridge04/review04.json) conferiu seis campos de runtime literais e52 fontes sem mudança. A [ativação controlada](evidence/e1_hoe_publication_20261030/activation01/receipt01.json) preservou o manifesto anterior; a validação posterior e o [gate final independente](evidence/e1_hoe_publication_20261030/independent_final_gate01/review01.json) aprovaram o incremento. A tentativa01 das80 suítes passou todos os testes mas foi reprovada por quatro protótipos alterados em paralelo; foi preservada e substituída pela rodada02 com fontes congeladas, sem enfraquecer a guarda. O checkpoint local677b17eb preserva488 arquivos novos/alterados e524 arquivos curados conferidos byte a byte com Git, incluindo arquivo nativo selecionado de166 membros; não inclui a configuração pessoal. As [duas poses próprias de semear S](evidence/e1_seed_s_20261030/independent_stills_review01/review01.json) receberam aceite restrito para autorar o ciclo320/160; não são ação integrada ou família publicada.

Incremento30/10, apresentação e contato: [extração neutra de pontos de apresentação](evidence/e1_presentation_hooks_20261030/independent_hooks_review01/review01.json) mantém o World padrão e o desenho normal dos cultivos, com3170 verificações focadas e33 verificações independentes; permite revisar movimento e revelação sem copiar o controlador inteiro. O Main5321d2ab daquele incremento difere do C1 usado no gate80 anterior por essa extração e normalização de finais de linha explicitamente registrada, não por publicação de física nova. A [revisão R2/SE K2](evidence/e1_partial_step_motion_20261030/independent_main_R2_review01/review01.json) aceita somente dois contatos elegíveis sem vão em nove sessões/27 imagens; não aceita ciclo, efeitos, alcance geral ou publicação. As12 aproximações diagonais rápidas30Hz×420 em que a célula indicada muda de quadrante permanecem registradas; não são tratadas como minério inacessível nem dispensadas. A [fonte SE de cinco poses](evidence/e1_mining_se_cycle_20261030/independent_cycle_review01/review01.json) recebeu aceite83/0 após207/216 verificações nativas: contato K2 preservado por recorte de metadados, preparações/recuo próprios e repouso visível literal, sem afrouxar pegas/contato. O [piloto temporal MainSEstarter](evidence/e1_mining_se_Main_20261030/independent_Main_review01/review01.json) recebeu depois aceite469/0: nove sessões,366 quadros,18 comparações de repouso sem diferença e seis hits por rodada com custo/HP/um efeito no contato real. Três posições centrais sem alcance mantêm o gesto, sem dano/custo/efeito. R2/World/bindings são literais ao piloto anterior; o ramo hit sem witness não foi induzido neste ensaio e não ganha aceite artificial. Save5 usa slots privados; os dois últimos snapshots foram posteriormente substituídos pelo próprio guarda de nova jornada, não por falha de save. O [sucessor SE4 Main04](evidence/e1_mining_se_materials_20261030/independent_Main_review04/review04.json) recebeu aceite9996/0 após12492 verificações funcionais e5296 gráficas:36 casos/12 capturados,384 PNGs,48 slots Save5 privados,57/21 upgrades reais e12 lifecycle capturados. Starter retém HP parcial e os demais tiers removem a ocupação com uma recompensa; a falha de setup02 e o erro de parse03 permanecem preservados. Nenhuma validação Game.load é inferida da leitura dos arquivos. Próximo gate: diagnóstico das oito vistas com o mesmo minério/seed/posições, seguido dos demais acessos e12 diagonais rápidas; nada desse experimento foi publicado no World normal. Legendas corrompidas da galeria foram registradas como defeito do diagnóstico, sem modificar as fontes aceitas; o próximo harness usará rótulos ASCII.

Histórico intermediário — 29/10: [preparação W04](evidence/e1_hoe_w_20261029/coordination_acceptance04.json) aceita pela coordenação após [revisão artística independente](evidence/e1_hoe_w_20261029/independent_review01/review04.md), somente como insumo estático. Corpo, mãos e ferramenta separados; duas mãos ligadas aos braços, cabeça/roupa/bolsa/pés próprios preservados e cauda do cabo próxima da palma, separada da bota. As tentativas 01/02 foram retidas por cauda/contorno, 03 por afinamento involuntário da haste; 04 preserva literalmente a ferramenta acima da pega e corrige só a cauda. Medição nativa 44/0, seis desenhos Workbench delimitados, 0 IA/US$0. Margem comum de 8 px em canvas 80×64 ainda exige rig e raster 47/56 no motor; não há timing de pose, contato, ciclo ou tier W aprovado. Enxada continua com 420ms/contato210ms, sem herdar a mineração de 475ms. Cobertura completa permanece em 12 pares, faltando 20. Próximo gate: vincular preparação e autorar/provar o contato W antes do ciclo. E1 continua aberta.

Registro anterior de29/10: retomada técnica em execução. O [inventário da enxada e contrato W](evidence/e1_next_20261029/hoe_plan01/README.md) conferiu 150 verificações/75 fontes, preservando os 12 pares E/S/N×4 aceitos. Faltam 20 combinações W/NE/NW/SE/SW×4. Próximo gate: projeção/duas pegas/poses próprias W, contato antes do ciclo e integração opt-in antes de expandir materiais; não espelhar o corpo E ou herdar 475 ms da mineração. O [piloto estático da ferramenta W](evidence/e1_next_20261029/tool_W_source_QA01/review01.json) recebeu aceite somente de insumo conceitual, 26 verificações/0, com fonte nativa própria e saldo 783→783/US$0. Quatro keyposes e requests de probe/ciclo são propostas, sem geração de corpo; a possível sobreposição de mão/cabeça na preparação deve ser resolvida antes. Este incremento ainda não produziu uma vista W animada aprovada e não publicou enxada parcial.

Histórico intermediário —29/10: o contato W02 e o ciclo Wstarter02 receberam [revisão independente favorável](evidence/e1_hoe_w_contact_20261029/independent_cycle02_review01/review01.md) como corpo e11 keyposes no compositor real47. A fonte preserva420ms, contato210ms, corpo compartilhado, duas pegas e ferramenta04. O amostrador passou em headless/GPU (315 verificações na captura); não é playback do Main. Liberados cobre/ferro/lunar W como candidatos e o ensaio de input antes das quatro diagonais. Cobertura plenamente integrada continua12 pares E/S/N×4; nenhum tier parcial ou nova família publicada.

Situação histórica — 24/10: pronto para retomar. Todas as dependências estão concluídas; BL-011.05 publicou as oito vistas e quatro tiers após arte, rig, matrizes e regressão canônica aprovados no [gate final](evidence/e1_closure_20261024/full_family_matrix_QA01/RELEASE_gate01.json). A mineração passa a ser referência integrada para equipamento substituível. Enxada E/S/N parcial e demais fontes permanecem preservadas; completar as famílias restantes e seus próprios gates, sem refazer insumos aceitos sem defeito concreto. O aceite da mineração não conclui este cartão. Os registros seguintes mantêm o histórico dos bloqueios e reparos.

Registro 21/10/2026: BL-007.03 e BL-011.01 concluídos. Primeiro piloto de golpe pesado E autorizado com orçamento próprio de seis gerações incluídas/US$0, separado de enxada, dash e parada. Vista original e composição estática Workbench gratuitas precedem revisão da pose; sonda de contato de duas incluídas precede ciclo de quatro. Geometria fixa: Q no chão a25 e M elevado12, sem ajustar alcance ao minério. Nenhuma família parcial publicada. [Proposta técnica](../assets/art/motion_v5/stop_east/pose2/pickaxe_e_proposal.md).

Complemento21/10/2026: vista estática própria de picareta E foi aceita como insumo; primeira sonda corporal de três poses foi rejeitada por mãos junto ao rosto/fora das pegadas, fontes preservadas (duas incluídas,US$0). O diagnóstico também encontrou dobra inadequada no guia. Empunhadura02 e anatomia receberam revisão independente apenas como hipótese; contato gratuito autorado a partir do corpo protegido precede outro job. Quatro incluídas restantes não autorizam automaticamente retry2+ciclo4; orçamento deve ser revisto antes desse conjunto. Catálogo normal e M/Q não foram alterados.

Bloqueio21/10/2026: BL-007.04 demonstrou que a referência de contato únicoQ25 não atende a aproximação normal. Dono do desbloqueio: gameplay com animação e QA; próxima ação: decidir e provar trajetória visível/contínua com ferramenta rígida antes de novas gerações corporais. Fontes estáticas, sonda rejeitada e contato gratuito revisão02 permanecem como insumos históricos, sem alegar ciclo aprovado. A parada da corrida e o estudo dos perfis podem prosseguir independentemente.

Refinamento corrente: preparo0 e pose E0,35 receberam aceite restrito como insumos, sem provar a ligação temporal. A [pose E0,20](../assets/art/action_v5/pickaxe_east/preparation_phase020/README.md) teve revisões01/02 retidas e revisão03 aceita apenas como insumo estático: ombro/cotovelo redesenhados abrem a manga sob o cabelo. A ligação temporal dos ramos ainda precisa prova; geometria das mãos não aprova um ciclo. A [pose N0,45](../assets/art/action_v5/pickaxe_north/contact_phase045/README.md) foi retida porque o cabeçote quase desaparece na composição real, apesar dos grips corretos. A revisão N03 reautorou os braços para giro pequeno, recebeu aceite estático restrito e [nova matriz física794](evidence/e1_mineral_family_n03_input_20261021/README.md); não é ciclo ou publicação. Não aprovar um gesto somente por acertar sockets ou contar pixels de metal.

Quatro marcos N03, 21/10/2026: fases 0 / 0,08 / 0,20 / 0,28945 foram autoradas gratuitamente e capturadas pelo Main/binder real. Preflight 514 e bancada gráfica 572 passaram; a [coordenação reteve o conjunto](../assets/art/action_v5/pickaxe_north/evidence/cycle_pilot01_four/coordination_review.md) porque o cabelo muda de identidade entre neutro e inclinação. A leitura do cabeçote no impacto continua dependente da sequência temporal, sem aceite por contagem de pixels. A [correção de identidade N/0,08](../assets/art/action_v5/pickaxe_north/hair_identity_revision01/coordination_review.md) recebeu aceite estático da coordenação; aplicar o mesmo reparo protegido a 0,20/0,28945 e autorar um único ciclo N03 completo opt-in, cronograma de 47 poses dentro do teto de 55 poses compostas gratuitas, antes da prova temporal. Nuca e metal no contato permanecem em revisão. Em E, o [plano do preparo](../assets/art/action_v5/pickaxe_east/prefix_plan01/PLAN.md) recebeu autorização somente para três poses gratuitas 0,08 / 0,16 / 0,18; lacunas corporais intermediárias continuam abertas. As três intermediárias E foram capturadas e [aceitas pela coordenação como insumos estáticos](../assets/art/action_v5/pickaxe_east/evidence/prefix_plan01/coordination_review.md). Próxima entrega: um ciclo E/h3 completo opt-in, cronograma de 29 células corporais, dentro do teto de 40 poses gratuitas; 21 desenhos novos, sete fontes existentes e uma célula reutilizando o corpo 0,20 antes da pega obrigatória. Camadas PNG são contadas separadamente. Preflight de todos os intervalos antes da prova temporal. Nenhuma geração paga/incluída, outra direção/tier ou publicação normal foi autorizada nessa ampliação.

Prova temporal seguinte: o [ciclo N03 de47 poses](../assets/art/action_v5/pickaxe_north/cycle_pilot02/coordination_review.md) passou646 checks de fonte e151.784 do preflight denso. Input real nativo passou845 headless/941 gráficos com96 quadros, dois acertos caminhados e um gesto vazio; não é percurso de título ou descoberta. A coordenação reteve a atuação: picareta/cabeçote muito encobertos e pouco esforço visível do tronco, sem leitura convincente de golpe pesado em1×. O [diagnóstico E](../assets/art/action_v5/pickaxe_east/cycle_pilot01/DIAGNOSIS.md) também reteve o gesto:39 poses,16.460 observações, prova contínua de94 subintervalos no domínio mundial8192 e2.267 checks/96 quadros gráficos tecnicamente válidos, porém corpo quase imóvel e mudança de apoio na entrada. Não produzir outra família ou repetir dezenas de desenhos antes de decidir poucas keyposes com peso, identidade, projeção e rig viáveis. Propostas E/N preservadas como documentos, sem adoção automática ou publicação.

Piloto de atuação posterior: [três corpos E](../assets/art/action_v5/pickaxe_east/body_keyposes02/README.md), além do idle literal, foram recuperados de um único job3poses/2incluídas/US$0 (`a1290a41-d1d2-4864-92d1-bff66a0292f4`). Compromisso E passa a4/6 incluídas históricas; sem retry automático. B/D melhoram coluna/joelhos como referências; C foi retida como impacto pelo punho junto ao rosto. Medir mãos reais/apoio e rever composição separada antes de qualquer correção/curva. Em N, estudo gratuito de duas projeções da mesma ferramenta precede novo corpo. A proposta de preparação autoral inerte recebeu parecer técnico, mas não foi implementada: primeiro provar a viabilidade visual em poucas imagens, depois fechar contrato/captura e solver. Nenhum perfil normal mudou.

Revisão seguinte: projeções longa/intermediária N aceitas somente como fontes estáticas. A [sonda corporal N04](../assets/art/action_v5/pickaxe_north/projection_keyposes04/body_probe01/README.md), job único `e42921fe-c1a0-4903-a28a-42b4018fd823`, consumiu2 incluídas/US$0, saldo843→841. Coordenação confirma retenção: ponte com volume truncado no topo e drive sem esforço convincente; pegadas ocultas não foram demonstradas por camadas reais. Não ampliar esse lote ou alterar o runtime para acomodá-lo. Próxima ação da arte é propor três keyposes em camadas com anatomia e esforço explícitos. As duas correções gratuitas dos braços E, [C1/D2](../assets/art/action_v5/pickaxe_east/body_keyposes02/coordination_static_review.md), receberam parecer independente e aceite estático restrito; próximo gate são imagens fixas no Main, sobretudo a leitura do antebraço distante na escala real. Sem curva nova, intervalos ou publicação.

Os [holds E no Main](../assets/art/action_v5/pickaxe_east/body_keyposes02/main_holds01/coordination_review.md) receberam aceite restrito: quatro keyposes e três contextos de ordem de mundo,2162 verificações gráficas/180 quadros e329 fontes estáveis. Não é sequência animada. A [sonda geométrica da janela C1→D2](../assets/art/action_v5/pickaxe_east/body_keyposes02/short_active_feasibility01/README.md) foi retida:9 aproximações naturais deixariam de atingir. QA investiga um nó baixo adicional, sem estreitar o requisito ou alterar minerais/alcance. Em N, três keyposes manuais em camadas foram autorizadas gratuitamente; anatomia e esforço devem convencer antes de integração, sem repetir o lote retido.

A sonda adicional C2 recuperou os nove casos, ainda sobre posições históricas. A [nova caminhada real E](evidence/e1_east_keyposes02_curve_input_20261021/README.md) passou794 verificações/144 gestos,108 acertos e36 recusas externas,29 fontes estáveis; não é animação ou publicação. A [C2 autorada](../assets/art/action_v5/pickaxe_east/body_keyposes02/C2/coordination_review.md) recebeu parecer independente e aceite estático, aguardando hold Main. As [três poses N manuais](../assets/art/action_v5/pickaxe_north/projection_keyposes04/layered_keyposes01/coordination_review.md), com a fileira de bota corrigida e fontes iniciais preservadas, também receberam aceite estático e passam aos holds. Cadência, quina da curva, retirada, ponte canônica N e contrato de preparação seguem abertos antes de produzir ciclos. Nenhuma nova geração incluída ou alteração normal.

Fechamento dos insumos: C2/Main passou1760 verificações gráficas/45 quadros,324 fontes estáveis; A/B/C N no Main passou2116/135 quadros,345 fontes estáveis. Coordenação reviu os contextos1×/4× e aceitou somente holds; não é ciclo ou prova de golpe. A [revisão independente da nova matriz E](evidence/e1_east_keyposes02_curve_input_20261021/independent_review.md) conferiu a derivação sem relaxar movimento/custo/efeito,29 fontes e tempos físicos novos; leitura binária equivocada do cap foi preservada como erro auxiliar, sem reexecutar a caminhada. Com esses insumos viáveis, próxima entrega é fechar o mínimo contrato de captura visual/preparação inerte, antes de autorar intervalos. Nenhuma família normal foi substituída.

Contrato em implementação: engenharia prepara uma captura privada de corpo, vistas e material da ferramenta por gesto; a coordenação integra a seleção transacional em Main; QA prepara casos independentes de recusa, pausa, recarga de catálogo e limpeza. O preparo autoral permanece inerte; a fase ativa continua vinculada à mesma trajetória física. A ponte entre as duas representações deve conservar o desenho efetivo. Nenhum teste desse contrato ou publicação é alegado antes dos resultados. A arte trabalha somente na proposta da ponte canônica N; intervalos e ciclos completos ainda aguardam essa base.

Verificação focada do contrato: [componente](evidence/e1_mining_visual_contract_20261021/README.md) passou301 verificações e [integração independente](evidence/e1_mining_visual_integration_20261021/README.md) passou73, sem erros/avisos na versão final. Corrigidos dois problemas encontrados durante a execução: números integrais vindos do JSON eram recusados, e os últimos bits de um ângulo double eram comparados em vez da matriz efetivamente desenhada. A emenda agora exige Transform2D e demais campos exatos, sem ampliar tolerâncias. A [pose C1 literal em403 origens](evidence/e1_mining_visual_capture_20261021/README.md) passou, incluindo limiares de meia unidade;21 fontes estáveis. A regressão integral53 foi aceita sem erros/avisos, com210 fontes estáveis; campanha18/18. Isso fecha a prova técnica mínima e libera a próxima autoria pequena; não aprova intervalos, ciclo, outras vistas ou publicação normal.

A [quarta keypose N, D canônica](../assets/art/action_v5/pickaxe_north/projection_keyposes04/canonical_entry_coordination_20261021.md), recebeu aceite estático após auditorias28/96 e leitura1×/camadas, sem novas gerações incluídas. Core B literal e braços completos reais; ambas palmas ficam ocultas pelo corpo, com metal estreito lateral. Esse endpoint permite preparar o hold Main pela captura nova; não demonstra esforço, projeção B→D ou gesto. Os42 arquivos do pacote ficaram congelados; nenhum catálogo normal mudou.

O [preflight da D no contrato](../assets/art/action_v5/pickaxe_north/projection_keyposes04/canonical_entry_main_hold01/README.md) parou antes dos holds:428/438 origens aceitaram a ponte; dez limiares expuseram diferença real de1px no Y da ferramenta entre autoria e bind. Vinte fontes ficaram estáveis. Investigar a reconstrução local sem subtrair coordenadas mundiais; não ampliar tolerância ou mover o ator para escapar desses casos. Este defeito de integração mantém o próximo gate retido, sem reclassificar os holds estáticos anteriores como animação.

Os diagnósticos seguintes preservam duas hipóteses retidas: origem local pura manteve as dez falhas N e criou cinco; inversão escalar resolveu N mas criou sete em E. A [convenção local com novo adapter N](../assets/art/action_v5/pickaxe_north/projection_keyposes04/canonical_entry_main_hold01/diagnostic_local_vector32_adapter03/REVIEW.md) passou E403/N438 na simulação: metadados N foram normalizados uma vez em1ULP, palmas/PNG/anchors/perfil/ponta física intactos, com15 destinos raster diferentes da representação antiga explicitamente contados. Não é alteração visual neutra. Implementação concluída: base local fixa mais compensação do pequeno deslocamento permitido de feet; o preparo recebe a mesma compensação uma vez. MiningPose passou150 casos focados, o helper1257 e a [suíte independente de precisão](evidence/e1_mining_visual_precision_20261021/README.md)1866 em112 combinações; integração Main73 e nova captura E403 também passaram. A testemunha sintética inválida da tentativa02 foi preservada; somente a tentativa03 sustenta o aceite independente. Regressão54 concluída com213 fontes estáveis e nenhum erro/aviso; a53 anterior permanece histórica. O hold N pela implementação real recebeu o aceite restrito registrado a seguir, sem aprovação de ciclo ou publicação.

O [novo hold D norte](../assets/art/action_v5/pickaxe_north/projection_keyposes04/canonical_entry_main_hold02_native_rig/coordination_review.md) passou pela implementação real:438/438 origens,836 verificações headless e1717 gráficas/45 quadros, sem erros/avisos. Coordenação reviu os três contextos1×/4× e aceitou somente o endpoint estático; o cabeçote continua estreito à direita. A autoria normalizada, os dez casos antigos retidos e as15 mudanças raster permanecem rastreáveis. A fase.2 foi selecionada explicitamente sobre uma transação real de início, sem avançar relógio ou dano: isso não comprova animação, esforço, projeção B→D ou contato.

A [pose E/L tardia](../assets/art/action_v5/pickaxe_east/body_keyposes02/late_preparation01/revision01/static_acceptance_coordination.md) recebeu aceite estático após parecer independente: primária conduz a picareta e a secundária livre fica separada da madeira. A origem foi retida por contato do contorno; revisão gratuita removeu somente quatro pixels autorizados. Resultado técnico permanece44/45: o pixel de cuff conectado diagonalmente foi julgado legível em47, sem reclassificar o check4-adj como PASS. Core C1, palmas e máscaras preservados; recibo original e representação anterior mantidos. O [hold Main L](../assets/art/action_v5/pickaxe_east/body_keyposes02/late_preparation_main_hold01/coordination_review.md) passou854 verificações headless e1747 gráficas/45 quadros,377 fontes estáveis. Coordenação reviu1×/4× e mãos8×: livre separada da haste, cuff legível e ordem de mundo coerente. Preparação original preservada; seis depths de duas repetições foram corrigidos antes do baseline para evitar promover o braço inteiro sobre o minério. Não houve alteração de pixels ou núcleo. Esse aceite é somente do hold; aproximação, fechamento e ciclo continuam abertos.

Próximo gate E: o [estudo mínimo de ciclo](../assets/art/action_v5/pickaxe_east/body_keyposes02/cycle_minimal_study02/PLAN.md) identifica levantamento, peso, fechamento real da segunda mão e lacunas ativas. O teto documental de14 fontes não é autorização em massa: somente G1 entre C1/C2 foi liberada gratuitamente, com core/solas literais, braços completos próprios e palmas medidas. O modelo de sockets ideais não vale como pixels existentes nem preflight do Renderer. Retirada reversa em126ms permanece um risco artístico explícito a julgar no futuro ciclo, sem mudar relógio/física para mascarar a atuação.

G1 passou pela [revisão estática independente](../assets/art/action_v5/pickaxe_east/body_keyposes02/G1/revision01/independent_review.md) e pelo [hold Main](../assets/art/action_v5/pickaxe_east/body_keyposes02/G1/main_hold01/coordination_review.md):896 verificações headless e1817 gráficas/45 quadros,391 fontes Main/140 wrapper estáveis. Import01 foi retida por aviso de snapshot; import02 passou após isolamento documentado. GPU01 perdeu foco e foi retida; GPU02 passou com arte/harness/guardas idênticos. Coordenação reviu punhos e três contextos, aceitando somente o endpoint.

A [viabilidade nativa C1/G1/C2](evidence/e1_c1_g1_c2_native_feasibility_20261021/README.md) reteve a ponte: nas amostras.432/.433/.434 nenhuma das três poses passa em todos os56 contextos fixados. G1 cobre32 das35 amostras que C1+C2 deixavam abertas, mas selecionar por origem esconderia a lacuna. A tentativa limpa passou82.518 verificações/16.968 avaliações,87 fontes estáveis; recusas `detached_grip` são resultado observado, não falha do teste. Plano14 fica retido até rever essa necessidade; palmas/fontes/tolerância permanecem intactas.

A [hipótese G0 separada](evidence/e1_g0_planned_grips_feasibility_20261021/README.md), com palmas virtuais P29,39/S36,37, passou globalmente nas52 amostras.420..471, sobrepondo C1/G1/C2 e cobrindo as três descobertas. Foram108.903 verificações/22.624 avaliações,90 fontes estáveis. Os pontos ainda não existem como arte G0; resultado permite propor uma única autoria com braço distante G1 literal e braço próximo próprio, antes de cronograma. Não retocar sockets de fonte aceita nem inferir continuidade a partir da grade. A escolha de usar G0/G1 e o teto do plano serão revistas após os desenhos e a leitura temporal; não há intervalo ou ciclo aprovado.

A [proposta G0](../assets/art/action_v5/pickaxe_east/body_keyposes02/G0/proposal01/PROPOSAL.md) recebeu autorização da coordenação para somente uma fonte gratuita:103 coordenadas próximas permitidas, core C1 e58 pixels distantes G1 literais, braço próximo completo até a palma real planejada. Não há autorização de intervalo, lote ou ampliação do plano14. Uma investigação adicional de arredondamento verificará frações mundiais ausentes da grade anterior; nenhum resultado finito será apresentado como cobertura contínua.

A [G0 real](../assets/art/action_v5/pickaxe_east/body_keyposes02/G0/revision01/coordination_review.md) recebeu parecer independente e aceite da coordenação somente para corpo/camadas estáticos:67 alterações próximas na máscara103, distante58 e frontal30 literais, duas palmas reais e core preservado. A [sonda adicional de rounding](evidence/e1_g0_rounding_corners_20261021/README.md) encontrou em.4700 origens em que G1 falha e outras em que C2 falha; nenhuma das quatro fontes é comum. Seus300 checks/48 avaliações/90 fontes estáveis comprovam esse limite finito. A cadeia aguarda estudo consolidado por todas as frações, sem seleção por posição mundial ou relaxamento de guardas.

**Correção de produto21/10/2026 — cabo da picareta:** Sammy avaliou a ferramenta mostrada como longa demais; a extremidade deve terminar próxima da mão que segura. Proporção visual reaberta em BL-011.02 para E/N e fonte futura S. Encurtar a sobra além da primária, preservando cabeça, trecho entre pegas, anchors e alcance; a decisão geométrica será conferida nas fontes reais. Não declarar as pranchas antigas ou o corpo G0 como correção desse cabo. A arte prepara máscara/novas fontes em pastas próprias, sem reescrever originais ou capturar Main com a cauda rejeitada como aprovada.

O [plano de cauda curta](../assets/art/action_v5/pickaxe_tail_plan01/README.md) recebeu revisão da coordenação e autorização para um único lote gratuito nas quatro vistas E/N. Limite de aproximadamente5 pixels após P,169 remoções previstas/26 pontos de acabamento e7325 RGBA protegidos; cabeça, anchors atuais e trecho útil literais. Autorização de autoria não é fonte pronta: exigir delta real, composição no mesmo G0 e revisão antes de qualquer troca de caminho ou nova captura. S fica suspensa até rever sua extremidade; plano anterior preservado.

Correção entregue e [aceita estaticamente por QA/coordenação](evidence/e1_pickaxe_short_tail_coordination_20261021.md): quatro fontes E/N próprias, cabo E21→5 pixels após P,184 alterações dentro das máscaras,7325 protegidos literais, nenhuma mudança de cabeçote/pegas/aresta. Antes/depois no mesmo G0 confirma a sobra próxima da mão, sem mover o corpo. Cópias importáveis curadas byte a byte; manifest normal intacto. Custo0 incluídas/US$0; originais e85 arquivos do lote preservados.

Gate posterior [G0 curto no Main](../assets/art/action_v5/pickaxe_east/body_keyposes02/G0/main_hold_short_tail01/post_capture_cpu01/RESULT.md) passou importação sem issues,880 verificações headless e1.775 gráficas/45 quadros; auditoria CPU222. Coordenação conferiu1×/4×/mãos8× e aceita o endpoint estático: tampa próxima da mão, duas pegas e ordenação real nos três contextos. O [parecer independente](../assets/art/action_v5/pickaxe_east/body_keyposes02/G0/main_hold_short_tail01/independent_endpoint_review01/README.md) também foi favorável, com824 arquivos/17 de preparação/378 fontes Main intactos. Gate estático encerrado; fase.433 selecionada, sem prova de ciclo/relógio/dano ou outras vistas.

O [estudo consolidado de cobertura](../assets/art/action_v5/pickaxe_east/body_keyposes02/active_coverage_study03/PLAN.md) mantém a cronologia atual retida: modelo conservador com todas as frações/guardas declaradas e66 células fechadas, limite inferior4 fontes futuras e solução suficiente6, sem mínimo absoluto. O [adendo T1](../assets/art/action_v5/pickaxe_east/body_keyposes02/active_coverage_T1_addendum01/README.md) troca somente a meta por P29,38/S37,36 e evita a inversão de punho antes de G0, mantendo suficiência e pior limite1,9324. A [revisão independente](../assets/art/action_v5/pickaxe_east/body_keyposes02/active_coverage_independent_review01/README.md) passou77 verificações documentais, sem motor/busca/arte, com13+4 arquivos e29 fontes intactos. Coordenação adota18 como envelope revisável de planejamento, substituindo a hipótese14; libera somente plano anatômico de uma T1. Não autoriza lote18: premissas numéricas não provam o binário, anatomia futura, preparo ou retirada126ms.

A [proposta anatômica T1](../assets/art/action_v5/pickaxe_east/body_keyposes02/T1/anatomy_plan01/PLAN.md) foi lida e aceita como base do próximo piloto individual: máscara de 111 coordenadas, core C1, raízes das mangas e apoio literais. Braços devem ser redesenhados como cadeias completas até P(29,38)/S(37,36), com pele real medida; não relabelar sockets existentes ou arrastar mãos. Core C1 serve somente à ponte curta C1/T1/G0; o restante exige atuação própria. Cinco arquivos preservados, sem pintura ou ciclo autorizado neste lote.

**Decisão posterior21/10/2026, grade por tile:** o [contrato novo](25_grade_e_interacao.md) encerra a face estreita como requisito de dano normal. Antes de executar T1 ou o envelope18, recalibrar um gesto visual de picareta com peso/preparo/impacto/retirada para uma célula inteira e corpo47; a trajetória pode ser escolhida pela anatomia e leitura, sem satisfazer a antiga janela de interseção. Ferramenta rígida substituível, pegas/cabo curto e oito vistas continuam obrigatórios. Os estudos antigos são fontes históricas, não fila automática de dezoito novas pinturas. A parada corporal W0 é frente independente.

O [inventário das seis vistas restantes](evidence/e1_pickaxe_remaining_views_inventory_20261021/README.md) confirmou que swing legado e ícones não fornecem segunda pega, aresta ou guia própria de picareta. Só E/N têm perfis atuais elegíveis. Liberado somente o estudo documental de uma fonte/rig S própria, antes de sprite, curva e corpo; não copiar alcance da enxada, girar E ou inverter N como se resolvessem outra projeção. Os outros cinco lados mantêm suas lacunas explícitas.

O [plano geométrico S recuperado](../assets/art/action_v5/pickaxe_south/rig_plan01/README.md) preserva proporção material E/N e expõe a compressão distante/folga ideal estreita da mão secundária. Os pontos são metas de desenho, sem fonte opaca, anchors aprovados ou perfil. r8 não virou mínimo e r0/r4 continuam tensões não excluídas; a faixa natural ainda precisa ser medida. Índice9/9 e inventário23/23 conferidos após indisponibilidade do agente, sem refazer cálculos. A fonte isolada S e sua guia ainda aguardam gates próprios.

O [parecer independente S](evidence/e1_pickaxe_south_plan_review_20261021/README.md) é favorável à autoria de uma única ferramenta frontal própria, antes do corpo: proporção/partição coerentes e paleta E/N literal. Registra risco de parecer enxada, pegas ainda sem pixels, cruzamento do rosto emr0/r4 e margem secundária distante estreita. Não aprova trajetória, anatomia ou ciclo; a coordenação decidirá a fonte isolada sem excluir aproximações para fazer o rig passar.

Situação histórica após Full14: o bloqueio funcional BL-007.04 foi encerrado; o pedido posterior de substituir o gesto de mineração por cinco chaves medidas da referência está em BL-011.05/Em execução, com piloto leste antes das outras vistas. A família final permanece bloqueada por esse novo ciclo, sem retomar os antigos planos de18 fontes como requisito de acerto.

Incremento 22/10/2026: os pilotos de enxada E/S/N foram transferidos para camadas complementares e quatro materiais em [hoe_family01](../assets/art/action_v6/hoe_family01/README.md), sem novas gerações. Auditoria independente conferiu 37 fontes históricas, 45 poses e 12 ferramentas; o [parecer de insumos](evidence/e1_hoe_family_20261022/qa_sources01.md) reteve o aceite visual por 12 pixels cinza externos herdados de N/pose2. Correção sibling gratuita, seguida de gate atual Main/tiles/uso livre, precede as cinco vistas restantes. Não publicar três vistas como família completa; não reutilizar cadência da mineração.


Atualização22/10/2026: [reparo N/pose2](evidence/e1_hoe_family_20261022/qa_sources02_northrepair.md) aprovado somente como fonte:12 pixels cinza externos removidos;0 outras alteraçõesRGBA, punho/pele/âncoras e37 fontes históricas preservados. `profile_pending02.json` sucede01 sem sobrescrever a rejeição anterior. O primeiro gateMain reteve233 asserções:196 mediam mãos inativas/ferramenta oculta,36 ignoravam regeneração legítima de energia e1 revelou resíduo real do relógio genérico no término exato420ms. O teste terá ledger independente e máscaras de aplicabilidade; o runtime elimina apenas resíduos≤1ns, mantendo419999µs ativo. Repetir em nova pasta antes de ampliar as cinco vistas ou encerrar o cartão.

Gate de transferência02,22/10/2026: [dossiê da enxada](evidence/e1_hoe_family_20261022/README.md) conserva108casos/6guards/10.955estados sem falhas e a capturaGPU de36casos/936PNG60Hz mais12endpoints separados. A energia é conferida por ledger independente; testes mantêm209999/210000 e419999/420000µs. O perfil só está em memória de revisão e o manifesto normal é restaurado. Revisão visual dos12combos e precisão47/56 ainda precedem as cinco vistas novas; não encerra o cartão nem publica família parcial.

Revisão posterior22/10/2026: a captura02 revelou80 chaves atrasadas por ruído numérico do decoder. Nova regressão pura reproduziu5falhas; correção de comparação1e-14fase mantém1µsantes, fontes e relógio. A [captura03](evidence/e1_hoe_family_20261022/qa_capture03_review.md) aceita o lote parcialE/S/N×4 após auditoria12.767/0 e lógica independente29.919/0. Precisão finita47/56 passa901.176preparações/360grupos, ainda com revisão independente/finalampla em andamento. Só depois liberar cinco vistas próprias restantes; nenhuma publicação parcial.

Liberação do próximo lote22/10/2026: a [precisão finita](evidence/e1_hoe_family_20261022/qa_precision02_review.md) recebeu parecer favorável com máximos aplicáveis1,431/1,482px; Full02passou67suítes/17.093fontes estáveis na nova fonte. E/S/N×4estão aceitas como lote parcial de revisão, liberando planejamento/autoria das cinco vistas W/NE/NW/SE/SW. A prioridade de produção imediata permanece fecharSE/SW da mineração contra a pedra1×1 antes de deslocar o artista. Não publicar enxada3/8 nem encerrarBL-011.02.

A [bateria da vara](evidence/e1_rod_normal_support_20261111/rod84_independent_review01.json) passou nas 84 suítes com seleção temporária pelo controlador normal. O [gate combinado](evidence/e1_net_normal_support_20261112/local_release_gate01.json) ativou as oito direções da vara e da rede juntas no jogo normal. A espada permanece na revisão de contato e feedback antes da integração.

A [espada 8×4 está no jogo normal](evidence/e1_sword_full_gate/local_sword_release01.json) com os quatro níveis e o volume de corte autoral. A seleção e as trocas foram verificadas com a vara, a rede e o toque ativos. O aceite completo deste cartão ainda exige a mineração progressiva com o contato revisto de BL-007.08.

### BL-011.03 Refinar repouso locomoção e dash

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Animação

Depende de: BL-010, BL-013.

Entrega: revisar idle/andar/corrida em oito direções e produzir dash reconhecível pelo corpo. Preservar identidade, pivô, volume, cadência e contato dos pés nas transições.

Concluído quando: apoio/passagem/apoio oposto e emenda são visíveis em1×; não há idle de pernas presas abertas, pés deslizando ou alteração de tamanho. Dash possui poses próprias, sem reutilizar corrida como prova de entrega. Vídeos incluem arrancar, parar, diagonal, colisão, pausa e retomada.

**Aceite30/10:** [família64 no jogo normal](evidence/e1_runstop64_20261030/independent_release80_QA01/review01.json), após revisão individual das64 origens e seleção do Main padrão sem opt-in.192 casos em30/60/144Hz passaram em cada backend; interrupções/colisão/toque/joy sintéticos têm seus limites registrados. Importação e80 suítes do worker03 passaram, com835 fontes estáveis e27 relatórios originais restaurados. A QAfinal979/0 ligou as revisões4004/0 da candidata e3420/0 da produção, conferiu catálogo/PNG/dash/run literais e os dois ajustes pós-rodada de testes: encaminhamento padrão e verificador da sessão. AST/preflight do comando normal e smokes headless/Windows64 foram executados; o80 foi pelo mesmo worker antes do encaminhamento, sem alegar uma segunda execução pelo wrapper. Encerra este cartão; não encerra BL-011, ferramentas ou E1.

Histórico intermediário — 29/10: **42/64 entradas aceitas na sessão autoral**. As quatro [NE0/1/4/5](evidence/e1_ne_remaining4_20261029/independent_visual_QA01/review01.md) e seis [NW0/1/2/4/5/6](evidence/e1_nw_remaining6_20261029/independent_visual_QA01/review01.md) receberam pareceres independentes após input real em30/60/144Hz. Leitura temporal abrangeu1.096 e1.639 PNGs sequenciais válidos, respectivamente; o gate NW exclui a tentativa NW5_gpu01 com92 perdas de foco, substituída por gpu02. A [integração42](evidence/e1_nw_remaining6_20261029/authoring_session42_integration01/coordination_acceptance01.json) preserva as36 definições do incremento NE e passou smokes headless/Windows pela coordenação, com restauração e teardown limpos. Faltam22 entradas W/SE/SW, revisão do conjunto e publicação completa. W7/W1 e uma ponte SE3 receberam aceite estático restrito para pilotos, sem herdar sequências AI retidas; controles W já foram executados e aguardam leitura óptica. Nenhuma parada parcial foi publicada no catálogo normal.

Histórico — 23/10: [Run2 oeste](evidence/e1_closure_20261023/Run2_AI_controller01_qa/review01.json) recebeu aceite focal próprio em 30/60/144 Hz, sem herdar Run3. A [sessão 32](evidence/e1_animation_session/current32_20261023/qa_review01.json) acrescenta somente W2, preserva as 31 definições anteriores e abre com progresso separado. Cobertura 32/64; demais 32 entradas e revisão do conjunto continuam abertas. O único job AI do estudo R7/Walk4 terminou; os cinco originais foram preservados e a [sequência integral ficou retida](evidence/e1_closure_20261023/West_Run7_AI_source_review01/ROOT_REVIEW01.md) por abertura frontal excessiva nos intermediários2/3. Não há candidata ou timing aprovado desse estudo; eventual seleção exige proposta e revisão próprias, sem nova geração automática. Histórico anterior:

Registro 20/10/2026: [auditoria em 1×](../assets/art/motion_v5/README.md), 180 quadros e 143 fontes estáveis, recebeu parecer independente favorável para idle/andar/correr na bancada, com limites de translação/colisão/pausa ainda não exercitados. Dash atual confirmado como reutilização de fontes da corrida; permanece aberto. Primeiro piloto de deslize foi rejeitado por redução de volume e término sem apoio neutro. Segundo piloto E, com início/fim neutros, está em produção; outras direções aguardam revisão. Orçamento separado de 20 gerações incluídas, US$0, com recibos no lote.

Complemento: percurso parcial no Main real registrou 781 verificações, 723 quadros e 80 eventos em 60 atualizações: andar/correr nas oito direções, soltura, pressão contra base e pausa/retomada. Fontes estáveis e cena/áudio liberados; aguarda parecer visual independente. Duas tentativas com erros do harness permanecem inválidas, mesmo que uma delas tenha impresso PASS lógico. Superfície quadriculada é calibração, sem alegação de cenário final; dash novo e ações pertencem aos gates ainda abertos. Revisões independentes de QA e animação aceitaram o escopo parcial; a parada da corrida ainda fecha braços/tronco em um quadro (332→333 e 368→369) e exige refinamento. O dash E V3 recebeu parecer artístico favorável em bancada, após correção documentada de 326 pixels da bolsa, sem mudança de alpha, escala ou registro por quadro. O controlador e as outras sete direções ainda não foram aprovados.

Registro 20/10/2026, dash no controlador: a primeira tomada de 1.278 verificações/336 quadros foi [retida pela revisão independente](evidence/e1_dash_review/README.md): pose de impulso surgia após43,75–56px de deslocamento, e invulnerabilidade acionava vermelho de dano. Main agora separa o relógio de dano visual; o catálogo aceita intervalos autorais estritos por clip. Candidato E separado inicia nas poses de impulso e reserva0,06s à recuperação, sem mudar distância100,8px, custo9 ou duração física0,24s. Nova tomada de2.150 verificações/336 quadros em30/60/144 recebeu [parecer independente favorável](evidence/e1_dash_review/retake02/README.md), conferido pela coordenação: impulso imediato, recuperação após o deslocamento e ausência de vermelho de dano. Libera autoria das sete vistas restantes; não publica o conjunto parcial. As tentativas e fontes permanecem preservadas. Um piloto separado de parada E da corrida foi solicitado a partir da pose6 real e do idle original; recibo/ID e limite de5 incluídas/US$0 estão no ledger de stop_east. Nenhum resultado desse piloto está aprovado ainda.

Registro 20/10/2026, demais vistas do dash: S inicial foi rejeitada por girar para SE; a nova S mantém orientação frontal. N recebeu aceite artístico e registro constante (0,2) na bancada. As sete vistas seguintes passaram 2.150 verificações/336 quadros cada no controlador, com pausa, colisão e três frequências. [Dossiê e limites](../assets/art/motion_v5/evidence/dash_controller/README.md). NE/NW foram entregues pelos URLs oficiais dos trabalhos originais após erro QueuePool na consulta completa, sem regeneração. Orçamento: dez de vinte incluídas consumidas, US$0. Os rastros agora usam a fase visual do corpo; 958 verificações de movimento passaram. NE/NW já foram capturadas com essa correção; as outras tomadas preservam suas fontes anteriores. Revisão independente dos sete movimentos integrados e dos rastros continua pendente; o catálogo normal ainda usa o dash legado.

Registro 20/10/2026, parada da corrida: a primeira sequência foi retida por iniciar outra passada e perder o registro vertical na entrada. A reseleção conserva pixels e o quadro 6 original com seu registro exato. `ActorTransitions` aceita apenas a cobertura autoral declarada, com duração finita, entrada idêntica e interrupção imediata pelo próximo movimento/ação; ausência ou ambiguidade não empresta outra pose. [Piloto E/pose 6](../assets/art/motion_v5/evidence/stop_east/controller02/README.md): 157 verificações lógicas na revisão corrente e 461 gráficas/305 quadros na versão capturada, inclusive posição fracionária, pausa, dash e troca de mapa. Snapshots distinguem as versões. Uma de cinco gerações incluídas consumida, US$0. A revisão independente e a cobertura das demais solturas continuam pendentes; não declarar a parada da corrida resolvida no conjunto.

Registro 21/10/2026: [revisão independente de movimento](evidence/e1_motion_independent_20261021/README.md) aprovou os sete corpos novos, NE/NW e cinco recapturas de rastros (10.750 verificações/1.680 quadros). Coordenação aceitou e publicou somente a família dash completa nas oito direções em `motion_v5/catalog.json`, depois de v4, sem mudar pixels/pivôs/fases/física. Verificação de publicação: 171 casos, fontes aprovadas por hash, poses distintas da corrida e neutro final com os mesmos pixels visíveis/registro; Motion958 passou. A parada E/6 recebeu aceite restrito, cobre 1/64 entradas reais de corrida e permanece fora da produção. O plano documenta as 64 entradas; piloto oposto E/2 foi autorizado com teto de uma incluída/USD0, dentro das quatro restantes, sem liberar pontes em massa. BL-011.03 continua em execução pela cobertura da parada.

Complemento21/10/2026: parada E/pose2 recebeu [aceite independente de autoria](evidence/e1_stop_east_pose2_independent_20261021/README.md) e [piloto do controlador](evidence/e1_stop_east_pose2_controller_20261021/README.md), conferidos pela coordenação:360 verificações,220 quadros e33 capturas pontuais. A posição mundial não muda; a câmera continua suavizando e isso está distinguido da emenda do corpo. Entrada original, assentamento e saída idle preservados, pausa e interrupções corretas. E/2 e E/6 cobrem2/64 entradas autorais; sem publicação parcial ou empréstimo de outra pose. Duas de cinco incluídas consumidas,US$0.

Complemento21/10/2026, E/0: o [intermediário gratuito revisão02](../assets/art/motion_v5/stop_east/pose0/revision02/independent_single_review.md) recebeu aceite independente e da coordenação após corrigir sola/cuff em32 pixels, preservando o quadro anterior. Uma sequência local de seis poses está preparada para revisão temporal; uso proposto do assentamento já existente E/2/7 depende de compatibilidade observada nesta entrada, não de empréstimo automático do clip. Não aumenta a cobertura aprovada2/64 e não consome geração incluída.

Aceite posterior de 21/10/2026, E/0: a [sequência temporal](../assets/art/motion_v5/stop_east/pose0/sequence_01/independent_temporal_review.md) e o [controlador real](../assets/art/motion_v5/stop_east/pose0/controller_01/independent_review.md) receberam pareceres independentes favoráveis, conferidos e aceitos pela coordenação. São 319 verificações headless e 660 gráficas, 341 quadros, 42 capturas pontuais e 31 fontes congeladas. A entrada vem da pose real de corrida 0, posição mundial permanece constante, pausa/interrupções funcionam e o assentamento compartilhado foi revisto nesta transição específica. Em 60 Hz o filme de 30 fps não registra a breve pose5; ela aparece nas tomadas de 30/144 Hz. A cobertura restrita passa a **3/64** entradas, E/0, E/2 e E/6. Nenhuma parada parcial foi publicada; demais entradas e aceite do conjunto continuam abertos. Custo adicional zero.

Aceites seguintes de 21/10/2026: [E/source4](../assets/art/motion_v5/stop_east/pose4/independent_controller_review.md) recebeu parecer independente favorável no controlador,339 verificações headless/610gráficas,271 quadros e32 fontes congeladas. [E/source1](../assets/art/motion_v5/stop_east/pose1/retake03/independent_controller_review.md) recebeu o mesmo aceite,341/552 verificações,211 quadros e30 fontes. A nova entrada1→2→E2 foi revista especificamente, sem transferir o aceite do pai automaticamente; bancadas anteriores com corte de relógio inválido continuam retidas. Em ambos os controladores,15emendas ocupadas têm zero diferenças e o mundo fica imóvel. Coordenação aceita os dois escopos; cobertura então **5/64**, entradas E0/1/2/4/6, na sessão AnimationReview, não no catálogo normal. Orçamento então3/5 incluídas,US$0; E1 usa seleção sem nova geração.

Novos aceites restritos: [E/source3](../assets/art/motion_v5/stop_east/pose3/independent_controller_review.md) e [E/source5](../assets/art/motion_v5/stop_east/pose5/independent_controller_review.md) receberam parecer temporal e de controlador favorável, aceito pela coordenação. As ligações3→4→E4 e5→6→E6 encerram uma plantada com mundo imóvel, entrada literal, pausa/interrupções corretas e15emendas ocupadas sem diferenças cada. Cobertura corrente **7/64**, E0..6;57 combinações e revisão do conjunto pendentes. A ligação E7→0 foi rejeitada por armar outra passada; recuperação própria E7 está em revisão, com fontes preservadas. Orçamento corrente4/5 incluídas,US$0. O launcher separado expõe a cobertura; não há publicação parcial no catálogo normal.

Fechamento da primeira vista: [recuperação própria E7/tomada02](../assets/art/motion_v5/stop_east/pose7/retake02/independent_controller_review.md) recebeu parecer favorável de autoria e controlador, aceito pela coordenação:331 checks headless/659GPU,328 quadros,29 fontes e15emendas ocupadas sem diferenças. Variação de expressão/luz no endpoint foi examinada e registrada. Cobertura corrente **8/64**, todas as solturas E; faltam56 combinações das outras vistas. A [sessão8](evidence/e1_animation_session/current8_20261021/README.md) passou headless/Windows. O orçamento permanece4/5 incluídas,US$0, sem publicar a família parcial.

Parada S, primeiro piloto de 21/10/2026: a coordenação iniciou uma [recuperação própria da pose S/7](../assets/art/motion_v5/stop_south/PLAN.md), com referência e idle originais e seus registros exatos. Job `93d41beb-474f-4a00-b851-9abd47fd3493`, uma geração incluída/US$0 em orçamento separado; sem retry automático. As nove fontes foram recuperadas, mas a [revisão independente reteve o piloto](../assets/art/motion_v5/stop_south/pose7/pilot01/independent_review.md): registro inicial incorreto em relação ao catálogo resolvido e apoio alto em raw1. Provas preservadas; sem offsets por bbox ou controlador. Uma referência gratuita nova incorporou o registro real uma única vez no canvas, preservando os pixels opacos. Segunda tentativa explicitamente autorizada após a correção, job `9200e89c-af94-4c75-b66c-061b43667752`, mais uma incluída/US$0, cinco fontes recuperadas e também retidas: raw1 suspende apoio; alça/bolsa só aparece no fechamento, diferença já presente entre run7 e idle normais. Orçamento S total 2 incluídas; sem controlador ou terceiro job. A primeira captura também preserva um erro de caminho do log CLI, corrigido somente na invocação seguinte. A cobertura aceita continua 8/64, toda E; não publicar S ou atribuir seu resultado às outras fases. Trabalho independente da revisão da picareta, sem avançar E2.

A [auditoria da roupa após todos os overlays](evidence/e1_locomotion_wardrobe_review_20261021/README.md) conferiu79 fontes/72 quadros: os oito quadros de corrida S não têm a alça diagonal do idle; as outras sete vistas têm alça/oclusão correspondente. Isso explica parte da emenda retida. Um piloto gratuito S/7 preservou alpha e alterou58 pixels de roupa; uma revisão de17 pixels internos da alça restaurou a face clara do couro, aceita pela coordenação como insumo estático. Autorizada extensão gratuita somente aos sete S/run0..6 e às roupas das derivadas stop raw2/3, cada uma sobre a própria pose protegida, antes de revisão do conjunto. Não publicar apenas um quadro, não tratar pranchas CPU como captura Main e não atribuir essa inspeção de roupa à aprovação anatômica das outras vistas.

Fechamento dessa correção: o [conjunto de roupa S](evidence/e1_south_clothing_input_20261021/README.md) recebeu aceite estático e no Main pela coordenação, independente do autor QA. Captura real60updates/30fps com117 quadros,182 verificações e40 fontes estáveis, incluindo oito poses e emendas walk/idle. Publicados somente os oito caminhos run/down no overlay normal, com todos os metadados antigos literais; retestes de publicação181, movimento958 e transições157 passaram. Percurso headless normal sem override26 passou. Os dois derivados de roupa da parada são insumos; não recebem aceite de atuação, nem encerram as56 combinações pendentes. As51 suítes integrais anteriores precedem essa mudança de catálogo; esta correção tem regressão focal própria. Sem exportação.

Aceite posterior, somente S7: [sequência03](../assets/art/motion_v5/stop_south/pose7/sequence03/coordination_review.md) e [controlador real](evidence/e1_south_stop7_sequence03_input_20261021/README.md) aceitos pela coordenação após parecer QA e leitura independente. São339 verificações headless/671 gráficas,332 quadros,77 fontes estáveis e15 entradas ocupadas idênticas; quatro poses aparecem nas três taxas. Uma plantada/assentamento, sem relançamento, com roupa contínua. Olhos/franja mudam visivelmente, mas sem troca dominante de identidade na escala real; não chamar de piscar autorado. Cobertura passa a9/64(E0..7/S7),55pendentes. Integrada só no AnimationReview; abertura/restore passaram headless/Windows. Próxima S3 é proposta própria antes de controller, sem herdar este aceite. Nenhum novo pixel/geração ou publicação normal de parada.

Aceite seguinte, S3: [proposta01 no controlador](../assets/art/motion_v5/stop_south/pose3/proposal01/coordination_review.md) aceita pela coordenação na tomada GPU02:331 verificações headless/582 gráficas,251 quadros,78 fontes estáveis e15 emendas ocupadas sem diferenças. As quatro poses aparecem nas três frequências; a compressão encerra o apoio sem relançar a passada, mantendo roupa e posição mundial. A GPU01 continua inválida por perda de foco. Cobertura aceita10/64(E0..7/S3/S7),54pendentes; [launcher10 verificado](evidence/e1_animation_session/current10_20261021/README.md) em headless/Windows, sem publicação normal. Próximo lote: seis solturas S com fontes existentes; cinco propostas CPU foram liberadas para controlador, enquanto S4 viaR7 foi retida por apoio extra. Alternativa direta S4 passa por revisão própria antes de qualquer aceite.

Fechamento S: as [seis solturas restantes](evidence/e1_south_remaining6_input_20261021/coordination_review.md) receberam parecer QA e aceite da coordenação no Main:2076 verificações headless/3749 gráficas,1673 quadros,82 fontes estáveis e90 entradas ocupadas idênticas. Aceita S4 direta; viaR7 continua retida. Todas as fontes aparecem nas três frequências; fechamento de apoio/roupa/identidade revisto por entrada, sem novo pixel/job. Cobertura16/64, todas E/S,48 pendentes; [launcher16 verificado](evidence/e1_animation_session/current16_20261021/README.md) em headless/Windows com203 fontes estáveis e27 JSONs. Sem publicação normal. Próximo lote: diagnóstico CPU de N/run3 e7 com fontes existentes, antes de nova autoria ou controlador.

Fechamento N: as [seis paradas restantes](evidence/e1_north_remaining6_input_20261021/coordination_review.md) receberam parecer independente e aceite da coordenação:1928 verificações headless,3546 gráficas/1618 quadros,99 fontes estáveis e90 emendas ocupadas sem diferenças. N1 recolhe sem recuo; N2/N6 recebem a plantada sem novo impulso, com compressão breve visível. Uma suspeita de figura cortada em dois quadros foi investigada e descartada por PNGs originais/repouso normal idênticos; nenhuma fonte ou prancha foi alterada para ocultá-la. Cobertura24/64, todas E/S/N,40 pendentes. A [sessão24](evidence/e1_animation_session/current24_20261021/README.md) passou em headless/Windows depois da integral54, com226 fontes/35 JSONs. O [estudo O](../assets/art/motion_v5/stop_west/diagnostic01/README.md) recebeu [parecer independente de retenção](../assets/art/motion_v5/stop_west/independent_review01/README.md) antes do controlador: W0/W4→idle muda bruscamente perfil/volume de cabeça e torso, inclusive nos prefixos simples O3/O7. Corrigir essa ponte comum antes de ampliar; O0/O4/O5 ainda têm riscos próprios de recolha. Não houve nova arte, offsets, teste de controlador ou publicação dessa vista.

A [proposta de ponte O](../assets/art/motion_v5/stop_west/bridge_plan01/PLAN.md) separa intenção comum de bitmap universal: W0 e W4 têm diferenças reais de apoio/roupa. A [máscara exata W0](../assets/art/motion_v5/stop_west/bridge_mask_w0_plan01/PLAN.md) recebeu revisão da coordenação:558 pixels permitidos e3538 protegidos, incluindo mãos/cuffs e corpo inferior. Autorizada somente uma pose gratuita de giro parcial, sem ampliar máscara silenciosamente, mudar idle/registro ou iniciar controlador. W4 e os prefixos O0/O4/O5 não recebem aceite por essa proposta.

Primeiro piloto W0 recuperado gratuitamente e retido pela coordenação:178 alterações dentro da máscara e3538 pixels protegidos literais, porém o rosto ainda conserva o perfil e concentra o giro no idle final. Integridade não fecha atuação. Próximo passo é uma proposta curta de redesenho real de face/franja/pescoço/ombro, dentro da mesma máscara, antes de outra pintura ou controlador.

A [revisão W0](../assets/art/motion_v5/stop_west/bridge_w0_revision01/coordination_review.md) recebeu parecer independente e aceite da coordenação como insumo estático: olho/franja/orelha/pescoço agora indicam giro intermediário, com91 alterações sobre o piloto retido, quatro remoções de alpha e nenhuma nova inflação. O último ombro/peito/alça ainda exige piloto temporal próprio W0→revisão→idle. Não libera controlador nem W4/prefixos/quantidade de entradas; pacotes anteriores mantidos exatos.

O [piloto temporal W0](../assets/art/motion_v5/stop_west/terminal_w0_revision01/README.md),45/45/75ms com registros literais, foi retido pelo autor e pela coordenação: mesmo com antecipação facial, ombro/torso/braços/quadril/apoio mudam concentrados no idle aos90ms. Alongar o hold não corrige o corpo ausente. O [diagnóstico de projeção](../assets/art/motion_v5/stop_west/projection_diagnosis01/README.md) distingue perfil de walk/run da abertura de peito/ombro no idle; não prova lateralidade invertida ou confusão com SO. O endpoint atual do dash coincide com os pixels visíveis desse idle. Coordenação escolhe giro corporal próprio até o idle atual; próximo gate é plano de anatomia/máscara de uma W0, incluindo braços/pelve/apoio antes protegidos. Sem pintar ainda, alterar idle/dash ou iniciar controlador; W4/prefixos próprios e as oito entradas O continuam pendentes.

O [plano corporal W0](../assets/art/motion_v5/stop_west/whole_body_bridge_plan01/PLAN.md), cinco arquivos, foi lido e aceito pela coordenação como base do próximo piloto: 1.130 coordenadas permitidas, 2.966 RGBA protegidos e cinco pixels de sola literais. Libera ombros, braços, pelve e botas para um giro real. Esse pin de chão é uma restrição de desenho, não prova de apoio 3D; nenhum sprite, duração ou controlador foi autorizado neste lote. Cobertura permanece 26/64.

Execução22/10/2026: a [ponte corporal W0](../assets/art/motion_v5/stop_west/whole_body_bridge_pilot01/source_handoff01.json) foi produzida em uma operação Workbench gratuita, 0AI/US$0. Contrato, proteções/solas/NPZ e montagens passaram; porém [QA independente](evidence/e1_tile_alignment_20261022/qa_W0_bridge_native01_review.md), autor e coordenação retiveram a qualidade visual: manga/tórax verticais e giro insuficiente de ombro/pelve deixam salto ao idle. Fonte e tentativa preservadas, sem retry ou integração. Requer nova proposta corporal concreta; não alterar timing para ocultar o defeito. Cobertura continua26/64 e este trabalho independente não libera os cartões bloqueados pela mineração.

O [inventário diagonal](../assets/art/motion_v5/stop_diagonals/source_inventory01/README.md) conferiu68 quadros literais nas quatro vistas e74 fontes estáveis. A inspeção não revelou o mesmo salto extremo de perfil de O; foram preparadas duas hipóteses CPU NE3/NE7, com apoios e vizinhos próprios, para revisão independente. Não há nova arte, execução no motor, aceite ou aumento de cobertura por essas pranchas. As demais30 entradas diagonais e as oito oeste continuam pendentes.

O [parecer independente NE3/NE7](../assets/art/motion_v5/stop_northeast/independent_review01/README.md) liberou somente os dois pilotos de controlador. Headless passou319/323 verificações com136 fontes congeladas; GPU01 de NE3 foi retida exclusivamente por perda de foco, sem outras falhas, e NE7 gráfico não iniciou. Tentativa preservada, sem retirar a guarda ou atribuir aceite ao filme. Cobertura continua24/64; revisão temporal e eventual tomada nova continuam pendentes.

Fechamento posterior [NE3/NE7](evidence/e1_northeast_stop3_7_coordination_20261021.md): GPU02 passou564/649 verificações e571 quadros, após diagnóstico de foco e sem mudar candidatos/harness/guardas. Parecer independente e coordenação aceitam as duas entradas: aterrissagem/recolha sem novo impulso, roupa/identidade preservadas e30 emendas ocupadas idênticas. W4 de NE7 aparece uma vez no filme144Hz, limite declarado da amostragem. Cobertura26/64 e [launcher26](evidence/e1_animation_session/current26_20261021/README.md) headless/Windows aceitos; não publica paradas no catálogo normal, não aprova as demais vistas ou encerra E1.

Avanço independente23/10: [NE2/NE6](evidence/e1_closure_20261023/NE2_NE6_coordination01.md) e [NW3/NW7](evidence/e1_closure_20261023/NW3_NW7_controller_qa01/review01.md) receberam aceite focal de controlador. Cobertura aceita30/64(E/S/Ncompletas,NE2/3/6/7,NW3/7),34pendentes. NW: headless323/325 eGPU571/651checks/574PNG,QA1469/0; trinta emendas ocupadas idênticas, sem herdarNE. [Sessão30](evidence/e1_animation_session/current30_20261023/root_smoke01.json) abre em headless/Windows com41JSONs estáveis, F8normal/candidato/teardown e28entriesanteriores literais; sem publicação normal. Colisão comobstáculos e conjunto não são aceitos por esseharness. W0A03 foi retida como capa no braço; [A04](evidence/e1_closure_20261023/W0A04_qa01/review01.json) passou somente como insumo estático após segundo desenho; B02 foi retida por braço vertical e giro ainda concentrado no repouso; B03 foi redesenhada como conjunto e está em QA independente, sem teste de tempos, controlador ou entrada oeste aceita.





**Estado posterior de paradas — 23/10:** [B03](evidence/e1_closure_20261023/W0B03_qa01/review01.json) também foi retida; as duas tentativas manuais B foram encerradas, sem terceira renderização ou tempos usados para mascarar o corte corporal. [SE3/SE7](evidence/e1_closure_20261023/SE3_SE7_qa01/review01.json) e [SW3/SW7](evidence/e1_closure_20261023/SW3_SW7_qa01/review01.json) registram retenção antes do controlador (SW7 sem candidata). Interpolação corporal nova usa apenas W0 registrado e idle próprios, com contrato02 de chão59; um job/uma geração concluído e cinco originais baixados. A sequência completa foi retida por giro frontal excessivo; a seleção explícita0→AI1→AI4→idle passou somente na QA estática para planejar um piloto W0 no controlador, sem aceite temporal ou Runprefix herdado. Não há novas entradas aceitas: permanecem30/64.

**Marco corrente Run3 oeste:** [controlador focal](evidence/e1_closure_20261023/Run3_AI_controller01_qa/review01.json) aceito com732QA/0,333headless/0 e584GPU/0 (251quadros+42costuras). Rota somenteR3→W0normal→AI1→AI4→idle literal,205ms; outros índices não herdam o aceite. A sequência AI completa continua retida; headless01 com seis erros de PNG não importado também foi retido, seguido de importação Godot e reteste limpo. [Sessão31](evidence/e1_animation_session/current31_20261023/qa_review01.json) passou arranque/restauração emheadless/Windows,48fontes e226QA/0. Fonte01da integração foi retida por igualdade ArrayJSONfloat/Arrayint; fonte02 compara número integral finito, preservando gate/candidato/30defs. O smoke alterna catálogo porAPI e não pressionaF8. Cobertura31/64 somente em revisão,33pendentes, sem publicação normal.

Histórico de preparação29/10 — família64: as32 entradas faltantes receberam testes por input e pareceres visuais individuais favoráveis. A sessão64 passou em headless/Windows, com título/prólogo, isolamento e restauração; [recibo](evidence/e1_diagonal_stop_remaining15_20261029/authoring_session64_integration01/root_smoke01.json). Os pareceres NE/NW/W/SE/SW permanecem nos dossiês de29/10. O candidato completo foi preparado sem alterar o catálogo normal. Próximo gate: seleção sem allow_pending no Main padrão,64 identidades em30/60/144Hz, interrupções e colisão, seguido de publicação conjunta e regressões. Não encerra este cartão ou E1.

**Fechamento em 20/11.** A candidata importada repetiu a campanha de 18 capítulos e os 12 pisos da Mina da Aurora, com o primeiro combate no Abismo das Memórias e progresso restaurado. O plano de ação de cada ferramenta está ligado aos seus quadros e eventos. Uma variante nova do regador foi integrada em oito direções por metadados, com 564 comandos corporais idênticos, custo e marca preservados. A retirada experimental do clipe sudoeste produziu erro explícito de família. A prova libera a revisão conjunta de BL-011.04. [Campanha com importação padrão](evidence/e1_mining_release_verification_20261120/full_campaign_receipt01.json) · [Variante e critérios](evidence/e1_tool_metadata_variant_20261120/BL-011.02-checklist01.md)

### BL-011.04 Rever o conjunto de animação no controlador real

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: QA e integração

Depende de: BL-007.03, BL-007.04, BL-011.02, BL-011.03, BL-007.09, BL-007.10.

Entrega: percurso contínuo com oito direções, todas as famílias e tiers, troca durante gesto, cancelamentos e30/60/144 atualizações; confrontar imagem, corpo, ferramenta, alvo e momento do efeito.

Concluído quando: revisão independente aceita os critérios do épico e não há regressão de entrada, ação, persistência ou exploração. Fontes, fixtures, mídia e resultado são rastreáveis; quantidade de quadros ou PASS lógico não equivale a aprovação visual.

Aceite em 20/11/2026. O percurso integrado do Main da candidata passou 83 verificações em cada frequência, a 30, 60 e 144 Hz. Na mesma sessão entraram as sete ferramentas, o deslocamento nas oito direções, troca durante o gesto, cancelamento da pesca, entrada e saída físicas da mina, contato no cobre gerado e Save5. A revisão de composição reuniu o vídeo contínuo 1× recomposto dos comandos do motor e as matrizes de oito vistas e níveis de cada família. A prova focal de HUD e combate passou 59 verificações. A versão selada repetiu as 249 verificações da rota e 40 de toque a dois dedos, pausa e Continuar. [Revisão conjunta](evidence/e1_joint_tool_route_20261112/integrated_review01/README.md) · [Repetição selada](evidence/e1_pipeline_release_handoff_20261120/sealed_route_receipt01.json)

A revisão encontrou cinco vistas em que o aviso de quebra cobria o herói. A correção passou os 16 casos nas duas resoluções lógicas, com uma marca na célula e um aviso fora da silhueta. A versão selada também congela o aviso durante o mapa e limpa os efeitos antigos ao mudar de região. O aviso e a mineração revisada seguem no pacote candidato. [Prova do aviso](evidence/e1_joint_tool_route_20261112/integrated_review01/notice01/README.md) · [Reteste nas duas resoluções](evidence/e1_pipeline_release_handoff_20261120/sealed_notice_receipt01.json)

A [captura conjunta de mineração](evidence/e1_mining_frame_integration_20261112/combined01/README.md) verificou os avisos de recompensa e as barras nos quadros de impacto. O recorte leste mostra o número de dano recebido junto à cabeça do herói. Rever sua posição quando o jogador recebe dano enquanto usa a ferramenta, junto com a prova das demais interações deste cartão.

Na [comparação do aviso da rede](evidence/e1_net_capture_feedback_20261112/native_review01.json), a proposta privada retirou a cópia sobre o rosto e preservou os pixels da confirmação no HUD. Na [mina com golpe letal](evidence/e1_combat_feedback_pair_20261111/lethal_foreground_review06.json), o layout privado manteve a barra do inimigo sobrevivente inteira e a cifra visível. O [ensaio de toque simultâneo](evidence/e1_touch_emulation_order_20261112/native_review01.json) confirmou que o clique emulado chegava antes da propriedade do joystick e antecipava o golpe. A proposta privada passou sem janela e em nove capturas. A [correção na cena normal](evidence/e1_touch_emulation_order_20261112/focal_normal_native01.json) passou sem janela, com três capturas gráficas e nas cinco suítes afetadas. O adaptador anterior e os 31 relatórios foram restaurados após o ensaio. A [ativação do toque](evidence/e1_touch_emulation_order_20261112/local_touch_release01.json) passou as 84 suítes, preservou os 31 relatórios e repetiu o teste gráfico na cena normal após a instalação. O movimento no joystick virtual já pode começar sem antecipar uma ação. O layout da espada entrou no jogo normal com o corte autoral. O aviso de captura e a leitura dos efeitos no percurso com todas as ferramentas continuam em revisão conjunta.

Na [captura oeste da mineração](evidence/e1_mining_frame_integration_20261112/bundle01/follow02/native03/oeste_noroeste_2x.png), uma barra de vida ainda aparece acima da parede, separada do inimigo. Verificar oclusão e associação da barra ao ator no percurso conjunto de BL-011.04.

A pré-checagem mediu até 27,5 px de parede entre a barra e o slime no oeste e encontrou a âncora de altura fixa sem teste de oclusão. A captura leste também mostrou `−8` sobre a cabeça do herói, enquanto o cálculo de defesa do golpe indica 2 HP. A [reprodução nativa](evidence/e1_joint_tool_route_20261112/feedback_occlusion01/reproduction01/README.md) mediu o dano real de 2 HP com a cifra −8 sobre o corpo e 13 amostras de parede entre barra e slime no recorte oeste. O ensaio estrito falha nesses defeitos. A correção será testada depois da mineração conjunta. [Diagnóstico e roteiro A/B](evidence/e1_joint_tool_route_20261112/feedback_occlusion01/README.md)

Na [revisão em janela do aviso de minério](evidence/e1_mining_joint_scene_20261112/all01/notice01/README.md), o texto saiu da silhueta do herói durante as quebras do percurso com a picareta inicial. As duas ordens preservaram os 32 resultados de ação e exibiram os seis avisos a partir do quadro da quebra. A [montagem com os quatro níveis](evidence/e1_mining_joint_scene_20261112/all01/tiers01/notice01/README.md) passou em 1.984 quadros e 24 avisos, com as mesmas transações da matriz sem janela. A captura leste com a lunar mostrou a barra do slime sobre o herói. O [ensaio seguinte](evidence/e1_mining_joint_scene_20261112/all01/tiers01/notice01/bars01/README.md) reaproveitou o posicionamento de combate. A barra passou para baixo do slime e conservou seus pixels no preparo, impacto e recolhimento. As 16 ações e oito avisos da sessão foram preservados. O [patch reversível no controlador base](evidence/e1_mining_joint_scene_20261112/all01/tiers01/notice01/bars01/production01/README.md) passou 22 verificações com a picareta normal. A [comparação gráfica com os quadros preparados](evidence/e1_mining_frame_integration_20261112/feedback01/README.md) passou em 248 quadros, manteve as oito ações e mostrou os quatro avisos na quebra. A [regressão de toque e troca](evidence/e1_mining_joint_scene_20261112/all01/tiers01/notice01/bars01/production01/README.md) passou em 960×540 e 640×360. A espada e a picareta mantiveram o gesto capturado ao trocar de slot, inclusive com o clique emulado. A contraprova de 308 px úteis confirmou uma limitação da câmera presente nos dois controladores. A candidata continua privada.

Observação31/10/2026 para a revisão conjunta: as capturas da [espada S](evidence/e1_sword_s_Main_20261030/root_review02/review01.json) e da [rede E/S](evidence/e1_net_ES_Main_20261030/root_review01/review01.json) mostram barras de vida e textos flutuantes atravessando o herói em proximidade. Rever posicionamento/ordenação e legibilidade desses overlays, preservando a autoria corporal; esse aceite privado não encerra a apresentação da interface.

Observação30/10/2026 para a revisão conjunta: a [ponte normal da rega](evidence/e1_watering_publication_20261030/final_normal_review01/reticle_scope03.json) preservou os160 retângulos do ator e a água, mas um idle_after S/ferro mudou somente o indicador no chão:172pixels no recorte e256 no original, abaixo do corpo. Pés, direção nominal, alvo, energia, solo e última intenção eram iguais; ponteiro mundial e vetor bruto de facing não foram registrados. Causa não estabelecida, sem atribuição ao sistema operacional ou à família. Rever o retículo após a ação com esses dados explícitos; o aceite da rega não certifica equivalência global da interface.

O [reteste da mira no jogo normal](evidence/e1_joint_reticle_20261111/README.md) mostrou a borda do tile norte atrás da silhueta do herói. Após regar por input, mover só o ponteiro mudou 256 pixels nas duas células e conservou a direção bruta, o estado de repouso, o solo molhado e a energia. Andar limpou a mira do ponteiro. Esse recorte verifica a ordem de desenho e a resposta da mira; a revisão de todas as famílias segue pendente.

Observação21/10/2026: [Renderer03](evidence/e1_tile_reference_20261021/README.md) mostra textos “tic” remanescentes entre arenas repetidas; HP/custo únicos passaram. A correção independente está em BL-007.06; verificar sua integração ao mudar região/reset antes do aceite do conjunto. `particles` mantém vida1,2s e `set_region` não o limpa na fonte observada; não foi reproduzido como defeito numa sessão humana normal. Não confundir presença de texto com dano extra nem homologar o feedback completo pela aprovação da grade.

Observação posterior do renderer de aproximação: na [mira norte](evidence/e1_natural_approach_feedback_20261021/natural_renderer14/stills/central_stone_60_f0_d6.png), o contorno do bloco é desenhado sobre o corpo/rosto do herói. A seleção lógica e a leitura funcional da célula são avaliadas separadamente; este cartão deve compor indicador no chão/oclusão dos atores e rever contraste/ordenação no cenário final. O aceite funcional de BL-007.04/07 não homologa essa apresentação. Placa/NPCs desenhados por código ainda aparecem nas arenas com arrays de cenário limpos; não são uma amostra do kit final.

Refinamento pontual,22/10/2026: foi removido somente o texto“tic” dos golpes minerais parciais; som e marca de contato continuam. Isso evita o texto sobre a cabeça sem trocar a animação, alcance, ferramenta ou regra da recompensa. O testeBL-007.06 passou229checks/148eventos tanto em headless quanto na janelaGPU: agora usa depleção realHP1→0/+1minério/+8XP para provar o ciclo de vida de texto e acrescenta parciaisHP3→2 sem texto em30/60/144Hz. Pausa/mapa/transições/título/Continue/reload/reset/expiração e ausência de recompensa duplicada continuam cobertos; sem partículas injetadas. O relatório anterior foi preservado nos [recibos09](evidence/e1_tile_alignment_20261022/archives09/index.json). Captura posterior:4.634checks/8vistas starter60/704PNGs, com120estados únicos e96pares; aguarda parecer visual independente. [Prévia sem“tic”](evidence/e1_tile_alignment_20261022/no_tic_preview/eight_views_starter60.mp4). A regressão amplaFull04 está em execução com70suítes, incluindo compatibilidadeV1. Esta correção pontual não inicia nem encerra a homologação consolidada dependente das famílias restantes.

Aceite posterior do refinamento pontual: [QA sem“tic”](evidence/e1_tile_alignment_20261022/qa_no_tic_stone_review60.md) aprovou a limpeza do texto e preservaçãoBL-007.06;704originais/120estados/96pares e3.521checks independentes/0. Full04normal70 também passou e recebeu [auditoria final](evidence/e1_tile_alignment_20261022/qa_full04_review.md),71logs e33.537fontes exatos. O auditor inicial interpretava somentePASS/PASS_LOGIC_ONLY e reteve o novoPASS_V1_REFERENCE; saída inicial preservada e sibling02 reconhece explicitamente921/18, sem alterar logs/gate/teste. Este aceite de limpeza não encerra contatoE/W reaberto nem a revisão consolidada.

O [ensaio privado do feedback de espada](evidence/e1_combat_feedback_layout_20261111/visual_review02.md) eliminou sobreposições da barra e da cifra sobre herói e arma nos 32 acertos auditados. A primeira versão deslocava a barra em até 68,69 px entre amostras. A segunda mantém a barra junto ao inimigo, com deslocamento vertical de 13,88 px ainda observado no leste. As 64 rotas e 324 capturas preservaram acerto, dano e recuo. O [checkpoint](evidence/e1_combat_feedback_layout_20261111/checkpoint01/README.md) conserva as duas tentativas. Seguem pendentes múltiplos inimigos, golpe letal, bordas, toque e revisão conjunta.

O [ensaio com dois inimigos](evidence/e1_combat_feedback_pair_20261111/native_pair_review03.json) passou a lógica no Main atual. As oito capturas com foco mostraram uma sobreposição da cifra com o segundo inimigo. O ajuste do posicionamento do feedback ainda precisa considerar as duas silhuetas antes de integrar a espada.

O percurso conjunto percorreu as sete ferramentas e quatro transições automáticas por sessão a 30, 60 e 144 Hz no jogo normal. A prova conferiu troca durante gestos, pausa, conservação do plantio e recompensas, remoção do feedback mineral ao cruzar a borda, cancelamento e recolha da vara, confirmação de captura no HUD e golpe único de espada. Foram 186 verificações e 17.308 eventos. A rota de toque passou a 30, 60 e 144 Hz em duas instâncias da cena normal. Conferiu dois dedos simultâneos, troca pela barra, congelamento e liberação dos dedos, cancelamento e Save5 sem reaplicar a rega pendente ao Continuar. Foram 120 verificações e 90 eventos de toque. A bancada usou notificações do Godot para foco e suspensão. A revisão gráfica das oito direções e dos níveis segue em aberto. [Percurso conjunto](evidence/e1_joint_tool_route_20261112/README.md) · [Toque e Continuar](evidence/e1_joint_touch_route_20261112/README.md)

O [aviso lateral de quebra](evidence/e1_mining_joint_scene_20261112/mineral_notice01/visual01/receipt01.json) passou na captura do sul com cobre, ferro e lunar. Em 12 comparações de quadros, o texto saiu da faixa sobre o herói e apareceu no corredor lateral. O [ensaio do tempo de exibição](evidence/e1_mining_joint_scene_20261112/mineral_notice01/native_notice01.json) confirmou 426 amostras sem cruzar herói, ferramenta, contato ou interface. A [matriz de bordas e toque](evidence/e1_mining_joint_scene_20261112/mineral_notice01/edge_touch01/README.md) passou 12 ações em 960×540 e 640×360, com 568 quadros sem cortes nem cruzamento de bloqueadores. Na borda, o aviso chegou a saltar 71 px durante a exibição. No formato compacto, a primeira posição ficou 388 px distante da preferência. A [revisão estável](evidence/e1_mining_joint_scene_20261112/mineral_notice01/stability01/README.md) zerou o salto em 960×540 e usa um cartão da HUD desde a emissão em 640×360 quando falta espaço lateral. As duas dimensões passaram na captura. As sequências de avisos iguais e diferentes foram validadas sem janela, com recompensa imediata e duração de texto preservada. A fila de textos diferentes usou uma ocorrência de pedra de teste. Mudança de tamanho durante a exibição e captura da fila continuam abertas. A [pose intermediária sul](evidence/e1_mining_joint_scene_20261112/south_bridge01/README.md) apareceu entre a preparação e o impacto, inclusive a 30 Hz. A captura inicial no 2×2 confirmou o apoio das botas e ausência de sobreposição durante a descida. Os 27 gestos sem janela também cobriram a inicial no 1×1 e a lunar no 2×2, com o impacto aos 190 ms e as mesmas transações. A [matriz completa da pose intermediária](evidence/e1_mining_joint_scene_20261112/south_bridge01/matrix01/README.md) ampliou a prova para 216 gestos, quatro níveis, dois tamanhos, faixas −4/0/+4 e 30/60/144 Hz. A pose apareceu em 504 quadros e todos os 144 acertos mantiveram o impacto aos 190 ms.

Em 20/11, o jogo normal passou a exibir o dano aplicado após a defesa e a reposicionar a barra do inimigo quando uma parede interrompe sua ligação visual. O teste focal passa no Main em 59 verificações, incluindo dano inicial e lunar, barra junto à parede, invencibilidade e golpe bloqueado. As 84 suítes passaram no mesmo Main em duas execuções, com 31 relatórios restaurados. A revisão conjunta permanece aberta para o percurso completo. [Teste de combate](../tests/test_combat_feedback_normal01.gd) · [Recibo das regressões](evidence/e1_joint_tool_route_20261112/combat_feedback_regressions_20261120.json)

### BL-011.05 Substituir mineração pelo movimento de Stardew Valley

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Animação, gameplay, direção de arte e QA

Depende de: BL-007.04, BL-007.05, BL-007.07, BL-011.01, BL-013.

Entrega: trocar o gesto atual de mineração por movimento igual ao padrão de mineração de Stardew Valley, reproduzindo poses-chave, sequência, duração relativa de preparo/impacto/retirada e reação corporal observadas na referência. Usar a instalação autorizada e registrar a condição base (ferramenta, direção, buffs/velocidade quando aplicáveis) antes de fixar números. Produzir o herói e sprites próprios de Lunavale na câmera/escala aprovadas, com picareta curta em camada separada, mãos reais e equipamento substituível. Não reutilizar os pixels ou código extraídos da referência. A ação lógica continua pela célula inteira, com um único evento de efeito.

Concluído quando: medidas e poses da referência são reproduzíveis e distinguem observação de inferência; um piloto próprio integrado é comparado em1× no motor antes da expansão. Preparo, impacto e retirada são legíveis, pés/apoiados não deslizam e empunhadura não atravessa corpo/rosto/minério. Oito vistas próprias, tiers compatíveis, uso no vazio, aproximação natural e30/60/144Hz conservam o gesto e efeito único; troca de arma modifica metadados/arte sem redesenhar corpo. Revisão independente aceita ciclos contínuos e transições, com fontes/origem/custo. Publicação normal ocorre atomicamente após cobertura/revisão; screenshot isolada, contagem de frames ou timing presumido não aprovam a animação.


Situação corrente — 24/10/2026:

**Defeito que motivou a reabertura e requisito mantido:** Sammy relatou atuação norte ruim em topdown e picareta lateral à câmera. A [retenção artística](evidence/e1_tile_alignment_20261022/qa_N_human_actuation_reopen01.json) superou o parecer parcial da matriz short. O novo piloto norte e os oito starters abaixo já receberam seus aceites focais; eles não encerram a família. Continua obrigatório usar elevação, descida e recuperação humanas, com corpo e ferramenta concebidos juntos e exportados separados para troca de tiers. As oito direções devem ter mudanças próprias de pitch/yaw nas cinco chaves, conforme a estratégia observada em Stardew. Novos tiers exigem revisão de suas composições, sem herdar automaticamente o aceite da ferramenta inicial. Troca long/middle/short, rotação 2D lateral ou contato geométrico isolado não substituem esse critério.

Família própria de 24/10: os oito starters e 24 upgrades receberam aceite conjunto de arte, rig e matrizes; os 32 pares estão publicados no jogo normal:

| Vista | Inicial | Cobre / ferro / lunar |
|---|---|---|
| N | Main focal e master starter aceitos | Composição, mundo e rig aceitos nos três upgrades |
| S | BaseS03, Main focal e master starter aceitos | Composição, mundo e rig aceitos nos três upgrades |
| SE | Main focal aceito | Composição, mundo e rig aceitos nos três upgrades |
| SW | Main focal aceito | Composição, mundo e rig aceitos nos três upgrades |
| NE | Main focal aceito; review02 substitui critério óptico antigo | Três upgrades aceitos; settle distinto preservado |
| NW | Main focal aceito | Composição, mundo e rig aceitos nos três upgrades |
| W | Main focal aceito | Composição, mundo e rig aceitos nos três upgrades |
| E | BaseE02, Main focal e master starter aceitos | Composição, mundo e rig aceitos nos três upgrades |

**Fechamento — 24/10/2026:** o [gate independente final](evidence/e1_closure_20261024/full_family_matrix_QA01/RELEASE_gate01.json) aprovou a família completa e sua publicação normal, com 1718 vínculos de integridade e nenhuma falha. Revisão visual das 32 combinações/160 vínculos, lógica de 1536 casos, 108 casos de mundo, perímetros/depleção e pausa/troca/cancelamentos sustentam o aceite; equivalências e limites de cobertura GPU estão explícitos no parecer. Troca atômica e rollback foram exercitados; Main normal passou 64 casos CPU e oito casos/704 PNGs GPU. O comando canônico concluiu importação e 70 suítes, sem erros ou avisos, com 729 fontes estáveis e 24 relatórios anteriores restaurados. Perfil aprovado `fca2d75c`, ponteiro normal `e46c9809`. BL-011.02 e BL-012.03 passam a Pronto; E1 continua aberta e E2 não foi iniciada. As tentativas e retenções abaixo são históricas, sem alteração de seus bytes. Não houve exportação.

**Reabertura visual humana E/S — 23/10:** as [duas capturas preservadas](evidence/e1_closure_20261023/E_S_human_projection_reopen01/capture_preservation01.json) mostram o defeito também em starter/cobre, antes das novas revisões02. Na primeira, E K2/150ms e S K0/150ms perdem projeção/forma; na segunda, E K3/250ms permanece lateral em vez de apresentar o bico voltado ao chão. A indicação de K é a observada na captura; arredondamento do rótulo temporal não prova troca incorreta de chave. Reabrir desenho/projeção e sua relação com pegas/oclusão; não tentar corrigir só por recoloração, rotação 2D de toda a ferramenta ou mudança de tempo. O corpo reutilizável e a troca por metadados continuam requisitos. O critério novo exige cabeçote reconhecível na carga e bico descendente legível no impacto/assentamento, em 1× e no ciclo contínuo. Mudanças necessárias de aresta/rig precisam provar novamente contato real com o tile e as duas mãos.

**Master visual starter — aceite histórico, reaberto em E/S:** a [conjunta02](evidence/e1_closure_20261023/starter_family_review01/GPU_QA02/review01.json) recebeu parecer independente favorável,2291verificações/0,73PNG/readbacks/36pares e74fontes estáveis. A nova E resolveu `STARTER-VOLUME-001`; [Main E02](evidence/e1_tile_alignment_20261022/qa_E_Main02_review.json),3570QA/0, confirma contato nas duas pedras e retirada no corte anterior. Esses registros permanecem imutáveis, mas não autorizam superar o novo veto visual ou expandir a família sem correção e novo parecer conjunto. [Inventário02](evidence/e1_closure_20261023/Starter_family_tiers_inventory02.json) e manifesto03 preservam o corte técnico anterior; rig global, contato oculto, matrizes afetadas, quatro tiers e publicação continuam pendentes.

**Marco histórico — oito pilotos iniciais:** [NE Main02/review02](evidence/e1_tile_alignment_20261022/qa_NE_Main02_review02.json), [NW Main01](evidence/e1_tile_alignment_20261022/qa_NW_Main01_review.json), [E Main01](evidence/e1_tile_alignment_20261022/qa_E_Main01_review.json) e [W Main01](evidence/e1_tile_alignment_20261022/qa_W_Main01_review.json) completaram os aceites focais, cada um com quatro casos e352PNG. Verificações independentes: NE3708, NW3761, E3558 e W3995, sem falhas. O parecer NE01 permanece preservado, superado explicitamente pelo review02: o contato visível com a massa opaca é válido pelo contrato25; uma faixa estreita da face não determina dano. As capturas atuais usam o driver v2 com espera por foco e retenção após perda; não alegamos ter identificado a causa externa das perdas anteriores.

**Correção E anterior, reaberta pela projeção de impacto:** a [nova fonte própria](../assets/art/action_v6/mining_east_projection01/README.md) tem quatro desenhos e cinco slots 40×56, mantendo corpo, registro, pegas, segmentos, flags e relógio 475/140 da base. Uma operação nativa gratuita, sem geração IA, produziu o original `2747b36c…`; o [diagnóstico](evidence/e1_closure_20261023/E_starter_joint_scale_diagnosis01/DIAGNOSIS.md) está preservado. A [coorte E03](evidence/e1_tile_alignment_20261022/qa_E_Lunavale_cycle03_review.json), o [Main E02](evidence/e1_tile_alignment_20261022/qa_E_Main02_review.json) e o master conjunto receberam revisão independente própria. Não houve ajuste de corpo ou alvo para encaixar a ferramenta.

**Sequência histórica de reparo, já cumprida pelo fechamento de 24/10:** corrigir primeiro as projeções base E/S e suas poses adjacentes, validar o ciclo e o contato afetados e emitir novo parecer conjunto. Só então retomar adaptação/composição dos tiers e expansão às demais vistas. Os [nove estudos01](../assets/art/action_v6/mining_lunavale_tier_pilots01/README.md) e as [seis revisões02](../assets/art/action_v6/mining_lunavale_tier_revision02/production_handoff02.json) permanecem preservados; [GPU02](evidence/e1_closure_20261023/tier_pilot_composition02_GPU_qa/review01.json) e [QA técnica dos bytes02](evidence/e1_closure_20261023/Tier_iron_lunar_revision02_bytes_qa/review01.json) não superam o novo veto visual. O [adapter parcial](evidence/e1_closure_20261023/Mining_family_v2_adapter01/README.md) reúne apenas os oito starters: teste CPU02 e [QA independente](evidence/e1_closure_20261023/Mining_family_v2_partial_CPU02_qa/review01.json) continuam fatos técnicos do corte anterior, preservando a tentativa de serialização falha; fontes novas exigem novos vínculos e suporte a quatro tiers não pode ser inferido. O [plano versionado](evidence/e1_closure_20261023/Starter_family_tiers_plan01.md) e o [desenho técnico do reader](evidence/e1_closure_20261023/Mining_family_reader_v2_design01.md) continuam referências de arquitetura, com norte 48×64 e sem starter duplicado como tier. Depois vêm as 32 combinações, rig global, vazio, aproximação, materiais, tamanhos, 30/60/144 Hz e publicação atômica. A bancada `./tools/play.ps1 -MiningFamilyReview` mostra a revisão conjunta atual dos oito starters, com E02/S03 e sem Main ou progresso; a bancada antiga de tiers permanece histórica. Oito aceites focais históricos não encerram BL-011.05 nem E1.

**Correção focal E02/S03 — 23/10:** a [nova composição](evidence/e1_closure_20261023/E_S_physical_root_review02.md) ganhou face metálica contínua, terminal descendente E e bico principal legível S, com corpo/pegas/cauda/relógio preservados. Cada direção completou73PNG e controles limpos. A QA independente aceitou somente gesto/perspectiva e liberou novo Main isolado; E01/S02 permanecem retidas. Teste separado: `./tools/play.ps1 -MiningProjectionReview E` ou `S`. Contato, novo conjunto, materiais e publicação ainda dependem de seus próprios resultados; o jogo normal não foi alterado.

**Fechamento do reparo starter E/S — 23/10:** novos Main focais E/S passaram em quatro casos/352PNG por direção, com pareceres independentes. O [conjunto04](evidence/e1_closure_20261023/starter_family_review02/README.md) substituiu somente E/S, completou73PNG/269fontes estáveis e recebeu aceite visual dos oito starters para próxima derivação de tiers. `-MiningFamilyReview` usa esse conjunto atual. Os escopos de Main são starter/60Hz e vazio/pedra em dois catálogos; a bancada conjunta não amplia contato, rig, mundo ou dispositivos. Próxima execução: identidade e composição dos materiais, expansão e validação8×4. A família completa e publicação normal continuam pendentes; E1 não foi encerrada.

**Execução24/10 — upgrades e32combinações:** [frentes coordenadas](evidence/e1_closure_20261024/README.md) retomaram cobre/ferro/lunar a partir do master17b7. Arte prepara pilotos E/S/N03; integração desenvolve reader completo versionado sem preencher pares ausentes; QA confere fontes, identidade visual e a matriz afetada. A expansão às outras cinco vistas depende do aceite desses pilotos. O ponteiro normal permanece protegido até fonte/reader/família8×4/rig/matriz/regressão aceitos; a autorização de publicar depois desses critérios já foi dada por Sammy. Nenhuma exportação nesta etapa.

**Incremento24/10 — pilotos reais:** nove fontes03,45bindings e30originais nativos conferidos independentemente. O [gate de bytes](evidence/e1_closure_20261024/tier_pipeline_qa01/material_bytes_gate01.json) liberou composição diagnóstica; o [lote GPU](evidence/e1_closure_20261024/pilot_composition03_GPU01_root/report01.json) completou12painéis/73PNG, duas repetições, fontes estáveis e foco amostrado. Identidade dos materiais e expansão aguardam parecer visual. A revisão do readerv3 encontrou comparação indevida atlas/crop e teste temporal sem oráculo independente: ambos estão em correção antes do CPU e da integração dos17pares reais disponíveis. O jogo normal permanece na família anterior.

**Incremento24/10 — expansão liberada:** o [parecer visual9](evidence/e1_closure_20261024/pilot_composition03_GPU_QA01/review_portable01.json) aceitou os pilotos03 e liberou apenas autoria de SE/SW/W/NW/NE×três upgrades. Receitas15fontes/75bindings prontas, aguardando revisão de receita e produção nativa. Readerv3 corrigido e17pares reais passaram4386checks/0falhas em CPU30/60/144; a primeira falha de compilação do teste foi corrigida com preservação da fonte e repetição válida. Próximas dependências: fontes15 → gate de bytes/família32 real → CPU completo e composição32 → rig/matrizes afetadas → publicação/regressão. Sem antecipar E1 ou aceite dos novos pixels.

**Incremento24/10 — fontes32 montadas:** [QA de receitas5](evidence/e1_closure_20261024/expansion_pipeline_QA01/recipe_source_gate01.json) precedeu cinco chamadas nativas gratuitas e50downloads originais. Autoria15 passou1679checks/0falhas; o [gate independente de bytes15](evidence/e1_closure_20261024/expansion_pipeline_QA01/material_bytes_gate01.json) confirmou75recortes/contratos/PNG-NPZ e alpha/madeira/ink literais. As24fontes novas mais8starters formam32pares/160bindings em montagem real, ainda sem aceite visual completo. Importação de texturas Godot concluída sem exportar; ponteiro normal/configuração local intactos. Fonte32, CPU completo e composição/matriz seguem a ordem de dependências.

**Incremento24/10 — visual32 e lógica aceitos:** [QA visual32](evidence/e1_closure_20261024/full_family_GPU_QA01/review_portable01.json) aceitou os quatro tiers, projeções, ciclos e transições em1×/2×,292PNG. [QA de fonte final](evidence/e1_closure_20261024/full_family_source_QA01/review_final01.json) e CPU32/negativas06 concluídos. [Cobertura lógica independente](evidence/e1_closure_20261024/full_family_matrix_QA01/logical_coverage01.json):1536casos atuais/3072contatos,619900checks/0falhas, todos os cruzamentos8direções×4tiers×4minerais×2catálogos×2condições×3taxas. [QA dos perímetros grandes](evidence/e1_closure_20261024/full_family_large_GPU_QA01/review_portable01.json):32aproximações/64golpes/2816PNG aceitos; não inclui filme da depleção. Os108casos GPU de mundo cobrirão taxas, oclusão, três pares de contraste e contraplano E/W; vazio não se replica por mineral/catálogo, equivalência medida nos96grupos atuais. Guards M5 e depleção GPU em preparo. Primeira tentativa M5 expôs expectativa de energia que ignorava regeneração legítima; teste será corrigido com oráculo independente, mantendo produção intacta. Sem publicação antes dessas dependências e regressão.

Histórico dos incrementos anteriores, preservado com seus escopos:

Atualização de coordenação — 23/10: [SW no Main](evidence/e1_tile_alignment_20261022/qa_SW_Main02_review.md) recebeu aceite focal starter/60 Hz após quatro casos, 352 quadros e 4.082 verificações sem falhas. QA independente: 3.593 verificações sem falhas, 58 fontes preservadas; contato, custo e retirada conferidos. A tentativa SW01 permanece retida com 211 falhas, incluindo 199 de foco e 12 de outras verificações; não foi alegada correção de causa. A [ferramenta própria NE](../assets/art/action_v6/mining_northeast_projection01/README.md) já tem cinco desenhos e dois ciclos capturados; fonte e sequência aguardam QA independente antes do Main. Os pilotos N/S/SE/SW não aprovam os outros tiers, a família ou sua publicação.


- **23/10 — aceite Main SE e próxima SW:** [SEMain02](evidence/e1_tile_alignment_20261022/qa_SE_Main02_review.md) aceito no escopo starter60: quatro casos,352PNG/4082checks/0,3826QA/0,55fontes estáveis, contato exposto e partição literal nas cinco chaves. Main01 fica retido por foco e golpe inesperado isolado; causa não comprovada e nenhuma correção de gameplay alegada. A segunda execução usou os mesmos fontes e passou com área de trabalho livre. A candidata SW própria tem73GPU em bancada e aguarda QA; preserva repair01/pegas/rotações/segmentos heterogêneos por quadro, sem esticar tool para caber. Nenhuma promoção da família ou publicação normal.
- **23/10 — avanço S e SE:** o [piloto Main S](evidence/e1_tile_alignment_20261022/qa_S_Main02_review.md) foi aceito no escopo starter60: quatro casos,352PNG,3701checks/0 e3615checksQA/0; dois catálogos de apresentação, um efeito por golpe,190ms/custos/HP e partição frontal corretos. Quatro recusas reais pré-Main e teardown conferidos. Teste separado `./tools/play.ps1 -MiningSouthPlaytest`; candidata não ativa no catálogo normal. A [candidata SE](evidence/e1_tile_alignment_20261022/qa_SE_Lunavale_cycle01_review.md) passou73GPU/duas repetições na bancada e só libera próximo Main SE. Executor reutilizável em construção; outras vistas/tiers/rig completo e família continuam abertos.
- **23/10 — piloto próprio N no jogo:** [Main focal revisado](evidence/e1_tile_alignment_20261022/qa_N_Lunavale_Main01_review_readable.md): quatro casos,352PNG,3374checks/0; um efeito por golpe, custo/HP e retorno ao repouso corretos. Teste acessível com `./tools/play.ps1 -MiningNorthPlaytest`, campanha separada e somente N/starter candidato. Não é aprovação humana, de contato oculto, de rig ou família. Pointer normal preservado.
- **Próxima projeção: S/starter:** [plano atual das sete vistas](evidence/e1_tile_alignment_20261022/tool_projection_remaining07_plan01/plan02.md), fonte própria sul200×56, cinco slots/quatro desenhos e oito PNGs de composição; preserva corpos/pegas/rotações59858 e clock475/190. Reader N/S passou15checks/0. A primeira captura da bancada foi retida por sobreposição com a interface; a [segunda captura foi aceita para Main isolado S/starter](evidence/e1_tile_alignment_20261022/qa_S_Lunavale_cycle02_review.md),73PNG/duas repetições, sem aceite de contato ou Main já executado. Bancada disponível com `./tools/play.ps1 -MiningSouthReview`. Sem tiers ou aceite de família antecipado. Ordem S→SE→SW→NE→NW→W→auditoriaE, cada projeção precede tiers/matriz/família.
- **Candidata própria e retirada N:** conforme confirmação de Sammy, as ferramentas parecidas com o exemplo eram provisórias e não podem virar master. A [nova fonte Lunavale](evidence/e1_tile_alignment_20261022/qa_N_Lunavale_tool_source01_review.md) usa duas pontas curvas/paleta da inicial própria; retirada K4 distinta, cinco corpos preservados. O [gate de dois ciclos](evidence/e1_tile_alignment_20261022/qa_N_Lunavale_cycle01_review.json) confere73originais e relógios30/60/144, liberando somente Main isolado N/starter. Não é aceite de rig/família, impacto oculto ou playback humano. Ferramentas finais de quatro tiers e outras sete composições continuam dependentes.
- **Revisão acessível ao usuário:** `./tools/play.ps1 -MiningNorthReview` reproduz a candidata N/starter em bancada visual interativa, com pausa, quadros e velocidade. [Comando e controles](../assets/art/action_v6/mining_north_human_pilot02/README.md), [smoke e captura](evidence/e1_tile_alignment_20261022/north_human_interactive01/receipt01.json). Sem Main, acesso a progresso ou publicação; não substitui integração/gameplay na mina nem aprova o recolhimento.
- **Novo piloto artístico N:** cinco fontes corporais originais e projeções de ferramenta separadas estão preservadas no [inventário experimental](../assets/art/action_v6/mining_north_human_pilot02/README.md). A primeira composição foi [retida pela revisão artística](evidence/e1_tile_alignment_20261022/qa_N_human_sequence01_artistic_review.json): só a ponta aparecia no preparo. A [segunda prancha GPU](evidence/e1_tile_alignment_20261022/north_human02_optics02/with_tool01.png) redesenha carga/descida para mostrar cabeçote/haste; o [parecer focal](evidence/e1_tile_alignment_20261022/qa_N_human_sequence02_preparation_review.json) favorece somente K0/K1. Recolhimento, coerência da pega oculta e ciclo contínuo seguem abertos. Guias de skeleton não são palmas observadas; ferramentas em quatro tiers e outras sete direções ainda não foram produzidas nessa nova família. Custo corporal: três gerações incluídas/US$0; estudos de ferramenta nativos: zero incluídas/US$0. Não avançar Main, expansão ou publicação por esta estática.
- **Norte — correção em revisão:** a [contraprova dos PNGs reais](evidence/e1_tile_alignment_20261022/qa_N_contact_diagnosis02_review.json) encontrou mineração no ar em K2 nos quatro minerais registrados1×1 e nos dois acessos norte da pedra2×1. O cabeçote long fica separado da massa; aprovação lógica/grade não resolve esse defeito visual. O aceite norte anterior é limitado por esta errata. O [A/B global short/middle](evidence/e1_tile_alignment_20261022/qa_N_projection_Main03_review.json) conferiu2.464PNG: short foi selecionado somente para matriz diagnóstica; middle foi retido pelos vãos. Short preserva corpo, guias explicitamente inferidas, pés, pedra e relógio. Lógica192casos concluída sem falhas;A [matriz short](evidence/e1_tile_alignment_20261022/qa_N_short_matrix_review01.json) recebeu parecer favorável de gesto visível, contato rígido e ordem de oclusão nos64casosGPU/5.632PNG. Os32controles grandes e8visuaisN30/144 concluíram sem falhas nativas e estão em revisão independente; execução continua diagnóstica. Contato óptico oculto, conjunto e publicação ainda sem aceite. Não adaptar o gesto por alvo.
- **Noroeste:** [matriz afetada completa aceita](evidence/e1_tile_alignment_20261022/qa_NW_lowered_matrix01_complete_review.json): oito lotes, quatro materiais/tiers e dois catálogos,64casosGPU/5.632PNG. Auditoria independente21.472/0, leitura32pranchasocupadas/480estados e críticos4×. Direction e equipamentos relevantes são literais no pending59858; não chamar extrasNE de dadosNW. Duas tentativas inválidas por foco permanecem preservadas. Grandes/taxas/família não herdam este aceite.
- **Nordeste:** o renderer5102 reteve K4 por três pixels soltos; [errata](evidence/e1_tile_alignment_20261022/qa_NE_recovery_orphan03_04_errata01.json) limita os aceites antigos sem reescrevê-los. [Fonte06](evidence/e1_tile_alignment_20261022/qa_NE_recovery_native06_source_review.json), atlas03 e pending59858 preservam4.093RGBA/pegas/rig/relógios;45fontes/68descritores, sete vistas literais. [Precisão/lógica focal](evidence/e1_tile_alignment_20261022/qa_NE_cleanup_profile03_headless_review.json) e [estática47/56](evidence/e1_tile_alignment_20261022/qa_NE_cleanup03_static_review.json) passaram. O [piloto Main corrigido](evidence/e1_tile_alignment_20261022/qa_NE_cleanup03_Main_review.json) recebeu aceite temporal no recorte starter60/vazio+pedra/dois catálogos:352originais e116pares entre ciclos conferidos. A [matriz NE afetada foi aceita](evidence/e1_tile_alignment_20261022/qa_NE_cleanup03_matrix_review.json):192casos lógicos/80.540checks e64GPU/5.632PNG,32pranchas ocupadas e críticos ampliados; esse aceite permanece no seu escopo apesar da nova retenção norte. Não antecipar família/publicação.
- **Tamanhos e conjunto:** pedras 2×1/1×2 passaram no [baseline de geometria/interação](evidence/e1_tile_alignment_20261022/qa_NW_rectangles_Main01_review.md), que não aceita as costas antigas. Os novos controles completaram32casos grandes/2.816PNG e24casos visuais30/144Hz/3.072PNG. A revisão dos grandes revelou o novo defeito norte; testes nativos aprovados não certificam contato ou família. Retomar controles afetados somente após corrigir norte. Os minerais antigos e a família ee1 continuam no jogo normal; as candidatas corretivas permanecem experimentais.

Sequência concluída em 24/10: bases E/S corrigidas → ciclos e contato afetado → materiais E/S/N → outras cinco vistas → reader completo e conjunto 8×4 → rig e contraprovas afetadas → publicação atômica e regressão canônica. O gate final encerrou BL-011.05 e liberou BL-011.02/012.03 para retomar; E1 continua aberta. Alvo, ator e ferramenta não foram deslocados ou ocultados para contornar critérios de atuação.

O [dossiê de alinhamento](evidence/e1_tile_alignment_20261022/README.md) reúne fontes, custos, pareceres e provas atuais. O [histórico anterior completo](evidence/e1_tile_alignment_20261022/historico_BL01105_ate_40e54ba.md) conserva rejeições, aceites limitados, erratas e marcos de referência/piloto; não substitui a situação corrente acima.


Publicação local em 20/11/2026. A família revisada passou nos 32 ciclos 2×2, nos 32 contatos 1×1, nos 948 golpes por aproximação, no percurso das sete ferramentas e na campanha de 18 capítulos. As 84 suítes preservaram 31 destinos de relatórios. Após corrigir o caminho de saída do teste de combate, a retomada passou 59 verificações. O jogo normal passou pelo preflight e pelo carregamento dos seis atlas. O ensaio do Save5 confirmou dano, custo e retorno após Continuar nas reservas retangulares, com um marcador quando o formato ainda carece de arte assinada. [Regressão](evidence/e1_mining_promotion_20261120/canonical84_76e1_receipt01.json) · [Publicação](evidence/e1_mining_promotion_20261120/local_publication_receipt01.json)

### BL-012 Produzir um kit piloto de arte com PixelLab

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Arte e mundo

Depende de: BL-010, BL-013.

Entrega: kit pequeno de chão/transições, vegetação, construções e props para a fatia. Usar referências consistentes, metadados e controle de origem. PixelLab é ferramenta de produção; a seleção e a composição continuam sendo trabalho de direção artística.

Concluído quando: os elementos encaixam no mesmo chão e câmera, repetem sem costuras indesejadas, colidem na base e permitem leitura das interações. O lote foi integrado e revisto antes do seguinte. Preservar fontes, recortes e histórico de correções. Assets bonitos isoladamente não encerram o cartão.

Registro 21/10/2026: reaberto parcialmente após Sammy avaliar os minérios como feios no jogo. Integração, geometria e fontes técnicas de BL-012.01/02 permanecem preservadas, mas não anulam a rejeição de produto. BL-012.03 reavalia o padrão visual mineral antes de fechar E1. A composição do primeiro piso e os estados de desgaste/quebra serão produzidos em BL-019; não declarar a mina inteira aprovada pelo kit.

**Fechamento em 20/11.** O piloto reuniu casa, oficina, árvore, arco, poço, chão e água, com 63 verificações e 85 quadros contínuos de caminhada. O arco permitiu passagem, o poço e a árvore colidiram pela base e o herói ficou legível atrás da casa e da copa. O manifesto de entrega fixa os IDs que o renderer usa para caminho e água e preserva a origem das artes. A reabertura mineral foi concluída em BL-012.03. [Recibo do piloto](evidence/e1_kit_adoption_20261120/general01/receipt.json) · [Manifesto adotável](evidence/e1_kit_adoption_20261120/adoption_manifest.json) · [Parecer independente](evidence/e1_kit_adoption_20261120/independent_kit_review01.md)

### BL-012.01 Produzir e revisar as famílias que faltam no kit

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Arte e mundo

Depende de: BL-010, BL-013.

Entrega: completar a pequena família coerente de terreno, vegetação, construções e props, reutilizando somente fontes compatíveis já aprovadas. Provar árvore madura e minério de massa única antes de variantes; documentar pivô, base, face de trabalho, sort e escala global. Preservar fontes/derivações/rejeições e recibos de geração.

Concluído quando: cada família foi vista junto do herói e do chão em1×, com perspectiva/densidade/paleta compatíveis e interação legível. Minério substitui o perfil provisório junto da geometria, sem invalidar abordagens físicas; árvore madura não é a ornamental ampliada. Lotes seguintes dependem da integração do primeiro.

Registro 20/10/2026: árvore madura aprovada pela coordenação e revisão de animação no escopo do kit; percurso no Main registrou 243 verificações, 214 quadros, contato no tronco, contorno e passagem atrás da copa. Rocha01 foi rejeitada pelo porte; rocha02, por vários volumes/pedestal. A pedra autoral03 passou pela revisão visual e por 7.396 verificações de ocupação/projeção, liberando somente o piloto físico. `ResourceGeometry` agora aceita perfis nativos de forma atômica e Main desenha pelo mesmo pivô/escala; QA e arte verificam o perfil novo antes dos veios de cobre/ferro/cristal. [Handoff e limites](../assets/art/kit_v1/HANDOFF.md). Consumo confirmado desta frente: 12 gerações incluídas, US$0; variantes ainda não produzidas.

Complemento do piloto físico: [QA nativo](evidence/e1_native_resources/README.md), 118 verificações puras e 606 integradas, 6.552 eventos, oito direções em 30/60/144 atualizações e mineração progressiva dos 12 pisos. Como o gerador não cria stone na dungeon, os pisos usaram clones somente geométricos declarados, com IDs/HP/distribuição/recompensas originais; isso liberou a produção, sem fingir artes finais. [Piloto gráfico](../assets/art/kit_v1/evidence/stone_contact/README.md): 928 verificações, 406 quadros, circulação/pressão/oito contatos e passagem após depleção, fontes estáveis. A ferramenta antiga continua reprovada. Veios de cobre/ferro/cristal foram produzidos gratuitamente preservando alpha/pivô/base/face e receberam revisão visual independente favorável; agora aguardam integração dos materiais reais e novo reteste sem clones. Um problema de arredondamento da grade do teste legado permanece em correção, separado do aceite físico nativo.

### BL-012.02 Integrar o kit e entregar metadados reproduzíveis

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Arte e integração

Depende de: BL-012.01.

Entrega: catálogo pequeno de produção, cena-alvo, contatos, caminhos, oclusão e interações, consumidos sem ajustes dispersos. Manter histórico BL-010 imutável e delimitar explicitamente os mapas ainda não reconstruídos.

Concluído quando: outro responsável verifica o encaixe em movimento e a ausência de costuras/colisões de teto; fonte, receita e geometria reproduzem o lote. Kit fica pronto para o pipeline BL-014 e a fatia BL-015, sem alegar substituição dos sete mapas.

Registro 20/10/2026, encerramento do kit: quatro fontes minerais reais aprovadas, com veios/facetas próprios e alpha, pivô, base e face preservados. O caminho normal do Main publica os quatro perfis de forma atômica antes de construir o mundo e prepara suas texturas. [QA dos materiais reais](evidence/e1_native_materials/README.md) registrou 814 verificações, 6.632 eventos e mineração dos 12 pisos, sem clones de arte; a inicialização normal passou por título/prólogo em 28 verificações. O percurso integrado reuniu chão, arco, casa, árvore, poço e minérios: 2.843 verificações, 913 quadros e 111 fontes estáveis. [Revisão independente](../assets/art/kit_v1/evidence/integrated_handoff/independent_review.md) favorável de animação, conferida e aceita pela coordenação. BL-012, BL-012.01 e BL-012.02 encerrados no escopo do kit mínimo. Os relatos anteriores são históricos; cenário global, picareta N e gestos continuam abertos em seus cartões. Nenhuma exportação realizada.

### BL-012.03 Reavaliar o padrão mineral com o feedback de produto

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Direção de arte e QA

Depende de: BL-010, BL-012.02, BL-013, BL-007.05, BL-011.05, BL-007.08.

Entrega: observar a representação real dos quatro minérios em Main e na mina, em 1×, comparando material, silhueta, perspectiva, escala e encaixe no chão. Propor e revisar pedra pequena1×1 e grande2×2 com massa própria e os materiais correspondentes; preservar fonte/origem/custo e alinhar origem/ocupação ao contrato de grade, separando arte, base e ordenação. Não ampliar a PNG pequena para fazer a arte final grande.

Concluído quando: coordenação e revisão independente aceitam a amostra integrada, com comparação anterior/nova e critérios visuais explícitos. O padrão intacto não parece um ícone colado nem mistura ângulos/densidades. Pedra normal reserva1×1 e grande reserva2×2 com um ID/HP; colocação/remoção não sobrepõem caminhos/portais/outros objetos. Um piso de prova integra ambos e preserva HP parcial/removidos no save/load, com versão/migração explícita antes de mudar ordinais/distribuição do gerador. Entrega a BL-019 família apta a desgaste/quebra, sem produzir todos os pisos ou encerrar feedback só por contagem de testes. O parecer artístico de Sammy está no BL-022.04, na E7.

A prova de 20/11 confirmou o alinhamento da arte 1×2 e 2×1 às reservas de grade e recuperou as marcas das duas células por forma nos quatro níveis em arena privada. A expansão do kit continua aguardando o alcance em todas as aproximações do cobre 2×2 e a revisão integrada do BL-007.08. [Pedras retangulares](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/rectangular_stone01/README.md) · [Reserva do cobre em piso gerado](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/rectangular_copper01/README.md)

O [inventário de fontes e testes](evidence/e1_generated_rectangles_20261111/audit02/README.md) confirmou oito combinações com arte própria. Há fontes para os quatro tamanhos de pedra, cobre 1×1 e 2×2, ferro 1×1 e cristal 1×1. O gerador atual usa 1×1 no jogo normal. A política experimental de tamanhos maiores exige uma fonte de cada material emitido no piso, incluindo ferro e cristal nas camadas posteriores. O próximo ensaio retoma o cobre autoral 1×1 e 2×2 no mesmo piso após BL-007.08.

A bancada de interação já reuniu cobre autoral 1×1 e 2×2 no mesmo piso. Salvar e Continuar preservaram o HP parcial e a remoção, com marcas do aço e passagem pelas quatro células liberadas. A revisão visual do kit continua na dependência de BL-007.08. [Prova de Save5 e contato](evidence/e1_mining_frame_integration_20261112/bundle01/materials01/mixed_floor01/receipt01.json)

Situação atual — 29/10/2026: **bloqueado por BL-007.08 após retenção visual do cobre2×2**. A [captura GPU01](evidence/e1_copper2x2_20261029/runtime_execution01/README.md) concluiu 13.091 verificações/0, 12 pares/36 gestos e 1.092 PNGs, com foco válido. O [QA técnico independente](evidence/e1_copper2x2_20261029/runtime_QA01/matrix_gpu_technical_gate01.json) aprovou integridade e equivalência funcional; a [revisão artística](evidence/e1_copper2x2_20261029/runtime_art_QA01/GPU_review01/review01.md) reteve vãos e efeitos deslocados. Corrigir e revalidar a apresentação antes de expandir ou publicar minerais. Save5/Game/World/Main mantêm seu [gate final normal](evidence/e1_save5_20261029/compatibility_source01/normal_publication_QA01.json), com importação + 80 suítes e 1.770 verificações independentes/0. O Main02 posterior já provou a arte real no percurso de HP/save/remoção. Nenhum desses aceites funcionais encerra o bloqueio visual; catálogo continua kit_v1 e E1 aberta.

Registro funcional anterior à captura — 29/10/2026: [Main02](evidence/e1_copper2x2_20261029/runtime_QA01/main_functional_gate02.json) aceito com 383/0 e QA62/0 com arte real pequena/grande, três cenas, HP2→1, salvar/Continue, outra célula1→0, recompensa única, salvar remoção/segundo Continue e travessia das quatro células. A [matriz funcional de 12 pares](evidence/e1_copper2x2_20261029/runtime_QA01/matrix_headless_gate01.json) passou 7.619/0 e QA291/0: casos novos, mesmo ordinal gerado, 36 gestos e oito direções, starter/60Hz, cronologia de 140/190ms, família normal ativa e demais entidades intactas. Não houve janela/captura GPU; Sammy está usando o desktop e avisará quando livre. As contas/poses não aprovam contato óptico, faísca ou oclusão. [Registros e arquivo recuperável](evidence/e1_copper2x2_20261029/runtime_execution01/README.md) preservam falha geométrica inicial, reparo exclusivo do teste e execuções aceitas. Próximo gate do cobre é captura/revisão visual dos 12 pares, sem publicar catálogo ou iniciar E2.

Registro histórico da compilação — 29/10/2026: [compilação exata do cobre2×2](evidence/e1_copper2x2_20261029/runtime_execution01/README.md) aceita após execução nativa153/0 e [QA independente68/0](evidence/e1_copper2x2_20261029/runtime_QA01/compiled_geometry_gate02.json). Arte e variante permanecem literais; raster67/reserva64, face, apoio e quatro pontos da mesma entidade foram conferidos. A primeira rodada149/1 fica preservada: o probe confirmou um ponto na borda, em consulta distante, cujo arredondamento exigiu corrigir o critério do teste; o sucessor acrescenta quatro recusas de pontos exteriores e não altera física ou desenho. Próximo gate é o percurso Main com arte real, duas células/mesmo HP, salvar/Continuar, recompensa e passagem, seguido de capturas de contato/oclusão. Captura aguarda disponibilidade de foco da janela. Nenhum catálogo, gerador normal ou save pessoal foi alterado; E1 continua aberta.

Incremento visual posterior — 29/10/2026: [fonte própria de cobre2×2 take02](evidence/e1_copper_large_20261029/coordination_acceptance02.json) aceita pela coordenação após [parecer artístico independente](evidence/e1_copper2x2_20261029/source_art_QA01/review02.md). A take01 foi preservada e retida pelos dois veios em S; a segunda corrigiu somente 261 pixels da camada mineral, conservando host/relevo/alpha. Fonte nativa 80×80, camadas editáveis e 32 pins conferidos; o diagrama CPU mostra alpha/base dentro da reserva 64×64, sem ampliar o cobre pequeno. A variante de apoio/face/sort/impacto continua pending: não houve compilador, Main ou contato no motor para esta arte. Próximo gate é compilar a geometria e validar caminhada, mineração, oclusão, remoção e Save5 no piso V2 isolado, antes de expandir grandes materiais ou publicar catálogo. Dois desenhos Workbench gratuitos, 0 IA/US$0. Checkpoint funcional anterior: 869033ac, 187 arquivos conferidos byte a byte. E1 e BL-012.03 permanecem abertos.

No piso inicial V2, o cobre 2×1 e 1×2 gerado passou em 30 aproximações por input nas oito direções. Golpes em células diferentes de cada depósito reduziram o mesmo HP e a quebra liberou as duas células para caminhada. As fontes de pedra retangular foram resolvidas separadamente em 64×32 e 32×64. A aparência e o contato da futura arte de cobre retangular seguem em aberto. [Prova de ocupação e interação](evidence/e1_generated_rectangles_20261111/README.md)

Registro do incremento anterior de 29/10: em execução. A [entrega isolada de persistência e projeção](evidence/e1_next_20261029/README.md) recebeu [QA independente](evidence/e1_next_20261029/codec_review01/session_and_view_QA01.json), 158 verificações/0. Contexto externo completo, layout canônico e HP/removidos passam por arquivo real/nova instância; World confirma reserva 2×2, liberação das quatro células e 44 passos na rota, com 18 layouts V1 preservados. Nativos aceitos: 18/81/1585/69 verificações, sem falhas. World01 foi retido por erros no console apesar de falso relatório favorável. Deltas de dano são fornecidos pelo harness; não é gesto, recompensa, save normal ou migração. A próxima integração liga Game/World/Main ao contexto versionado e Save5/schema2 preservando V4/V1 e andares não visitados; arte grande dos materiais e piso também mantêm gates próprios. Catálogo normal continua kit_v1, gerador ativo V1 e save V4.

Situação histórica — 24/10/2026: pronto para retomar, com todas as dependências concluídas. O [gate final da mineração](evidence/e1_closure_20261024/full_family_matrix_QA01/RELEASE_gate01.json) encerrou o bloqueio de gesto; as provas de perímetro/depleção dos tamanhos 2×2, 2×1 e 1×2 e seus limites estão no parecer. Isso não publica o novo catálogo mineral: o jogo normal continua com kit_v1. Preservar fontes aceitas e retomar padrão dos quatro materiais, contato, piso de prova e persistência/versionamento, antes dos próprios gates de publicação. Arte de desgaste/quebra e recompensas no chão continuam em BL-019/019.01.

Situação histórica de 22/10/2026: dependência BL-011.05 retida pelo contato norte (NE/NW aceitos nos escopos afetados); novas publicações/expansões retidas. Fontes próprias 1×1/2×2/2×1 e 1×2 take02 e codec puro com QA independente permaneciam aceitos em seus escopos. Pedra 2×1 passou lógica/GPU, mas foi retida visualmente por NW. Pedra 1×2 take02 passou geometria e Main headless (22.758 checks/10 casos/880 estados/0), sem captura GPU/aceite de contato nesse corte. O rascunho de piso/save seguia isolado como preparo, sem consumidor de produção ou avanço de etapa.

Retomada após BL-007.05: dependência funcional de grade concluída; autoria pequena/grande, integração de piso e distribuição/persistência permanecem por fazer, sem reutilizar arte da referência.

Adendo21/10/2026: pesquisa de [construção visual](evidence/e1_tile_reference_20261021/visual_construction.md) orienta modularidade, bases, alturas e vãos. Grade32/escala47/56 mantidas; nenhuma imagem, mapa ou paleta de Stardew foi copiada. Suporte lógico2×2 em BL-007.05 não conclui esta produção artística/gerador.

Registro 21/10/2026: frente de arte retomada para diagnóstico e proposta pequena, sem novas gerações até definir causa e escopo do retrabalho. Não alterar a configuração local do usuário em project.godot.

Complemento21/10/2026: [diagnóstico no jogo normal](evidence/e1_mineral_product_review_20261021/README.md) confirmou silhueta repetida/parecida com botão, diferenças fracas entre materiais, chão ruidoso e paredes sem kit de caverna; o relato é procedente. Dois novos Pixen foram rejeitados por formato de totem/cubo (duas incluídas, kit14/25 consumidas,US$0). O cobre autoral gratuito03b recebeu aceite restrito de forma/câmera/material após remover uma faixa frontal semelhante a cobre líquido; [fonte e geometria candidata](../assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/README.md) preservam receitas/originais. A auditoria pura de60 verificações cobre alpha/base/face e oito headings; World/LOS/input/oclusão ainda aguardam o piloto independente. Catálogo normal não substituído; pedra/ferro/cristal terão massas próprias, sem simples recolorir o cobre. Interior, desgaste, quebra e drops mantêm seus cartões deE2.

Piloto independente03b: [World/input/oclusão](evidence/e1_copper03b_contact_20261021/README.md) aceito no escopo restrito,1.373 verificações headless e1.647 gráficas,274 quadros,31 fontes estáveis. Energia chegou ao teto por espera natural; três abordagens, LOS, depleção, recompensa legada uma vez e passagem posterior verificadas. Não aprova oito headings integrados/gerador/picareta. Na comparação conjunta, pedra01 e cobre03b receberam aceite visual restrito; ferro01 e cristal01 foram retidos por torreU/bacia e hastes como pilares. Uma revisão autoral gratuita de cada está em produção, sem publicar perfis ou alterar o fundo.

Família revista em 21/10/2026: a amostra conjunta pedra01/cobre03b/ferro03b/cristal03b recebeu [parecer independente favorável em 1×](../assets/art/kit_v1/mineral_revision_20261021/material_family_pilot04b/independent_visual_review.md), conferido pela coordenação, no mesmo chão atual da mina. O cristal ganhou suporte/terraço real e frente rochosa, preservando prismas; a última correção gratuita alterou 24 pixels, sem mudar alpha ou apoio. Seu [perfil candidato próprio](../assets/art/kit_v1/mineral_revision_20261021/material_family_pilot04b/geometry_candidate/README.md) passou 19 verificações e 1.918 amostras, sem vazio, sombra ou prismas na face; a margem mínima projetada é estreita, 0,14115 px. Raios analíticos não substituem caminhada e golpe. A prova dos quatro materiais por input real está atribuída a QA e depende da trajetória global de BL-007.04. Catálogo normal permanece com os quatro perfis históricos; não há publicação artística parcial ou aceite do cenário inteiro.

Complemento físico: a matriz E e seu recorte gráfico acima confirmaram os quatro perfis reais nos pontos caminhados, sem clones ou posicionamento de acerto. O padrão visual integrado e essa direção têm aceite restrito; N, demais direções, vizinhos/gerador e publicação continuam abertos. Desgaste, quebra e itens no chão permanecem em BL-019/019.01, como solicitado, sem serem considerados entregues por esta família intacta.

Revisão posterior de 21/10/2026: pedra01/cobre03b/ferro02/cristal02 receberam parecer visual restrito, mas a [análise fixa de aproximação](../assets/art/kit_v1/mineral_revision_20261021/material_family_pilot02/geometry_candidates/analysis/README.md) encontrou face de ferro deslocada, sem alinhamento em duas diagonais, e margem insuficiente do cristal. Ferro03 foi retido por aros/cavidades; a correção03b preserva a forma e recebeu [parecer independente favorável como insumo](../assets/art/kit_v1/mineral_revision_20261021/material_family_pilot03b/independent_iron03b_visual_review_animacao.md). Seu perfil próprio passou 17 verificações e 2.250 amostras de alpha/projeção; raios fixos continuam com margens estreitas e não provam usabilidade. Um piloto gratuito de host/terraço de cristal foi autorizado para corrigir material real, sem deslocar a face para vazio. Nenhum desses candidatos substitui o catálogo normal; aproximação natural, quatro materiais e gerador permanecem pendentes. Novas fontes Workbench não consumiram gerações incluídas nem dólares.

Correção de produto, 22/10/2026: Sammy identificou na prévia da mineração a pedra pequena deslocada em relação ao quadro verde. O [diagnóstico independente de ancoragem](evidence/e1_tile_alignment_20261022/README.md) confirmou centro lógico correto e pivô inferior aplicado nele, com apoio deslocado para o norte. Este cartão inclui fonte própria 1×1 com apoio central e silhueta contida na reserva, além de variantes próprias para 2×1, 1×2 e 2×2. Não corrigir apenas o desenho deixando face/sort/efeitos no referencial antigo, não esticar a pequena e não chamar fixtures de arte final. Um resolver de registro usa o mesmo transform raster para desenho e geometria; piloto pequeno em Main precede o restante. A seleção no chão e a composição com a mineração serão revistas em BL-011.04. A família corporal de BL-011.05 permanece preservada; E1 continua aberta.

Validação do piloto, 22/10/2026: a fonte própria pequena cabe na reserva1×1 e seu apoio está centralizado. O estudo estático floresta/mina passou8 checks e recebeu parecer favorável; a prova de input passou19.556 checks/48casos e a captura real8direções gerou704PNGs, mas o [parecer visual independente](evidence/e1_tile_alignment_20261022/stone01_review60.md) **reteve S/SE/SW por contato no ar**. Contagens funcionais não liberam arte. Corrigir poses de contato/acomodação com pés, cabo curto e relógio preservados antes de expandir os materiais ou publicar o mineral. O novo alvo expôs o defeito antes mascarado pela fonte elevada; não deslocar a pedra de volta para fora da célula. A seleção foi movida ao chão; o gateGPU registra separadamente ambiguidades de amostragem no contorno, sem certificar esses pixels como opacos.

PilotoS,22/10/2026: [88quadros em Main](evidence/e1_tile_alignment_20261022/qa_south01_review60.md) receberam aceite limitado starter/60Hz, com corpo abaixado/palmas reais/cabo curto preservado; a picareta agora alcança a pedra centralizada emK2 e assentaK3. A precisão do perfil passa256.810checks e o input2.791/6casos. A rejeição anterior de S/SE/SW continua histórica; **SE/SW ainda retidas**, em correção corporal própria antes da expansão de materiais. O seletor no chão passou72checksGPU e parecer independente restrito, sem fecharBL-011.04.

Família de contato02,22/10/2026: os pilotos [SE](evidence/e1_tile_alignment_20261022/qa_se01_review60.md) e [SW](evidence/e1_tile_alignment_20261022/qa_sw02_review60.md) receberam aceite independente limitado starter/60Hz/88originais cada. SW teve uma tentativa retida por um fragmento da bolsa fora do tronco; o reparo próprio preserva cabeça/palmas/pés, reposiciona a bolsa atrás do corpo e mantém o cabo curto. A família candidata completa `mining_tile_contact01/profile_pending02.json` conserva as outras cinco vistas, os equipamentos e475ms/contatos140ou190ms. Passou86.676checks/216casos/24.848estados em30/60/144Hz, com72contraplanos inaplicáveis declarados, e precisão256.810/256.808preparações; [fontes dos relatórios](evidence/e1_tile_alignment_20261022/archives04/index.json). A capturaGPU passou23.104checks/40casos/3.520originais. O [parecer independente completo](evidence/e1_tile_alignment_20261022/qa_family02_review60.md) leu40pranchas/1.948estados únicos/80ciclos e480pares, com17.601comparações de relógio/0falhas; aceitou a composição das 32 combinações e8contraplanos E/W no escopo opt-in/60Hz. A [auditoria lógica](evidence/e1_tile_alignment_20261022/qa_family02_logic60.md) passou190.048/0, distinguindo24.768estados da matriz e80checkpoints literais. A vistaN mantém oclusões autoradas, sem certificar pegas/contato escondidos; o texto“tic” continuaBL-011.04. [Nova prévia nativa](evidence/e1_tile_alignment_20261022/family02_preview/eight_views_starter60.mp4) reúne as oito vistas starter sem retiming. Este registro libera autoria dos próximos materiais/tamanhos, não publica a família/mineral nem concluiE1. Os três pequenos começaram em sibling próprio gratuito; gerador/save e recursos maiores continuam abertos.

Pequenos e feedback registrado,22/10/2026: o lote próprio `tile_resources_v1/small_family02` preserva stone1×1 e acrescenta copper/iron take01 e crystal take02. O [cristal inicial foi retido](evidence/e1_tile_alignment_20261022/qa_small_family02_sources01.md) por prismas alinhados/raízes na faixa comum e borda de recipiente; o [sibling02 corrige a leitura](evidence/e1_tile_alignment_20261022/qa_small_family02_sources02.md), sem apagar a tentativa. [Cobre/ferro](evidence/e1_tile_alignment_20261022/qa_small02_geometry01.md) e [cristal02](evidence/e1_tile_alignment_20261022/qa_small02_geometry02.md) receberam aceite de fonte/geometria para experimento em Main, não de metal/faísca/cenário. Alturas10/13/8,5 são medidas próprias; apoio e alfa ficam na reserva1×1, com o mesmo raster que face/sort/impacto. Handoff/NPZ/receitas preservados;8operações exatas gratuitas,0geraçõesAI/US$0. Capturas e piso de prova ainda são pendências.

O [adapter de feedback por célula](evidence/e1_tile_alignment_20261022/qa_cell_feedback_main02.md) passou1.137checks/10gestos em quatro footprints sintéticos e um erro de apresentação pós-resolução, com revisão externa favorável somente lógica. Células distintas selecionam regiões da mesma face, sem multiplicar HP/custo/loot, alterar a intenção ou a trajetória;1×1 mantém sua âncora. Uma falha de apresentação pós-resolução suprime a marca visual e mantém o acerto lógico. Isso não generaliza ao guard preexistente de fonte resolvida inválida. A [prova retangular2×1/1×2](evidence/e1_tile_alignment_20261022/qa_footprints_main01.md) passou586checks/6gestos, mesmo ID/HP e passagem após remoção; usa geometria legada declarada, não arte grande. [Relatórios06](evidence/e1_tile_alignment_20261022/archives06/index.json) e [07](evidence/e1_tile_alignment_20261022/archives07/index.json) preservam testes/limites. GeradorV1 continua emitindo1×1; distribuição maior, migração/save e arte dos objetos grandes permanecem abertos.

Aceite dos pequenos no Main,22/10/2026: a [revisão independente](evidence/e1_tile_alignment_20261022/qa_small02_review60.md) leu as30sequências dos três materiais novos, duas ações por caso, oito vistas e contraplanosE/W+8. Foram2.640originais/1.461estados únicos, mais88originais/49estados do controle de pedra. Cobre, ferro e cristal02 mantêm apoio dentro da reserva1×1, material legível e contato/faísca sem nova lacuna nas vistas expostas. Cada fluxo lógico passou22.042checks/54casos/6.272estados, com18contraplanos inaplicáveis; cada captura passou5.792checks/10casos/880PNGs. O QA refez2.728buffers/recortes e372pares, com13.203+441checks de relógio/0falhas e118.737checks lógicos/0; [relatórios preservados08](evidence/e1_tile_alignment_20261022/archives08/index.json). O [controle anterior/posterior do adapter](evidence/e1_tile_alignment_20261022/stone_control_after_adapter01.json) preservou88pares de PNG eRGBA byte a byte, somenteE/starter/ore/60. O aceite dos três materiais limita-se a starter/60Hz; outros tiers, visual30/144, quebra/loot e publicação continuam pendentes. A oclusãoN e o texto“tic” permanecem com os limites já declarados.

Dependência de tamanhos,22/10/2026: a autoria da pedra2×2 foi liberada pelo piloto pedra1×1 já aceito no Main e pelo gesto completo8×4. Essa dependência é por material; a liberação não aprovou antecipadamente cobre/ferro/cristal maiores. Agora os três pequenos também passaram o gate próprio acima. A pedra grande terá massa nativa independente, reserva64×64, umID/HP e quatro pontos por célula na mesma face; receita80×80 não equivale a fonte final. Testar as12aproximações acessíveis do perímetro, geometria observada, contato, remoção e navegação na mina antes de integração. Não aumentar a pequena por escala nem deslocar ator/alvo para forçar um contato.

Preparação de compatibilidade,22/10/2026: [V1 congelada](evidence/e1_tile_alignment_20261022/dungeon_v1_freeze_handoff01.md), removendo apenas a linha global `class_name` do gerador atual; nenhum consumidor foi trocado. A [referência preservada](evidence/e1_tile_alignment_20261022/dungeon_v1_reference01.json) tem18layouts finitos/76checks e inclui seed/dia/andar, digest, IDs ordinais/HP e exemplos de deltas; o módulo congelado passou921checks/18casos/0falhas contra esse corpus independente. Não é migração ou save real nem prova universal de RNG. Dispatcher, distribuição dos tamanhos, reserva de passagem e load/save sem perda continuam abertos; não usar a recuperação antiga que limpa deltas como migração. Full03 antecede esses três scripts novos.

Primeira pedra2×2 retida,22/10/2026: a [revisão nativa independente](evidence/e1_tile_alignment_20261022/qa_stone_2x2_source01.md) confirmou integridade das14referências/4camadasNPZ e coerência de densidade/paleta, mas reteve o desenho por circuito claro fechado, facetasVconcêntricas e contorno circular com leitura de medalhão. A compilação geométrica483/0 não aprova esse volume. Fonte01/receita/NPZ/pranchas permanecem imutáveis; sibling02 gratuito autorizado para planos abertos assimétricos e ombros desiguais, antes de Main ou expansão para outros materiais. O novo harness de12pares e caso lógico separado na mina passou somente análise de sintaxe; não houve execução Main com a fonte retida.

O [QA externo da preparaçãoV1](evidence/e1_tile_alignment_20261022/qa_dungeon_v1_freeze01.md) conferiu os bytes7772−28=7744, corpus18 e554vínculos de entidades com842verificações independentes/0. Mantém os limites: mesmo motor/corpus finito, sem dispatcher, save real ou migração. O teste de compatibilidadeV1 foi acrescentado ao runner normal, que passa a70suítes; o snapshotFull03 permanece histórico de69, sem aprovação retroativa dos arquivos novos.

Pedra2×2take02 no Main,22/10/2026: o [parecer nativo02](evidence/e1_tile_alignment_20261022/qa_stone_2x2_source02.md) aceitou a massa irregular e corrigiu o medalhão sem copiar a pequena. Fontes/NPZ e metadados medidos ficam preservados;8operações gratuitas/0AI/US$0 no lote. Sintaxe final e geometria483 passaram. Lógica03:27.387checks/12casos/1.056estados; captura03:33.723/12/1.056originais/24contatos. Caso separado na mina confirmaHP2→1→0 por células opostas,2pedras/+8XP uma vez, quatro células liberadas emAStar/colisão/caminhada e terceiroSpacevazio sem nova recompensa. A [revisão visual](evidence/e1_tile_alignment_20261022/qa_stone2x2_review60_03.md) **reteve east_top/west_top emK2**: metal atinge vazio acima do plano;K3 posterior não conserta o momento do efeito. Todos12painéis/180estados e144pares foram lidos,1.056PNGs/pre-encoder e73fontes conferidos; números não liberam arte. Duas vistasN têm lâmina oculta, sem certificação de contato invisível. O resumo da mina não serializa seu trace por update, limite explícito noQA. [Arquivo10](evidence/e1_tile_alignment_20261022/archives10/index.json) preserva também a tentativa02 rejeitada porPNGnovo não importado apesar doPASS numérico; importação explícita anterior ao03 resolveu a preparação, sem mudança de runtime. Não expandir tamanhos/artes maiores antes do reparo e novo gate.

Matriz adicional dos pequenos,22/10/2026: os três materiais1×1 passaram cada um86.914checks/216casos/24.848estados em30/60/144 e23.144checks/40casos/3.520PNGs starter/copper/iron/lunar a60. São120painéis/1.800estados únicos/1.440pares ao todo, [relatórios11](evidence/e1_tile_alignment_20261022/archives11/index.json). Permanecem diagnóstico/QA pendente, especialmente pelo contatoE/W reaberto; não são aprovação automática de todos os tiers nem base para publicar. Receitas próprias2×1/1×2 existem semPNG/Workbench e continuam bloqueadas pela composição2×2. Piloto puroV2 está em autoria de módulos novos sem consumidores; geração ativa e Save4 permanecem inalterados.

Bloqueio histórico de 22/10: a reabertura de BL-011.05 bloqueou BL-011.02 e BL-012.03; fontes e testes permaneceram preservados. Preparação lógica V2 sem consumidor não liberava produção, integração ou publicação. Esse bloqueio foi encerrado pelo gate final de 24/10, sem alterar as dependências para contornar o defeito.

Preparação isoladaV2 revisada,22/10/2026: [QA do piloto puro](evidence/e1_tile_alignment_20261022/qa_dungeon_v2_pure02.md) aceita38.515checks nativos/62.727externos,24pedidos mas23identidades distintas,729entidades/1.079células ocupadas e acessoBFS independente. Recusa densa não retorna piso parcial. Não há consumidor ou savecodec: fixar identidade de política/capacidades/tamanhos e regenerar/comparar antes de deltas; terreno continuaV1/Godot. Falha01 e observer02 rejeitados preservados, observer03 limpo; [recibos12](evidence/e1_tile_alignment_20261022/archives12/index.json) e [13](evidence/e1_tile_alignment_20261022/archives13/index.json). Gerador ativo/World/Game/Persistence/Save4/catálogo não mudaram. Preparação de dados não libera a dependência artística nem iniciaE2.


Retomada22/10/2026 após [Full05/QA](evidence/e1_tile_alignment_20261022/qa_full05_review.md): BL-011.05 encerrado e este cartão volta à execução. Todos quatro pequenos passaram a matriz8×4/60Hz com o gesto corrigido; pedra2×2take02 recebeu aceite focal dos12acessos emstarter60, sem antecipar outros tiers/tamanhos. O [handoff de arte](evidence/e1_tile_alignment_20261022/next_art_handoff01.md) libera executar as receitas próprias2×1/1×2 no Workbench gratuito, com medição e QA antes de Main. O [plano de codec/versão](evidence/e1_tile_alignment_20261022/generation_codec_integration_plan03.md) prepara módulos novos puros e depois piso de prova/arquivo isolado. V4 permaneceV1; não limpar deltas, mudar gerador global ou aplicar ordinal a layout diferente. Drafts sem consumidor não provam migração. Arte maior de cobre/ferro/cristal, distribuição, piso integrado e load/save continuam abertos; catálogo normal dos minerais ainda ékit_v1.

Incremento22/10/2026: [codec/dispatcher puros](evidence/e1_tile_alignment_20261022/generation_codec_gate01.md) passam33.733checks/26casos,35adulterações re-hashadas e uma recusa de checksum, sem mudar consumidores/saves/runner normal; revisão independente ainda pendente. [Harness retangular](evidence/e1_tile_alignment_20261022/stone_rectangle_harness01.md) reutiliza o fluxo real e preservou o controle2×2:12casos/24contatos/96queries iguais salvo campo informativo de tamanho. Fontes2×1/1×2take01 foram produzidas gratuitamente;1×2 foi retida em contexto por leitura de lâmina erguida e terá sibling próprio,2×1 aguarda parecer final antes de Main. Nenhuma arte mineral nova ou geraçãoV2 foi publicada.

**Fechamento em 20/11.** O Main da candidata integrou minérios pequenos e cobre de 2×2 no mesmo piso procedural. A revisão em escala de jogo aceitou as formas autorais, os materiais e o apoio no chão. A prova fez 464 verificações, cinco golpes e quatro retomadas pelo comando Continuar. O cobre grande teve HP 2→1→0 e liberou as quatro células; o cobre pequeno manteve 1 HP ao carregar a mesma partida. O conjunto mineral intacto fica disponível para o trabalho de desgaste e quebra de BL-019. [Recibo do piso e Save5](evidence/e1_kit_adoption_20261120/minerals01/receipt.json) · [Parecer independente](evidence/e1_kit_adoption_20261120/independent_kit_review01.md)

### BL-013 Estabilizar câmera escala colisão e profundidade

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Engenharia e mundo

Depende de: BL-005, BL-007, BL-010.

Entrega: convenção única de tamanho lógico, pivô, chão, sombra, volume de contato e ordenação por pés. Ajustar câmera e escala para arte legível sem tremulação ou mistura de pixels.

Concluído quando: herói passa pelo meio de arcos, atrás de casas e copas, tocando somente base de troncos/pilares; oclusão não esconde a ação essencial. Não há corte de sprite, colisão em telhado, costura de mapa nem tremulação no movimento em resoluções-alvo.

Registro20/10/2026, início após BL-010: coordenação assume câmera/perfil e integração main/world; QA escreve helper puro de metadados/contato, sem editar controlador; arte compara47/56 e1:1 em bancada separada, sem alterar o marco010 nem gerar novo lote. Verificar imagem temporal no renderer real, oclusão em movimento, margens e alvos sob HUD. Animação investiga em paralelo a contradição de entrada GPU em BL-013.01. BL-011/012/014 ainda não liberados.

Registro20/10/2026, revisão final: perfil `lv47-pixel-camera1`, janela inteira e origem de câmera quantizada integrados; casas receberam projeção de chão48px nativos em catálogo de produção separado do histórico010. Herói fica legível atrás de telhados/copas; água visual e pesca usam a mesma consulta. Minério vivo bloqueia corpo e navegação, mineração libera passagem, reconstrução preserva IDs/posições e Continue recupera chegadas legadas localmente. [Contrato](24_espaco_visual.md), [entrada e geometria](evidence/e1_geometry_input/README.md) e [regressões selecionadas](evidence/2026-10-20_e1_space_regressions.json) preservam provas e limites. Gravações30/60/144 e pesca terminaram com fontes estáveis; uma perda real de foco na tomada60 foi retomada pelo menu, com lacuna e posição registradas. Tentativas anteriores permanecem no pacote. Aguarda inspeção independente das imagens e filmes antes de encerrar/liberar BL-011/012. A borda visual provisória e a arte global continuam nos marcos de composição; não houve exportação.

Registro20/10/2026, encerramento: QA independente inspecionou sequências nativas1× das três taxas e pesca, conferindo32 fontes por rodada e hashes dos filmes960×540/30fps (877/868/866/208 quadros). Aprovação da coordenação e QA para câmera/contatos/oclusão/enquadramento no perfil escolhido; [pacote gráfico](evidence/e1_visual_space/README.md) distingue os lotes, falhas anteriores, retomada60 e fixtures144/pesca em segundo plano. Imagens lógicas e getters reais não são fotografia física nem homologação móvel. Libera BL-011/012; não aprova os gestos legados, cenário global ou descoberta humana. Nome flutuante de peixe limitado a110px foi observado, com toast íntegro, e permanece no polimento de UX.

### BL-013.01 Estabelecer tela segura e entrada por toque

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Engenharia e UX

Depende de: BL-005, BL-007.

Entrega: base de toque multitouch em paisagem, comandos pelas mesmas intenções de teclado/controle, adaptação de viewport e áreas seguras; liberação de entradas em pausa/foco/suspensão. É insumo independente da câmera artística de BL-013, motivado pela confirmação de Android/iOS na primeira versão.

Concluído quando: movimento, corrida, dash, interação, ferramenta/pesca e acesso aos menus funcionam com eventos de toque, sem recompensa direta ou comando preso, com múltiplos dedos e áreas seguras simuladas. A camada de toque não consome cliques dos controles da UI. Registrar limites: simulação não valida ergonomia, latência, assinatura, desempenho nem suspensão real em aparelho; percurso da fatia e validação física continuam BL-022/050/051/055.

Registro 20/10/2026: adaptador InputAction integrado, modo salvo em preferências, GUI não recebe mouse residual e fechamento reentrante não deixa painel órfão. Uma única deadzone0,18 corrige analógico parcial. Safe area usa transformação global real, incluindo barras/deslocamento, com overrides de teste preservados; GUI acompanha margens desde a primeira tela e resize.184 verificações puras,72 de entrada integrada (172 eventos,zero teclado),152 de UI e17 de lifecycle passaram. [Prova funcional r1](evidence/2026-10-20_e1_touch_input_r1.json) preserva a versão anterior à última correção de letterbox. Autoria/teste: animação; revisão/glue: coordenação. Aguarda inspeção das capturas de HUD completo antes de encerramento; não é certificação de Android/iOS.

Registro 20/10/2026, encerramento da base de toque: [revisão do HUD real](evidence/e1_touch_review/review.md) e cinco capturas960×540 com margens simuladas foram inspecionadas por animação e coordenação. Interagir passou a72px; instruções de HUD/Mochila/Opções acompanham o perfil; Pausa permanece acessível quando controles virtuais estão ocultos. [Retestes r3](evidence/2026-10-20_e1_functional_regressions_r3.json):190 verificações puras,83 de entrada/180 eventos/zero teclado e152 de UI. Capturas finais são fixtures visuais explícitas, separadas do teste de entrada; tentativas inválidas de harness gráfico estão registradas, sem aprovação. Não valida aparelho físico, ergonomia móvel ou a arte legada de fundo. BL-013 continua aguardando direção/câmera e seus próprios critérios.

Reaberto em20/10/2026: coordenação executou o mesmo teste integrado com janela OpenGL, sem headless, e obteve [21 falhas em77 verificações](evidence/2026-10-20_e1_touch_gpu_contradiction.json). Isso contradiz o PASS headless, sem invalidar as capturas de layout; causa ainda em diagnóstico pelo responsável de entrada. Investigar eventos/coordenadas/foco e corrigir antes do encerramento, sem trocar o fluxo por fixtures visuais. A string de escopo original do harness ainda diz headless; a nota de execução identifica a diferença real. Nenhuma certificação móvel alegada.

Registro20/10/2026, divergência corrigida e cartão encerrado: [causa, probe e retestes](evidence/2026-10-20_e1_touch_dispatch.md). O backend Windows recusava despacho reentrante de InputEventAction por Input.parse_input_event dentro do ScreenTouch, embora o estado consultável mudasse. O adaptador agora atualiza o estado e entrega pelo Viewport.push_input, preservando as mesmas intenções e fila. A regressão verifica callbacks reais;194 verificações puras e o mesmo fluxo83/180 eventos passaram tanto headless como GPU, com fontes estáveis. Coordenação repetiu o fluxo gráfico após a mudança de viewport para escala inteira: [83 sem falha](evidence/2026-10-20_e1_touch_integer_viewport.json). Aprovação de hardware físico continua fora deste cartão; enquadramento da boia/gestos continua BL-013/011.

Reabertura e correção em20/10/2026, apresentação inteira: a mudança para viewport revelou que `CanvasItem.get_screen_transform()` não incluía a transformação nativa com popups embutidos. O getter agora compõe origem nativa, `Window.get_final_transform()` e canvas local, contando cada offset uma vez. Android/iOS usam origem zero explicitamente, conforme as fontes oficiais; Window embutida/SubViewport não recebem um mapeamento fictício. [Probe e retestes](evidence/2026-10-20_e1_touch_safe_area.md):16 combinações reais de janela/offset/embed e12 recortes simulados passaram;197 verificações/183 eventos e83 integradas/180 eventos passaram em headless e GPU, sem teclado auxiliar, fontes estáveis. Insets inteiramente nas barras não invadem a área lógica. Cartão encerrado após revisão da coordenação; notch, ergonomia e suspensão em aparelho físico continuam nos marcos de plataforma.

### BL-014 Fechar o pipeline entre arte animação e level design

Etapa: E1 | Prioridade: P1 | Estado: Concluído | Responsável: Integração e direção de arte

Depende de: BL-004, BL-007.03, BL-007.04, BL-011, BL-012, BL-012.03, BL-013.

Entrega: importar um lote completo com manifest, contatos, animações, IDs, fonte e evidência de custo; verificar antes de disponibilizar no catálogo de produção. Versionar o contrato de câmera, densidade, proporções e pivôs associado ao lote.

Concluído quando: outro agente consegue integrar o kit a partir do handoff, sem adivinhar pivô ou retocar valores espalhados no código; personagem, ferramenta e cenário conservam proporção; arte antiga incompatível não volta por fallback silencioso. Mudar câmera/densidade/proporção/pivô reabre a revisão dos assets afetados e exige nova amostra integrada antes de continuar a família.

Aceite em 20/11/2026, após BL-011. A montagem parte do Git e do pacote com 69 arquivos e 48 referências de base assinadas. A importação padrão carregou a família V4 e os atlas assinados. Outro agente repetiu 464 verificações de mineração e Save5, 63 de circulação e composição exterior e oito comparações RGB pixel a pixel. O lote inclui pivôs, escala, IDs, reservas, máscaras, metadados de mão e os registros de fonte e custo. O ensaio de falha confirmou que um atlas inválido impede o golpe e exibe um marcador dentro da reserva 2×2. A versão íntegra continua usando os cinco formatos do catálogo ativo. Ferro e cristal 2×2 ficam para a ampliação da mina. [Montagem](evidence/e1_pipeline_release_handoff_20261120/README.md) · [Handoff](evidence/e1_pipeline_handoff_20261120/README.md) · [Recibo independente](evidence/e1_pipeline_handoff_20261120/independent_handoff_receipt01.json)

Extensão22/10/2026: a [auditoria dos demais elementos](evidence/e1_tile_alignment_20261022/other_entities_audit01.md) encontrou coletas1×1 desenhadas acima do centro, raiz de cultivo em(16,25) e props normais ainda baseados em percentuais/arte legada. O handoff deve declarar reserva, apoio central, acesso/vão, projeção e mapeamento raster comum para cada família integrada. Usar o mesmo referencial em desenho, base e sort; o kit de bancada aceito não equivale à conversão dos mapas. Não reaplicar o helper mineral limitado a2×2 em edifícios maiores nem transformar telhado/copa em caixa sólida.

O [inventário do handoff](evidence/e1_kit_handoff_20261111/README.md) conferiu 901 arquivos versionados do kit piloto e das sete famílias de ação publicadas. Ele registra os pivôs, bases, faces e os 32 encaixes dos atlas de terreno. O atlas de grama e terra aparece como `grass_tiles` no handoff histórico e como `path_tiles` no catálogo assinado. A composição final ainda depende do kit mineral, do uso das fontes no recorte jogável e da repetição por outro integrador.

**Ferramentas PixelLab verificadas em 22/11.** Para o cenário, comparar Map Workshop, salas e kits com referência de estilo em um trecho do BL-015.01 e medir transições, escala, pivôs e leitura em jogo. Testar o recorte de mobília por sala para preservar posições e liberar variações por morador. Usar os geradores de UI para estudar molduras no BL-022.02, com texto, foco, layout e entrada montados no Godot. Para ações norte/sul, comparar Animate with Text (New) e animação com esqueleto usando os sprites próprios registrados. Para oponentes e animais, experimentar estados direcionais e clipes curtos por espécie antes de ampliar. Controlar fonte, parâmetros e evidência visual. Se o PixelLab estiver indisponível ou sem gerações, continuar com arte original feita no editor, ImageGen ou outro fluxo que preserve câmera, paleta, densidade, registro e autoria de Lunavale. [API oficial](https://api.pixellab.ai/v2/docs) · [Animação com referência](https://www.pixellab.ai/docs/tools/animate-with-text-new) · [Ferramentas de mapa, salas e personagens](https://www.pixellab.ai/mcp)

## E2 Fatia vertical integrada

Execução iniciada em 20/11/2026. A rota do BL-015 libera o ciclo rural, a conversa piloto e as recompensas físicas. Com BL-017, o trabalho de rotina dos dois moradores pode começar. BL-019 mantém o registro da primeira incursão. BL-020 integra os sistemas jogáveis à narrativa e BL-021 fecha o retorno das ações dos ciclos rural e da mina. O BL-022 encerra a entrega técnica da fatia. O playtest e o parecer artístico ficam na E7.

### BL-015 Construir a pequena rota com qualidade de produção

Etapa: E2 | Prioridade: P1 | Estado: Concluído | Responsável: Level design e arte

Depende de: BL-009.01, BL-009.02, BL-012, BL-013, BL-014.

Entrega: fazenda, trecho da praça, casa principal, ambientes mínimos de moradia/trabalho de Célia e Bento e trajeto até a entrada da mina em Pedra Clara. Incluir o trecho de Bosque/Brejo necessário ao encontro com Rony, preservando sua localização e os demais requisitos narrativos reais. Usar blockout claro nas ligações ainda fora da fatia, sem fingir que os sete mapas estão acabados.

Concluído quando: caminho, escala, paleta e arquitetura formam um lugar habitável; cada prop tem função de composição ou gameplay; entradas são legíveis e nenhuma silhueta de ângulo incompatível permanece na área avaliada. Percurso completo funciona a pé e com corrida.

Requisito21/10/2026: usar o [módulo de grade](25_grade_e_interacao.md) na colocação de terreno, recursos e construções da fatia; bases e vãos têm ocupação explícita, separada de telhado/copa e sprite. O conjunto precisa demonstrar pedra1×1/grande2×2, caminho legível e portas/arcos transitáveis, sem colagem ou expansão arbitrária de assets. Não copiar o estilo/mapa da referência.

Aplicação22/10/2026 do pedido de alinhamento: na pequena rota, recursos pequenos devem ter fonte/apoio próprios centrados em1×1; objetos2×1/1×2 precisam da orientação/extensão correspondente, e grandes2×2 de massa própria. Bases de construções/móveis, pilares, portas e cercas devem declarar ocupação e acesso coerentes, preservando projeções altas e vãos. Conferir também ervas/flores/fibras/baú, hoje com pivô inferior e fonte legada; somente migrar a amostra da fatia após BL-014. BL-023/024/046 ampliam esse padrão, não adiam sua primeira prova.

Registro de 20/11/2026. O poço da praça foi centralizado em 2×1 células de 32 px, com o apoio contido no espaço reservado. O arco do Bosque ganhou dois apoios independentes, mantendo a abertura no eixo da trilha. Ambos usam o catálogo de produção e os pivôs do kit aprovado para composições pequenas. A prévia jogável abre no título com `./tools/play.ps1 -E2Preview` e usa progresso próprio. O [teste focal](../tests/test_e2_route_pilot.gd) passou 27 verificações pelo teclado desde Nova história: Fazenda → praça → Bosque → Brejo Manso → Pedra Clara → Fazenda, acesso ao trecho onde Rony vive, rota física até a aproximação da Mina da Aurora, poço com passagem por trás e arco transitável a pé e correndo. A revisão visual da rota integrada, o terreno da fatia e os exteriores e interiores de fazenda, praça e Pedra Clara seguem em BL-015. [Revisão do kit](evidence/e1_kit_adoption_20261120/general01/README.md)

**Incremento da fazenda e da praça.** A prévia E2 usa terreno em células de 32 px, com caminhos do atlas Wang do kit, 48 canteiros alinhados e pavimento próprio na praça. O caminho da fazenda liga a casa à área de plantio. A praça ganhou acessos pavimentados à casa de Célia e à ferraria de Bento. A fachada de Célia é própria, com janela de cozinha e estufa. A Casa do Recomeço e a ferraria usam as fontes aprovadas do kit. Cada soleira determina a entrada automática e o retorno ao exterior, com bases físicas nas laterais e no fundo e passagem atrás dos telhados. [Terreno](../scripts/vertical_slice_terrain.gd) · [Fachadas](../scripts/vertical_slice_facades.gd) · [Proveniência da arte de Célia](../assets/art/e2_route/celia_kitchen.geometry.json)

A casa e a ferraria da praça receberam interiores caminháveis. A prévia permite salvar e continuar nesses cômodos. O teste independente passou 120 verificações a partir do título, incluindo as três entradas a pé, as saídas correndo, Save5, oclusão e continuidade da rota. O teste de terreno passou 9.948 verificações, e a rota anterior passou 27. As regressões de Save5, interiores e geometria do mapa passaram. O pré-voo das 84 suítes conferiu as fontes atuais e os relatórios históricos. [Teste integrado](../tests/test_e2_farm_town.gd) · [Teste de terreno](../tests/test_e2_terrain.gd)

A captura no Godot Compatibility conferiu o terreno e as fachadas no enquadramento real de jogo. Os interiores de Célia e Bento apareceram após caminhar pelas respectivas soleiras. [Fazenda](evidence/e2_farm_town_20261120/farm.png) · [Praça](evidence/e2_farm_town_20261120/town.png) · [Casa de Célia](evidence/e2_farm_town_20261120/celia_house.png) · [Ferraria de Bento](evidence/e2_farm_town_20261120/bento_workshop.png)

**Incremento de Bosque, Brejo e Pedra Clara.** O terreno da rota alcança cinco mapas e conserva a grade de 32 px. O Bosque recebeu trilha e sinalização entre o arco e a saída leste. No Brejo, o passadiço de madeira leva à clareira de Rony e a margem usa o mesmo contorno da colisão de água. Pedra Clara recebeu pavimento de pedreira, um galpão frontal junto aos trilhos, a fachada de madeira e ardósia da Mina da Aurora e o portal de pedra do Abismo. Os volumes usam bases e vãos próprios. A Aurora mantém a trava de Rony, com corrente visível antes da conversa. O Abismo mantém a exigência do reencontro final. [Arte da Aurora](../assets/art/e2_route/aurora_entrance.geometry.json) · [Galpão](../assets/art/e2_route/quarry_shed.geometry.json) · [Portal do Abismo](../assets/art/e2_route/abyss_entrance.geometry.json)

A rota passou 48 verificações desde o título. O teste chegou à Aurora fechada, falou com Rony, entrou no piso 1 a pé e voltou a Pedra Clara pela saída antes de retornar à fazenda. O terreno passou 24.778 verificações, incluindo costuras e equivalência da colisão antes e depois da instalação das camadas. A regressão da fazenda e da praça passou 120 verificações. O pré-voo das 84 suítes conferiu as fontes e os relatórios fixos. A validação automatizada da rota usa a geometria para navegar. [Bosque](evidence/e2_pedra_clara_20261120/bosque.png) · [Brejo](evidence/e2_pedra_clara_20261120/brejo.png) · [Aurora fechada](evidence/e2_pedra_clara_20261120/pedra_clara_fechada.png) · [Aurora aberta](evidence/e2_pedra_clara_20261120/pedra_clara_aberta.png)

**Aceite de 20/11/2026.** O galinheiro, o poço rural, a fachada leste da praça, o abrigo do Brejo e a estação de Pedra Clara receberam arte própria com bases e reservas verificadas. A Casa das Marés ganhou entrada alinhada à soleira após a adoção de Lume. A ferraria ganhou forja, bigorna e piso de pedra na área de trabalho. A pedreira demonstra pedra 1×1 e cobre 2×2 com contato validado por golpe. Ervas, flores e fibras da rota têm imagem própria e centro no tile.

A revisão do viewport real percorreu os cinco mapas, os três interiores principais e a entrada da Aurora em 74 verificações e 9.018 quadros. O retorno passou pelos cinco mapas com corrida. A Casa do Recomeço usa uma fachada externa na prévia e conserva o interior de cada nível de reforma. O BL-016 está liberado após conferir BL-007, BL-007.03, BL-008 e BL-011, todos concluídos. Conversas, serviços e rotina dos moradores seguem nos respectivos cartões, e o piso da mina segue em BL-019. [Aceite e capturas](evidence/e2_bl015_closure_20261120/README.md)

### BL-016 Validar o dia de trabalho rural

Etapa: E2 | Prioridade: P1 | Estado: Concluído | Responsável: Gameplay

Depende de: BL-007, BL-007.03, BL-008, BL-011, BL-015.

Entrega: preparar, selecionar semente, plantar, regar, dormir, colher, guardar, cozinhar e vender em uma sessão orientada pelo próprio jogo. Revisar mira, alcance e feedback de canteiro.

Concluído quando: a pessoa entende o efeito e a falha de cada ação, não perde recursos por cancelamento e consegue completar o ciclo sem comandos internos. Chuva, falta de energia, estoque zero e canteiro ocupado têm resposta clara e recuperação.

Revisão22/10/2026: confrontar raiz/apoio, canteiro, tile mostrado, plantio/rega/colheita e seus efeitos no ciclo completo. A raiz atual em(16,25) precisa ser reconciliada com o centro lógico(16,16) no registro autoral comum; não deslocar só o sprite. Folhas altas podem projetar sobre vizinhos; fruto/base1×1 deve caber e ficar centrado, ou declarar ocupação maior com arte própria. Não dar colisão da imagem inteira a cultivos passáveis. BL-041 amplia espécies/estágios depois da prova rural inicial.

Início em 20/11/2026 após o aceite do BL-015. A primeira rodada partiu do título na prévia, preparou o canteiro, escolheu semente de nabo, verificou o consumo de uma semente, regou e descansou duas vezes e colheu o nabo pelo controle de interação. A revisão do registro visual da raiz, as etapas de armazenar, cozinhar e vender, e a matriz dos casos de falha seguem neste cartão. [Primeiro ciclo rural](../tests/test_e2_farm_day.gd)

**Aceite de 20/11/2026.** O percurso de dois nabos foi do título à venda. Uma parte foi guardada e retirada do baú, outra virou ensopado e uma unidade foi vendida pela caixa de envio. A rodada exercitou os botões com eventos de teclado e mouse. Conferiu cancelamento antes do contato e antes de confirmar no baú, terra despreparada, falta de energia, falta de sementes, canteiro ocupado e água da chuva. A chuva umedece a terra preparada e conta para o crescimento, sem cobrar rega. Solo, mira, toque da ferramenta, raiz e ordenação usam o mesmo centro da célula. A folhagem pode ultrapassar a borda e a célula cultivada permanece caminhável. [Teste](../tests/test_e2_farm_day.gd) · [Nabo maduro](evidence/e2_bl016_20261120/02_nabo_maduro.png) · [Cozinha](evidence/e2_bl016_20261120/03_cozinha.png) · [Chuva](evidence/e2_bl016_20261120/04_canteiro_na_chuva.png)

### BL-017 Criar conversa natural antes dos serviços

Etapa: E2 | Prioridade: P1 | Estado: Concluído | Responsável: Narrativa e UX

Depende de: BL-006, BL-007, BL-010, BL-015.

Entrega: diálogo piloto de Célia e Bento com aproximação, reconhecimento, fala contextual e encerramento; comércio, pedido e presente aparecem quando pertinentes. A ficha de amizade fica disponível como consulta, sem substituir a conversa.

Concluído quando: os dois têm voz, ritmo e reações distintos; trabalho/chuva/primeiro encontro/retorno mudam o contexto; leitura funciona com teclado, mouse e controle; conversar não concede crédito antes do ponto definido pelo diálogo. Cancelar e retomar não duplica evento nem trava o NPC.

**Aceite de 20/11/2026.** A prévia abre falas curtas de Célia e Bento sobre a cena, com retrato e respostas. Primeiro encontro, retorno, trabalho e chuva têm falas distintas. Pedido, presente e serviços aparecem depois da conversa. A resposta final registra o encontro. Sair durante a fala conserva amizade e progresso, e repetir no mesmo dia conserva a pontuação. O teste passou com teclado, mouse em janela escalada e eventos de controle. [Teste](../tests/test_e2_village_dialogue.gd) · [Célia](evidence/e2_bl017_20261120/01_celia_apresentacao.png) · [Bento](evidence/e2_bl017_20261120/02_bento_resposta.png) · [Bento na chuva](evidence/e2_bl017_20261120/03_bento_chuva.png)

### BL-018 Criar um ciclo de vida convincente para dois moradores

Etapa: E2 | Prioridade: P1 | Estado: Concluído | Responsável: NPCs e mundo

Depende de: BL-006, BL-013, BL-015, BL-017.

Entrega: Célia e Bento com casa/descanso, trajeto, trabalho visível, pausa, convívio e reação à chuva; comportamento de atividade que vai além de ficar no destino. O piloto valida o contrato antes dos 24.

Concluído quando: observá-los durante um dia explica quem são e o que fazem; apenas passar perto não congela sua vida indefinidamente; interação interrompe e retoma a atividade corretamente. Portas, caminhos estreitos, mudança de horário, ausência do jogador e save/load não criam teleporte visível ou inacessibilidade de missão.

Primeira verificação da rotina em praça. Célia e Bento alternam entre estações de trabalho caminháveis, mantêm o trajeto perto do jogador e retomam a atividade quando a conversa termina. A conexão com os interiores, a rotina completa e o teste de recarga seguem abertos. [Teste](../tests/test_e2_village_movement.gd)

**Aceite funcional e visual da rotina piloto.** Célia e Bento percorrem a praça, passam pelas soleiras de casa e da ferraria, fazem pausa à mesa e procuram abrigo quando chove. Na ferraria, Bento usa a bancada e a bigorna entre as pausas. Célia prepara a mesa comunitária e usa a escrivaninha em casa. A conversa pausa a rotina e retoma o trajeto ao sair. O teste conferiu movimento contínuo frame a frame nas duas passagens de Bento, trabalho com o jogador por perto, chuva enquanto o jogador estava em outro mapa, registro da posição ao continuar e acesso às conversas em interiores. O menu de moradores acompanha a localização atual. [Teste](../tests/test_e2_village_movement.gd) · [Ferraria](evidence/e2_bl018_rotina01/01_bento_na_ferraria.png) · [Casa de Célia durante a chuva](evidence/e2_bl018_rotina01/02_celia_abrigada.png)

### BL-019 Completar a primeira incursão na mina

Etapa: E2 | Prioridade: P1 | Estado: Em revisão | Responsável: Dungeons e combate

Depende de: BL-002, BL-007, BL-007.03, BL-008, BL-009.01, BL-009.02, BL-011, BL-012.03, BL-015, BL-019.01.

Entrega: entrada, primeiro piso com arte coerente, minério, encontro de combate, recompensa no chão, saída e retorno à superfície. Provar um inimigo com repouso/movimento, antecipação, ataque, recuperação, reação a dano e morte legíveis, com contato e janela de esquiva correspondentes ao desenho. Provar um minério com estados de dano/fragilização ligados ao HP, reação ao golpe e sequência de fratura/desaparecimento, sem trocar tudo por uma piscada de cor. Usar o ciclo de itens físicos de BL-019.01. Piso, paredes, luz, chão, escada, minérios e inimigos precisam da mesma câmera/paleta/densidade, caminhos legíveis e oclusão coerente. Testar uma variação procedural sem abandonar controle da experiência inicial.

Concluído quando: a primeira incursão é encontrada e completada por uma pessoa sem auxílio; arma e picareta têm contato/feedback corretos, perigo é anunciado, morte/retirada são recuperáveis e o retorno conserva itens/progresso. O bloqueio relatado por Sammy foi retestado no mesmo contexto de BL-001.

Registro 21/10/2026: incorporar o feedback de combate ruim, inimigos só caminhando, minério sem fragilização/quebra, ausência de drops e arte ruim da mina. Esses ciclos precisam funcionar juntos já na fatia; BL-038 e BL-033 expandem o padrão aceito, não são o primeiro momento de corrigir o básico. Minério danificado conserva estado após salvar/carregar conforme HP; golpe vazio é permitido, mas só contato compatível afeta o mundo. Vídeo inclui aproximação, golpe errado/vazio, dano progressivo, quebra/morte, queda do item, recolhimento por proximidade e retorno.

O primeiro piso da prévia já recebeu ardósia própria sobre as células transitáveis, com sombra de borda e luz perto das passagens. Uma captura no mapa ativo registrou o chão, escada e saque, ainda com as escadas e parte dos volumes provisórios. [Captura](evidence/e2_bl019_piso01/piso_1.png)

O cobre 2×2 da pedreira passou por golpe, fragilização, gravação e recarga do HP, fratura em fragmentos e desaparecimento no teste gráfico. A arte de desgaste reaproveita os pixels do próprio veio e a colisão só cede quando o jogo registra a quebra. A mesma regra usa o HP original do veio no mapa da mina. A prova de combate e da rota está registrada a seguir. [Rachadura](evidence/e2_bl019_piso01/cobre_fragilizado.png) · [Fratura](evidence/e2_bl019_piso01/cobre_fratura.png) · [Teste](../tests/test_e2_ground_loot.gd)

**Validação técnica da incursão.** O percurso automatizado começou em Nova história, falou com Rony e entrou e saiu a pé. Provou antecipação, salto, esquiva, contato único, reação à espada, recuperação e derrota do slime, além de cobre do veio e do inimigo no chão. O ensaio de esquiva fixou a posição inicial de um slime para comparar o mesmo golpe. Uma segunda expedição conferiu a variação do piso e venceu um inimigo em posição e estado naturais. A gravação e a recarga mantiveram os recursos recolhidos e o retorno à superfície. O piso ganhou faces de parede de ardósia e degraus com iluminação para distinguir as passagens. [Teste](../tests/test_e2_mine_incursion.gd) · [Antecipação](evidence/e2_bl019_piso01/01_ameaca.png) · [Salto](evidence/e2_bl019_piso01/03_salto.png) · [Derrota e saque](evidence/e2_bl019_piso01/05_derrota.png) · [Veio rompido](evidence/e2_bl019_piso01/08_veio_quebrado.png)

**Revisão de entrada, escadas e câmera.** Uma partida nova foi salva e retomada junto à boca da mina antes da conversa com Rony. A fachada permaneceu opaca durante a aproximação, e a entrada fechada indicou Rony e o Brejo Manso. Após falar com ele, a entrada e o retorno funcionaram por caminhada. O piso distingue as duas escadas por setas e degraus e dá prioridade à instrução de travessia perto delas. A checagem gráfica confirmou a ardósia na extremidade do mapa depois de deslocar a câmera, e a caminhada pela escada de descida levou ao piso 2 na segunda expedição. A regressão da rota manteve 74 verificações em 9.018 quadros simulados. [Entrada fechada ao continuar](evidence/e2_bl019_piso01/00_entrada_fechada_ao_continuar.png) · [Aproximação da descida](evidence/e2_bl019_piso01/10_escada_de_descida.png)

O baú antigo agora usa a arte de mobiliário de Lunavale e o mesmo ordenamento por profundidade dos atores. A dica de navegação é calculada à parte da interação. Na segunda expedição, a prova de jogo abriu o baú junto à escada, confirmou relíquia, ensopado e 30 ouros, salvou e recarregou a abertura e desceu a pé. [Baú e escada no mesmo enquadramento](evidence/e2_bl019_piso01/11_bau_ao_lado_da_escada.png)

**Pendente para o aceite de BL-019.** Observar alguém jogar uma Nova história em `./tools/play.ps1 -E2IncursionPlaytest`, usando apenas as pistas do jogo, até encontrar a entrada, completar a primeira incursão e voltar à superfície. Registrar a primeira pista seguida, as hesitações, o que foi recolhido e o retorno. O comando usa um progresso dedicado à observação. O ensaio automatizado conhece a rota e a observação segue registrada neste cartão. Por decisão de Sammy, BL-019 deixou de ser uma dependência para continuar a E2. Os aceites integrados da fatia estão em BL-022.03 e BL-022.04, na E7.

### BL-019.01 Criar recompensas físicas e coleta por proximidade

Etapa: E2 | Prioridade: P1 | Estado: Concluído | Responsável: Gameplay e persistência

Depende de: BL-007.03, BL-008, BL-011, BL-015.

Entrega: sistema compartilhado de drops para mineração e inimigos. Quebra ou morte cria pilhas visíveis no chão com breve saída/queda e repouso legível; o personagem recolhe ao passar perto, sem menu ou tecla obrigatória. Quantidade/tabela de recompensa e posição segura ficam determinadas uma vez pelo evento de origem. Extender persistência e transações para itens soltos por mapa/piso/expedição, sem perder o estado de saves anteriores.

Concluído quando: recompensas não entram diretamente na mochila ao quebrar/matar e não se duplicam em frames, transições ou recarga. Aproximar recolhe apenas a quantidade que cabe; excesso permanece disponível e nunca some por mochila cheia. Save/load/retorno ao piso preservam pilhas e não rerrolam prêmio; morte do ator e recuperação têm política explícita. Pilhas não nascem em paredes/água/fora do mapa, coleta não atravessa obstáculos nem outro piso, e IDs/quantidades são conservados até o commit. Desenho/oclusão, raio de coleta e som comunicam queda e recolhimento sem esconder o combate. QA prova minério e inimigo pelo caminho normal e cenários de inventário cheio, coleta parcial e falha de gravação.

Registro 21/10/2026: requisito de produto para mineração e combate; primeira implementação pertence à fatia E2. BL-033/034/038 reutilizam esse sistema em vez de manter fluxos concorrentes de recompensa imediata. As dívidas de recompensa e garantias de integridade já implementadas em BL-008 serão migradas/compatibilizadas, não removidas silenciosamente.

**Aceite de 20/11/2026.** Picareta e espada transferem o resultado à mesma fila persistente de recompensas físicas da prévia. A posição é escolhida uma vez em chão transitável e seco. A pilha cai e repousa antes de poder ser recolhida por proximidade, com linha de visão. A coleta só transfere o que cabe e mantém o restante na pilha. O Save5 guarda a posição e o saldo da pilha vinculados ao recibo original e, na mina, à expedição e ao piso. Desmaiar leva o jogador de volta à fazenda e mantém o saque no piso. Quando o descanso encerra a expedição, o saque restante passa às recompensas guardadas. Saves antigos continuam legíveis.

O teste partiu do título, quebrou a pedra com a picareta e confirmou coleta parcial, obstáculo no raio de coleta, save, falha de gravação e recarga, retorno ao mapa e reentrada no piso. Um inimigo preparado no piso 1 isolou o contato real da espada para conferir queda, persistência, desmaio e recuperação de fim do dia. O confronto completo e o acabamento visual do piso ficam em BL-019. [Teste](../tests/test_e2_ground_loot.gd) · [Pedra no chão](evidence/e2_bl01901_20261120/01_recompensa_de_mineracao.png) · [Saque do inimigo](evidence/e2_bl01901_20261120/02_saque_de_combate.png)

### BL-020 Integrar o começo da história ao ciclo jogável

Etapa: E2 | Prioridade: P1 | Estado: Concluído | Responsável: Design narrativo

Depende de: BL-006, BL-016, BL-017, BL-018.

Entrega: retorno, computador da infância, primeiro vínculo, cuidado com a terra e convite ao mistério através de ações no mundo. Encaminhar pistas ao encontro de Rony no Bosque/Brejo, com ação dele no cenário e indicação causal da mina. Não mover Rony para a praça, remover Iara/colheita dos requisitos definidos ou antecipar Clóvis para encurtar a prova.

Concluído quando: objetivos mostram ação e lugar, descobertas anteriores são reconhecidas, não há dependência circular ou avanço escondido em botão do diário sem comunicação. A pessoa entende por que cuida e explora; o começo não revela antecipadamente o mistério da família.

**Aceite técnico da abertura.** A partida começa com a visita ao computador na Casa do Recomeço. A lembrança conduz a Célia e o primeiro vínculo abre o cultivo. Os três nabos plantados, regados e colhidos liberam os ecos no vale. Iara e Bento têm conversas que explicam a pista, e encontros anteriores contam. Rony patrulha os rastros no Brejo Manso e indica a entrada em Pedra Clara. O objetivo da primeira incursão pede voltar à superfície. Os cinco capítulos registram suas recompensas uma vez e avançam pelas ações no mundo. A sessão automatizada percorreu esse caminho desde o título e retomou o mesmo progresso pelo menu. [Teste](../tests/test_e2_opening_story.gd) · [Computador](evidence/e2_bl020_historia01/01_o_computador.png) · [Iara](evidence/e2_bl020_historia01/02_iara_no_lago.png) · [Rony](evidence/e2_bl020_historia01/04_rony_no_brejo.png) · [Objetivo na mina](evidence/e2_bl020_historia01/05_objetivo_de_retorno.png)

### BL-021 Dar resposta sonora e visual às ações da fatia

Etapa: E2 | Prioridade: P1 | Estado: Concluído | Responsável: Áudio e gameplay

Depende de: BL-011, BL-015, BL-016.

Entrega: passos, materiais, ferramentas, impactos, coleta, água, UI e ambiência no mesmo espaço; música acompanha o tom acolhedor e misterioso sem competir com a leitura.

Concluído quando: cada ação tem retorno sincronizado, o jogador distingue acerto/falha/perigo sem depender só de som ou cor; não há repetição excessiva, clipping ou volume intrusivo durante conversa.


Relato30/10: no ensaio S×4, o texto normal “+1 Minério de cobre” atravessa o torso durante K2/K3 após a quebra (GPU60 frame141 e143 em `test-results/e1_s5_materials_20261030`). Mãos, cabo e ponta continuam legíveis; isso não foi ocultado na captura nem tratado como veto ao material. Reposicionar/simplificar esse feedback junto das recompensas físicas de BL-019.01, com validação em combate e mineração, preservando visibilidade da ação.

**Aceite técnico do retorno das ações.** Os passos acompanham a fase da animação em terra, grama, pedra e madeira. Enxada, semente, água e recusa têm sinais distintos no contato. A mina tem sons de impacto, fratura e coleta, e o slime avisa o salto com som e marca de trajetória. A chuva e a mina têm camadas próprias. A música baixa durante a fala e recupera o volume ao fechar. O teste de mistura calculou pico linear conservador de 0,707 em volume máximo, com quatro efeitos e as duas camadas simultâneas. A prova de entrada confirmou no runtime os sinais de antecipação do slime e os dois contatos da picareta. [Teste dos sons](../tests/test_e2_slice_audio.gd) · [Teste da mina](../tests/test_e2_mine_incursion.gd)

### BL-022 Validar tecnicamente a fatia antes da expansão

Etapa: E2 | Prioridade: P1 | Estado: Concluído | Responsável: Coordenação e QA

Depende de: BL-004, BL-014, BL-015, BL-016, BL-017, BL-018, BL-020, BL-021, BL-015.01, BL-019.02, BL-019.03, BL-020.01, BL-020.02, BL-021.01, BL-022.01, BL-022.02.

Entrega: candidata da fatia com percurso completo verificado em jogo, progresso separado, correções reproduzidas e documentação para a sessão humana.

Concluído quando: as dependências técnicas estão concluídas, o percurso partindo da tela de título valida objetivos, ferramentas, diálogos, incursão, retorno e recarga, os defeitos P0/P1 reproduzidos na fatia foram corrigidos e os retestes e comparativos estão registrados. A observação sem ajuda e o parecer de Sammy seguem em BL-022.03 e BL-022.04.

**Candidata pronta para a sessão.** O mesmo progresso passou pelo título, cinco capítulos iniciais, cultivo, mineração, combate com inimigo em posição natural, coleta, retorno, recarga, armazenamento, cozinha e venda. O percurso passou em execução sem janela e no Godot Compatibility. O comando `./tools/play.ps1 -E2ReviewPlaytest` foi conferido com o slot próprio. [Registro da revisão](evidence/e2_bl022_revisao01/README.md) · [Combate e saque na sessão integrada](evidence/e2_bl022_revisao01/06_saque_da_primeira_incursao.png) · [Cozinha no mesmo progresso](evidence/e2_bl022_revisao01/03_cozinha.png)

A fatia também passou pelo percurso integrado com eventos de toque e arraste no Godot Compatibility, incluindo movimento pelo analógico, interação, ferramentas, menus e recarga. O ensaio usou o Godot no Windows em modo paisagem, com margens de segurança simuladas. [Teste](../tests/test_e2_touch_story.gd) · [Mina com controles na tela](evidence/e2_bl022_revisao01/08_mina_toque.png)

A revisão corrigiu um bloqueio na saída da Aurora para quem explora além do primeiro piso. O teste agora inclui descer, salvar e carregar no segundo piso, sair a pé para Pedra Clara e receber uma única recompensa de capítulo. A rota direta do primeiro piso passou em separado. [Segundo piso](evidence/e2_bl022_revisao01/09_saida_do_segundo_piso.png) · [Reprodução dentro do teste](../tests/test_e2_opening_story.gd)

Em 23/11, a candidata revisada passou outra vez pela abertura, pelos pedidos, pelo cultivo e pela volta da Aurora após recarga no segundo piso. A rota gráfica passou 74 verificações em 9.039 quadros simulados. O ensaio de incursão repetiu entrada fechada em Continuar, abertura, esquiva, saque, saída, variação de expedição e baú. A revisão de ferramentas BL-021.01 foi concluída. A versão revisada está disponível para a observação de descoberta e para o parecer visual de Sammy. [Protocolo, evidência e critérios](evidence/e2_bl022_revisao01/README.md#critérios-da-candidata-revisada)

A bateria canônica passou as 84 suítes sem alterações nos fontes protegidos. O teste adicional de resposta do combate passou as 59 verificações. [Recibo das regressões](evidence/e2_bl022_revisao01/regressoes_candidata.json)

Os modos de prévia, incursão e revisão também foram conferidos pelo lançador PowerShell com dados temporários. Cada um criou seu próprio diretório de progresso. O guia indica como reunir evidências para os dois cartões em uma única sessão quando ela cobrir a incursão e o retorno. [Protocolo do playtest](evidence/e2_bl022_revisao01/README.md#como-jogar-e-registrar)

Em 23/11/2026, BL-022 foi encerrado com as 16 dependências técnicas concluídas. Sammy autorizou iniciar a E3 e transferiu o playtest e o parecer artístico para [BL-022.03](#bl-02203-observar-o-playtest-da-fatia) e [BL-022.04](#bl-02204-registrar-o-aceite-artístico-da-fatia) na E7.

## Correções da E2 após o playtest de 22/11

A sessão de Sammy produziu feedback funcional e rejeitou a ambientação atual. A imagem registra a prévia da E2 com uma janela maximizada e a área jogável centralizada, cercada por margens pretas. A versão observada também mostra o texto persistente de movimento. O relato não informa a duração nem confirma que todo o roteiro foi completado. O BL-022 foi reaberto, e sua revisão técnica anterior permanece como linha de base. [Registro do playtest](evidence/e2_bl022_revisao01/README.md) · [Captura enviada](evidence/e2_bl022_revisao01/10_playtest_janela_maximizada.png)

| Ordem de trabalho | Cartões | Dependência que determina a ordem |
| --- | --- | --- |
| Iniciar em paralelo | BL-015.01, BL-019.02, BL-019.03, BL-021.01, BL-020.01, BL-022.01 | A ambientação tem prioridade artística. Cada piloto usa fontes do jogo e preenche uma lacuna diferente da fatia. |
| Integrar a abertura e a interface | BL-020.02, BL-022.02 | A aquisição inicial usa o contrato de missões. Mapa, menus e ajuda usam a área segura e a política de resolução. |
| Retestar a fatia | BL-022 | Rodar os cenários reproduzíveis das correções e reunir comparativos. |
| Ampliar após a validação técnica | BL-023/024/027–029/033/038/039/041/046/050/054/055 | Aplicar as referências técnicas e avançar conforme as dependências. |
| Observar a experiência e revisar a arte | BL-022.03 e BL-022.04 | Registrar o playtest e o parecer de Sammy na E7. |

Enquanto Sammy estiver ausente, a coordenação segue pelos cartões com dependências satisfeitas. A revisão humana, quando necessária, fica pendente no cartão correspondente enquanto outras frentes avançam. O BL-019 permanece independente da liberação da E2.

### BL-015.01 Corrigir escala e ambientação da rota piloto

Etapa: E2 | Prioridade: P1 | Estado: Concluído | Responsável: Direção de arte e mundo

Depende de: BL-010, BL-012, BL-013, BL-014, BL-015.

Entrega: usar herói, porta e tile como referências comuns de escala. Compor um trecho da fazenda e da praça, incluindo exterior e interior conectados, com volumes de casas proporcionais, transições de chão, entorno habitado e objetos próprios do lugar. Corrigir o enquadramento em jogo preservando a densidade de pixel, a passagem por portas e a colisão nas bases.

Concluído quando: comparativos no viewport real mostram herói, entradas, edifícios e vegetação em proporção coerente. Dois interiores identificam seus moradores por composição, objetos e materiais. Camas e eletrodomésticos comuns podem se repetir em parte do elenco, com variações coerentes. Caminhada, oclusão e travessia mantêm as referências físicas.

Piloto validado em 22/11/2026. Casa do Recomeço e cozinha de Célia ganharam fachadas próprias com 235 e 269 px de largura, portas de 55 px em relação ao herói de 47 px e terreno contínuo. Célia tem balcão de chá sobre cerâmica, e Bento tem bancada, forja e bigorna na oficina. A inspeção gráfica comparou os locais no mesmo ponto de vista. As rotas automatizadas passaram por oclusão, soleiras, interior, recarga, chuva e retorno, com 120 verificações na fazenda e praça e 74 na rota completa. A revisão humana do conjunto está em BL-022.03 e BL-022.04, na E7. [Comparativo e proveniência](evidence/e2_bl01501_celia01/README.md)

### BL-019.02 Reproduzir o segundo golpe e unificar a meia-lua da espada

Etapa: E2 | Prioridade: P1 | Estado: Concluído | Responsável: Combate, animação e QA

Depende de: BL-007.09, BL-011, BL-015, BL-019.01.

Entrega: reproduzir dois golpes seguidos a alcance normal, com atenção ao recuo, reativação e sincronização. Modelar uma meia-lua de tamanho padrão em coordenadas do mundo, rotacionada para as oito direções, com arco desenhado e dano no mesmo volume e instante. Vincular o gesto a armas substituíveis e aplicar o piloto ao encontro da Aurora. Identificar o baú de três faixas da sessão, incluindo piso e tipo, e substituir qualquer marcador provisório equivalente acessível na prova.

Concluído quando: dois ataques na cadência normal atingem o alvo a partir de uma distância legítima de combate, com o recuo padrão e sem obrigar o jogador a se afastar e voltar para reativar a colisão. Os oito ângulos e tiers usam a mesma escala geométrica, cada alvo recebe no máximo um dano por golpe e parede e alvos fora do arco ficam protegidos. O inimigo da amostra comunica ataque e recuperação em movimento. Baús encontrados nas variantes testadas são reconhecíveis e têm o conteúdo preservado.

Validado em 23/11/2026. A cápsula anterior produziu 54 combinações de distância e direção em que o primeiro contato acertava e o recuo fazia o segundo falhar. A prévia usa uma meia-lua rotacionada e compartilha seu contorno entre desenho e interseção com o corpo do inimigo. Passaram os 32 pares de golpes, com recuo de 12 px, alvo de costas e parede protegendo o corpo. O slime mostra a preparação, o salto e o assentamento após o ataque. Os baús do primeiro e segundo pisos passaram por abertura com o mesmo conteúdo, e o segundo piso usa agora a arte de baú. [Capturas, escopo e testes](evidence/e2_bl01902_espada01/README.md)

### BL-019.03 Posicionar a saída da Aurora na parede norte e confirmar o retorno

Etapa: E2 | Prioridade: P1 | Estado: Concluído | Responsável: Dungeons e UX

Depende de: BL-009.01, BL-015, BL-019.01.

Entrega: reservar a escadaria de retorno na parede norte da sala de entrada da Aurora. Ao entrar no volume, mostrar uma confirmação clara para voltar à superfície. Manter entrada e descida por caminhada e provar a saída nos dois primeiros pisos e após carregar a partida.

Concluído quando: cada layout da amostra liga a escada à área transitável e a volumes vizinhos seguros. Cancelar conserva posição, piso e loot e permite sair do volume antes de oferecer nova confirmação. Confirmar leva a Pedra Clara uma vez, sem reabrir a confirmação na chegada. Salvar e carregar dentro ou fora do volume preserva a possibilidade de retorno.

Validado em 22/11/2026 nos dois primeiros pisos da Aurora da prévia E2. A escada usa a parede voltada ao norte próxima à chegada e uma posição estável determinada pelo layout e elenco originais. A entrada pede confirmação com foco inicial em continuar na mina. Passaram cancelamento, recarga na soleira, nova aproximação, retorno a Pedra Clara, entrega única da recompensa e teste de outra expedição com descida. A busca da escada preservou uma rota à descida em 1.024 pisos amostrados. A ampliação fica no BL-033. [Capturas, método e limites](evidence/e2_bl01903_saida01/README.md)

### BL-020.01 Tornar aceitação entrega e recompensa das missões explícitas

Etapa: E2 | Prioridade: P1 | Estado: Concluído | Responsável: Narrativa, missões e UX

Depende de: BL-006, BL-008, BL-017, BL-020.

Entrega: definir estados de oferta, aceita, pronta para entrega e concluída. Pedidos de NPC exigem aceite voluntário e identificam a pessoa que recebe a entrega. Gatilhos de área, item e acontecimentos devem comunicar a origem e por que iniciaram a missão. A conclusão mostra o que mudou e a recompensa, com histórico no diário. Revisar as primeiras falas de Célia para que sejam claras e tenham voz própria. Registrar em separado se a estranheza percebida vem do texto, da cadência ou do áudio, conforme reprodução.

Concluído quando: conversar com um NPC antes de aceitar o pedido apresenta a oferta. Recusar conserva a possibilidade de aceitar depois. Cumprir um pedido de entrega deixa o retorno ao NPC explícito, e a entrega explica a recompensa uma única vez. Um gatilho de área ou item demonstra a origem e uma conclusão automática de história avisa o jogador. Saves anteriores preservam objetivos concluídos e recompensas registradas.

Validado em 23/11/2026. A conversa inicial permite aceitar o pedido de Célia em separado. Colher os três nabos muda o objetivo para voltar a ela e contar como foi. O diário lista capítulos e recompensas. Nos pedidos opcionais, ter os materiais deixa a oferta disponível até o aceite. O mural anuncia as ofertas, o diário registra os pedidos aceitos e só a conversa com o solicitante permite entregar. Entrar na Aurora apresenta a origem do objetivo de exploração. Passaram a história por teclado e por toque simulado, a recusa, a recarga, a entrega única e o histórico. [Relato e capturas](evidence/e2_bl02001_pedidos01/README.md)

### BL-020.02 Vincular as ferramentas e sementes ao começo jogado

Etapa: E2 | Prioridade: P1 | Estado: Concluído | Responsável: Progressão, fazenda e missões

Depende de: BL-008, BL-015, BL-016, BL-020.01.

Entrega: iniciar com poucas ou nenhuma ferramenta e oferecer o equipamento inicial conforme as ações do jogador. Usar a proposta de Célia entregar sementes de nabo e regador ao aceitar sua missão e a enxada ser encontrada no baú ou em outro ponto explicado dentro de casa. Indicar onde conquistar ou fabricar o restante conforme a rota se abre.

Concluído quando: uma partida nova chega a cultivar e depois à mina pelo caminho apresentado, com aquisições registradas, ações liberadas na ordem correta e uma forma de recuperar itens essenciais. Saves já iniciados preservam o equipamento conquistado e a repetição de uma conversa ou abertura de baú conserva o saldo devido.

Validado em 23/11/2026. Nova história na prévia E2 começa com os sete atalhos vazios e sem sementes. A enxada está no baú. Célia entrega o regador e oito sementes quando o pedido é aceito. Após o relato da colheita, Bento entrega picareta e espada para a Aurora. Iara e Lia oferecem vara e rede. O diário e os atalhos indicam o próximo passo. Os recibos preservam as aquisições e o saldo ao continuar, e Célia repõe as sementes que faltarem para três nabos se estoque e plantas forem insuficientes. A história completa passou com teclado e toque simulado, e um progresso no formato anterior conservou o equipamento. [Evidências e validação](evidence/e2_bl02002_equipamento01/README.md)

### BL-021.01 Corrigir proporção e contato das ferramentas norte e sul

Etapa: E2 | Prioridade: P1 | Estado: Concluído | Responsável: Arte de animação e QA

Depende de: BL-011, BL-014, BL-015, BL-021.

Entrega: revisar as ferramentas nos perfis norte, sul e diagonais próximas em captura contínua do jogo. Reproduzir proporção, ângulo, pega, oclusão, gesto e encaixe com o tile antes de produzir correção. Manter corpo e equipamento separados para reutilizar o gesto nos tiers.

Concluído quando: apoios, pegada, comprimento e perspectiva permanecem estáveis no preparo, contato e recuperação em escala 1×. As ferramentas afetadas passam em uso real com e sem alvo e os quadros da família corrigida integram o jogo após reteste de contato.

Diagnóstico em 23/11/2026. Enxada, semente e regador passaram em 36 gestos de entrada no jogo, cobrindo norte, sul e as quatro diagonais próximas em solo válido e fora do canteiro. O recorte contínuo mostra que a lâmina da enxada permanece visível à direita do corpo no contato norte, o que dá ao gesto uma leitura lateral. Também aparecem a projeção longa no preparo sul e o contato da água encoberto no norte. A revisão mantém os pés e a célula de destino fixos e refaz a projeção da enxada por fase. Depois de aprovar o gesto, retestar em escala nativa com alvo e no vazio, nos tiers afetados, e revisar as demais ferramentas. [Reprodução e quadros](evidence/e2_bl02101_perfis01/README.md)

A prova comparou duas ferramentas recentes do PixelLab sobre a arte do herói. A geração por texto manteve o perfil de costas, com gesto insuficiente. A geração por esqueleto deu uma preparação mais convincente, mas misturou a enxada, a terra e a vista frontal no corpo dos quadros críticos. As duas provas ficam em bancada. A revisão desses quadros segue por poses e projeções separadas, de modo que a mesma ação possa usar todos os tiers. [Comparação e parâmetros](evidence/e2_bl02101_perfis01/README.md#comparação-no-pixellab)

O piloto sul encurtou a projeção no preparo e no recolhimento, conservando o alcance físico da lâmina no contato. Em execução gráfica, a referência e o piloto passaram os oito casos dos quatro tiers, com e sem alvo. Os recortes de contato e repouso são idênticos pixel a pixel. A bancada sul está pronta para a comparação conjunta com norte e diagonais. [Piloto, comparação e reprodução](evidence/e2_bl02101_perfis01/README.md#piloto-de-projeção-sul)

As projeções norte e sul da enxada foram integradas na prévia E2 após comparar a família em oito direções e quatro tiers. O norte ganhou uma trajetória à frente do corpo e a lâmina se encobre no contato com o solo. As solas mantêm o mesmo registro de pixels. Os 64 pares de casos passaram com e sem alvo, inclusive a verificação do instante da alteração do solo. As seis outras vistas são iguais pixel a pixel nos recortes comparados. A revisão das demais ferramentas continua neste cartão. [Matriz gráfica e ciclo norte](evidence/e2_bl02101_enxada01/README.md)

A rega voltada ao norte e às duas diagonais ganhou respingos na camada do chão para revelar o contato encoberto pelo herói. Em 48 pares de casos, os pixels novos ficaram dentro da célula regada após o contato válido. Os gestos no vazio e as três vistas sul corresponderam à referência. A revisão agora deve aferir as demais poses e ferramentas em uso real, incluindo picareta, rede e vara. [Comparação da rega](evidence/e2_bl02101_rega01/README.md)

Encerrado em 23/11/2026 na prévia E2. A revisão final comparou postura, pega e contato da picareta em pedra 1×1 e cobre 2×2, da rede em insetos naturais no bosque diurno e no brejo à noite, e da vara em terra e na margem. Passaram 200 casos gráficos com e sem alvo. A rede ganhou alvos com silhueta e batida de asas em escala nativa. O percurso integrado voltou a passar com toque, gravação, recarga e saída do segundo piso da Aurora. A sessão humana e o parecer artístico do conjunto estão em BL-022.03 e BL-022.04, na E7. [Revisão de campo e fonte dos testes](evidence/e2_bl02101_campo01/README.md)

### BL-022.01 Corrigir uso da janela e opções de resolução em paisagem

Etapa: E2 | Prioridade: P1 | Estado: Concluído | Responsável: Engenharia de interface e QA

Depende de: BL-013, BL-013.01, BL-015.

Entrega: reproduzir a área jogável encolhida da captura. Ajustar política de viewport, escala de pixel, configuração de janela, tela cheia e seleção de resoluções suportadas. Posicionar HUD, menus e alvos de clique/toque pela área disponível. Usar a mesma composição para revisar escala e legibilidade dos cenários.

Concluído quando: redimensionar ou maximizar aproveita a tela, preserva proporções, foco e precisão do ponteiro. A opção de resolução é aplicável, reversível e persistente. Testar 16:9, 16:10 e 21:9, janela menor e tela cheia, incluindo paisagem com margens seguras e toques na área útil.

Validado em 22/11/2026 no Godot Compatibility, com janela real no Windows. A configuração anterior reproduziu os 960×540 centralizados na área de 1920×1009. A nova projeção ocupa toda a área e preservou foco, clique, mira no mundo e toque com margens seguras simuladas. Em Opções, o tamanho da janela pode ser escolhido e persistido. Tela cheia usa a resolução do monitor. O fluxo completo da fatia também passou com eventos de toque simulados. [Medições, capturas e limites](evidence/e2_bl02201_janela01/README.md)

### BL-022.02 Provar menus mapa e ajuda de controles na fatia

Etapa: E2 | Prioridade: P1 | Estado: Concluído | Responsável: Interface e direção de arte

Depende de: BL-015.01, BL-017, BL-022.01.

Entrega: dar hierarquia e identidade aos menus de título, pausa, diálogo, diário e mochila. Provar um mapa geográfico visual acessível pela pausa e pelo toque, com posição, regiões e conexões úteis. Mostrar controles antes da partida ou durante a transição de carregamento, manter a ajuda disponível nas opções e tirar do HUD permanente as instruções genéricas de movimento. Preservar dicas breves de interação e objetivos.

Concluído quando: os menus têm legibilidade e caráter próprios, são alcançáveis por teclado/mouse, controle e toque, e deixam o cenário respirar conforme o contexto. Uma sessão encontra o mapa, se orienta por território e retorna ao jogo. As instruções de início e ajuda em Opções são encontráveis. O remapeamento completo fica em BL-050.

Validado em 23/11/2026. Na prévia E2, título, pausa, diálogo, diário e mochila receberam composições próprias. O mapa mostra as regiões, a posição por território, as estradas e as conexões com a Aurora. O ensaio abriu o mapa pela tecla M e pela pausa, leu a rota da fazenda à praça, atravessou a fronteira a pé e confirmou a atualização da posição. O direcional selecionou uma região com A e voltou com B. Toques simulados abriram o mapa e a ajuda em Opções dentro da área segura. O prólogo oferece os três modos de controle e o HUD mantém objetivos e dicas pertinentes. A observação humana está em BL-022.03, na E7. [Capturas e reprodução](evidence/e2_bl02202_interface01/README.md)

## E3 Mundo elenco e narrativa

### BL-023 Produzir os sete exteriores por regiões completas

Etapa: E3 | Prioridade: P1 | Estado: Concluído | Responsável: Mundo e arte

Depende de: BL-022.

Entrega: fazenda, Lunavale, Bosque, Lago, Brejo, Pedra Clara e Verdelume com geografia, arquitetura, materiais, clima, recursos e marcos próprios. Rony pertence ao Brejo; transições mantêm continuidade espacial.

Concluído quando: cada região tem identidade reconhecível sem depender do título da HUD; todos os caminhos e retornos são legíveis, não há área vazia por acidente ou colagem de perspectivas, e cada lote é jogado antes do próximo. Excluir/retrabalhar artes incompatíveis, incluindo as do acervo antigo.

Requisito21/10/2026: ampliar o padrão modular já provado na fatia, com grade32 comum, ocupação por células e máscaras de bases/vãos para casas/arcos/troncos. Não medir colisão pelo teto/copa ou reservar espaço de recurso pelo bbox desenhado. Cada região precisa verificar colocação, circulação, efeitos de ferramenta e perspectiva em conjunto; a organização aprendida com Stardew não autoriza reaproveitar suas artes.

Ampliar a escala e ambientação verificadas em BL-015.01. Dar identidade a fachadas e caminhos por região e expandir o mapa da fatia de BL-022.02 para as sete regiões, com conexões, posição e marcos coerentes com a geografia real.

Primeiro lote em 23/11/2026. Verdelume ganhou viveiro próprio, canteiros, terreno modular e sinalização de ida e volta pelo Bosque. A prévia `./tools/play.ps1 -E3Preview` isolou o progresso. O ensaio gráfico partiu do título, cruzou o arco, abriu o Santuário das Folhas, conferiu o mapa, salvou e voltou a Lunavale após recarga. A rota anterior da E2 passou em 74 verificações. [Capturas e ensaio de Verdelume](evidence/e3_bl023_verdelume01/README.md)

Segundo lote em 23/11/2026. Lago Sereno recebeu uma Banca de Iara com fachada própria, redes em secagem, terreno modular e píer com desenho e apoio compartilhando a mesma base. O ensaio gráfico confirmou a transição pela praça, a vara obtida com Iara, o arremesso, a fisgada, o santuário, a consulta ao mapa e a volta após recarregar. Verdelume e o terreno da E2 passaram nos retestes. [Capturas e ensaio de Lago Sereno](evidence/e3_bl023_lago_sereno01/README.md)

Terceiro lote em 23/11/2026. O Bosque dos Sussurros ganhou uma figueira própria, um poste na encruzilhada, um caminho contínuo sob o arco e uma extensão visual de terreno nas três saídas. O ensaio gráfico validou o arco, a oclusão da copa, as três transições de ida e volta, a rede com Lia, a chegada a Rony e a recarga na encruzilhada. Passaram 12 casos de uso da rede na E3 e os retestes de Lago Sereno, Verdelume, terreno e rota da E2. [Capturas e ensaio do Bosque](evidence/e3_bl023_bosque01/README.md)

Quarto lote em 23/11/2026. Brejo Manso ganhou o píer do Remanso, juncos, folhas flutuantes, placas de madeira e lanternas que acendem ao anoitecer. O ensaio gráfico veio do Bosque, falou com Rony, pescou no Remanso, conferiu o bloqueio e a abertura da Casa das Marés e retornou após salvar e recarregar. O teste preparou os pré-requisitos tardios para exercitar a adoção pela interface normal. A rede à noite passou em 12 casos na E3. [Capturas e ensaio do Brejo](evidence/e3_bl023_brejo01/README.md)

Quinto lote em 23/11/2026. Pedra Clara ganhou um guincho original, trilhos contínuos até a Aurora e uma área de calcário no Santuário dos Ecos. O ensaio gráfico confirmou a pista na entrada fechada, a abertura pela conversa real com Rony, a subida confirmada no primeiro piso e o retorno após recarga na superfície. Os retestes de mineração e saque passaram na E3. [Capturas e ensaio de Pedra Clara](evidence/e3_bl023_pedra01/README.md)

Sexto lote em 23/11/2026. A Fazenda do Recomeço ganhou um pomar com arte própria, uma caixa de vendas com acesso pela frente e placas que ligam casa, canteiros e saída leste. O ensaio gráfico começou no título, passou por trás das copas, encontrou a enxada no baú, preparou um canteiro, abriu a caixa de vendas e confirmou a travessia até a praça e a persistência após recarga. A abertura completa passou na prévia da E3 e a rota da E2 passou em 120 verificações. O cultivo em área ampliada e a mecânica de árvores frutíferas seguem no BL-041. [Capturas e ensaio da fazenda](evidence/e3_bl023_fazenda01/README.md)

Sétimo lote e fechamento em 23/11/2026 na prévia E3. A Praça de Lunavale ganhou mesa comunitária própria, pátio pavimentado junto ao poço e placas para as quatro saídas. O ensaio abriu o mural e a partilha, atravessou as soleiras da casa de Célia e da ferraria, cruzou cada estrada nos dois sentidos e recarregou na praça. A revisão conjunta corrigiu o corte de terreno, completou a continuidade da passarela do Brejo e acendeu lanternas na margem do Lago ao anoitecer. Passaram os sete percursos, com 34.017 quadros simulados, e a abertura até voltar da Aurora. O BL-024 pode integrar interiores e serviços. [Capturas e revisão das sete regiões](evidence/e3_bl023_praca01/README.md)

### BL-024 Construir interiores e conexões para serviços e moradia

Etapa: E3 | Prioridade: P1 | Estado: Concluído | Responsável: Mundo

Depende de: BL-018, BL-022, BL-023.

Entrega: interiores necessários às casas e ocupações, com planta e função antes de decoração; portas bidirecionais, cama/trabalho/comércio e pontos de interação integrados ao espaço.

Concluído quando: moradores e jogador conseguem entrar e sair sem teleporte visível ou tecla extra para atravessar; cada serviço planejado tem lugar funcional, objetos respeitam bases e profundidade, rotas de NPC não atravessam móveis e missões continuam acessíveis.

Cada casa deve ser reconhecível pelos objetos, materiais, arranjo e sinais de ocupação de seus moradores. Permitir repetição pontual de utilidades genéricas, como cama, geladeira e fogão. Revisar paleta, escala, profundidade e passagem no interior ativo.

Primeiro lote integrado em 23/11/2026. A Banca de Iara ganhou um interior com bancada própria, expositor de pesca e carta do lago. A soleira da fachada conecta a margem e a sala para o jogador e Iara. Ela alterna margem, caderno e píer, com trabalho abrigado durante a chuva. O ensaio gráfico verificou o trajeto da moradora pelos pés, a passagem atrás da bancada, a entrega da vara, a compra de peixe, a retomada dentro da banca e o salvamento na saída mesmo em dia de chuva. O próximo lote é a loja de sementes de Nilo na praça. [Capturas, teste e regressões](evidence/e3_bl024_iara01/README.md)

Segundo lote integrado em 23/11/2026. A loja de sementes de Nilo abriu na fachada leste da praça, com balcão, armário de sementes e bandeja de mudas próprios. O comerciante percorre a porta para a pausa na praça e volta ao atendimento em dias de chuva. O ensaio gráfico verificou a compra de quatro sementes, o acesso atrás do balcão, a recarga no interior e a travessia física de Nilo. A banca de Iara e a praça passaram no reteste. O próximo lote é o Viveiro de Verdelume com Flora. [Capturas, teste e regressões](evidence/e3_bl024_nilo01/README.md)

Terceiro lote integrado em 23/11/2026. O Viveiro de Verdelume abriu com bancada de mudas, prateleira de propagação, barril e piso de pedra. Flora atravessa a porta entre canteiros e estufa e retorna ao trabalho abrigado quando chove. O ensaio gráfico comprou sementes, recarregou dentro do viveiro e concluiu **Cores de volta**, com cinco flores recolhidas a pé e 160 ouros entregues uma vez. O requisito de Clóvis no Santuário das Folhas foi preservado. O teste revelou e corrigiu a coleta com mãos vazias. Os retestes de ferramentas e mineração passaram. O próximo lote é o posto dos mineiros de Pedra Clara com Otávio. [Capturas e regressões](evidence/e3_bl024_flora01/README.md)

Quarto lote integrado em 23/11/2026. O Posto dos Mineiros abriu em Pedra Clara, com travessia física de Otávio, mesa de mapas e estante de equipamento próprias. O Livro da Aurora indica os trilhos e atualiza a orientação de acordo com a conversa com Rony e a condição de entrada. A entrega de doze madeiras em **Corrimão primeiro** paga 160 ouros e instala o corrimão junto à drenagem, com bases respeitadas nas rotas de circulação e resultado preservado na recarga. Os ensaios cobriram a entrega dentro e fora do posto e a incursão de ida e volta. A próxima frente de interiores é o abrigo de Rony no Brejo Manso. [Capturas, teste e regressões](evidence/e3_bl024_otavio01/README.md)

Quinto lote integrado em 23/11/2026. O abrigo de Rony abriu na passarela oeste do Brejo Manso e ganhou mesa de patrulha, suporte de capa e cama próprios. Rony usa a porta conforme a rotina. O primeiro ensaio colocou a investigação dos rastros na chuva. O BL-026 passou a situar a conversa chuvosa no abrigo e manteve a patrulha na manhã seca. O ensaio recarregou dentro do abrigo, entregou dois ensopados em **Patrulha de barriga cheia**, recebeu 240 ouros uma vez e entrou e voltou da Aurora com a pista obtida no interior. A rota do Remanso e a adoção na Casa das Marés passaram no reteste. A navegação de moradores usa a geometria real sem rasterizar os mapas invisíveis. O próximo lote é a ambientação da Casa das Marés e a rotina de Ema. [Capturas, teste e regressões](evidence/e3_bl024_rony01/README.md)

Sexto lote integrado em 23/11/2026. A Casa das Marés ganhou armário de panos e cesta de junco próprios, com bases físicas e passagem atrás do armário. Ema atende na passarela enquanto a casa aguarda a adoção. Depois de acolher Lume, ela trabalha no interior, sai para a pausa e retorna quando chove. O ensaio gráfico verificou as travessias, o cantinho de Lume, a recarga e a entrega voluntária de dez madeiras em **Um canto seco**, com 130 ouros pagos uma vez. O próximo serviço a integrar é a cozinha de Dora na praça. [Capturas, teste e regressões](evidence/e3_bl024_ema01/README.md)

Sétimo lote integrado em 23/11/2026. A cozinha de Dora abriu na alameda a sudeste do poço de Lunavale. Ganhou fachada própria, fogão de pedra, bancada e mesa de refeições. O ensaio gráfico contornou a bancada, preparou um ensopado, comprou outro por 98 ouros, recarregou no salão e acompanhou Dora saindo pela porta e voltando na chuva. A mesa comunitária permaneceu na praça e a rota de Nilo passou no reteste. O próximo serviço a integrar é o ateliê de lapidação de Mara em Pedra Clara. [Capturas, teste e regressões](evidence/e3_bl024_dora01/README.md)

Oitavo lote integrado em 23/11/2026. O ateliê de Mara abriu na antiga posição do galpão, a leste do guincho de Pedra Clara. Fachada, bancada e mostruário têm arte própria. O ensaio observou a pausa de Mara no pátio e sua volta pela soleira quando choveu. Validou o comércio, a entrega voluntária de quatro cristais em **Uma nota rachada**, o pagamento único de 240 ouros e a atualização da etiqueta após recarregar dentro do ateliê. Os percursos do posto de Otávio e da Aurora passaram no reteste. O próximo interior é o arquivo de Amélia em Lunavale. [Capturas, teste e regressões](evidence/e3_bl024_mara01/README.md)

Nono lote integrado em 23/11/2026. O arquivo de Amélia abriu pela alameda a sudoeste da praça, com fachada, mesa de leitura e estante de inventários próprias. A consulta inicial mostra a ata pública. A página do pacto só aparece depois da conversa com Clóvis. O ensaio entrou pela soleira, acompanhou Amélia até a praça e de volta na chuva, verificou o diálogo com Clóvis e recarregou no mesmo interior para consultar o pacto. Praça, loja de Nilo e cozinha de Dora passaram nos retestes. A próxima frente é a sala de observação de Lia no Bosque. [Capturas, teste e regressões](evidence/e3_bl024_amelia01/README.md)

Décimo lote integrado em 23/11/2026. A sala de Lia abriu junto à trilha leste do Bosque, com mesa de observação, suporte de plantas e caderno de campo. O empréstimo continua com Lia na clareira desde a primeira visita. Os dois ensaios pegaram a rede e capturaram três borboletas naturais. A entrega voluntária de **Asas no caderno** passou dentro e fora da sala, com 130 ouros e os registros por espécie preservados após recarregar. A variante externa acompanhou a volta de Lia à mesa quando choveu. A captura direta segue com a interação vigente até o BL-043. A próxima frente é a oficina de barcos e redes de Nara e Gaspar no Lago Sereno. [Capturas, testes e regressões](evidence/e3_bl024_lia01/README.md)

Décimo primeiro lote integrado em 23/11/2026. A oficina de barcos e redes abriu na margem oeste do Lago Sereno. Nara cuida do casco e Gaspar dos nós da rede, com travessias pelo mesmo batente e horários próprios. A entrega voluntária de oito fibras coletadas no mundo em **O barco que volta** pagou 120 ouros uma vez. Após recarregar, o quadro indicou o reparo e a corda nova apareceu no píer. Os dois moradores voltaram a seus postos na chuva. Pesca, banca de Iara e Santuário das Águas passaram no reteste. A próxima frente é o observatório de Sora no Lago Sereno. [Capturas, teste e regressões](evidence/e3_bl024_boats01/README.md)

Décimo segundo lote integrado na prévia E3. O Observatório de Sora abriu a leste do Santuário das Águas, com fachada, luneta e mesa de cartas próprias. O ensaio acompanhou Sora da mesa à margem e da margem à mesa quando choveu. As anotações de dia, noite seca e chuva foram registradas por escolha do jogador e permaneceram após salvar e recarregar. O reteste da margem e da oficina de barcos passou. A próxima frente é a oficina de Davi em Brejo Manso. [Capturas, teste e regressões](evidence/e3_bl024_sora01/README.md)

Décimo terceiro lote integrado na prévia E3. A oficina de Davi abriu na clareira de Brejo Manso, com fachada, bancada e maquete próprias. Jogador e carpinteiro usam a mesma soleira. Davi inspeciona o Remanso em tempo seco e retorna à bancada quando chove. A maquete permite comparar dois apoios para a passagem da corrente. Após o teste, o jogador pode prender seu esboço à planta, em que ele permanece ao carregar a partida. A próxima frente é o posto comunitário de Joana no Brejo Manso. [Capturas, teste e regressões](evidence/e3_bl024_davi01/README.md)

Décimo quarto lote integrado na prévia E3. O posto comunitário de Joana abriu na passarela entre a oficina de Davi e a Casa das Marés, com fachada, bancada de ervas e banco próprios. **Aromas do caminho** exigiu o aceite explícito e a entrega presencial de cinco ervas colhidas no mundo. A entrega pagou 150 ouros uma vez, mostrou a conclusão e atualizou o caderno do posto após recarregar. A visita de Joana à passarela e o retorno à bancada na chuva passaram. A próxima frente de interiores é o pátio e depósito de Rui em Pedra Clara. [Capturas, teste e regressões](evidence/e3_bl024_joana01/README.md) · [Serviços por região](16_interiores.md#cobertura-dos-serviços-na-prévia-da-e3)

Décimo quinto lote integrado na prévia E3. O depósito de Rui abriu na estrada sul de Pedra Clara com pátio, bancada e estrado próprios. Rui percorre a porta para inspecionar a estrada e volta à bancada na chuva. O frete de sementes exige recolher a caixa por escolha do jogador e levá-la ao balcão de Nilo em Lunavale. O Diário mostra o pedido antes e depois da entrega. O pagamento único de 85 ouros, a carga em trânsito e a entrega concluída persistiram nos testes de recarga. A reserva de cobre de 2×2 ficou nas células originais. O próximo interior é a pensão dos trabalhadores de Pedra Clara. [Capturas, teste e regressões](evidence/e3_bl024_rui01/README.md)

Décimo sexto lote integrado na prévia E3. A Pensão dos Trabalhadores abriu a oeste da estrada sul de Pedra Clara. Rui e Otávio saem de seus locais de trabalho, percorrem o exterior e entram pelo batente. O ensaio gráfico confirmou as duas soleiras de cada morador, a recarga no interior e a saída ao amanhecer. A cama de hóspedes usa o descanso do calendário, recupera vida e energia e salva o dia novo na pensão. Passaram os retestes de Pedra Clara, do depósito, do Posto dos Mineiros e da Casa das Marés. O próximo lote integra o galpão do apiário de Caio e a triagem de Inês em Verdelume. [Capturas, teste e regressões](evidence/e3_bl024_boarding01/README.md)

Décimo sétimo lote integrado na prévia E3. O Apiário de Verdelume abriu com galpão, colmeias, bancada de Caio e triagem de Inês. O ensaio separou as sementes maduras, capturou três vaga-lumes com a rede de Lia e entregou o pedido **Luz entre os juncos** a Caio. Os 200 ouros, o caderno da aula, o registro da triagem e a coleção passaram na recarga. Caio e Inês atravessaram a soleira para as colmeias e a clareira em tempo seco e voltaram às bancadas na chuva. O próximo interior é a escola comunitária de Téo em Lunavale. [Capturas, teste e regressões](evidence/e3_bl024_apiary01/README.md)

Décimo oitavo lote integrado na prévia E3. A Escola Comunitária abriu entre a casa de Célia e a loja de Nilo. O jogador aceita a atividade no caderno de Téo, observa duas marcas na praça e volta à escola para deixar as notas. O ensaio recarregou antes da segunda marca e depois da entrega, preservando a folha corrigida na parede. Téo passou pela praça em tempo seco, foi à cozinha de Dora ao anoitecer e cruzou as duas soleiras até o arquivo quando choveu. Passaram os retestes da praça, do arquivo, da cozinha e da loja de Nilo. O próximo interior é o abrigo cartográfico de Sol no Bosque dos Sussurros. [Capturas, teste e regressões](evidence/e3_bl024_school01/README.md)

Décimo nono lote integrado na prévia E3. O abrigo cartográfico de Sol abriu no ramal sul do Bosque. O jogador leva a folha de campo, confere o marco da figueira e o da trilha oeste e volta para atualizar a legenda. O ensaio gráfico confirmou a legenda no mapa antes e depois de carregar, a passagem de Sol pela porta e seu retorno à mesa na chuva. Passaram os retestes do Bosque, da sala de Lia, de Verdelume e da escola. A próxima frente é o ponto postal de Baltazar na praça de Lunavale. [Capturas, teste e regressões](evidence/e3_bl024_sol01/README.md)

Vigésimo lote integrado na prévia E3. O Correio de Lunavale abriu a sudeste da praça e ganhou uma caixa abrigada no Lago Sereno. O jogador leva a carta lacrada para Gaspar, deposita na caixa e registra o carimbo no livro de Baltazar. O ensaio recarregou com a carta em trânsito e com o carimbo pendente, confirmou a baixa no Diário e acompanhou Baltazar da praça ao interior durante a chuva. Passaram os retestes da praça, do lago, da oficina de barcos e da escola. A agenda semanal de Baltazar segue no BL-026. A próxima frente de interiores é a bancada de reparo de Clóvis em Pedra Clara. [Capturas, teste e regressões](evidence/e3_bl024_post01/README.md)

Vigésimo primeiro lote integrado na prévia E3. A Oficina de Reparos abriu entre o Posto dos Mineiros e o guincho. A bancada mostra as peças que faltam, restaura Clóvis após o marco do guardião do oitavo piso e salva o despertar. O ensaio confirmou o bloqueio inicial, o consumo exato, o deslocamento após o reparo, a primeira conversa após a recarga e a saída para Pedra Clara. O guardião e os materiais foram preparados no progresso isolado. O BL-033 integrou a descoberta e o envio de Clóvis à oficina. O encadeamento completo dos capítulos segue em BL-028. O BL-024 segue para a verificação conjunta das portas, serviços e moradias. [Capturas, teste e regressões](evidence/e3_bl024_clovis01/README.md)

A revisão conjunta passou os 28 percursos dos sete exteriores e dos 21 lotes de serviços na prévia E3, com 153.751 quadros simulados. O reteste da loja de Nilo passou depois de corrigir a verificação do nome no mapa. As moradias seguem no BL-024. O primeiro espaço residencial pendente é o de Dora e Téo, ligado à cozinha já validada. [Resultados dos percursos](evidence/e3_bl024_auditoria01/README.md) · [Moradia e descanso](16_interiores.md#moradia-e-descanso)

A moradia de Dora e Téo está integrada à cozinha na prévia E3. O corredor a leste liga os quartos ao salão. Cada quarto ganhou um móvel próprio, com receitas de família ou desenhos e brinquedos. O ensaio gráfico acompanhou Téo da escola ao quarto e Dora do fogão ao seu ponto de descanso. Recarregou dentro da casa, usou o fogão e voltou para a praça. Os retestes da cozinha, da escola e da praça passaram. A próxima moradia é a de Davi, ligada à oficina no Brejo. [Capturas, teste e regressões](evidence/e3_bl024_dora_home01/README.md)

A moradia de Davi está integrada à oficina de Brejo Manso. O quarto tem um baú de mantas próprio e acesso interno a oeste da bancada. O ensaio acompanhou Davi atravessando o batente à noite e voltando à bancada pela manhã. Recarregou no quarto, abriu a maquete e voltou à passarela. Passaram os retestes da oficina, do Brejo, da Casa das Marés e do posto de Joana. A próxima frente residencial é a casa de Amélia, ligada ao percurso entre praça e arquivo. [Capturas, teste e regressões](evidence/e3_bl024_davi_home01/README.md)

A casa de Amélia está integrada à prévia E3 em endereço próprio na alameda a sudoeste do arquivo. A fachada, a mesa de remendar livros e a placa são específicas da moradia. O teste acompanhou o percurso da arquivista entre arquivo, praça e casa, recarregou dentro da moradia e observou o retorno pela manhã. O mapa registrou a casa, e o livro de consulta continuou disponível. Passaram os retestes do arquivo, da escola e da praça. A próxima moradia é a de Nilo. [Capturas, teste e regressões](evidence/e3_bl024_amelia_home01/README.md)

A moradia de Nilo está integrada à loja de sementes na prévia E3. À noite, ele passa pelo batente interno e se recolhe junto à escrivaninha de contas. O ensaio acompanhou ida e volta ao balcão, recarregou dentro do quarto, comprou sementes, abriu a triagem e retornou à praça. Passaram os retestes da loja, do frete de Rui, da praça e da moradia de Davi. A próxima frente residencial é a casa de Iara e Nara no Lago Sereno. [Capturas, teste e regressões](evidence/e3_bl024_nilo_home01/README.md)

A casa de Iara e Nara abriu entre a banca e a oficina de barcos no Lago Sereno. A sala liga dois quartos, com o armário de observações de Iara e o baú de bússola de Nara. O ensaio acompanhou cada irmã pelo seu percurso de trabalho e descanso, recarregou no quarto de Nara e confirmou o quadro de travessias depois da volta à oficina. Passaram os retestes do lago, da banca, da oficina, do observatório e do correio. O próximo lote residencial do Lago trata Gaspar e Sora. [Capturas, teste e regressões](evidence/e3_bl024_lake_sisters_home01/README.md)

A Taverna do Lago e o quarto de Sora estão na prévia E3. Gaspar sai da oficina de barcos, toma chá no salão e passa ao quarto. Sora observa pela luneta à noite e segue pelo batente interno ao quarto com planisfério. Os ensaios recarregaram nos dois quartos, acompanharam o retorno ao trabalho e abriram o quadro de travessias e o caderno de Sora. Passaram os retestes do Lago Sereno, da oficina, do observatório, da casa de Iara e Nara e do correio. A próxima moradia é a de Mara em Pedra Clara. [Capturas, testes e regressões](evidence/e3_bl024_lake_rest01/README.md)

Os quartos de Mara e Lia estão na prévia E3. Mara passa pela bancada, pelo pátio e pelo mirante antes de se recolher no ateliê. A recarga preservou **Uma nota rachada** em andamento e o ensaio concluiu a entrega com pagamento único. Lia mantém o encontro do empréstimo no bosque e agora se recolhe no quarto ligado à sala de campo. A rede persistiu na recarga e o caderno abriu pela manhã. Passaram os retestes dos dois serviços, de Pedra Clara, do Bosque, de Sol e de Clóvis. A próxima frente residencial é Ema e Joana, em Brejo Manso. [Capturas, testes e regressões](evidence/e3_bl024_mara_lia_home01/README.md)

Em Brejo Manso, Ema ganhou casa e baú de costura próprios a leste da Casa das Marés. Joana ganhou um quarto ligado ao posto, com aparador de chá próprio. Os ensaios acompanharam o descanso e a recarga das duas moradoras, o retorno de Joana à triagem e as travessias de Ema entre as duas casas após adotar Lume. A tentativa antes do guardião preservou a porta fechada e os materiais. Os cinco retestes do Brejo passaram. A próxima frente residencial é Verdelume, com Flora, Caio e Inês. [Capturas, testes e regressões](evidence/e3_bl024_ema_joana_home01/README.md)

Em Verdelume, Flora ganhou quarto ligado ao viveiro e Caio passou a descansar num quarto do apiário. Inês ganhou casa própria a leste, com varanda, ramal de acesso e baú de coleta. Os ensaios conferiram as soleiras, a recarga nas três moradias e a retomada da loja, do caderno e da triagem. Os retestes de Verdelume, Bosque, viveiro e apiário passaram. A próxima frente cobre os pontos de descanso de Sol e Baltazar. [Capturas, testes e regressões](evidence/e3_bl024_verdelume_home01/README.md)

Sol ganhou um quarto de hóspedes ligado ao abrigo cartográfico e Baltazar ganhou um quarto de pernoite no correio. Os ensaios verificaram as travessias a pé, a recarga com a folha de campo ou o envelope aceitos e o retorno aos serviços pela manhã. Os seis retestes passaram. A auditoria conferiu soleiras pareadas, áreas de contato, caminho de saída e carregamento da mobília em 29 interiores, além de 384 destinos amostrados dos 24 moradores nas sete regiões. **BL-024 concluído na prévia E3.** Os itinerários semanais, eventos e alternativas de encontro seguem no BL-026, após o BL-025. [Fechamento, capturas e auditoria](evidence/e3_bl024_travelers01/README.md)

### BL-025 Completar arte e animação dos 24 moradores

Etapa: E3 | Prioridade: P1 | Estado: Concluído | Responsável: Arte e animação

Depende de: BL-010, BL-014, BL-018, BL-022.

Entrega: identidade exclusiva e oito direções por morador, com idle neutro, caminhada e ações de ocupação/interação necessárias ao seu papel. Preservar diferenças de corpo, roupa, postura e acessórios; evitar clones com recoloração.

Concluído quando: todos os 24 passam pelo padrão visual e movimento 1× definido na fatia, sem substituição silenciosa por folhas antigas; apoio, passagem e apoio oposto alternam corretamente, a emenda é contínua e parar não muda volume ou escala. Trabalho e conversa têm gestos adequados. Atlas completos não bastam: cada lote precisa ser visto na região e em seu ciclo.

Na auditoria inicial, Rony e Clóvis tinham repouso e caminhada nas oito vistas. Os outros 22 tinham folhas próprias de quatro vistas e usavam uma vista cardinal nas diagonais. A revisão em jogo começou por Célia e Bento, com o percurso validado da praça. [Inventário e fontes](08_elenco_visual.md#cobertura-de-movimento-na-e3)

Primeiro estudo de Célia com repouso diagonal a 48 px. A primeira SE e a primeira NE foram retidas pela direção do rosto e pelo lado da cesta, respectivamente. A segunda SE segue para revisão de abertura e apoios no ciclo. [Comparação e proveniência](evidence/e3_bl025_celia_diagonal01/README.md)

O primeiro conjunto de caminhada SE de Célia preservou a cesta. O conjunto repetiu o mesmo apoio nas poses 1 e 4 e a perna suspensa nas poses 3 e 6. A comparação a 48 px registrou a retenção. O próximo ensaio deve conferir contatos opostos e passagem antes de encadear a marcha. [Prancha das seis poses](evidence/e3_bl025_celia_diagonal01/README.md#caminhada-sudeste)

As duas tomadas independentes de contato SE de Célia mantiveram sua identidade, com quase a mesma projeção do sapato da frente. A alternância ainda ficou ambígua a 48 px. O próximo ensaio parte de tronco fixo e apoios desenhados em uma referência de chão comum. [Comparação dos contatos](evidence/e3_bl025_celia_diagonal01/README.md#revisão-isolada-de-contatos)

A grade de chão de 64 × 64 px produziu dois contatos SE de Célia com diferença visível na pose de trás a 48 px. O par segue para registro dos pivôs, passagens e ensaio do ciclo em jogo. [Grade, comparação e fonte](evidence/e3_bl025_celia_diagonal01/README.md#contatos-com-referência-de-chão)

As duas passagens formaram um piloto SE de quatro quadros com os contatos de Célia. A folha usa células de 64 × 64 px, um único fator de escala, pivô em (32, 60) e bases no mesmo chão. O ensaio de controlador ainda precisa conferir passada em movimento, continuidade e retorno ao repouso. [Prévia, folha e pivôs](evidence/e3_bl025_celia_diagonal01/README.md#passagens-e-primeiro-ciclo-sudeste)

O piloto SE de Célia passou dois ciclos com a fase ligada à distância no controlador e capturas na praça. Ao parar, a vista volta para o repouso frontal existente. A sequência permanece em revisão para integrar o repouso diagonal e conferir a continuidade dos apoios. [Ensaio e capturas](evidence/e3_bl025_celia_diagonal01/README.md#ensaio-no-controlador)

O repouso SE entrou no ensaio isolado de Célia. O controlador repetiu os dois ciclos e conservou a orientação sudeste e o pivô ao parar por 60 atualizações. O próximo ensaio confere os apoios e a troca com as vistas adjacentes em movimento. [Parada na praça](evidence/e3_bl025_celia_diagonal01/README.md#parada-na-mesma-diagonal)

O ensaio na praça manteve o passo e a fase nas viradas leste, sudeste e sul. As capturas revelaram uma troca visível de braço da cesta entre a arte leste atual e o piloto sudeste. A referência passa a ser o braço esquerdo de Célia, como na vista sul. O próximo lote corrige o leste e confere o apoio no chão antes de ampliar a família. [Capturas das duas viradas](evidence/e3_bl025_celia_diagonal01/README.md#viradas-entre-leste-sudeste-e-sul)

A nova pose de repouso leste de Célia passou na comparação estática com a cesta no braço esquerdo e o chão registrado na mesma escala do sudeste. Ela serve de referência para refazer a caminhada leste. O próximo ensaio volta a comparar as viradas com os novos passos. [Pose e proveniência](evidence/e3_bl025_celia_diagonal01/README.md#nova-referência-de-repouso-leste)

A caminhada leste de Célia ganhou quatro desenhos próprios no ensaio isolado. A comparação gráfica confirmou que a cesta conserva o braço esquerdo na virada de leste para sudeste. O controlador exibiu os quatro quadros durante a marcha. A revisão do apoio ao longo da passada e a expansão às outras vistas seguem no BL-025. [Prancha, medições e capturas](evidence/e3_bl025_celia_diagonal01/README.md#caminhada-leste-com-a-cesta-no-braço-esquerdo)

O segundo apoio leste de Célia ganhou uma pose intermediária e novos instantes de troca dos desenhos. No controlador de 60 Hz, a posição da sola nas três entradas de quadro variou até 0,17 px. A distância e a velocidade do ciclo foram preservadas. A revisão isolada precisa fechar a emenda e os apoios entre trocas antes de expandir o padrão. [Clipe e medições](evidence/e3_bl025_celia_diagonal01/README.md#apoio-b-da-passada-leste)

A vista leste de Célia agora tem 30 posições de apoio no ensaio isolado. A medição pela sola rasterizada acompanhou quatro apoios e a emenda entre duas passadas. A oscilação no chão ficou em até 1 px nas três frequências (30, 60 e 144 Hz). A versão anterior tinha até 8 px estimados ao longo do apoio, apesar de alinhar as entradas. O próximo ensaio confere as transições de tronco e braço e a aplicação da técnica ao sudeste. A família continua em revisão. [Captura e medições](evidence/e3_bl025_celia_diagonal01/README.md#apoios-completos-da-vista-leste)

A candidata sudeste de Célia ganhou 30 posições de apoio nos dois eixos. O ensaio isolado na praça registrou até 1 px de oscilação por eixo a 30, 60 e 144 Hz, verificou a sequência leste–sudeste–sul com fase contínua e confirmou a parada na mesma diagonal. A transição de tronco e braço, o contato nas viradas e as demais vistas ainda fazem parte da revisão. [Captura e medições](evidence/e3_bl025_celia_diagonal01/README.md#apoios-completos-da-vista-sudeste)

Célia tem uma candidata de repouso em oito direções. Norte, nordeste, noroeste e sudoeste ganharam poses próprias com a cesta no braço esquerdo. O ensaio verificou oito paradas de 60 atualizações na praça, com escala de 48 px e pivô comum. A família ainda precisa das passadas restantes e de gestos de ocupação antes de entrar no catálogo. [Pranchas e capturas](evidence/e3_bl025_celia_diagonal01/README.md#repouso-nas-oito-direções)

Norte, nordeste e noroeste de Célia ganharam candidatas de caminhada com apoio alternado e cesta mantida no braço esquerdo. Nos trechos retos da praça, os apoios oscilaram até 1 px por eixo a 30, 60 e 144 Hz. O ensaio percorreu a virada pelos três rumos e manteve o repouso noroeste ao parar. A família tem cinco candidatas de marcha. Continuam em produção sul, sudoeste e oeste, as transições entre vistas e os gestos de ocupação. [Passadas, viradas e retestes](evidence/e3_bl025_celia_diagonal01/README.md#caminhada-de-costas)

Sul, sudoeste e oeste completaram as oito candidatas de caminhada de Célia no ensaio isolado. Os trechos retos das oito vistas registraram até 1 px de oscilação por eixo a 30, 60 e 144 Hz. O circuito conservou a fase e terminou em repouso nordeste. A medição das sete trocas registrou até 5,39 px de deslocamento do mesmo pé de apoio. O ajuste de contato nas curvas, a passagem de tronco e braço e os gestos de ocupação seguem no BL-025 antes da integração. [Folha, circuito e retestes](evidence/e3_bl025_celia_diagonal01/README.md#sul-sudoeste-oeste-e-ensaio-das-oito-vistas)

O ensaio de apoio nas curvas de Célia separou corpo, perna livre e bota apoiada. No circuito da praça a 60 Hz, o deslocamento do mesmo pé caiu de até 5,39 px para 0 px nas sete viradas. As 76 poses corrigidas tiveram sola visível e a reversão fora do alcance liberou o apoio. A revisão de tronco, braço e gestos de ocupação segue no BL-025 antes da integração. [Capturas e medições](evidence/e3_bl025_celia_diagonal01/README.md#apoio-do-pé-nas-viradas)

Célia ganhou os clipes de cumprimento frontal na praça e preparo de chá em vista nordeste na cozinha. O ensaio viu as quatro poses de cada gesto, manteve os pés no ponto de apoio, abriu a conversa com a interação normal e conferiu a ida ao caderno quando a agenda mudou. Os clipes seguem na prévia isolada. A continuidade de tronco e braço durante a caminhada permanece em revisão antes de integrar a família. [Capturas e retestes](evidence/e3_bl025_celia_diagonal01/README.md#cumprimento-e-preparo-do-chá)

A revisão jogável de Célia reúne 240 quadros de marcha, oito poses de repouso, apoio nas viradas e os gestos de cumprimento e chá. O registro da cabeça dentro de cada direção é consistente ao longo da passada. O roteiro pela praça e pela cozinha usou seis direções de marcha, acionou 18 correções de apoio e retomou a partida na cozinha após salvar. O circuito isolado cobre as oito direções. A suavidade de ombros e braços durante a passada segue em revisão antes de integrar Célia ao catálogo. A sessão usa progresso próprio com `./tools/play.ps1 -CeliaReview`. [Capturas, medições e retestes](evidence/e3_bl025_celia_diagonal01/README.md#revisão-jogável-de-célia)

A prévia de Célia ganhou movimento contínuo de braço e cesta nas oito direções. A comparação mediu menos mudanças de pixels do tronco nas oito vistas em cada emenda de ciclo. O circuito na praça percorreu todos os 240 desenhos da nova marcha, com 76 correções de apoio. O percurso normal, os gestos e a recarga passaram com a mesma família. A troca da marcha para o repouso ainda muda a silhueta em algumas vistas e segue em revisão antes de integrar Célia ao catálogo. [Comparativo e validação](evidence/e3_bl025_celia_diagonal01/README.md#continuidade-do-tronco-e-dos-braços)

A prévia de Célia alinha a silhueta de marcha e repouso nas oito direções e acrescenta uma parada curta em três poses. O pé que vinha apoiado conserva sua posição até o outro tocar o chão, inclusive na parada testada depois de uma curva. A rota integrada e 16 paradas controladas passaram com e sem janela. Resta trabalhar a partida que entra diretamente na passada aberta antes de integrar Célia ao catálogo. [Comparativo e paradas em jogo](evidence/e3_bl025_celia_diagonal01/README.md#parada-com-dois-apoios)

Célia integrada à prévia E3. A partida tem dez quadros em cada direção, começa na pose de repouso e transfere o peso antes de entrar na passada normal. O teste viu a família na agenda da praça e da cozinha, percorreu 16 partidas e paradas nas oito vistas e recarregou o progresso da E3. `-CeliaReview` usa a mesma arte com slot separado. O BL-025 continua para Bento e o restante do elenco. [Partidas, integração e regressões](evidence/e3_bl025_celia_diagonal01/README.md#primeira-passada-e-integração-na-e3)

Bento ganhou quatro candidatas de repouso diagonal e um gesto de martelar em quatro poses. A sessão `-BentoReview` acompanha a entrada pela soleira, o golpe com os pés fixos e o contato do martelo no tampo, a pausa para conversa e a ida à bancada. A caminhada em oito direções e a leitura de nordeste e noroeste seguem em produção antes de integrar a família à prévia padrão. [Capturas, fontes e reprodução](evidence/e3_bl025_bento01/README.md)

A sessão de Bento ganhou marcha e repouso nas oito direções, com 224 quadros de caminhada e novas vistas nordeste e noroeste. O teste gráfico e sem janela repetiu o percurso à ferraria e verificou o apoio em oito trechos retos e sete viradas na praça. Faltam as transições de partida e parada e a conferência do lado do martelo nas vistas de costas antes de integrar Bento à prévia padrão. [Passadas, fontes e validação](evidence/e3_bl025_bento01/README.md#marcha-nas-oito-direções)

Bento integrado à prévia E3. A família tem partida, marcha, parada e repouso nas oito direções, com martelada na ferraria e cinto revisado em nordeste. O teste cobriu oito saídas do repouso, as paradas e as retomadas interrompidas, a travessia da porta, a oficina e a recarga. Célia e Bento estão ativos na prévia padrão. O BL-025 continua para os demais moradores. [Animação, capturas e retestes](evidence/e3_bl025_bento01/README.md#transições-e-integração-na-e3)

Rony e Clóvis ganharam gestos próprios de trabalho na prévia E3. Rony usa a pena no registro do abrigo, em posição caminhável junto à mesa. Clóvis examina uma engrenagem no horário de inspeção após despertar. Os ensaios gráficos e sem janela viram as quatro poses de cada gesto, a pausa para conversa e a recarga dos interiores. A auditoria da marcha confirmou oito vistas no catálogo e identificou duas prioridades para o lote seguinte, a leitura do apoio frontal de Rony e o contorno do passo de perfil de Clóvis. [Capturas, inventário e validação](evidence/e3_bl025_rony_clovis01/README.md)

A marcha revisada entrou na prévia E3 em três vistas. Rony alterna os pés na marcha frontal. Clóvis conserva o volume das botas e placas nos dois perfis. As partidas, os ciclos e as paradas passaram no abrigo e na oficina, com oscilação de até 2 px na projeção de cada apoio a 30, 60 e 144 Hz. Os gestos de trabalho e as recargas também passaram no reteste. O BL-025 continua com as demais vistas do par e o restante do elenco. [Passadas em jogo e medições](evidence/e3_bl025_rony_clovis01/README.md#primeiras-vistas-revisadas)

Rony e Clóvis agora têm partida, marcha e parada nas oito direções na prévia E3. Passaram 48 trechos retos e seis circuitos a 30, 60 e 144 Hz, incluindo retomada após parada curta e retestes da conversa, da atividade e da recarga. A posição projetada dos apoios mantidos variou até 1 px. O BL-025 segue com os gestos de conversa do par e com o restante do elenco. Iara é o próximo lote, com percurso de validação entre o píer, a banca e o empréstimo da vara. [Oito vistas, capturas e testes](evidence/e3_bl025_rony_clovis01/README.md#oito-vistas-e-curvas)

Iara ganhou repouso, partida, caminhada e parada nas oito direções, além do caderno de mão na banca. O percurso gráfico passou pelo empréstimo da vara, compra, recarga, chegada ao píer e retorno à banca na chuva. As 21 viradas a 30, 60 e 144 Hz confirmaram 19 apoios mantidos, com diferença projetada de até 1,41 px. A pesca de Iara recebeu o lote na sequência. Os gestos próprios de diálogo seguem no BL-025. [Animação e testes de Iara](evidence/e3_bl025_iara01/README.md)

Iara pesca no tablado do Lago Sereno na prévia E3. As seis poses registram a mão que move a vara. A boia percorre o arco até a água, espera e volta no recolhimento. O teste conferiu a conversa no píer, a retomada, a pescaria do jogador ao lado e a volta de Iara à banca na chuva. O gesto próprio de conversa recebeu o lote seguinte. [Sequência em jogo e retestes](evidence/e3_bl025_iara01/README.md#pesca-no-píer)

Quatro gestos de conversa entraram na prévia E3. Iara toca a aba do chapéu e mostra a boia no empréstimo. Rony ergue a mão no aviso sobre a Aurora. Clóvis leva a mão ao peito no primeiro diálogo após o reparo. Os comandos estiveram disponíveis durante os gestos. Passaram os ensaios gráficos na banca, no píer, no abrigo e na oficina, além dos retestes de Célia e do áudio da E2. O BL-025 continua com a animação do restante do elenco. [Capturas e testes](evidence/e3_bl025_dialogos01/README.md)

Nara ganhou repouso, partida, caminhada e parada nas oito direções e um gesto de enrolar a corda na oficina. Passaram os trechos entre casa, cais e oficina, 24 trechos retos e 21 viradas a 30, 60 e 144 Hz, a conversa que interrompe o trabalho e a recarga. O atlas de locomoção é carregado apenas na região em que Nara aparece. [Capturas e testes de Nara](evidence/e3_bl025_nara01/README.md)

Na oficina, Nara mostra a ponta desfiada ou o nó reforçado conforme o pedido das amarras. A conversa reconhece as fibras na mochila e aguarda a confirmação. O percurso verificou os dois gestos, a aceitação voluntária, a entrega de oito fibras, o recibo de 120 ouros e a recarga. O BL-025 segue com o restante do elenco. [Conversa na oficina](evidence/e3_bl025_nara01/README.md#conversa-na-oficina)

Nilo ganhou repouso, partida, caminhada e parada nas oito direções, triagem de sementes no balcão e gesto próprio de atendimento. O percurso gráfico conferiu a compra, a recarga, a pausa na praça e a volta na chuva. O reteste da moradia passou pelo quarto e pelo recebimento da loja. A prévia E3 tem sete moradores com oito vistas integradas. O BL-025 continua com as 17 famílias direcionais restantes e os gestos pendentes. [Capturas e testes de Nilo](evidence/e3_bl025_nilo01/README.md)

Flora ganhou repouso, partida, caminhada e parada nas oito direções, preparo de uma muda na bancada e gesto de conversa em **Cores de volta**. O percurso confirmou a oferta voluntária, a compra e a recarga, as cinco flores entregues por 160 ouros e a retomada do trabalho na chuva. A prévia E3 tem oito moradores com oito vistas próprias. O BL-025 segue com as 16 famílias direcionais restantes e os gestos pendentes. [Capturas e testes de Flora](evidence/e3_bl025_flora01/README.md)

Lia ganhou repouso, partida, caminhada e parada nas oito direções, escrita à mesa, demonstração da rede e gesto com o caderno no diálogo. A rota validou o empréstimo voluntário, a captura direta de três borboletas, a entrega na sala e na trilha por 130 ouros e a permanência das anotações após recarregar. A prévia E3 tem nove moradores com oito vistas próprias. O BL-025 segue com as 15 famílias direcionais restantes e os gestos pendentes. [Capturas e testes de Lia](evidence/e3_bl025_lia01/README.md)

Caio e Inês ganharam repouso, partida, caminhada e parada nas oito direções, trabalho com o favo e a bandeja na bancada e gestos próprios de conversa. O percurso verificou a escolha na triagem, a entrega de três vaga-lumes por 200 ouros, a recarga, o turno a céu aberto e o regresso na chuva. Passaram os retestes das duas moradias. A prévia E3 tem 11 moradores com oito vistas próprias. O BL-025 segue com as 13 famílias direcionais restantes e os gestos pendentes. [Capturas e testes do apiário](evidence/e3_bl025_apiario01/README.md)

Dora e Téo ganharam repouso, partida, caminhada e parada nas oito direções. Dora usa a concha diante do fogão, prepara os ingredientes na bancada e oferece a receita e a refeição. Téo escreve na escola e mostra no diálogo as marcas que o jogador pode registrar. Passaram os percursos de preparo, compra, observação da praça, recarga, casa e arquivo na chuva. A prévia E3 tem 13 moradores com oito vistas próprias. O BL-025 segue com as 11 famílias direcionais restantes e os gestos pendentes. [Capturas e testes de Dora e Téo](evidence/e3_bl025_dora_teo01/README.md)

Joana e Amélia ganharam repouso, partida, caminhada e parada nas oito direções. Joana amarra ervas no posto e a conversa reconhece a etapa de **Aromas do caminho**. Amélia folheia o livro no arquivo e oferece acesso à ata pública. A revelação do pacto continua dependendo do encontro com Clóvis. Os percursos gráficos confirmaram as atividades, travessias, recarga e retorno ao trabalho na chuva. A E3 tem 15 moradores com oito vistas próprias. O BL-025 segue com as nove famílias direcionais restantes e os gestos pendentes. [Capturas e testes do posto e do arquivo](evidence/e3_bl025_joana_amelia01/README.md)

Davi e Ema ganharam repouso, partida, caminhada e parada nas oito direções. Davi ajusta um encaixe na bancada, oferece o teste da maquete no diálogo e reconhece o esboço salvo. Ema dobra a manta de Lume depois da adoção e conversa sobre **Um canto seco**. Os percursos gráficos confirmaram a abertura independente da Casa das Marés, a entrega voluntária de dez madeiras por 130 ouros e o retorno ao trabalho na chuva. A prévia E3 tem 17 moradores com oito vistas próprias. O próximo lote reúne Gaspar e Sora no Lago Sereno. [Capturas e testes de Davi e Ema](evidence/e3_bl025_davi_ema01/README.md)

Gaspar e Sora ganharam repouso, partida, caminhada e parada nas oito direções. Gaspar remenda a rede na oficina e abre o quadro de travessias pelo diálogo. Sora compara anotações na mesa, examina a ocular junto à luneta e conversa sobre a condição atual do lago. Os percursos confirmaram o registro voluntário das três observações, a recarga, o trabalho na chuva e o fluxo da carta de Gaspar. A prévia E3 tem 19 moradores com oito vistas próprias. O BL-025 segue com as cinco famílias restantes, começando por Otávio e Mara em Pedra Clara. [Capturas e testes de Gaspar e Sora](evidence/e3_bl025_gaspar_sora01/README.md)

Otávio e Mara ganharam repouso, partida, caminhada e parada nas oito direções. Otávio folheia o livro da Aurora e explica o pedido do corrimão. Mara avalia a faceta de um cristal na bancada e comenta o resultado depois da entrega. Os percursos confirmaram a pista de Rony, as entregas no posto e no pátio, o corrimão persistente, a compra no ateliê, a entrega dos cristais, a recarga e a volta de Mara à bancada na chuva. A prévia E3 tem 21 moradores com oito vistas próprias. O BL-025 segue com Rui, Sol e Baltazar. [Capturas e testes de Otávio e Mara](evidence/e3_bl025_otavio_mara01/README.md)

Rui confere as etiquetas do frete, Sol traça a carta do Bosque e Baltazar compara envelopes no balcão. Os três ganharam repouso, partida, marcha e parada nas oito direções. As conversas acompanham a etapa do frete, do mapa ou da carta. O fechamento acrescentou a apresentação da ferradura no diálogo de Bento. Passaram os percursos gráficos, os retestes de recarga e o retorno ao trabalho na chuva. [Capturas e ensaios do último lote](evidence/e3_bl025_rui_sol_baltazar01/README.md)

**BL-025 concluído na prévia E3.** A auditoria reuniu as 192 vistas de locomoção dos 24 moradores, seus gestos de trabalho e interação e as capturas de cada lote em jogo. Rony e Clóvis conservam os oito repousos do catálogo direcional registrado. Os itinerários semanais, eventos e alternativas de encontro entram no BL-026. [Cobertura dos 24 moradores](evidence/e3_bl025_rui_sol_baltazar01/cobertura_24.json)

### BL-026 Expandir o ciclo de vida para o elenco completo

Etapa: E3 | Prioridade: P1 | Estado: Concluído | Responsável: NPCs e engenharia

Depende de: BL-008, BL-018, BL-023, BL-024, BL-025.

Entrega: agendas próprias, atividades, deslocamento entre locais/mapas quando necessário, persistência e comportamento fora da região ativa. Empregar atualização simplificada fora de câmera, mantendo chegadas coerentes e sem simulação desnecessária de cada frame.

Concluído quando: casa, trabalho, pausa e lazer de cada morador podem ser acompanhados; chuva e eventos alteram a agenda; entrar/sair/recarregar não reposiciona o elenco arbitrariamente. NPC de missão tem alternativa de encontro e não some por uma janela única de horário. Clóvis inerte não passeia antes do reparo.

A prévia E3 agora acumula intervalos de 125 ms para o movimento fora da região ativa e mantém atualização por quadro na região do jogador. A travessia do jogador mantém os trajetos dos moradores gerenciados. Davi cede passagem por até 180 ms e retoma a caminhada mesmo se o jogador ficar perto. O ensaio mediu 15 atualizações em 120 quadros fora da região, reconciliou os pés ao regressar e retomou a rota de Davi após recarga. O diretório indica o local atual e o destino durante a travessia. [Simulação, capturas e retestes](evidence/e3_bl026_rotinas01/README.md)

No dia seco do calendário da feira, Célia e Bento têm estações separadas na praça das 09:30 às 11:00. A chuva mantém as atividades cobertas. O ensaio acompanhou Bento saindo da ferraria, abriu o diretório, recarregou na praça e conferiu as duas bordas do horário. [Agenda de feira](evidence/e3_bl026_rotinas01/README.md#agenda-da-feira)

Baltazar vai a pé do correio ao Lago Sereno no sexto dia seco do ciclo. No quinto dia seco, Sol sai do Bosque, cruza Lunavale e observa a estrada do píer. Os ensaios verificaram travessia e retorno pelas fronteiras do mapa, recarga no trecho final da estrada e no lago, e a alternativa de iniciar pedidos pelo livro do correio e pela folha de campo. O Diário indica a localização e a atividade do destinatário dos pedidos aceitos. A auditoria verificou 5.712 destinos para os 24 moradores no ciclo semanal, com e sem chuva. [Itinerários, capturas e testes](evidence/e3_bl026_estradas01/README.md)

**BL-026 concluído na prévia E3.** O ensaio percorreu casa, trabalho, pausa e lazer dos 24 moradores. As pausas seguem horários individuais e Otávio e Rui se encontram para jogar cartas na pensão. As rotinas começam enquanto o jogador ainda está na fazenda, com recarga no trecho já caminhado. Na chuva, Iara conta a pista e empresta a vara na banca, e Rony encaminha à Aurora no abrigo. O Diário aponta os dois locais. Clóvis mantém a posição até o reparo. [Ciclo diário, encontros, capturas e regressões](evidence/e3_bl026_agendas01/README.md)

### BL-027 Expandir diálogos contextuais e relações

Etapa: E3 | Prioridade: P1 | Estado: Concluído | Responsável: Narrativa e UX

Depende de: BL-017, BL-025, BL-026.

Entrega: aplicar conversa natural aos 24, com prioridade história → acontecimento → pedido → atividade/rotina; gostos, aniversário, amizade e lembranças entram no contexto. Revisar as 48 conversas existentes pela voz e função de cada pessoa.

Concluído quando: três visitas em contextos diferentes não abrem a mesma lista genérica com uma frase trocada; respostas reagem a acontecimentos reais e não antecipam revelações. Comércio e presentes continuam acessíveis com poucas ações, sem transformar o diálogo numa fila cansativa.

Dar a cada morador um guia curto de voz com registro, ritmo e vocabulário próprios. Preservar traços de personalidade, inclusive uma cadência peculiar de Célia quando intencional, mantendo falas e instruções claras. Conferir diálogo comum antes, durante e depois de um pedido.

Primeiro lote na prévia E3. Célia e Bento reconhecem feira, pausa, entardecer e trabalho na chuva. Rui e Otávio têm vozes distintas durante a partida na pensão, e Otávio responde ao aceite do corrimão. Os ensaios verificaram três visitas na praça e uma na chuva para Célia e Bento, além do aceite e da entrega do corrimão na pensão e da regressão dos diálogos da E2. [Guias de voz, capturas e testes](evidence/e3_bl027_conversas01/README.md)

**BL-027 concluído na prévia E3.** Cada morador tem assunto e resposta próprios no trabalho, na pausa e em deslocamento, além de uma fala de aniversário. As ações de pedidos, presentes, comércio, gostos e lembranças seguem o contexto e a elegibilidade. A revisão editorial conferiu as 48 cenas de amizade. A auditoria percorreu 72 assuntos e as 48 lembranças pela interface, seguida de visitas reais, presentes, pedidos, recargas e retestes da E2. [Revisão do elenco, capturas e testes](evidence/e3_bl027_elenco01/README.md)

### BL-028 Produzir os 18 marcos no mundo

Etapa: E3 | Prioridade: P1 | Estado: Concluído | Responsável: Narrativa e gameplay

Depende de: BL-006, BL-020, BL-023, BL-024, BL-027, BL-030, BL-033, BL-035, BL-036, BL-037, BL-038.

Entrega: ações, encontros e consequências de cada marco, com encenação proporcional à importância. Integrar Rony, reparo de Clóvis, casa de Lume, santuários, comunidade e restauração. Planejar a ligação com as dungeons de E4 antes de fechar capítulos.

Concluído quando: todos os capítulos têm começo, objetivo, mudança e consequência verificável; interlocutores estão presentes ou a encenação explica sua participação; o diário acompanha o progresso sem ser o mecanismo oculto que faz a história funcionar. Final preserva cuidado e reconstrução como tema.

Expandir os estados, gatilhos visíveis e avisos de conclusão de BL-020.01 para os 18 marcos. Entregas pedem o destinatário quando a história o prevê, e eventos do mundo registram a origem e o efeito no diário.

Primeiro lote após o combate da Aurora. Em **Zeladores, não donos**, Clóvis reconhece os selos e aponta Amélia. O jogador pode adiar ou aceitar o pacto. A recarga mantém a pista e a decisão pendente. O aceite em pessoa atualiza o livro de registros, e a baixa no Diário abre a contribuição da vila com recibo único. O teste gráfico, o percurso sem janela e os retestes do arquivo e dos Ecos passaram. A integração dos 18 marcos permanece neste cartão. [Capturas e validação](evidence/e3_bl028_pacto01/README.md)

Segundo lote na prévia E3. Os capítulos 15 a 18 têm um percurso conectado da Cozinha de Dora ao Abismo. Cada ensopado servido fica visível e salvo. O terceiro libera a passagem da Aurora. A bancada do piso 12 oferece preparo protegido, o Guardião Descompassado é vencido em tempo real e o jogador religa e escuta a Raiz-Mãe. Célia mantém a escolha com o jogador. A última baixa abre carta, créditos e pós-jogo, e rever o epílogo preserva o recibo. Passaram a captura gráfica, o percurso sem janela, 36 plantas do piso 12 e os retestes da praça, cozinha, pacto, guardiões, Núcleo e escadarias. O fechamento por partida nova está no lote seguinte. [Capturas e percurso final](evidence/e3_bl028_reencontro01/README.md)

**BL-028 concluído na prévia E3.** A execução automatizada partiu de Nova história e completou os 18 capítulos em um único save, com coleta, cultivo, pesca, ferraria, três guardiões, três santuários, escolhas em pessoa, carta após recarga e entrada no Abismo. O save final contém os 18 recibos. Passaram os retestes dos guardiões e do trecho final. O cartão libera BL-031. [Percurso, escopo e retestes](evidence/e3_bl028_campanha01/README.md)

### BL-029 Dar variedade e consequência às missões secundárias

Etapa: E3 | Prioridade: P2 | Estado: Concluído | Responsável: Design de missões

Depende de: BL-006, BL-023, BL-027.

Entrega: revisar os 12 pedidos existentes e desdobrar arcos com observação, exploração, reparo, produção e ajuda; distribuir atividades entre habilidades e regiões, com recompensa útil e caráter opcional.

Concluído quando: cada morador envolvido tem motivação própria, pelo menos três famílias de objetivo funcionam no mundo, requisitos/recompensas são claros e a conclusão gera resposta ou mudança perceptível. Não exigir item aleatório raro para história principal nem permitir entrega remota sem justificativa.

Cada pedido opcional registra aceite do jogador ou um gatilho comunicado de área/item. Mostrar origem, objetivo, destinatário, recompensa e confirmação de entrega, com proteção contra duplicação e sem tratar ofertas como pedidos aceitos.

Primeiro lote da E3. A Vistoria do Remanso pede duas observações a pé e a entrega do relatório em pessoa. O recibo paga ouro e XP e fixa as réguas de cheia nas duas estacas. As atividades de Téo e Sol aparecem no Diário do aceite à conclusão. Os 12 pedidos de materiais passaram pela checagem de aceite, presença e recibo repetido e mostram ouro e XP no pedido. [Vistoria, auditoria e regressões](evidence/e3_bl029_remanso01/README.md)

**BL-029 concluído na prévia E3.** Foram conferidos os doze percursos de entrega e as devolutivas dos moradores. Cinco nabos cultivados reabrem a horta de Célia, que cresce com os dias. A entrega de cobre a Bento abre um reparo presencial que devolve o balde ao poço. A entrega a Iara usa a pesca no píer e confirma o destino dos peixes. Com os percursos de Davi, Téo, Sol e Rui, o conjunto tem observação, exploração, reparo, produção e ajuda, todos opcionais. A validação cobriu pagamento, Diário, efeitos no mundo e recarga. [Capturas e evidências das doze entregas](evidence/e3_bl029_praca01/README.md)

### BL-030 Integrar Rony Clóvis e Lume como presenças ativas

Etapa: E3 | Prioridade: P2 | Estado: Concluído | Responsável: Narrativa e IA

Depende de: BL-020, BL-026, BL-027, BL-033.

Entrega: encontros, ajuda, acompanhamento ou ações no mundo adequadas a cada personagem; Clóvis interpreta mecanismos, Rony conhece os caminhos, Lume contribui com vínculo e exploração. Definir em cada cena quem acompanha e por quê.

Concluído quando: cada um altera a experiência por comportamento visível e contexto, não só por um botão ou renda periódica. Companheiro não bloqueia passagem, rouba recurso/XP nem resolve todo puzzle sozinho; reparo/adoção/retorno persistem.

Primeiro lote na prévia E3. Rony oferece acompanhar o jogador do Brejo até a boca da Aurora. Ele faz o caminho a pé pelo Bosque, por Lunavale e por Pedra Clara, espera quando fica à frente e aponta os trilhos e a escadaria no fim. O percurso validou aceite voluntário, desistência, espera, recarga no Bosque e em Pedra Clara, gravação da chegada e entrada e retorno reais. Uma partida separada confirmou a saída do abrigo na chuva. Clóvis e Lume continuam neste cartão. [Percurso de Rony, capturas e regressões](evidence/e3_bl030_rony01/README.md)

Segundo lote na prévia E3. Após o reparo e a primeira conversa na oficina, Clóvis pode ser convidado ao Núcleo Azul. Com a passagem livre, ele caminha até o conduto escolhido, projeta seu traçado e explica o encaixe. O jogador faz as ligações e decide a estabilização. O percurso conferiu convite, as duas travas, recarga da escolha, recursos preservados e retorno à oficina. A colocação passou em 768 leituras de 256 layouts. Lume segue neste cartão. [Clóvis, capturas e regressões](evidence/e3_bl030_clovis01/README.md)

**BL-030 concluído na prévia E3.** Lume acompanha o jogador pelo chão do mapa com marcha, repouso e farejo próprios. A cesta oferece ficar em casa ou voltar a acompanhar, com a escolha gravada. No Brejo ele aponta uma relíquia comum a quem explora o musgo, com coleta voluntária e recibo único. Passaram a adoção, a recarga, a navegação e a coleta com e sem Lume. Com o guia de Rony e a leitura de Clóvis já validados, o cartão libera os três santuários. BL-028 ainda depende desses espaços e do combate. [Lume, captura, fonte da arte e testes](evidence/e3_bl030_lume01/README.md)

### BL-031 Produzir calendário social e festivais jogáveis

Etapa: E3 | Prioridade: P2 | Estado: Concluído | Responsável: Design e narrativa

Depende de: BL-026, BL-027, BL-028.

Entrega: Feira do Retorno, Noite das Luzes, Vigília do Brejo e Celebração das Raízes, com montagem no mundo, agenda dos moradores e atividades próprias. Confirmar duração de estação e datas antes de produzir diálogos sazonais em massa.

Concluído quando: os quatro eventos podem ser descobertos, frequentados e encerrados; têm participação/atividade real além de recompensa por menu, repetem sem quebrar calendário e podem ser perdidos sem impedir a campanha. Não duplicam automaticamente o minigame de pesca para tudo.

Primeiro lote do BL-031 na prévia E3. As estações seguem com 14 dias. O calendário do vale exibe Feira do Retorno na primavera 7, Noite das Luzes no verão 9, Vigília do Brejo no outono 11 e Celebração das Raízes no inverno 13. Cada abertura tem horário, local e programa previsto. Passaram a navegação pelo Diário, as quatro datas, as janelas de horário em três anos e a regressão da interface social. O lote seguinte integrou o programa ao mundo. [Datas e testes](evidence/e3_bl031_calendario01/README.md)

**BL-031 concluído na prévia E3.** A Feira tem distribuição e triagem de cestas na praça. A Noite das Luzes usa a pescaria no reflexo do píer. A Vigília registra observações com o jogador parado. Na Celebração o jogador planta mudas nos viveiros. Os quatro eventos reabrem depois de 56 dias, fecham na mesma região e mantêm o estado da história. Passaram os percursos com controles, as validações de save e as rotinas de feira. [Atividades e evidências](evidence/e3_bl031_festivais01/README.md)

### BL-032 Revisar a continuidade do mundo e da história

Etapa: E3 | Prioridade: P1 | Estado: Concluído | Responsável: QA narrativo

Depende de: BL-023, BL-024, BL-025, BL-026, BL-027, BL-028, BL-029, BL-030, BL-031.

Entrega: campanha e vida na vila percorridas por exploração em ordens diferentes, com visitas antes/depois das restaurações, amizade e mudanças de clima.

Concluído quando: não há contradição de personagem, fala consciente antes do despertar, missão inacessível por agenda ou cenário sem função narrativa. Cada região tem atividades e relações que justificam visitá-la depois da primeira missão.

Primeiro lote de BL-032. A primeira conversa com Clóvis na oficina continua disponível para quem restaura os três santuários antes de voltar. O encontro registra o despertar e preserva a escolha com Amélia. Passaram os retestes de assuntos e rotinas dos 24 moradores, amizade com Nilo, Iara na chuva, oficina e pedidos. [Cobertura e resultados](evidence/e3_bl032_continuidade01/README.md)

**BL-032 concluído na prévia E3.** A campanha em ordem do Diário e a campanha em ordem de exploração terminaram no Abismo a partir de Nova história. A segunda passou pela chuva após perder a Feira, restaurou Ecos, Águas e Folhas antes da primeira conversa com Clóvis e aceitou o pacto na casa de Amélia. A auditoria reúne os retornos às sete regiões, as reações às restaurações e os retestes de horários, vínculos, pedidos e fatia E2. A E3 encerra com 10 de 10 cartões. [Percursos, saves e retestes](evidence/e3_bl032_continuidade01/README.md)

## E4 Sistemas completos e dungeons

### BL-033 Produzir a Mina da Aurora completa

Etapa: E4 | Prioridade: P1 | Estado: Concluído | Responsável: Dungeons

Depende de: BL-019.01, BL-019.03, BL-022, BL-023.

Entrega: doze pisos em três faixas com materiais, perigos e ritmo próprios; marcos/arenas dos pisos 4, 8 e 12 desenhados para seus eventos, sem confundir mudança de HP com variedade. Expandir a direção de arte do piso aprovado em BL-019 para todos os biomas, com transições, paredes, luz e volumes coerentes. Produzir variantes minerais com fragilização progressiva, reação, quebra e drops físicos pelo sistema compartilhado de BL-019.01.

Concluído quando: os doze pisos são acessados normalmente, elevadores e retorno funcionam, recursos para progressão são recuperáveis e as arenas atendem ao contrato de dimensões, alcance e telegráficos definido em BL-006/019. A validação dos três guardiões finais pertence a BL-038/047, sem tornar a construção da arena dependente de um chefe que depende dela. A descoberta de Clóvis e a aproximação do núcleo têm apresentação espacial específica.

Generalizar a escadaria na parede norte e o retorno confirmado do piloto BL-019.03 para todos os pisos e variantes da Aurora. Incluir baús, escadas e encontros reconhecíveis no mesmo kit visual e verificar recuperação após carregar.

Primeiro lote da Aurora na prévia E3. A escadaria norte com confirmação funciona nos 12 pisos. O percurso verificou aproximação, cancelamento e retorno a Pedra Clara em cada piso, além de recarga na soleira dos pisos 4, 8 e 12. A busca encontrou posições nos 6.144 layouts V1 amostrados. A regressão percorreu a saída do segundo piso da fatia E2. Este lote libera a continuação das faixas, arenas e marcos da Aurora dentro do BL-033. BL-030 e BL-028 seguem aguardando a entrega do cartão. [Teste, amostra e capturas](evidence/e4_bl033_escadarias01/README.md)

Segundo lote da Aurora na prévia E3. O painel junto ao guincho abre os pisos 4, 8 e 12 conforme são alcançados. O ensaio gráfico partiu de Nova história, falou com Rony e desceu os 12 pisos pelas passagens do mapa. As travas dos guardiões e da passagem 8→9 foram conferidas antes de preparar os resultados dos confrontos e da comunidade. Salvar e retomar pelo elevador preservou os marcos, a identidade dos pisos e o baú recolhido no piso 4. A ardósia cobre os pisos 1–4, a alvenaria ocupa 5–8 e a rocha com raízes e conduítes cobre 9–12. As texturas acompanham as células existentes. Restam as arenas dos três marcos, as cenas da Câmara Azul e do Núcleo e a variedade de recursos e perigos por faixa. [Percurso, capturas e fontes das texturas](evidence/e4_bl033_elevador_terreno01/README.md)

Terceiro lote da Aurora na prévia E3. Marcas azuladas levam à Câmara Azul no piso 8. A vitória abre a cápsula, o jogador identifica Clóvis, solta as travas e aciona o guincho de serviço em outro ponto. A subida deixa o berço vazio e abre a oficina, a peça do computador e a conclusão do capítulo. Os dois estados de recarga, o retorno pelo elevador, a chegada de Clóvis dormente e o recibo único passaram no percurso gráfico. A colocação encontrou duas estações acessíveis em 4.096 layouts V1 sem alterar seus minérios, inimigos ou portais. A integração preserva o acesso das jornadas anteriores. Restam as três arenas, a aproximação do Núcleo e os recursos e perigos por faixa antes do fechamento de BL-033. [Percurso, capturas e regressões](evidence/e4_bl033_camara_azul01/README.md)

Quarto lote da Aurora na prévia E3. Marcas no piso 12 levam à Raiz-Mãe. Depois da vitória, três condutos numerados podem ser ligados em qualquer ordem. Os encaixes acendem por trecho e a confirmação só aparece quando todos conduzem. O teste gráfico verificou a trava do guardião e da comunidade, a recarga parcial, o cancelamento, a confirmação, o pagamento único e a saída norte. Os 4.096 layouts V1 amostrados mantiveram acesso à raiz e a cada encaixe com o elenco original. A linha de base das arenas encontrou 41 de 1.536 posições originais de guardião sem curso completo de esquiva em nenhum eixo. O BL-033 segue pelas arenas e pela variedade de recursos e perigos. Os combates definitivos e a ajuda dos companheiros têm validação própria. [Núcleo, arte, testes e linha de base das arenas](evidence/e4_bl033_nucleo_azul01/README.md)

Quinto lote da Aurora na prévia E3. Câmara das Vigas, Átrio da Câmara Azul e Anel da Raiz têm plantas próprias nos pisos 4, 8 e 12. As áreas ampliam o chão quando necessário, conservam as estações e o elenco original e limitam a perseguição e o aviso do guardião à arena. O percurso gráfico mediu as duas esquivas de 100,8 px em cada piso e verificou antecipação, retirada, recarga, elevador e saque do guardião do piso 4 com o ID original. As plantas principais couberam nos 6.144 layouts V1 amostrados. Um acesso problemático à escadaria revelou a necessidade de validar sua aproximação sul sem atravessar os portais. O ajuste passou na nova amostra e na incursão E2. O BL-033 segue pelas variantes de minérios, recursos de progressão e perigos por faixa. Os combates definitivos permanecem em BL-038. [Arenas, capturas e regressões](evidence/e4_bl033_arenas01/README.md)

Sexto lote da Aurora na prévia E3. Cobre, ferro e cristal têm silhuetas distintas em uma célula. As artes usam a geometria de impacto já registrada, incluindo desgaste, quebra e coleta física. O percurso extraiu um cobre no piso 1 e sete ferros e seis cristais no piso 8 com a picareta inicial. O ferro parcialmente danificado sobreviveu a Salvar e Continuar. A engrenagem e o reparo usaram esse ferro e deixaram dois cristais para o santuário. A amostra de 2.048 layouts encontrou reserva suficiente no piso 8. Restam os perigos próprios de cada faixa e a regressão integrada do cartão. [Minérios, percurso e amostra](evidence/e4_bl033_minerios01/README.md)

**BL-033 concluído na prévia E3.** Quedas de ardósia, descargas na galeria e pulsos das raízes dão aviso visual e sonoro próprio às três faixas. A colocação conserva escadas, veios, arenas e estações de história. A amostra de 1.536 pisos encontrou posições livres e alcançáveis em todos os casos. O teste com controles confirmou retirada antes do impacto, dano ou perda de energia uma vez, reentrada e recarga. Passaram também os ensaios das 12 descidas e retornos, mineração e reparo, arenas, Câmara Azul, Núcleo e incursão E2. O fechamento libera BL-030. BL-028 mantém as demais dependências de companheiros, santuários e combate. [Perigos, capturas e regressões](evidence/e4_bl033_perigos01/README.md)

### BL-034 Completar a dungeon procedural e o pós-jogo

Etapa: E4 | Prioridade: P1 | Estado: Concluído | Responsável: Geração e dungeons

Depende de: BL-008, BL-019.01, BL-022, BL-033.

Entrega: dungeon que escolhe layout, inimigos, minérios e recompensas com regras de bioma, dificuldade e percurso, incluindo expedição recorrente após o final. Usar o padrão de combate, arte, dano/quebra mineral e drops físicos já provado na fatia, com colocações seguras e caminhos legíveis, sem gerar uma colagem aleatória de assets. Resolver os nomes divergentes de Fenda/Abismo no design, UI e save.

Concluído quando: milhares de sementes têm saída e distribuição válida, versão do gerador e deltas são compatíveis com save/load, recarregar preserva prêmios e a campanha continua acessível. O conteúdo escala com limite e os biomas variam percurso, inimigos, minérios e recompensas. A observação humana de escolhas e variedade está em BL-034.01.

Nome canônico estabelecido na bíblia do mundo e na documentação de sistemas. Abismo das Memórias é a entrada de Pedra Clara que abre após o epílogo. A integração em andamento separa a identidade da expedição do calendário diário, preserva a Aurora e prevê a confirmação antes de renovar a descida.

Entrega técnica concluída na prévia da expansão. O Abismo tem 24 pisos por expedição, três biomas e guardiões a cada quatro andares. Cada piso tem escadaria norte com confirmação. O caderno de Pedra Clara retoma a profundidade após dormir ou carregar e pede confirmação antes de trocar a semente. A auditoria passou em 2.048 sementes e 49.152 plantas. Passaram a descida com controles pelos 24 pisos e seis guardiões, a mineração e o saque físico, o retorno do piso final, a recarga e as regressões Save5, E2 e epílogo. O playtest específico aguarda a revisão final em BL-034.01. [Percursos, capturas e testes](evidence/e4_bl034_abismo01/README.md)

### BL-035 Construir o Santuário das Folhas como espaço jogável

Etapa: E4 | Prioridade: P1 | Estado: Concluído | Responsável: Puzzle e mundo

Depende de: BL-006, BL-020, BL-022, BL-023, BL-030.

Entrega: dungeon de Verdelume com caminhos e mecanismos de raízes/luz/crescimento, pistas no ambiente e participação apropriada de Clóvis. Substituir o enigma textual provisório.

Concluído quando: sequência é compreendida por observação e ação espacial, erros podem ser desfeitos, salvar/retomar mantém o estado e a restauração muda o lugar. Não é o mesmo painel de três símbolos com nova decoração.

**BL-035 concluído na prévia E3.** O arco de Verdelume leva a uma casa de irrigação com cisterna, dois canteiros, drenos e veneziana. Clóvis interpreta a placa e observa as raízes enquanto o jogador regula os canais. Água e luz fazem crescer a ponte até a nascente. As 16 combinações conservaram acesso aos registros e à saída. O percurso confirmou recarga antes e depois da travessia, custo único da oferta, resposta de Flora e passagem para o capítulo das Águas. [Capturas, testes e arte](evidence/e4_bl035_folhas01/README.md)

### BL-036 Construir o Santuário das Águas como espaço jogável

Etapa: E4 | Prioridade: P1 | Estado: Concluído | Responsável: Puzzle e mundo

Depende de: BL-006, BL-020, BL-022, BL-023, BL-030.

Entrega: dungeon do Lago com canais, comportas, correnteza e pistas próprias, preservando acesso seguro e relação com a ecologia local.

Concluído quando: manipular água altera caminhos de forma legível, não cria posição sem saída nem exige tentativa aleatória; erros/save/load têm recuperação e a conclusão se reflete no lago e nos diálogos.

**BL-036 concluído na prévia E3.** O arco do Lago Sereno leva ao cais do santuário após o despertar de Clóvis. A régua de Nara orienta baixar o nível, abrir o retorno e voltar ao volante para erguer o flutuante. A corrente desloca o jogador e perde força após a abertura da comporta. O viveiro recebe dois peixes comuns uma vez, revela a memória e muda a margem do lago, com reações de Iara e Nara. Passaram as quatro combinações de geometria, a recarga em dois pontos da travessia, a volta ao lago e os retestes de Lago Sereno, Folhas e Aurora E2. BL-037 e BL-038 seguem como dependências de BL-028. [Capturas, percurso e testes](evidence/e4_bl036_aguas01/README.md)

### BL-037 Construir o Santuário dos Ecos como espaço jogável

Etapa: E4 | Prioridade: P1 | Estado: Concluído | Responsável: Puzzle e mundo

Depende de: BL-006, BL-020, BL-022, BL-023, BL-030.

Entrega: dungeon de Pedra Clara com ecos, ressonância e mecanismos de escuta; pistas têm representação visual equivalente ao áudio.

Concluído quando: possui lógica e geografia diferentes dos outros dois, pode ser resolvido sem depender exclusivamente da audição e persiste corretamente. A ordem entre os três santuários não introduz bloqueio circular.

**BL-037 concluído na prévia E3.** O arco a sudoeste de Pedra Clara abre três galerias, um salão de ressonância e o arquivo do colapso. As pedras deixam sinais visuais e legendas persistentes na inscrição. Os três ressonadores abrem a porta quando a resposta respeita a ordem. Errar mantém as leituras. Os testes com o som mudo confirmaram acesso antes dos outros selos, recarga durante a sequência e dentro do arquivo, oferta única, retorno e reação de Mara. A auditoria passou nas 32 combinações e nas seis ordens. BL-038 segue como dependência de BL-028. [Capturas, percurso e testes](evidence/e4_bl037_ecos01/README.md)

### BL-038 Refinar combate inimigos e três guardiões

Etapa: E4 | Prioridade: P1 | Estado: Concluído | Responsável: Combate e animação

Depende de: BL-007, BL-011, BL-019.02, BL-022, BL-033.

Entrega: combate em tempo real com alcance, dano, recuperação, esquiva, reações e inimigos de padrões distintos. Expandir a validação de combate de BL-019.02 para o elenco completo: repouso/locomoção, antecipação, ataque, recuperação, reação a dano e morte com poses próprias, duração e hitboxes sincronizadas. Os três guardiões ensinam e combinam comportamentos diferentes, com arenas e animações próprias. Morte entrega recompensas físicas por BL-019.01, com queda e coleta por proximidade.

Concluído quando: ataques são anunciados e evitáveis, cada golpe tem contato único, dano recebido é legível, câmera não oculta ameaça e derrota/retirada preservam recuperação. Nenhum encontro obrigatório exige consumível finito, arma rara ou exploração de falha de IA.

Registro 21/10/2026: inimigos só caminhando não satisfazem este cartão. Validar distância/ritmo, leitura do ataque, janela de resposta, sensação de impacto e término da luta em movimento real, sem substituir estados de combate por deslocamento/colorização. Avaliação humana de diversão em BL-048.01 complementa os testes; a fatia já precisa apresentar combate satisfatório antes da expansão.

Usar a meia-lua e a validação de dois golpes seguidos de BL-019.02 como base para as armas que cortam. Expandir a animação dos inimigos com antecipação, movimento de ataque, contato, recuperação e reação coerentes. Medir alinhamento do dano com a animação e as janelas de esquiva.

Primeiro lote integrado na prévia E3. O lodo usa a preparação, o salto, a recuperação, a reação e a morte da fatia vertical ao longo da Aurora. No piso 5, o ensaio confirmou a esquiva lateral, o dano único no trajeto, dois golpes seguidos com a espada inicial, a queda e a coleta do saque e a escadaria de retorno. A incursão E2 e as arenas 4, 8 e 12 passaram nos retestes. Morcegos, autômatos e guardiões ainda precisam dos seus próprios ataques e poses. [Capturas, percurso e retestes](evidence/e4_bl038_lodo01/README.md)

Segundo lote na prévia E3. O morcego faz um rasante com trajetória marcada, e o autômato levanta a garra para atingir um arco no chão. Os nove quadros por criatura preservam os apoios entre locomoção, preparação, contato, recuperação, recuo e derrota. O teste do piso 8 confirmou dano único, esquiva, saque físico e retorno. [Capturas e validação](evidence/e4_bl038_criaturas01/README.md)

**BL-038 concluído na prévia E3.** As arenas ganharam o Guardião das Vigas, o Vigia da Câmara Azul e o Guardião Descompassado. Foram validados seis golpes com as áreas no chão, esquiva a pé, dano único, recuperação, retorno após derrota, vitória com a espada inicial e saque físico que persiste após recarga. O aviso de salvamento espera até a recuperação quando encobriria o chão. Passaram os retestes da incursão E2, arenas, elevadores, leitura de Clóvis e reconexão da Raiz-Mãe. BL-028 pode integrar os marcos em sequência. [Capturas e validação dos guardiões](evidence/e4_bl038_guardioes01/README.md)

### BL-039 Criar progressão independente de equipamentos

Etapa: E4 | Prioridade: P1 | Estado: Concluído | Responsável: Sistemas e inventário

Depende de: BL-008, BL-011, BL-022, BL-038.

Entrega: armas, ferramentas e proteção evoluem separadamente, com atributos e usos claros, materiais, equipamentos selecionáveis e aparência associada ao item real. Reutilizar o movimento corporal, não a mesma arma desenhada em todos os clipes.

Concluído quando: trocar uma peça altera apenas seus efeitos previstos, guardar/vender não perde ferramenta essencial, melhoria não retira o único meio de progredir e o save restaura a configuração. Existe decisão compreensível de equipamento além de comprar o próximo número.

Ampliar as aquisições iniciais de BL-020.02 com fabricação e evolução progressiva. Implementar inventário em slots e barra de atalhos de Lunavale, inspirados no fluxo do gênero. Arrastar entre slots e atalhos deve permitir mover, trocar e empilhar. Oferecer operação equivalente por toque/controle/teclado, preservar contagens, posse e posição ao continuar e migrar saves anteriores com uma ordem inicial estável.

**Decisão de 24/11/2026 sobre os atalhos.** As teclas de 1 a 7 selecionam posições da barra. O jogador pode mover ferramentas e itens entre essas posições. Pressionar um espaço vazio apenas seleciona a posição, sem abrir aviso ou exibir instruções de aquisição. As pistas de como encontrar ferramentas surgem durante a história, em conversas, objetos e objetivos. Validar uma ferramenta no atalho antigo, no novo atalho, em uma posição vazia e após recarregar. O BL-050 estende a mesma regra aos controles remapeados e ao toque.

Concluído em 24/11/2026 na prévia da expansão. Bento oferece melhorias separadas de picareta, espada e proteção, com custos e efeitos próprios. A aba **Organizar** permite mover e trocar pilhas inteiras entre a mochila e os sete atalhos por arraste ou seleção da origem e do destino. O estoque reúne automaticamente as unidades do mesmo item numa pilha. O ensaio `--independent-gear` comprou os três tiers de cada peça, moveu a picareta da tecla 4 para a 1 por arraste, colocou uma refeição na tecla 4 pelo teclado e trocou duas posições por controle e toque simulados. Conferiu a seleção silenciosa, o consumo, a recarga e a leitura do save anterior com tier único. Passaram 32 verificações de inventário, 180 verificações de Save5, a abertura E2 e a campanha da prévia até o Abismo. Os testes em dispositivos físicos ficam na revisão de entrada prevista em BL-050.

### BL-040 Refinar habilidades e suas consequências

Etapa: E4 | Prioridade: P2 | Estado: Concluído | Responsável: Sistemas

Depende de: BL-016, BL-019.01, BL-022, BL-039.

Entrega: combate, cultivo, mineração, pesca e natureza com progressão visível e efeitos demonstráveis, incluindo dano e rendimento de colheita. Explicações de bônus devem usar as regras reais.

Concluído quando: ações concedem XP uma vez, níveis e bônus persistem, crescimento é perceptível sem tornar ferramenta/monstro irrelevante; nenhuma habilidade exige grind desproporcional para a história. Especializações adicionais só entram com decisão e teste próprios.

Concluído em 24/11/2026. A mochila mostra XP dentro do nível e o bônus ativo de cada habilidade. Combate aumenta dano e vida, cultivo dá chance de colher uma unidade extra, mineração melhora a força nos níveis 3, 6 e 9, pesca estende a janela depois da fisgada e natureza aumenta em uma unidade a coleta de madeira, fibra, ervas e flores a partir do nível 4 e em duas a partir do 8. O ensaio `--skill-effects` confrontou os valores no jogo com os efeitos, verificou XP único em coleta e pesca e confirmou a recarga. Passaram 10.987 verificações do minigame de pesca e 5.685 das regras de ferramenta. A história permanece acessível com a progressão obtida nas atividades normais.

### BL-041 Expandir a fazenda recursos e animais

Etapa: E4 | Prioridade: P2 | Estado: Concluído | Responsável: Vida rural

Depende de: BL-008, BL-016, BL-022, BL-023, BL-039, BL-040.

Entrega: terreno cultivável além do canteiro fixo, estações e produção das seis culturas, manejo de árvores/recursos, irrigação/fertilizantes e ciclo de animais com alimentação, cuidado e produtos. Desdobrar em lotes para não misturar todos os sistemas numa única mudança.

Concluído quando: crescimento, rebrote, chuva, espaço, ferramenta e retorno econômico são previsíveis; árvores não são somente madeira no chão; cuidado animal tem representação funcional e produtos necessários têm fonte acessível. Falha de manejo não torna campanha irrecuperável.

Permitir cultivo em quase toda a área limpa da fazenda pela regra da célula. Bloquear bases de casas, cercas, água, áreas reservadas e obstáculos reais. Preparar, plantar, regar e colher devem consultar a mesma célula e aceitar novos locais após limpar bloqueios removíveis. Animar animais no cenário, incluindo repouso, locomoção e interações com alimentação, cuidado e produção.

Primeiro lote integrado em 24/11/2026 na prévia da expansão. O jogador pode transformar células livres da fazenda em canteiros. A regra usa as bases dos objetos e a ocupação dos recursos, reserva cercas, acessos, pátios e caminhos, e protege canteiros existentes na geração de recursos de um novo dia. O ensaio `--open-farm-soil` confirmou que recolher um recurso libera a célula e passou por preparar, plantar, regar, dormir, recarregar e colher fora do canteiro original. O ensaio da fazenda também passou pelo pomar, pelo canteiro original e pela caixa de vendas.

Segundo lote integrado em 24/11/2026. A bancada do poço fabrica composto e aspersores. O composto acrescenta 10 pontos percentuais à chance de colher uma unidade extra uma vez por aplicação. O aspersor de cruz cobre os quatro lados e o de anel inclui as diagonais. A mira mostra a área, o equipamento ocupa uma célula livre e pode voltar à mochila. As quatro macieiras produzem individualmente no verão e no outono, com nova fruta três dias após a colheita. A maçã serve de alimento e pode ser vendida. Os percursos `--farm-supplies` e `--orchard` validaram fabricação, instalação, rega, colheita, rebrote e recarga. O ensaio `--crop-calendar` validou o ciclo das seis culturas, a rega por chuva, o rebrote e a dormência entre estações.

Terceiro lote concluído na prévia. Três árvores da fazenda oferecem galhos que voltam após três dias. A galinha alterna repouso, caminhada e bicadas, reage ao carinho e à alimentação e deixa ovos no ninho quando alimentada. A adoção permanece opcional e Nilo vende leite para as receitas. O ensaio `--farm-hen` passou por cuidado, alimentação, avanço de dia, recarga, coleta, falta de ração e renovação dos galhos.

### BL-042 Refinar a pesca própria de Lunavale

Etapa: E4 | Prioridade: P2 | Estado: Concluído | Responsável: Pesca e UX

Depende de: BL-007, BL-011, BL-022, BL-023, BL-040.

Entrega: minigame no cenário com lançamento, beliscada e boia afundando, recolhimento no momento certo, espécies reconhecíveis e feedback. Expandir condições/iscas quando o núcleo estiver consistente.

Concluído quando: segurar o botão não captura automaticamente, erro/cancelamento devolvem controle, o momento é legível com ou sem áudio e a habilidade tem efeito coerente. Todas as espécies planejadas podem ser obtidas; alternativa de receita preserva a campanha sem trivializar a coleção.

Concluído em 24/11/2026. Lançamento, beliscada e fisgada têm sinais sonoros próprios. A boia e o aviso na água continuam indicando a fisgada. Iara oferece isca opcional de erva aromática. Um lançamento válido consome uma erva e reduz em 20% os intervalos de espera, com a mesma janela de reação. A bancada vende peixe para receitas sem registrar descobertas no caderno. O ensaio `--fishing-conditions` verificou as oito espécies pelos horários e pela chuva no Lago e no Brejo. Os percursos `--shop` e `--lake --herbal-bait` conferiram a escolha na banca, a fisgada, o estoque e a recarga. Passaram 11.051 verificações da sessão de pesca, incluindo erro, cancelamento e o comando solto antes de recolher.

### BL-043 Refinar insetos e a captura direta com rede

Etapa: E4 | Prioridade: P2 | Estado: Concluído | Responsável: Natureza e animação

Depende de: BL-007, BL-011, BL-022, BL-023, BL-040.

Entrega: espécies com visual e comportamento próprios, habitat, horário e captura por alcance/direção/linha de visão. **Não acrescentar minigame de insetos.**

Concluído quando: o jogador vê o alvo e a rede em contato coerente, não captura através de parede e distingue fuga de falha de comando; cancelar ou errar não elimina permanentemente a espécie. Regras correspondem ao caderno.

O inseto recebe uma espécie conforme o habitat e mantém a identidade quando o horário muda ou a região recarrega. Desenho e contato da rede consultam a mesma disponibilidade, incluindo vaga-lumes visíveis à noite. Borboletas e vaga-lumes têm ritmos de voo distintos. Correr ou esquivar perto de um inseto pode assustá-lo e deslocá-lo por uma rota livre. O aviso de fuga aparece junto ao animal e o gesto sem contato indica rede vazia. Passaram os ensaios `--insect-shifts`, `--insect-escape` e o percurso que empresta a rede, captura três borboletas e entrega o pedido na Sala de Lia. A família publicada continua governando o gesto e o volume da captura direta.

### BL-044 Dar função às coleções e descobertas

Etapa: E4 | Prioridade: P2 | Estado: Concluído | Responsável: Exploração e UX

Depende de: BL-023, BL-029, BL-034, BL-042, BL-043.

Entrega: caderno, relíquias, registros, pistas, doação/exposição e recompensas de exploração. Definir espaço de coleção com função narrativa antes de construir decoração extensa.

Concluído quando: descoberta persiste após uso/venda, não revela automaticamente tudo o que falta, pistas permitem procurar e completar coleções produz consequência/recompensa própria. Contadores não substituem um propósito no mundo.

Concluído na prévia. O caderno mostra as espécies encontradas e pistas de habitat, época e horário. No Arquivo de Amélia, a vitrine recebe registros de insetos e peixes e uma relíquia física. Cada série abre uma peça da exposição e paga uma recompensa única. O ensaio `--field-exhibits` verificou venda com registro preservado, doação, três pagamentos, recusa de repetição e recarga.

### BL-045 Completar crafting culinária comércio e economia

Etapa: E4 | Prioridade: P2 | Estado: Concluído | Responsável: Economia e sistemas

Depende de: BL-022, BL-024, BL-039, BL-040, BL-041, BL-042.

Entrega: receitas e cadeias de produção ligadas às ocupações, fundição/fabricação quando necessárias, lojas com identidade, fontes garantidas de itens de missão e utilidade de refeições. Rever os seis crafts atuais e expandir pelo ciclo, não por contagem.

Concluído quando: compra, venda, fabricação e lotes são atômicos, custos e efeitos são legíveis, não há arbitragem infinita e materiais obrigatórios têm fonte acessível. A observação de jogadores avançando por caminhos econômicos diferentes está em BL-045.01.

Registro 21/10/2026: balancear rendimentos e cadeias considerando drops físicos de minério/inimigo e coleta parcial por capacidade, já implementados em BL-019.01. Não introduzir uma segunda recompensa automática paralela ao item no chão.

Registro 20/10/2026: a transação de recurso/baú em pilha/moedas no limite foi identificada em E0. A correção de integridade precisa entrar na base via BL-008 antes da expansão de economia; este cartão mantém a revisão de balanceamento e cadeias completas. Não adiar perda de recurso até E4.

Entrega técnica concluída na prévia. Bento funde chapa de cobre, Davi usa a chapa na luminária e fabrica banco e tapete, e a compota usa maçãs do pomar. O ensaio `--e4-market-craft` percorreu compra, fundição, marcenaria, cozinha, recusa atômica de lote e consumo. Auditou também os preços das lojas e todas as cadeias que podem ser fabricadas só com compras. O percurso principal confirmou fontes para os materiais e refeições exigidos na campanha. A sessão de observação econômica passa para a E7 por decisão de Sammy.

### BL-046 Completar moradia reformas e decoração

Etapa: E4 | Prioridade: P2 | Estado: Concluído | Responsável: Moradia e mundo

Depende de: BL-008, BL-022, BL-024, BL-041, BL-045.

Entrega: reformas, casa secundária, armazenamento e decoração posicionável com regras de passagem, interação e convivência com o pet. Preservar a função narrativa do computador.

Concluído quando: mobília pode ser colocada/retirada e salva sem bloquear saída, cama, NPC ou item de história; baús não duplicam/perdem itens e as reformas geram espaço e uso reais. A casa parece habitada, com composição e luz coerentes.

Expandir a identidade dos interiores de BL-024 nas reformas e na decoração colocável. Validar que cada alteração mantém objetos pessoais, coerência da casa e passagens essenciais.

Concluído na prévia. Banco, tapete e luminária saem da mochila e ocupam pontos próprios para cada casa. A colocação verifica bases, passagens e posição do jogador. Retirar devolve uma unidade à mochila. O ensaio `--home-decor` passou pelas duas reformas, pelo uso narrativo do computador, pela outra casa de Lume, pela recarga e pela retirada de uma peça. A auditoria ocupou todos os encaixes com bancos, a peça com a maior base, e encontrou caminhos a todas as interações e saídas nos quatro layouts.

### BL-047 Encerrar a alpha de conteúdo e sistemas

Etapa: E4 | Prioridade: P1 | Estado: Concluído | Responsável: Coordenação e QA

Depende de: BL-032, BL-033, BL-034, BL-035, BL-036, BL-037, BL-038, BL-039, BL-040, BL-041, BL-042, BL-043, BL-044, BL-045, BL-046.

Entrega: campanha solo e vida livre completas no escopo registrado, com epílogo, créditos/contexto final, persistência e mundo após a restauração.

Concluído quando: todo conteúdo principal é acessível por uma partida normal, não há placeholder essencial fingindo uma dungeon/atividade, o final não apaga relações/conquistas e o pós-jogo tem objetivo. Nenhuma funcionalidade indispensável fica prometida para depois deste marco.

Concluído em 24/11/2026 na prévia da expansão. O ensaio `--campaign-sequence` partiu de Nova história e terminou os 18 capítulos, com os três guardiões, o pacto, o epílogo e a entrada no Abismo. Passaram 63.285 quadros simulados e 61.878 eventos de entrada. A variação `--campaign-continuity` restaurou os santuários em outra ordem e fechou o pacto na casa de Amélia. Também concluiu os 18 capítulos e chegou ao Abismo, com 67.181 quadros simulados e 61.640 eventos. Passaram a abertura E2, inventário, Save5, irrigação, galinheiro, insetos, vitrine, economia e moradia. As dependências da alpha estão concluídas e a E5 está liberada.

## E5 Refinamento beta e qualidade

### BL-048 Preparar o playtest de campanha e vida livre

Etapa: E5 | Prioridade: P1 | Estado: Concluído | Responsável: Design e QA

Depende de: BL-047.

Entrega: quatro perfis da campanha atual com progresso e preferências separados, partindo da tela de título. Preparar o protocolo para observar início, meio, pós-jogo e vida livre sem intervir na rota ou acelerar o relógio.

Concluído quando: Nova história e Continuar passam nos quatro perfis, os modos rejeitam combinações inválidas e preservam os outros slots, e o observador tem comandos, ficha e critérios de registro.

Encerrado em 24/11/2026 após oito partidas de teste automatizadas, guardas de argumentos e regressão de mochila e configurações. Sammy transferiu as quatro sessões humanas e seus retestes para BL-048.01 na E7. Os cartões de arte e controles da E5 dependem desta entrega técnica. [Protocolo e ficha](evidence/e5_bl048_sessions/README.md)

### BL-049 Fazer a revisão artística e audiovisual do jogo inteiro

Etapa: E5 | Prioridade: P1 | Estado: Concluído | Responsável: Direção de arte e áudio

Depende de: BL-023, BL-025, BL-027, BL-038, BL-047, BL-048.

Entrega: passagem completa por mapas, interiores, clima, estações, dungeons, ferramentas e cenas com a câmera de gameplay. Corrigir composição, silhueta, material, luz, cor, timing e som de forma dirigida.

Concluído quando: não restam assets incompatíveis por origem/ângulo/escala, regiões são visualmente autorais e os efeitos valorizam a ação sem esconder o mundo. Animação e ferramenta passam em vídeo contínuo; avaliação artística registrada contempla os defeitos relatados por Sammy.

Registro 21/10/2026: revisar também a mina e os estados intacto/danificado/quebra/drop. Arte ruim da mina e minérios feios têm correção inicial em BL-012.03/019 e expansão em BL-033/034; este cartão refina o conjunto e não serve para adiar essas entregas.

**Decisão de 24/11/2026 sobre as animações de uso.** A apresentação ativa das ferramentas usa quatro vistas, norte, sul, leste e oeste. Caminhada e corrida preservam as oito direções já produzidas. Para uma ação de ferramenta iniciada na diagonal, escolher uma vista cardinal uma vez no começo do gesto e fazer uma transição curta e fluida desde a marcha ou o repouso. Retomar a locomoção sem salto de pose ao terminar. Usar Stardew Valley como referência de comportamento quando necessário e preservar a autoria de Lunavale. Aplicar a regra ao catálogo de animações usado em jogo e conservar as fontes anteriores para regressão.

**Aceite das quatro vistas.** Validar entrada pelas oito direções e por ponteiro, controle e toque quando aplicável. Conferir gesto contínuo, pega, proporção, oclusão e contato legível durante preparo, efeito e retorno. Preservar a intenção, a célula selecionada, a linha de visão, o volume de efeito e os recibos únicos nos gestos diagonais. Usar os contratos de BL-007 e BL-011 e a troca de equipamento de BL-039, com reteste de mineração, cultivo, pesca e rede nas quatro vistas e regressão do combate. A cardinalização substitui a exigência histórica de manter oito animações de uso de ferramentas em produção.

Confirmação de Sammy em 24/11/2026. A regra vale para as seis ferramentas, inclusive a picareta, no jogo normal e na prévia. O controle de movimento continua com oito direções. A validação da picareta usa 160 golpes, cobrindo o perímetro de cada formato de rocha com os quatro materiais. A revisão de movimento precisa passar junto com a mira, o dano e o contato para liberar a família.

Revisão gráfica em 24/11/2026. A câmera nativa registrou 33 imagens dos sete exteriores, interiores, santuários, chuva e anoitecer, Aurora e Abismo. As quatro estações ganharam paletas de vegetação com caminhos e solo cultivável preservados. Passaram 24.778 verificações do terreno. A captura do barramento passou 30 verificações de mistura, transições, diálogos e mudo. O aceite dos gestos de ferramenta continua neste cartão. [Revisão da câmera e comparativo sazonal](evidence/e5_bl049_visual_review/README.md)

O primeiro lote da prévia pôs enxada, semeadura, regador, vara e rede em quatro vistas de ação. Caminhada e corrida usaram oito direções. A enxada passou 112 gestos em quatro materiais e sete posições por diagonal. A rede passou as oito entradas de corrida e 16 encontros com insetos vivos no Bosque. O renderer integrado repetiu os 280 quadros da bancada pixel por pixel. [Pranchas, clipes e matriz](evidence/e5_bl049_cardinal/README.md)

A primeira candidata perdeu contato visual em 36 de 64 golpes. As novas poses articulam os braços sobre o cabo na vista norte, mantêm a lâmina legível junto à cabeça e corrigem as lacunas do atlas no tronco. A vista sul prepara o pé de apoio, transfere o peso e recolhe o gesto nas aproximações longas. Leste e oeste receberam ajustes rígidos de alcance quando necessários. O custo e o instante do golpe vêm da intenção original. [Pose norte](evidence/e5_bl049_cardinal/picareta_norte_pose/README.md) · [Pose sul](evidence/e5_bl049_pickaxe_south/README.md)

Concluído em 24/11/2026. A revisão gráfica no jogo normal capturou 224 ciclos contínuos antes da publicação, com 160 acessos pelo perímetro e 64 aproximações diagonais distantes. Passaram as oito entradas, os quatro materiais e as rochas 1×1, 2×2, 1×2 e 2×1. Os retângulos usaram as respectivas artes nativas em perfil de teste. O exame do quadro de impacto confirmou contato por aresta ou sobreposição dentro da célula, dano único, energia e recuperação. As seis ferramentas foram ativadas nas quatro vistas por padrão no jogo normal e na expansão. O reteste sem a opção de candidata confirmou os dois lotes no jogo normal, o perímetro na expansão e os ensaios das outras ferramentas nos dois fluxos. [Matriz gráfica e testes de publicação](evidence/e5_bl049_pickaxe_matrix/README.md)

### BL-050 Completar interface acessibilidade e controles

Etapa: E5 | Prioridade: P1 | Estado: Concluído | Responsável: UX

Depende de: BL-007, BL-017, BL-027, BL-047, BL-048.

Entrega: remapeamento, ajuda contextual, navegação por controle físico, alternativas a cor/áudio, texto legível em português, ajustes de leitura/efeitos e assistência de pesca quando necessária. Definir suporte a arrastar itens sem tornar isso o único método.

Concluído quando: menus, diálogos e ações funcionam por cada entrada anunciada, sem foco perdido, texto cortado ou comandos conflitantes; ajustes persistem e não escondem informações essenciais. A versão candidata oferece alternativas de leitura, entrada e efeitos para teste. A observação de jogadores com necessidades diferentes está em BL-048.01 na E7.

Completar a linguagem visual dos menus e a ajuda inicial de BL-022.02. Incluir menu de Controles em Opções com remapeamento, detecção de conflitos, restauração dos padrões, prompts dinâmicos e persistência. Completar a consistência de arrastar e reorganizar o inventário entre mouse, toque e alternativas de teclado/controle.

Retestar a regra de BL-039 para posições vazias depois de remapear os atalhos e nas entradas por toque e controle. A navegação pela barra preserva a documentação de controles em Opções e as pistas de obtenção de ferramentas durante a história.

Encerrado em 24/11/2026. Opções abre Controles com remapeamento, conflitos, restauração e persistência. O guia e os atalhos acompanham a configuração e posições vazias ficam silenciosas. Acessibilidade tem texto narrativo maior, redução de efeitos e aviso de pesca por texto e seta, com reação ampliada opcional. O ensaio integrado retomou o foco, simulou falha de gravação e usou teclado, controle e toque na mochila e na pesca. A demonstração gráfica passou no desktop e o teste compacto de 640×360 validou o foco, o rodapé e o aviso de pesca. Sammy transferiu a observação com jogadores com necessidades diferentes para BL-048.01. A validação em hardware móvel segue em BL-055.01 e BL-055.02 na E7. [Controles, capturas e reprodução](evidence/e5_bl050_controls/README.md)

### BL-051 Otimizar a partir de medições no jogo real

Etapa: E5 | Prioridade: P1 | Estado: Concluído | Responsável: Engenharia e QA

Depende de: BL-026, BL-034, BL-047.

Entrega: perfil de CPU/GPU/memória, importação, streaming de mapas, atlas, NPCs fora da câmera, iluminação e tempos de save. Definir e registrar máquina de referência e aparelhos-alvo antes de comparar números.

Concluído quando: orçamento acordado é atendido nos cenários mais caros, com alvo inicial de 60 fps e medição de picos/tempos de entrada, não somente média; não há crescimento contínuo de memória nem carregamento que cause perda de comando. Qualidade visual não é removida sem análise do gargalo.

Encerrado em 24/11/2026 na máquina Windows com RTX 3060 Ti. O índice de colisões e a guarda do roteador foram verificados em 28.702 pontos, 72 caminhos e rotas de moradores. Carregar sprites somente da região reduziu o primeiro quadro da fazenda de 1,87 para 1,09 s na comparação gráfica. Praça e brejo passaram de 218 e 245 ms para 64 e 96 ms. Foram 26.996 de 27.000 quadros abaixo de 16,67 ms em quatro minutos e 225 visitas, com texturas estáveis e memória de vídeo em platô. A repetição de 1.800 quadros após o último ajuste ficou toda no orçamento. Seis travessias preservaram o comando mantido e o novo comando após a chegada. As medições de espera inicial, save pesado e picos periódicos continuam registradas. A validação em outras plataformas pertence à E6. [Perfil e dados brutos](evidence/e5_bl051_baseline/README.md)

### BL-052 Testar resistência persistência e recuperação

Etapa: E5 | Prioridade: P1 | Estado: Concluído | Responsável: QA e engenharia

Depende de: BL-008, BL-026, BL-034, BL-039, BL-046, BL-047.

Entrega: longas sessões, troca de estação/ano, muitos itens, NPCs em viagem, expedições, derrota, pausa e falha/interrupção de escrita em saves isolados. Testar migrações com dados representativos de versões anteriores.

Concluído quando: não há perda/duplicação de itens, flags ou NPCs; backups recuperam progresso; erro é comunicado e não sobrescreve a última cópia válida. A gravação não congela ou altera um combate em andamento.

Encerrado em 24/11/2026. A jornada de 60 viradas preservou itens, recibos, decoração, cultivo, moradores em trânsito e 12 pisos de uma mesma expedição. Passaram as 147 verificações de recuperação, compatibilidade com Save 1 a 5 e a regressão de golpe, perigo ambiental, vitória de guardião, saque único, pausa e recarga. A troca de mapa preserva o backup anterior. O custo síncrono restante fora dos gestos de combate continua em BL-051. [Evidência e comandos de reprodução](evidence/e5_bl052_resilience/README.md)

### BL-053 Encerrar a beta e congelar o conteúdo da entrega

Etapa: E5 | Prioridade: P1 | Estado: Concluído | Responsável: Coordenação e QA

Depende de: BL-048, BL-049, BL-050, BL-051, BL-052.

Entrega: versão candidata do projeto-fonte com escopo congelado, defeitos conhecidos classificados e evidência do percurso final.

Concluído quando: zero defeitos P0 e zero P1 que prejudiquem o escopo anunciado; pendências menores têm impacto e decisão registrados; regressões passam e o responsável por produto confirma que qualidade e identidade atingiram o padrão pretendido. Novas ideias voltam à fila, sem reabrir produção indefinidamente.

Concluído em 24/11/2026 com o aceite explícito de Sammy para `0.8.0-beta.1`. A versão tem escopo, fontes da publicação e regressões registrados. Dois percursos partiram de Nova história e chegaram ao Abismo após os 18 capítulos, com a seleção padrão das seis ferramentas. Passaram as verificações de controles, combate, saves e perfis. [Registro do aceite](evidence/e5_bl053_beta/README.md) · [Recibo dos percursos](evidence/e5_bl053_beta/campanha.txt)

## E6 Validação multiplataforma e entrega futura

### BL-054 Verificar Windows, Linux, Web e o pacote macOS

Etapa: E6 | Prioridade: P1 | Estado: Concluído | Responsável: Plataforma

Depende de: BL-053.

Entrega: exportar a candidata aprovada, testar Windows, Linux e Web e auditar o ZIP Universal 2 do macOS. Conferir saves, áudio, renderização, controles e desempenho nos alvos executados.

Concluído quando: Windows, Linux e Web têm versão identificável e sessão do pacote que inclua salvar, continuar, entrar e sair de dungeon. O ZIP macOS passa na verificação de arquitetura, metadados e dados. A sessão nativa do Mac é avaliada em BL-054.01.

Retestar seletores de resolução, redimensionamento, densidade de pixel, modo janela/tela cheia e ponteiro do BL-022.01 no desktop e na Web, em resoluções e proporções distintas.

Pré-requisito registrado na E5. A Godot sinalizou que o carregamento direto dos PNGs de alguns retratos, poses e apoios de moradores pode falhar no pacote. Conferir os carregadores de arte usados em jogo. Validar os recursos importados ou a inclusão explícita dos arquivos quando a leitura dos bytes originais for exigida. Abrir retratos, acompanhar moradores em movimento e executar um ciclo de ferramenta nas versões exportadas.

A exportação abre `scenes/release.tscn` e usa os recursos do inventário de produção. Os retratos e atlas dos moradores usam as texturas importadas. Os catálogos assinados de ferramentas e minérios conservam os PNGs originais no pacote. A inspeção em diretório vazio confirmou a versão, o título, os retratos, as assinaturas, a carga das ferramentas e a proteção do áudio da RC4. O PCK Web passou de 324.942.156 para 179.442.116 bytes. [Verificação do pacote](../tests/test_e6_release_boot.gd)

Windows 11, Ubuntu 24.04 no WSL2 e Chrome passaram pelos fluxos de salvar, reabrir, entrar na Aurora e voltar à superfície. Os testes observaram um retrato, a rotina de um morador e a picareta ativa nos três alvos. No Linux, a Godot 4.7.2 registra dois avisos internos ao fechar o seletor nativo de resolução. Uma cena mínima sem o código de Lunavale reproduziu o problema. A resolução foi aplicada e persistida em Xvfb e WSLg. [Desktop](evidence/e6_bl054_desktop/README.md) · [Web](evidence/e6_bl054_web/README.md)

A regressão com o PCK incorporado no executável da RC4 partiu de Nova história, concluiu os 18 capítulos e chegou ao piso 1 do Abismo. [Log da campanha no pacote](evidence/e6_distribuicao/campanha-rc4.txt)

Encerrado pela coordenação em 24/11/2026. O ZIP macOS Universal 2 passou na auditoria de arquitetura, metadados e dados. O teste nativo foi transferido para BL-054.01 por decisão de Sammy. [Auditoria do macOS](evidence/e6_distribuicao/README.md)

### BL-055 Verificar o APK emulado e preparar a exportação iOS

Etapa: E6 | Prioridade: P2 | Estado: Concluído | Responsável: Plataforma e UX

Depende de: BL-050, BL-051, BL-053.

Entrega: verificar no APK Android a interface por toque, orientação horizontal, recortes e retomada construídos na base. Auditar os dados exportados do iOS e registrar as dependências de compilação, assinatura e aparelhos.

Concluído quando: o APK permite abrir uma partida por toque, salvar e retomar após interrupção, respeitar recortes de tela e completar o percurso de ida e volta da Aurora no Android emulado. O pacote de dados iOS passa na auditoria, com dependências para gerar um aplicativo instalável registradas. Os aceites em aparelhos físicos são avaliados em BL-055.01 e BL-055.02.

O APK da RC4 foi instalado no Android API 35 emulado. O teste por toque abriu uma nova partida, moveu o personagem, respeitou o recorte lateral e retomou a mesma posição após interrupção e encerramento pelo sistema. Um progresso isolado completou a entrada no piso 1 da Aurora e o retorno pela escada norte. Também passaram a mineração de cobre, a persistência do drop e o retrato de Célia. A integração corrigiu a queda nativa no primeiro retorno de um loop PCM. A taxa de quadros medida usa o renderizador por software do emulador. [Validação móvel](evidence/e6_bl055_mobile/README.md) · [Teste do áudio](../tests/test_soundscape_loop.gd)

Encerrado pela coordenação em 24/11/2026. O PCK de auditoria iOS abriu a campanha no teste de pacote. Sammy transferiu a sessão em Android físico para BL-055.01 e a compilação, instalação e teste em iPhone para BL-055.02. Ambos os alvos continuam obrigatórios na primeira versão. [Alvos Apple](evidence/e6_distribuicao/README.md)

### BL-056 Consolidar pacote, documentação e manutenção

Etapa: E6 | Prioridade: P1 | Estado: Concluído | Responsável: Produção

Depende de: BL-053, BL-054, BL-055.

Entrega: documentação da versão, controles, créditos, autoria e licenças dos assets, migração, recuperação, requisitos, limitações e plano de atendimento a defeitos. Registrar a situação de cada alvo de BL-006 e os testes transferidos para a E7.

Concluído quando: os artefatos locais, o README, o formato do save e as evidências correspondem à mesma versão. Autoria, ferramentas, licenças e limitações estão registradas. O inventário identifica o que foi executado, o que foi auditado e o que segue para aceite na E7.

Encerrado pela coordenação em 24/11/2026 após BL-053, BL-054 e BL-055. A conferência ligou os recibos à `0.8.0-beta.1` RC4, verificou tamanho e SHA-256 dos 15 arquivos inventariados e confirmou os avisos da Godot nos seis diretórios. O guia registra o Save5 e os procedimentos de instalação, controles, recuperação, autoria e atendimento de defeitos. A E6 fecha com três cartões concluídos. Os testes nativos dependem deste pacote local e continuam no aceite da E7. [Guia de distribuição](26_distribuicao.md) · [Fechamento](evidence/e6_distribuicao/README.md) · [Inventário](evidence/e6_distribuicao/pacotes.json)

## E7 Revisão final e escopo condicionado

Em 24/11/2026, Sammy pediu para avançar no trabalho independente e concentrar os testes no final. A primeira frente encerrou BL-057, BL-058 e BL-059 com o escopo de expansão documentado. A coordenação preparou o registro da rodada final usando os perfis e roteiros existentes. Os dez cartões restantes aguardam sessões, parecer ou reteste a partir dos achados dessas sessões.

A ambientação, os limites visuais, as árvores, a fauna, o combate, as casas, a mobília, as revelações da história e o clima receberam cartões de implementação. A revisão de Sammy pode cobrir toda a campanha. Para cada trecho, registrar região ou interior, momento, elemento observado, efeito na experiência e resultado esperado. [Ficha de observação](evidence/e5_bl048_sessions/registro-modelo.md) · [Parecer da fatia](#bl-02204-registrar-o-aceite-artístico-da-fatia)

Em 24/11/2026, a coordenação integrou BL-060 a BL-068 no projeto-fonte. A regressão de Nova história aos 18 capítulos chegou ao Abismo. A rodada final usa a campanha atual do projeto e os novos pacotes identificados que vierem a receber aceite nativo. [Regressão da campanha e capturas](evidence/e7_mundo_vivo/README.md)

A comparação jogada até o dia 10 detalhou as intervenções de BL-073 a BL-079. O guia localiza os pontos do projeto, organiza a execução pelas dependências e descreve os percursos de aceite. Também reúne os casos de combate, comércio e ambientação para a rodada final. [Guia de implementação](evidence/e7_comparativo_stardew/guia-melhorias-lunavale.md)

### BL-060 Preencher as bordas visíveis do mapa

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: Engenharia e UX

Depende de: BL-013.01, BL-054.

Entrega: alinhar enquadramento e acabamento dos limites do cenário nas proporções horizontais suportadas. Preservar as chegadas e transições automáticas nas saídas.

Concluído quando: não há faixa vazia nos limites exteriores. O personagem e suas ações permanecem legíveis sob HUD e recortes. Interiores e galerias pequenas recebem enquadramento próprio. Testar redimensionamento e travessia das quatro bordas.

Integração conferida em 24/11/2026. A câmera evita enquadrar área além do mapa quando a ação cabe sob o HUD. A continuação do terreno usa a própria textura no limite. Passaram as verificações de recorte, quatro cantos e pesca, com capturas em 960 × 540 e 1320 × 540. [Evidência](evidence/e7_mundo_vivo/README.md)

Reaberto em 25/11/2026. Sammy ainda observou a borda ruim. A revisão deve reproduzir movimento e travessia nos quatro lados em janela real. Conferir onde o personagem cruza o limite na tela e remover a duplicação de trilha causada pelo espelhamento, preservando o alinhamento nas chegadas.

O reteste em 25/11/2026 fechou o cartão após 32 travessias em quatro formatos, 32 verificações de cantos e 16 percursos em interiores e minas, no jogo normal e na expansão. A câmera usa os limites físicos na caminhada, as placas ficam ao lado da passagem e o terreno prolonga os tiles da borda. [Antes, depois e medições](evidence/e7_viewport_edges/README.md)

Reteste de 26/11/2026. A câmera volta a enquadrar o herói ao entrar na Casa do Recomeço em 640 × 360 com 316 px úteis na vertical. O computador fica dentro da área de toque. Passaram também a matriz de câmera e os percursos de bordas e interiores. [Evidência da câmera compacta](evidence/e7_implementacao_comparativo/README.md#câmera-com-área-segura-compacta)

### BL-061 Dar identidade à natureza dos exteriores

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: Arte e level design

Depende de: BL-023, BL-060.

Entrega: enriquecer os sete exteriores com vegetação em grupos, transições do terreno e variações que identifiquem a região. Usar caminhos, margens e passagens como referência do arranjo.

Concluído quando: as sete regiões têm vegetação coerente com seus terrenos e as rotas e interações continuam legíveis. Conferir composição em escala de jogo e desempenho em deslocamento.

Integração conferida em 24/11/2026. Os sete exteriores receberam grupos e variações de vegetação próprios. A bancada conferiu densidade, margens e rotas sem acrescentar colisões. Os desenhos de cada região são reaproveitados ao carregar a área. [Evidência](evidence/e7_mundo_vivo/README.md)

Reaberto em 25/11/2026. Sammy viu árvores esparsas e estreitas, com aspecto de objetos soltos. A revisão organiza massas de copas sobrepostas, sub-bosque, manchas de sombra e clareiras conectadas. Conferir composição em caminhada no Bosque e em Verdelume, mais as transições para a fazenda, o lago e o brejo.

O reteste fechou o cartão após a caminhada até o Brejo e a conferência de rotas, raízes, sombra e presença das três silhuetas em jogo. O Bosque tem 67 árvores manejáveis e Verdelume tem 64. O desempenho foi medido nas duas áreas sob chuva. [Cinco vistas e resultados](evidence/e7_revisao_2511/README.md)

### BL-062 Cortar e plantar árvores na fazenda

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: Sistemas rurais e animação

Depende de: BL-007.03, BL-008, BL-016, BL-039.

Entrega: adquirir e usar machado, quebrar árvores em fases com queda e pedaços coletáveis e plantar sementes diretamente em solo limpo, sem arar. Fazer árvores crescerem com os dias e garantir que só a base do tronco bloqueie o movimento.

Concluído quando: o ciclo de plantio, maturação, corte, queda, quebra e coleta é jogável. Células bloqueadas recusam plantio e o save preserva progresso, danos, árvore derrubada e itens únicos após a retomada.

Encerrado tecnicamente em 24/11/2026. A ferraria vende o machado e Nilo e Flora vendem bolotas. O teste com entradas reais conferiu gesto em quatro vistas, dano no contato, queda, madeira no chão, plantio direto e crescimento no nono dia. Passaram Save5 anterior, checkpoint durante a queda e coleta única. [Capturas e validação](evidence/e7_woodland/README.md)

### BL-063 Animar fauna selvagem nos habitats

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Arte, animação e sistemas de mundo

Depende de: BL-061, BL-062.

Entrega: povoar exteriores com vários animais originais e movimentos próprios. Implementar reações legíveis à aproximação, incluindo fugas e esquilos que sobem nos troncos quando há árvore adequada.

Concluído quando: habitats, aproximação, fuga e retorno ao comportamento natural estão integrados. A fauna não fecha trilhas nem atrapalha os alvos de ferramenta. Observar os ciclos de animação e as reações em jogo.

Encerrado tecnicamente em 24/11/2026 após os refinamentos de terreno e árvores. A sonda confirmou que o esquilo sobe até a copa, a lebre foge pelo solo e o pato decola da água. Os três usam animações autorais e deixam as trilhas livres. [Fauna e validação](evidence/e7_woodland/README.md)

Reaberto em 25/11/2026. Sammy observou animais presentes com frequência excessiva e um esquilo que subiu fora do tronco. A revisão precisa de encontros raros por habitat e horário, com resultado estável ao reentrar e continuar. A subida deve ter contato visível ao chegar ao pé, aderir à casca, passar atrás da copa e reagir a uma árvore derrubada.

O reteste fechou o cartão com 224 dias amostrados. As oportunidades ocuparam de 1,27% a 2,22% do tempo jogável por região. Dias, clima e horários preservam o encontro ao reentrar, e o save guarda a fuga. As sequências gráficas pegaram o esquilo apoiando as patas em árvore nova e antiga, a ocultação pela copa e a fuga quando o tronco cai. [Sequências e rastros](evidence/e7_woodland/README.md#revisão-da-fauna-em-25112026)

### BL-064 Diversificar inimigos e aprofundar combate em tempo real

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: Combate e animação

Depende de: BL-034, BL-038, BL-049, BL-052.

Entrega: integrar novos inimigos originais que peçam maneiras diferentes de se posicionar, atacar e esquivar. Usar como referências a leitura de preparação e recuperação de jogos de ação, com ritmo e artes próprios de Lunavale.

Concluído quando: novos comportamentos, rastros de antecipação, janela de dano, reação, recuperação e recompensa funcionam em movimento. Os inimigos aparecem nos lugares previstos, podem ser derrotados por estratégias legíveis e preservam a compatibilidade de saves e pisos.

Encerrado tecnicamente em 24/11/2026. O Furaquartzo usa uma estocada direcionada que abre espaço nas laterais. A Mariposa de Esporos projeta um anel com o centro livre. As duas espécies receberam doze poses próprias. Passaram 223 verificações focadas, Save5, a expedição e os três guardiões da Aurora. A observação da experiência de combate do Abismo segue em BL-034.01. [Capturas e validação](evidence/e7_abyss_species/README.md)

### BL-065 Ajustar proporções externas das casas

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: Arte e level design

Depende de: BL-023, BL-024, BL-049.

Entrega: comparar fachadas e portas com o personagem, volume sugerido pelos interiores e espaço ao redor. Corrigir casas desproporcionais com arte coerente, soleira acessível e colisão na base.

Concluído quando: as fachadas residenciais revisadas têm portas e volumes convincentes na escala do personagem. Travessia pelas portas e movimento atrás das estruturas funcionam nos mapas existentes, com progresso anterior.

Encerrado tecnicamente em 24/11/2026. As casas de Amélia, Ema e Iara e Nara receberam fachadas autorais. As portas medem entre 55 e 65 unidades diante do herói de 47. As rotas gráficas passaram com entrada, saída e retomada. [Medidas, capturas e rotas](evidence/e7_bl065_066_casas/README.md)

### BL-066 Mobiliar interiores conforme seus moradores

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Arte e level design

Depende de: BL-024, BL-026, BL-065.

Entrega: organizar uso e circulação de cada cômodo. Posicionar mobília e detalhes de morador em grupos funcionais, com itens próprios em casas distintas.

Concluído quando: os interiores revisados têm função legível, objetos acessíveis e caminhos livres entre porta, moradores e estações. Verificar oclusão, colisão e rotinas nas plantas modificadas.

Encerrado tecnicamente em 24/11/2026 após BL-065. Seis casas receberam mobília própria, organizada por função. Passaram a auditoria de 29 interiores e 5.712 destinos, a retomada, a regressão de reforma e 562 verificações de geometria. O parecer artístico segue em BL-022.04. [Capturas e resultados](evidence/e7_bl065_066_casas/README.md)

### BL-067 Contextualizar revelações e interações pela história

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: Narrativa e engenharia

Depende de: BL-027, BL-028, BL-035, BL-036, BL-037.

Entrega: revisar altares, entradas e referências a personagens e sistemas que o jogador pode encontrar antes da apresentação. Mostrar pistas locais apropriadas e liberar nomes e ações pelos marcos corretos.

Concluído quando: o acesso prematuro apresenta pistas compreensíveis, progressão posterior libera a interação e saves antigos preservam o avanço. Validar estados antes da revelação, após apresentação e após restauração.

Integração conferida em 24/11/2026. Altares, arcos e portas consultam a apresentação de Clóvis. A entrada e o caderno do Abismo só citam o reencontro depois da restauração do Núcleo. Passaram os estados de descoberta, apresentação, restauração e os percursos das Folhas, das Águas e do Abismo. [Evidência](evidence/e7_mundo_vivo/README.md)

### BL-068 Animar chuva, neve e vento e seus efeitos no cenário

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Arte, áudio e engenharia

Depende de: BL-050, BL-051, BL-060, BL-061.

Entrega: produzir precipitação e rajadas em camadas. Fazer solo, telhados, vegetação e água reagirem de acordo com o clima, evitando precipitação em recintos fechados.

Concluído quando: chuva, neve e vento forte são distinguíveis em movimento, funcionam em proporções diferentes e respeitam redução de efeitos. Testar transições, áreas protegidas e compatibilidade com o calendário, cultivo e saves.

Integração conferida em 24/11/2026. Três climas têm animações, luz e efeitos no cenário. A chuva continua regando nos mesmos dias. A neve deriva do inverno e as rajadas têm balanço de copas e áudio exterior. Passaram o calendário, as camadas e as capturas com dois instantes por clima. [Evidência](evidence/e7_mundo_vivo/README.md)

Reaberto em 25/11/2026 para repetir os ensaios nos limites, copas e habitats alterados por BL-060 e BL-061.

O reteste passou com calendário, adaptação de efeitos, capturas em janela real e 49 provas de áudio. A luz e o vento continuam atuando sobre as novas árvores. [Clima nos exteriores revisados](evidence/e7_revisao_2511/README.md#retestes-dos-refinamentos)

### BL-069 Unificar a organização da Mochila

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: UX e engenharia

Depende de: BL-039, BL-050, BL-052.

Entrega: reunir itens, atalhos e equipamentos num único painel Mochila, com a estrutura visual de Organizar. Colocar detalhes e ações perto da seleção.

Concluído quando: mover e trocar itens continua possível com mouse, teclado, controle e toque. Os sete atalhos e a ordem persistem. A grade e as ações ficam acessíveis em janela pequena e no modo em paisagem.

Concluído em 25/11/2026. A Mochila abre em painel único com grade, sete atalhos, detalhes da seleção, equipamentos e habilidades. As provas passaram em janelas de 640 × 360, 960 × 540 e 1280 × 800 e no viewport compacto com área segura simulada. A ordem persiste no Save5. Os fluxos de baú, venda, coleta e uso de itens passaram os retestes. [Resultados e três capturas](evidence/e7_bl069_mochila/README.md)

### BL-070 Revalidar os refinamentos da E7 em conjunto

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: Coordenação e QA

Depende de: BL-060, BL-061, BL-062, BL-063, BL-064, BL-065, BL-066, BL-067, BL-068, BL-069.

Entrega: rever os nove pedidos e a Mochila na mesma versão-fonte. Combinar rotas reais, capturas, compatibilidade de save e desempenho. Registrar a cobertura de cada fronteira e o efeito das correções entre sistemas.

Concluído quando: campanha, ações rurais, habitats, bordas, casas, revelações, combate, clima e organização da Mochila passaram os retestes pertinentes. Os playtests finais de produto e os testes nativos seguem nos cartões específicos.

Concluído em 25/11/2026. Nova história percorreu 18 capítulos e entrou no Abismo. A rodada repetiu os ensaios focados de cada cartão, incluindo os ciclos de animais e de árvores, a travessia em janela, a auditoria de 29 interiores, os estados das revelações e o Save5 da Mochila. O ensaio de desempenho em sete áreas confirmou o movimento no Bosque e em Verdelume sob chuva. [Registro e capturas](evidence/e7_revisao_2511/README.md)

### BL-071 Preparar os perfis da rodada final

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: QA e engenharia

Depende de: BL-022, BL-048, BL-056, BL-070.

Entrega: oferecer perfis da revisão final para três sessões de campanha, vida livre, descoberta e fatia. Usar a cena inicial da distribuição com os sistemas atuais. Isolar progresso e preferências por sessão e reunir os registros técnicos e o roteiro de observação.

Concluído quando: os seis perfis abrem no título, começam Nova história e retomam por Continuar, com progresso e preferências próprios. O lançador recusa combinar modos e os perfis antigos podem ser usados separadamente. Testar descoberta e fatia com renderização em janela.

Concluído em 25/11/2026. O comando `-E7Playtest` passou nas 12 aberturas e retomadas dos seis perfis e em quatro execuções gráficas de descoberta e fatia. A abertura padrão da distribuição manteve o perfil de campanha. [Comandos, critérios e resultados](evidence/e7_rodada_final/README.md)

### BL-072 Melhorar a orientação na primeira colheita e nas minas

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: UX, narrativa e sistemas de mundo

Depende de: BL-022, BL-034, BL-071.

Entrega: mostrar a planta do piso atual da Aurora e do Abismo, com posição, escadaria para a superfície e o estado da descida. No Diário, orientar a primeira colheita com o estado do equipamento, dos nabos e da rega, preservando a leitura dos controles quando há um aviso.

Concluído quando: a planta segue os pontos físicos da dungeon carregada, mostra por que a descida está fechada e cabe na tela menor com toque. O Diário indica a ação em cada passo da colheita, inclusive quando faltam sementes. Repetir Aurora, retorno pela escadaria e expedição no Abismo na campanha atual. [Capturas e resultados](evidence/e7_bl072_orientacao/README.md)

Concluído em 25/11/2026. A legenda e a explicação do bloqueio ficaram visíveis a 640 × 360 lógicos com margens simuladas. Passaram o uso de toque, a primeira colheita com reposição, a caminhada com Rony e a expedição do Abismo. Na cena de distribuição, Nova história concluiu os cinco primeiros capítulos e preservou o retorno após recarregar no segundo piso. [Relatório](evidence/e7_bl072_orientacao/README.md)

### BL-073 Alinhar a indicação e o efeito do cultivo

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: UX e sistemas rurais

Depende de: BL-007.07, BL-016, BL-050, BL-072.

Entrega: alinhar a dica, a prévia e a célula atingida. Dar retorno legível para terra crua, arada e protegida, planta seca, regada e madura e clique fora do alcance. Indicar a célula direcional que receberá o efeito quando o ponteiro estiver fora do alcance.

Concluído quando: cada operação válida altera apenas a célula anunciada e cada recusa preserva solo, sementes e energia. O estado do nabo continua consultável depois do aviso de rega. Verificar teclado, controle, toque, apontamento por mouse e comando remapeado. [Reprodução](evidence/e7_comparativo_stardew/README.md#melhorias-priorizadas)

Integrado à distribuição em 26/11/2026. A dica, o contorno do quadrado e o contato da ferramenta usam a mesma célula. As recusas explicam o estado local e preservam os recursos. Passaram 35 verificações do cultivo, incluindo a troca entre métodos de entrada. Também passaram a regressão da primeira colheita, as regras de ferramenta, a matriz cardinal e o fluxo de toque. O fechamento libera o piloto BL-078. [Evidência e testes](evidence/e7_implementacao_comparativo/README.md)

### BL-074 Explicar a descida fechada antes da escada

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: UX e sistemas de dungeon

Depende de: BL-034, BL-072.

Entrega: fazer a indicação de aproximação, a planta e a travessia consultarem a mesma condição de descida. Manter a confirmação da escadaria que retorna à superfície.

Concluído quando: no piso 4 da Aurora, o motivo do bloqueio aparece antes do contato, a planta concorda e a trava funciona. Depois de derrotar o guardião, a indicação e a passagem atualizam. A escadaria de retorno volta a Pedra Clara após confirmar. [Reprodução](evidence/e7_comparativo_stardew/README.md#melhorias-priorizadas)

Integrado à distribuição em 26/11/2026. Proximidade, planta e travessia consultam o mesmo portal. Passaram 33 verificações de guardião, recarga, piso comum, porta do piso 8, confirmação de retorno e acesso ao Abismo. O ensaio manteve a descoberta espontânea como critério do BL-009.03. [Evidência e testes](evidence/e7_implementacao_comparativo/README.md)

### BL-075 Guiar a primeira interação na Casa do Recomeço

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: UX e narrativa

Depende de: BL-027, BL-071, BL-072.

Entrega: atualizar a pista do Diário quando o jogador entrar em casa e tornar a ação de se aproximar e ligar o computador legível no cenário. Avaliar luz e som para reforçar a descoberta da lembrança.

Concluído quando: Nova história leva da fazenda à lembrança com orientação coerente em cada ambiente, e a interação é descoberta com os comandos normais. Um clique fora do alcance no computador comunica o próximo passo. Repetir por teclado, mouse e toque. [Observação em jogo](evidence/e7_comparativo_stardew/README.md#lunavale)

Integrado à distribuição em 26/11/2026. A pista acompanha a saída, o interior e a lembrança. Botão direito e toque fora de alcance orientam a aproximação. A bancada verificou a abertura por teclado, mouse e toque, o cancelamento e a recarga da lembrança. A regressão da E2 cobre a oferta facultativa e a recompensa única de Célia. [Evidência e testes](evidence/e7_implementacao_comparativo/README.md)

### BL-076 Conter as fichas dos destinos no mapa do vale

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: UX e interface

Depende de: BL-050, BL-060, BL-072.

Entrega: conter as descrições regionais no próprio painel do mapa do vale e reservar espaço para os controles. Manter os destinos focáveis e a carta legível em janela pequena.

Concluído quando: selecionar Lunavale, Fazenda e as demais regiões com descrições extensas mantém Verdelume, Bosque e Brejo acessíveis e o rodapé inteiro dentro da moldura em 960 × 540 e 640 × 360 lógicos, incluindo margens simuladas e texto ampliado. Teclado, controle e toque alcançam os destinos e o botão de voltar. [Observação em jogo](evidence/e7_comparativo_stardew/README.md#lunavale)

Integrado à distribuição em 26/11/2026. A ficha tem rolagem, com os oito destinos, a viagem disponível e o rodapé acessíveis. A bancada passou pelas configurações de janela, área segura, texto ampliado, teclado, controle e toque simulado. O Xvfb privado confirmou a composição em janela normal e compacta. [Evidência e testes](evidence/e7_bl076_vale_atlas/README.md)

### BL-077 Tratar a margem e a passarela do Remanso

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Arte e level design

Depende de: BL-060, BL-061, BL-068.

Entrega: pilotar um tratamento autoral no encontro de trilha, margem e passarela do Remanso. Usar a transição entre terra seca e úmida, a vegetação baixa e a junção das tábuas para dar continuidade ao cenário. A proposta surgiu da leitura de capturas e material oficial.

Concluído quando: o trecho tem um antes e depois em movimento, com borda d'água, acesso e continuidade de piso legíveis nos dois sentidos. Conferir as mesmas passagens e colisões em tempo claro e com os efeitos de clima ativos. [Análise das imagens](evidence/e7_comparativo_stardew/rodada-10-dias.md#ambientação--observações-documentais)

Piloto integrado em 26/11/2026. A transição de terra seca para a margem do Remanso tem barro e musgo junto à água, soleira de madeira e apoios legíveis no píer. A distribuição passou a ida e a volta, borda sólida, recusa de arremesso distante e fisgada em tempo seco e com chuva. O vídeo compara as mesmas caminhadas antes e depois. [Comparativo e testes](evidence/e7_bl077_remanso/README.md)

### BL-078 Ligar a casa à caixa de vendas e à terra livre

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Arte e level design

Depende de: BL-060, BL-061, BL-068, BL-073.

Entrega: pilotar a composição do trecho entre a Casa do Recomeço, a caixa de vendas e a primeira faixa de terra cultivável. Usar a largura da trilha, suas margens e os agrupamentos de vegetação para distinguir circulação, serviço e área de plantio. Preservar a soleira, o pomar e as permissões da grade atual.

Concluído quando: o percurso aparece em movimento antes e depois, em tempo seco e com clima ativo. A faixa de passagem e os pontos de serviço dão para reconhecer pela cena e a arte não sugere que a terra cultivável termina no canteiro demarcado. Conferir a rota e a coerência com as células validadas em BL-073. [Primeira saída jogada e comparação](evidence/e7_comparativo_stardew/rodada-10-dias.md#aplicações-do-primeiro-dia-em-lunavale)

Piloto integrado em 26/11/2026. Soleira, trilha e caixa de vendas receberam uma composição contínua. O chão da campanha mostra os sulcos onde se cultiva, incluindo a terra livre fora do antigo retângulo. Os trajetos com sol e chuva passaram em 33 verificações no projeto de distribuição e os ensaios de terreno e cultivo aberto continuaram válidos. [Comparativo e testes](evidence/e7_bl078_fazenda/README.md)

### BL-079 Dar relevo e luz à chegada da Aurora

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Arte e level design

Depende de: BL-019.03, BL-033, BL-064, BL-072.

Entrega: pilotar um trecho do primeiro piso que reúna parede, escada de retorno, terreno e uma pedra minerável. Dar espessura à parede, integrar um ponto de luz à escada e manter minério e oponente legíveis junto à borda, com materiais próprios da Aurora.

Concluído quando: capturas antes e depois e um percurso em movimento deixam distinguíveis a parede sólida, a escada de retorno e o minério. Testar chegada, golpe na pedra, aproximação de um inimigo e retorno pela escada em janela pequena. Conferir colisão, contraste e a confirmação de saída. [Comparação dos primeiros pisos](evidence/e7_comparativo_stardew/rodada-10-dias.md#relevo-e-orientação-na-mina)

Piloto integrado em 26/11/2026. A primeira sala da Aurora ganhou parede facetada, soleira e luminária de cobre junto à escadaria norte. A prova em 640 × 360 comparou o mesmo percurso e planta, entrada pelos trilhos, recarga, desgaste e quebra do veio 1 × 1, coleta, combate e retorno com confirmação. [Comparativo e testes](evidence/e7_bl079_aurora01/README.md)

### BL-080 Liberar os atalhos e a leitura do HUD na tela compacta

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: Interface e QA

Depende de: BL-060, BL-075, BL-076.

Entrega: reservar espaço para comandos de toque, barras de estado e sete atalhos na área útil. Uma mensagem de interação precisa continuar legível mesmo com o personagem ao centro. [Reprodução no computador da fazenda](evidence/e7_implementacao_comparativo/computador-touch-640.png)

Concluído quando: em 640 × 360 com recortes laterais, todos os atalhos ficam selecionáveis, a mensagem pode ser lida e os botões de navegação ficam livres. Conferir também janela larga, mudança de dispositivo, pescaria e recuperação de foco.

A abertura da campanha passou na área segura de 560 × 316 em Godot headless e X11. A medição usa os retângulos reais dos controles. O aviso com duas linhas mantém contraste e fica acima dos sete slots. [Antes, depois e regressões](evidence/e7_hud_compacto/README.md)

### BL-081 Comprar e vender no mesmo balcão

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: Economia e interface

Depende de: BL-069, BL-071.

Entrega: informar lote, preço, capacidade e saldo no armazém de Nilo. Voltar de uma venda deve retornar ao balcão e recuperar a seleção. [Percurso de compra e venda](evidence/e7_comparativo_stardew/guia-melhorias-lunavale.md#comércio-e-mochila)

Concluído quando: duas compras e uma venda percorrem 140 → 92 → 44 → 52 ouros. Cancelar preserva dinheiro e itens. Retornar à oferta de 48 reflete a nova capacidade de compra. A caixa da fazenda mantém sua saída própria.

Percurso concluído em release. A revisão e o recibo ficam no painel do balcão. A mochila conserva sua função na venda, o foco volta ao atendente e cancelar preserva a transação. [Percurso, imagens e medições](evidence/e7_balcao_nilo/README.md)

### BL-082 Conferir contato e recuperação da espada junto às paredes

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: Combate e QA

Depende de: BL-064, BL-079.

Entrega: comparar a área visível da meia-lua com a área que pode causar dano. Medir golpes consecutivos em piso aberto, recuo contra parede, golpe livre e retomada após recuperação. [Casos do comparativo](evidence/e7_comparativo_stardew/guia-melhorias-lunavale.md#combate-em-tempo-real)

Concluído quando: a parede impede o golpe visual e o dano do outro lado. Acompanhar um alvo e repetir o ataque após a recuperação funciona pelo controle normal. Registrar direção, contato, resultado e recompensa.

A parede recorta a parte oculta do arco. No lodo da primeira sala, dois contatos reduziram os pontos de vida de 17 para 3 e depois para 0. O ensaio isolou alcance, intervalo de recuperação, recuo em espaço livre e recuo bloqueado. [Comparativo em movimento, medições e quadro do contato](evidence/e7_duelo_aurora/README.md)

### BL-083 Comparar vinte dias jogados em cada vale e retestar as lacunas

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: Coordenação, design e QA

Depende de: BL-080, BL-081, BL-082.

Entrega: após integrar as correções, iniciar partidas novas e registrar vinte dias ativos consecutivos em cada título. Cada dia precisa de escolhas, ações com resultado e evidência vinculada ao save. Conferir cultivo, exploração, moradores, comércio, menus, combate, mineração, pesca, apresentação e identidade própria.

A primeira campanha de Lunavale chegou pela cama à manhã do dia 21. O pacote contém os vinte saves, vinte recibos e 82 capturas. A praça, o lago, a conversa e a legenda da carta motivaram correções e uma nova passagem pela versão integrada. [Partida e escolhas de cada dia](evidence/e7_comparativo_20_dias/lunavale/diario.md) · [Perguntas da rodada e condições de comparação](evidence/e7_comparativo_20_dias/README.md)

Concluído quando: há vinte registros por jogo e a passagem à manhã do dia 21. Cada sistema tem uma comparação fundamentada em percursos equivalentes, uma decisão de design e evidência. Lacunas descobertas recebem responsável, correção e reteste. Observações humanas e de hardware conservam seus cartões de aceite.

Concluído. Na Fazenda Rosa, a manhã 21 da primeira primavera guardou 458 ouros após 1.282 sequências nas vinte jornadas e uma conferência adicional na manhã 21. Na versão integrada de Lunavale, a manhã 21 do verão guardou 562 ouros e 14 capítulos. Os vinte saves, seus vinte recibos e 101 capturas foram verificados. A campanha completa de dezoito capítulos passou em uma regressão separada. [Comparação por sistema](evidence/e7_comparativo_20_dias/comparacao.md) · [Pacote de Stardew Valley](evidence/e7_comparativo_20_dias/stardew/recibos-nativos.zip) · [Pacote de Lunavale](evidence/e7_comparativo_20_dias/lunavale/partida-validada.zip)

### BL-084 Diferenciar os interiores de Amélia e Ema

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Arte de ambientes e QA

Depende de: BL-066, BL-071.

Entrega: rever a composição repetida de cama a oeste, mesa alta a leste e tapete sobre o mesmo eixo. Desenhar a circulação a partir da atividade de cada moradora. Comparar também a sala e os dois quartos de Iara e Nara.

Concluído quando: as visitas às três casas mostram o uso de cada espaço em escala normal. Conferir porta, retorno, posição de trabalho e repouso, colisão por base e iluminação de dia e à noite. Registrar as visitas antes e depois.

Amélia trabalha entre fólios e cadeira de encadernação ao norte, com a cama a sudeste. Ema tem bancada de costura a oeste e lavatório perto da entrada. As irmãs conservam quartos próprios e a sala comum. Nas três casas, as janelas e as luminárias acompanham a hora enquanto a pessoa permanece no interior. [Seis pares de capturas e regressão de circulação](evidence/e7_casas_habitadas/README.md)

### BL-085 Integrar raízes e trilhas na clareira da figueira

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Arte de ambientes e QA

Depende de: BL-061, BL-070.

Entrega: corrigir os degraus longos e a distribuição uniforme de textura ao redor da bifurcação. Integrar a borda dos corredores ao chão da clareira, com raízes e vegetação em grupos reconhecíveis.

Concluído quando: a figueira continua identificável nas duas aproximações, o acabamento acompanha a estação, os caminhos mantêm largura e passagem e a cena passa no orçamento de execução. [Antes da revisão](evidence/e7_revisao_2511/bosque-figueira.png)

Quatro recortes sazonais preparados antes de abrir o jogo conservam a imagem da composição. A caminhada passou com p95 de 4,71 ms na primavera e 5,38 ms na neve na bancada headless. A tela privada registra os dois sentidos da trilha. [Arte, circulação e medições de entrada](evidence/e7_clareira_figueira/README.md)

### BL-086 Dar continuidade ao solo cultivado

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Cultivo e arte de terreno

Depende de: BL-073, BL-078.

Entrega: tratar a terra arada que na colheita do terceiro dia aparecia como três placas quadradas com linhas idênticas. Unir visualmente células adjacentes, recortar a borda externa e diferenciar terra seca, úmida e adubada em escala normal.

Concluído quando: conferir célula isolada, faixa e junção em L. O efeito visual de uma rega respeita o quadro atingido, a raiz continua no centro, os estados persistem e a colheita continua disponível. Registrar comparação em partida.

A segunda safra cresceu nas células do L e o jogador colheu os nabos para a oferenda. A umidade acompanha a ação, a chuva e o aspersor da campanha. A fala inicial de Célia permite escolher onde plantar. [Resultado em escala de jogo](evidence/e7_solo_cultivado/README.md)

### BL-087 Reconhecer e acompanhar as cestas da Feira do Retorno

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Arte e eventos da vila

Depende de: BL-031, BL-071.

Entrega: diferenciar os três produtos da feira por forma e tecido na escala da praça. Mostrar a cesta na mesa, junto ao personagem durante o transporte e na exposição depois da entrega.

Concluído quando: o dia 7 apresenta nabos, cenouras e morangos reconhecíveis. A cesta deixa a mesa quando é recolhida, acompanha o jogador e fica exposta no lugar correto. Concluir, errar o destino, recarregar e retornar depois do horário mantêm as regras de recompensa da feira.

Verificado na manhã arquivada do dia 7 e na regressão de evento. O aviso confirmou quatro sementes, e as capturas mostram o tecido livre durante o transporte e a banca completa após a entrega. [Antes, transporte e exposição](evidence/e7_feira_colheitas/README.md)

### BL-088 Dar relevo ao cais e à beira do Lago Sereno

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Arte de ambientes e QA

Depende de: BL-077, BL-085.

Entrega: tratar o trecho da primeira pescaria do oitavo dia. Variar tábuas, juntas e apoios no cais e integrar a beira úmida com as mudanças de profundidade da margem. Manter legível a boia sob chuva.

Concluído quando: comparar a mesma aproximação em tempo seco e chuva, com desembarque, retorno e arremesso que leva a uma captura. Confirmar chão e água nas duas bordas e comparar custo de preparação antes e depois.

Concluído com a mesma câmera sob céu limpo e chuva, 19 verificações gráficas em cada versão e conferência da fisgada. O primeiro preparo do lago ganhou 9,5 ms na amostra e a gravação mediana do desenho passou de 0,27 para 0,41 ms. [Oito capturas, percurso e medição de CPU](evidence/e7_cais_lago/README.md)

### BL-089 Conversar com os moradores sem perder a cena de vista

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Interface, narrativa e QA

Depende de: BL-025, BL-075, BL-080.

Entrega: na oferta de Célia do primeiro dia, corrigir a leitura do retrato e o corte da última escolha. Ajustar a janela de conversa para deixar visíveis o morador, suas falas e a opção principal. Preservar os assuntos voluntários e o acesso às demais respostas.

Concluído quando: repetir a oferta de Célia e a conversa com outro morador em janela normal e compacta, com teclado, controle, toque e texto ampliado. Verificar foco, retorno, retrato, frase longa, recusa e aceite dos pedidos.

A oferta, recusa e aceite de Célia e a conversa de Bento passaram com teclado, controle e toque. Na janela de 960 × 540 o painel passou de 348 a 278 pixels de altura e o retrato ganhou o enquadramento em busto. Na janela compacta, ações de resposta e despedida permaneceram acessíveis enquanto os assuntos rolavam. [Comparação e testes gráficos](evidence/e7_conversa_no_vale/README.md)

### BL-090 Orientar pelo cenário na praça

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Direção de ambientes e QA

Depende de: BL-061, BL-076, BL-087.

Entrega: no centro da Feira do Retorno é possível ler simultaneamente indicações para a Fazenda, Arquivo, Cozinha, Bosque e Lago. A sinalização ocupa o espaço das pessoas e das bancas. Fazer as quatro saídas reconhecíveis pelas placas e pelo terreno, apresentar o detalhe de direção perto de quem vai usá-lo e manter as pistas da Aurora e os endereços no mapa.

Concluído quando: percorrer a praça do centro às quatro saídas e retornar em sessão privada. Comparar centro, bifurcação e soleiras em horário claro e escuro, verificar que o destino fica legível antes da escolha, sem atravessar a recompensa ou ocultar moradores, e conferir a abertura e o retorno do mapa.

As quatro estradas têm placas físicas e marcas no piso. Os nomes de estabelecimento aparecem na aproximação e a placa norte conserva a linha da Mina da Aurora. Passaram 72 verificações gráficas, com 22 capturas e dois percursos filmados, além de 50 verificações headless. [Centro, soleiras e quatro caminhos](evidence/e7_placas_da_praca/README.md)

### BL-091 Preservar a leitura dos comandos no mapa do vale

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Interface e QA

Depende de: BL-076, BL-080.

Entrega: o aviso do novo dia sobrepunha o rodapé da carta logo após abri-la. Suspender sua exibição durante a consulta, mantendo a legenda do teclado, controle ou toque.

Concluído quando: abrir a carta com o aviso visível, selecionar e rolar os destinos, voltar e conferir o comportamento em janela normal, compacta, texto ampliado e toque. A regressão passou em 16 configurações de layout. A revisita da manhã 20 repetiu a abertura em seis regiões e salvou a manhã 21. [Antes](evidence/e7_comparativo_20_dias/lunavale/dia-20-01-lake_na_carta.png) · [Mesmo local depois](evidence/e7_comparativo_20_dias/lunavale/dia-20-legenda-livre.png) · [Teste da carta](../tests/test_e7_vale_atlas.gd)

### BL-092 Dar continuidade ao prado e às cercas da fazenda

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Arte de terrenos e QA

Depende de: BL-062, BL-078, BL-086.

Entrega: corrigir a repetição diagonal da relva e os intervalos visuais entre trechos da cerca vistos na revisita do dia 9. Compor o terreno por áreas e densidades e unir as travessas aos postes com contato no pé. Preservar solo livre, clareira de derrubada, caminhos e soleiras.

Concluído quando: verificar a câmera da derrubada e o acesso à casa em tempo seco, vento e chuva. Percorrer as duas pontas da cerca, cultivar na terra livre e conferir preparação da região e custo da mudança. [Situação que originou o cartão](evidence/e7_comparativo_20_dias/lunavale/dia-09-02-copa_em_queda.png)

Concluído após revisar os sete pares de capturas e retirar a pintura pesada da entrada na fazenda. A mediana da primeira montagem passou de 70,8 ms na arte anterior para 59,5 ms na distribuição revisada, com quatro estações em 429 kB. A queda, cultivo, pátio e 80 verificações de bordas e interiores passaram. [Antes, depois e equivalência do terreno](evidence/e7_prado_fazenda/README.md)

### BL-093 Reconhecer o peixe na retirada e no caderno

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Arte, pesca e QA

Depende de: BL-042, BL-088.

Entrega: no retorno do Lago, o peixe era apresentado por nome enquanto a mochila recebia o item de pesca. Dar identidade visual às oito espécies de Lago e Brejo na retirada e no caderno de descobertas. Respeitar o recolhimento no afundamento e a recompensa já armazenada.

Concluído quando: verificar silhuetas em escala de jogo e em fundo claro e escuro. A captura mostra o peixe correto e o caderno o reconhece em visitas posteriores. Falha, cancelamento e troca de mapa encerram a apresentação no momento apropriado. Manter quantidade, reserva quando a mochila está cheia e raridade. Conferir uma fisgada jogada e a consulta ao caderno com a cena de distribuição.

Concluído. A revisita ao dia 18 mostrou a retirada do lambari, o crédito de dois peixes e a consulta às figuras do lambari e da carpa antes da volta para casa. A regressão do cais passou em 30 verificações e as transações de recompensa conservaram limite e persistência. [Oito espécies, retirada e caderno](evidence/e7_peixes_do_vale/README.md)

### BL-094 Ler a coleta de pilhas vizinhas na Aurora

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Combate, interface e QA

Depende de: BL-082, BL-079.

Entrega: recolher na mesma atualização as pilhas deixadas por um veio e por um inimigo podia substituir o primeiro aviso pelo segundo. Mostrar num aviso legível o que de fato entrou na mochila naquele movimento. Conservar os recibos, limites de capacidade e o que ainda estiver no chão.

Concluído quando: recolher duas pilhas próximas e conferir o texto, a soma na mochila e os recibos de origem. Repetir com espaço parcial, afastamento, nova aproximação e recarga. Uma pilha pendente deve poder ser recuperada exatamente uma vez.

Concluído. Duas pilhas da Aurora deram dois cobres e cinco ouros. Quando coube apenas um cobre, o outro ficou no piso após salvar, voltar e liberar espaço. O recibo agrupa as origens e ocupa um canto livre para que seja possível ver a personagem, inclusive em 640 × 360. [Durante a coleta](evidence/e7_comparativo_20_dias/lunavale/aurora-coleta-confirmada.png) · [Antes em tela compacta](evidence/e7_comparativo_20_dias/lunavale/aurora-coleta-antes-do-reposicionamento.png) · [Depois, com quantidade restante](evidence/e7_comparativo_20_dias/lunavale/aurora-coleta-parcial-compacta.png)

### BL-095 Dar contexto às conversas e ao atendimento no intervalo

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Narrativa, comércio e interface

Depende de: BL-025, BL-081, BL-089.

Entrega: na sessão de vida livre, Iara mudou de lugar com a chuva mas repetiu a saudação da margem dentro da banca, um assunto aparecia cortado, e Nilo oferecia comércio na praça na pausa do balcão. Escrever reações adequadas ao lugar e ao turno, ajustar o enquadramento dos assuntos e distinguir a disponibilidade do balcão das conversas com Nilo.

Concluído quando: falar com Iara nos dois lugares e com Nilo na pausa e na loja. Conferir a origem voluntária das missões, o que pode ser comprado e quando voltar, além de assuntos, foco e despedida em 960 × 540 e 640 × 360. [Duas manhãs e uma noite de vida livre](evidence/e7_comparativo_20_dias/lunavale/vida-livre/README.md)

Concluído. A reprise encontrou Iara na margem, na pausa e na banca durante a chuva. A consulta ao catálogo na praça preservou 501 ouros. No balcão, quatro sementes custaram 48 ouros e a manhã seguinte conservou o lote e o saldo de 453. Os assuntos e a despedida ficaram acessíveis nas duas resoluções. [Reprise nos dias 11 e 12, fotografias e recibo](evidence/e7_encontros_e_turnos/README.md)

### BL-096 Ler as indicações do lago enquanto se caminha

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Direção de ambientes, navegação e QA

Depende de: BL-088, BL-090.

Entrega: ao encontrar Iara na margem, o objetivo na tela se mistura aos nomes desenhados sobre o terreno. Aplicar ao Lago a leitura contextual de placas diante de decisões de rota. Preservar os destinos do píer, banca e santuário e verificar se o mesmo conflito afeta os desenhistas compartilhados.

Concluído quando: caminhar do acesso à margem e à banca, consultar o mapa, ler os três destinos e conferir texto e desenho com o HUD e o objetivo visíveis. Revisitar outra área que use a sinalização compartilhada, verificar a pista para a mina e repetir sob chuva e em tela compacta. [Observação da margem e da banca](evidence/e7_comparativo_20_dias/lunavale/vida-livre/README.md)

Concluído. As placas têm poste físico e um pictograma visível à distância. Ao se aproximar, o nome do destino aparece ao lado da personagem sem cruzar a silhueta. A reaplicação alcançou Lago Sereno, Brejo Manso, Bosque, Fazenda, Verdelume, praça e Pedra Clara. O circuito em janela privada passou nas 44 verificações e registrou 15 enquadramentos, incluindo o convés do Remanso ao anoitecer e a orientação para a Aurora. [Percurso, antes e depois](evidence/e7_placas_lago/README.md)

### BL-097 Conservar a copa visível ao passar pelo canto vazio de uma árvore

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Renderização de personagens, ambientes e QA

Depende de: BL-092, BL-085.

Entrega: o caminho pela clareira da fazenda fez duas árvores desaparecerem parcialmente ao mesmo tempo. Nos quadros 427 a 429 a copa da direita ficava transparente apesar de nenhum pixel da árvore cruzar o retângulo corporal. Usar a folhagem visível para decidir qual copa precisa revelar a personagem. Preservar os pés, a colisão e as passagens debaixo das construções.

Concluído quando: repetir o caminho da imagem original e verificar separadamente a copa sobre o corpo e a vizinha. Conferir transparência e recuperação em movimento, vento, corte e replantio, além do custo de passar por um grupo de árvores. [Clareira antes da correção](evidence/e7_prado_fazenda/depois/seco-oeste.png)

Concluído. No mesmo passo, a árvore a oeste atenuou 839 pixels sobre o corpo e a árvore a leste permaneceu opaca com zero pixels sobre ele. Os nove casos incluíram vento, recuperação, queda e amadurecimento da muda. [Pares de imagens, percurso e custo por atualização](evidence/e7_copas_visiveis/README.md)

### BL-098 Explicar o retorno e o custo de um resgate na mina

Etapa: E7 | Prioridade: P2 | Estado: Concluído | Responsável: Combate, narrativa e QA

Depende de: BL-079, BL-082.

Entrega: na comparação, o resgate da Aurora levou a personagem ao quintal após treze golpes de um lodo. O aviso falava em casa e em uma pequena despesa. Informar o destino real, o custo debitado e o que aconteceu aos itens. Contemplar o retorno de alguém sem ouro.

Concluído quando: sofrer os golpes no jogo, chegar à fazenda e conferir o texto contra a diferença real do saldo. Reabrir a mochila, voltar à mina e verificar que o capítulo, a posição dos itens e a possibilidade de seguir jogando foram preservados. Conferir a leitura em tela compacta.

Concluído. No quinto capítulo, 13 pancadas de um lodo provocaram o resgate. O painel mostrou 32 ouros, o saldo passou de 326 a 294 e a personagem voltou a pé ao primeiro piso. Com saldo zero, a mensagem informou a gratuidade. Atalhos, itens e capítulo persistiram em ambos os casos. [Comparação na mesma manhã e retorno à Aurora](evidence/e7_resgate_aurora/README.md)

### BL-099 Abrir a campanha atual pelo comando habitual do projeto

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: Integração e QA

Depende de: BL-056.

Entrega: executar `tools/play.ps1` sem argumentos abre a cena de distribuição que recebeu as melhorias. O progresso da campanha usa seu diretório próprio. A prévia e a versão histórica da E1 continuam acessíveis com os parâmetros descritos no README.

Concluído quando: invocar o inicializador pelo PowerShell e confirmar o título da campanha e a cena histórica em perfis temporários. Verificar a seleção da cena e dos argumentos dos pedidos explícitos de editor, prévia, descoberta e perfil final. A campanha de vinte dias usa a mesma cena de distribuição. [Verificação dos seis modos de abertura](evidence/e7_comparativo_20_dias/lunavale/inicializacao.json)

### BL-100 Preservar a escolha ao passar da conversa para uma oferta

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: Interface, narrativa e QA

Depende de: BL-083, BL-089.

Na praça, um clique duplo em **Responder** abria e aceitava o pedido dos três nabos. Na tela compacta, o toque duplo também entregava o kit. No Brejo Manso, o abrigo de Lume mandava enfrentar um guardião já vencido e continuava anunciando a espera do animal após o acolhimento.

Concluído quando: abrir a oferta com teclado, controle, mouse ou toque conserva a decisão do jogador. Dispensar e voltar deve permitir aceitar uma vez e receber o kit. No brejo, conferir a porta antes da investigação, durante a missão da Aurora, com materiais insuficientes e após o reparo. Adiar conserva os recursos, acolher consome seis madeiras e um peixe e a recarga conserva o selo e o acesso à casa. Repetir os vinte dias da distribuição e conferir a manhã 21. [Oferta na praça](evidence/e7_conversa_no_vale/README.md) · [Casa das Marés](evidence/e7_escolha_abrigo/README.md)

Concluído em 27/11/2026. Clique duplo e toque duplo deixam o pedido de Célia aberto com zero sementes. Um novo aceite concede o regador e oito sementes. As visitas ao abrigo nos dias 2, 6 e 8 mostraram a pista e o custo correspondentes ao progresso. O reparo e a recarga passaram nas duas resoluções. A reprise completa chegou à manhã 21 com vinte saves idênticos aos da partida de referência de Lunavale. [Reprise e validação](evidence/e7_comparativo_20_dias/lunavale/reprise-das-escolhas.zip)

### BL-101 Diversificar os encontros da Mina da Aurora

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: Combate, arte e QA

Depende de: BL-038, BL-082.

Integrar três criaturas aos pisos regulares da campanha. O Escavador de Veios anuncia a aproximação no chão, o Cospe-estilhaços dispara fragmentos que a rocha pode deter e a Sentinela de Ardósia protege a frente e expõe o flanco. Cada criatura precisa de silhueta, antecipação, ataque, reação a dano, recuperação e derrota legíveis em movimento.

Concluído quando: enfrentar os três na campanha, demonstrar o contra-ataque e o dano de cada um, conferir cobertura, esquiva, proteção frontal e recompensas após recarga. Os inimigos preexistentes, as arenas narrativas e os encontros próprios do Abismo continuam acessíveis.

Concluído. Os encontros estreiam nos pisos 2, 5 e 9 em 128 sementes. Passaram 295 verificações de combate, incluindo acerto e esquiva nas três taxas de atualização, cobertura mineral, proteção frontal, recuperação e recarga. A captura na cena de distribuição mostra a direção e o movimento dos três ataques. A campanha atravessou os 18 capítulos e chegou ao Abismo. [Combate e saves](evidence/e7_aurora_variedade/README.md) · [Animações em jogo](evidence/e7_aurora_elenco/README.md)

### BL-102 Ampliar a pescaria para dezesseis espécies e abrir o poço subterrâneo

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: Mundo, pesca, arte e QA

Depende de: BL-101, BL-093.

Acrescentar duas espécies ao Lago Sereno, duas ao Brejo Manso e quatro a um poço de pesca acessível na Mina da Aurora. Dar motivos para revisitar as margens em outras condições, incluir uma pista de Iara e ilustrar as oito descobertas no caderno e na retirada da água.

Concluído quando: o jogador alcança o poço, lança da margem, recolhe as espécies nas condições indicadas e volta aos caminhos da campanha. Validar as dezesseis espécies, a proteção contra crédito duplicado, a recarga, o caderno e as capturas de superfície já existentes.

O percurso de teste retomou um save anterior à expansão na fazenda, desceu ao piso 3 pelas escadas e encontrou um cascudo-de-mica na primeira fisgada bem-sucedida. A bateria de 192 verificações cobriu 16 espécies em 17 capturas, confirmou o caderno e a mochila em duas recargas e verificou os outros 11 pisos da Aurora e os 24 do Abismo. Junto à escada, a dica acompanha a ferramenta selecionada e dá prioridade à fisgada quando a boia afunda. Após a primeira captura natural, usou sementes de sorteio reproduzíveis e ajustou o calendário para conferir cada espécie pela vara. [Percurso e resultados por espécie](evidence/e7_poco_aurora/pescaria.md) · [Prancha ilustrada](evidence/e7_peixes_do_vale/colecao-16.png)

O terceiro piso ofereceu uma margem alcançável nos 184 mapas testados, incluindo terrenos com rochas de vários tamanhos. O mapa local distingue a água da escada. [Margem, mapa e geração](evidence/e7_poco_aurora/README.md)

### BL-103 Conferir a execução das ferramentas com uma partida de referência

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: Jogabilidade, mundo e QA

Depende de: BL-049, BL-073, BL-101, BL-102.

Jogar Stardew Valley em sessão privada e registrar o comando, a direção, a célula ou o arco atingido, a recuperação e o resultado observado. Em seguida, reproduzir os gestos na campanha de distribuição de Lunavale, identificar divergências entre a indicação e o efeito e corrigir problemas de física ou execução. Incluir solo, madeira, mineração, combate, pesca e a rede própria de Lunavale. Separar constatações visíveis, medidas de teste e decisões de design.

Concluído quando: a referência e os testes nos dois jogos têm evidências verificáveis, as correções passaram pela mesma entrada que revelou o problema e a comparação identifica o que ficou fora da amostra.

Concluído em 27/11/2026. A rodada privada exercitou sete ferramentas básicas em Stardew Valley. A reprodução em Lunavale identificou e corrigiu divergências entre o quadrado indicado e o contato do machado e da picareta, a perda das repetições mantidas, o giro após cliques recusados e a procura de água atrás da personagem. A picareta agora desfaz terra preparada vazia. O ensaio de mineração passou a 30/60/144 Hz e com quatro tipos de entrada. O percurso dos 18 capítulos e a pescaria nos três habitats também passaram. [Referência, comparação por ferramenta e regressões](evidence/e7_ferramentas_comparadas/README.md)

### BL-104 Ambientar o título e encenar o retorno a Lunavale

Etapa: E7 | Prioridade: P1 | Estado: Concluído | Responsável: Direção de arte, narrativa, interface e QA

Depende de: BL-028, BL-050, BL-099.

Criar uma paisagem animada para o título e um prólogo 2D legendado que leve a criança diante do computador herdado até a volta do programador à casa da família. O jogador deve poder assistir, pausar, pular e rever o filme, continuar um save pelo título e chegar ao primeiro objetivo da campanha. Conferir proporções de tela, opções de movimento e texto, entradas e persistência na distribuição.

Primeira integração em 30/11/2026. O título apresenta o vale ao amanhecer. O prólogo acompanha a infância, a carreira e o retorno em oito planos legendados, com música e ambientação próprias. A validação gráfica cobriu três janelas e a reprodução completa voltou ao título preservando o save. A regressão da campanha confirmou a chegada ao computador da família. [Direção, capturas e testes](evidence/e7_abertura/README.md)

Revisão concluída em 30/11/2026 após avaliação da primeira montagem por Sammy. A tela de título conserva a pintura e anima 16 recortes registrados. O novo filme passa por 15 planos em dois minutos, com quatro pinturas adicionais, movimento independente, música e efeitos sincronizados. A reconstrução da encosta e do corrimão removeu o rastro deixado pelo viajante na caminhada. A rodada final verificou a recomposição em repouso, o movimento, as legendas ampliadas em janelas pequenas, a entrada na fazenda e a reprise com o mesmo save. [Tela inicial em movimento](evidence/e7_abertura/capturas/titulo-animado.webp) · [Filme completo](evidence/e7_abertura/volta-a-lunavale.mp4) · [Direção e resultados](evidence/e7_abertura/README.md)

Revisão de 01/12/2026 a pedido de Sammy. O prólogo passou de 15 para 26 planos (3min26s). Seis pinturas adicionais dão tempo à infância no campo, ao encontro com o viajante, à conexão discada, à primeira criação, aos estudos na cidade e à perda dos pais. Na praça, o menino chega de mãos vazias. O viajante desenha no verso de um envelope a ligação que o pai fará em casa. O telefone liga a promessa feita ao pai à mensagem de dona Célia. As legendas passaram por 416 verificações de tamanho e escala. O percurso por toque chegou ao computador da fazenda e recuperou a lembrança ao recarregar. [Montagem dos 26 planos](evidence/e7_abertura/capturas/montagem-26-planos.webp) · [Seis gestos com câmera fixa](evidence/e7_abertura/capturas/seis-cenas-camera-fixa.webp) · [Montagem e evidências](evidence/e7_abertura/README.md)

Segunda revisão de 01/12/2026, após três capturas de Sammy. Na conversa com o viajante, o menino apoia uma mão no próprio joelho e gesticula com a outra. Na chegada à vila, a janela enquadra o rio e as casas em um movimento contínuo. O terceiro reparo acompanha o fio da linha telefônica até o encaixe no modem. Depois do encaixe, ouve-se a negociação entre os modems. O recorte começa depois dos dígitos e da chamada telefônica. Na revisão seguinte, Sammy escolheu manter os primeiros cinco segundos desse áudio. O plano do encaixe passou a durar dez segundos para acomodar as duas falas. A sonorização usa uma gravação real de conexão discada de William Termini, preservada com a procedência no material de produção. [Gravação e verificações](evidence/e7_abertura/README.md)

### BL-054.01 Validar o pacote macOS em um Mac

Etapa: E7 | Prioridade: P1 | Estado: Planejado | Responsável: Plataforma e QA

Depende de: BL-054, BL-056.

Entrega: instalar e executar o aplicativo em um Mac de referência. Registrar versão, SHA-256, arquitetura, versão do macOS e a condição de assinatura do artefato. Criar partida, salvar, reabrir, entrar na Aurora, usar uma ferramenta e voltar pela escada norte.

Concluído quando: o recibo registra gravação e retomada, ida e volta da Aurora, teclado, ponteiro, controle, suspensão, áudio e desempenho. Conferir resolução, densidade de pixel, redimensionamento, tela cheia, retrato, rotina de morador e ferramenta. Corrigir e retestar falhas críticas antes do aceite de distribuição. [Roteiro](26_distribuicao.md#testes-nativos-da-e7)

### BL-055.01 Validar em Android físico

Etapa: E7 | Prioridade: P1 | Estado: Planejado | Responsável: Plataforma, UX e QA

Depende de: BL-050, BL-051, BL-055, BL-056.

Entrega: instalar o APK identificado em aparelho Android de referência e executar o roteiro da campanha até o retorno da Aurora usando somente toque. Registrar interrupção, retomada e reabertura após encerrar o processo. Conferir áreas seguras, alvos de toque, movimento com ação simultânea, textos, mapa, inventário, retrato, rotina de morador, ferramenta e saída de áudio. Medir taxa de quadros e memória no aparelho.

Concluído quando: a sessão registra o pacote e o aparelho, demonstra o percurso por toque em paisagem e confirma a recuperação do progresso após as interrupções. Falhas críticas são corrigidas e retestadas antes do aceite de distribuição. [Roteiro](26_distribuicao.md#testes-nativos-da-e7)

Na revisão física após a E9, confirmar letras e margens em resolução nativa, o Voltar do sistema em compra pendente e a retomada depois de encerrar o aplicativo. Medir o primeiro acesso ao balcão e as travessias em dispositivo dedicado, com e sem recursos já carregados. Os [tempos e imagens de referência](evidence/e9_interface/portatil/README.md) distinguem o dispositivo emulado dos pacotes de desktop e navegador.

### BL-055.02 Compilar e validar em iPhone

Etapa: E7 | Prioridade: P1 | Estado: Planejado | Responsável: Plataforma, UX e QA

Depende de: BL-050, BL-051, BL-055, BL-056.

Entrega: usar Mac com Xcode, App Store Team ID e assinatura de desenvolvimento para compilar e instalar a candidata em iPhone de referência. Executar o percurso até o retorno da Aurora usando somente toque. Conferir área segura em paisagem, movimento com ação simultânea, interrupção, retomada e reabertura, textos, mapa, inventário, retrato, rotina de morador, ferramenta e saída de áudio. Medir taxa de quadros e memória no aparelho.

Concluído quando: a sessão identifica a versão, o build assinado e o aparelho, demonstra o percurso por toque e confirma a recuperação do progresso. Falhas críticas são corrigidas e retestadas antes do aceite de distribuição. [Roteiro](26_distribuicao.md#testes-nativos-da-e7)

### BL-048.01 Observar campanha e vida livre com jogadores

Etapa: E7 | Prioridade: P1 | Estado: Planejado | Responsável: Design, QA e produto

Depende de: BL-048, BL-050, BL-053, BL-071, BL-100.

Entrega: acompanhar pelo menos três sessões humanas independentes na campanha e uma focada em vida livre. Distribuir a observação por início, meio e pós-jogo. Registrar tempo até entender o objetivo, primeira colheita, dungeon, pausas vazias, dificuldade de comando, repetição percebida, perfil e ajuda oferecida. Incluir jogadores com necessidades de acessibilidade distintas e observar as alternativas de leitura, efeitos, comandos e pesca do BL-050. [Protocolo e ficha](evidence/e5_bl048_sessions/README.md)

Concluído quando: as sessões da versão candidata não deixam bloqueios críticos abertos, os achados têm cartões e resultado de reteste e as metas de duração refletem os registros de tempo ativo durante as sessões. O percurso de acessibilidade identifica ajustes usados, tarefa, dificuldades e resultado dos retestes.

Em 640 × 360 com toque e margens seguras simuladas, BL-080 corrigiu a sobreposição dos atalhos aos painéis e o contraste da dica de aproximação. Na sessão humana, observar a leitura durante o deslocamento, o reconhecimento dos sete atalhos e o alcance confortável dos comandos. [Antes e depois do HUD compacto](evidence/e7_hud_compacto/README.md)

### BL-045.01 Observar caminhos econômicos com jogadores

Etapa: E7 | Prioridade: P1 | Estado: Planejado | Responsável: Economia e QA

Depende de: BL-045, BL-047, BL-071.

Entrega: acompanhar jogadores em partidas da versão de revisão final. Registrar as primeiras compras, quais fontes de renda escolhem, onde trocam de atividade e onde a falta de alternativas leva à repetição.

Observar na primeira visita se o preço e o saldo explicam uma oferta indisponível e se o jogador consegue voltar ao balcão depois de vender. A sequência de Nilo já tem estado inicial, compra, venda e saldo final reproduzidos. [Ensaio dirigido de comércio](evidence/e7_comparativo_stardew/rodada-10-dias.md#lunavale--comércio-em-ensaio-dirigido)

Concluído quando: o registro identifica versão e percursos, mostra formas viáveis de avançar com atividades diferentes e documenta os ajustes e retestes de desequilíbrios que forçarem repetição desproporcional.

### BL-034.01 Observar variedade e escolhas no Abismo

Etapa: E7 | Prioridade: P1 | Estado: Planejado | Responsável: QA e produto

Depende de: BL-034, BL-047, BL-071.

Entrega: observar uma pessoa jogando a versão da revisão final em expedições com sementes diferentes, pela entrada de Pedra Clara. Registrar escolhas de rota, mineração, confronto, saque e retirada, além da compreensão de como retomar ou renovar a expedição.

Concluído quando: o registro identifica a versão, as sementes, quais diferenças a pessoa percebeu, que escolhas elas provocaram e onde houve repetição, hesitação ou perda de progresso. Corrigir e retestar problemas críticos revelados na sessão.

### BL-057 Detalhar e implementar o cooperativo condicionado

Etapa: E7 | Prioridade: P3 | Estado: Concluído | Responsável: Produto e engenharia

Depende de: BL-006, BL-022.

Entrega: executar o encaminhamento de co-op descrito na história e decidido em BL-006. Se entrar na entrega, desdobrar autoridade, relógio, inventários, diálogos, desconexão e latência em cartões aqui; completar a implementação antes da alpha, adicionando este cartão às dependências de BL-047. A decisão de escopo e os contratos arquiteturais não esperam esta etapa.

Concluído quando: decisão e justificativa estão registradas; se aprovado para a versão-alvo, conclusão exige quatro pessoas jogando, reconectando e salvando sem duplicação ou perda. Decidir adiar não pode ser apresentado como co-op implementado.

Encerrado em 24/11/2026 pela coordenação na revisão de escopo da primeira versão solo. O contrato detalha a proposta de mundo compartilhado, papéis dos convidados, autoridade do anfitrião, identidade, recompensas e a prova inicial de reconexão e persistência. A expansão exige produção e verificação próprias quando aprovada. [Encaminhamento do cooperativo](22_escopo_e_contratos.md#encaminhamento-das-expansões)

### BL-058 Detalhar e produzir romance e arcos condicionados

Etapa: E7 | Prioridade: P3 | Estado: Concluído | Responsável: Produto e narrativa

Depende de: BL-006, BL-027, BL-032.

Entrega: detalhar a decisão registrada em BL-006 sobre romance adulto, consentimento, disponibilidade e arcos além das 48 conversas atuais. Preservar personagens e prioridades da campanha, sem impor romance para progredir. Se incluído na versão-alvo, adicionar o cartão aos critérios de alpha antes de congelar conteúdo.

Concluído quando: decisão e conteúdo previsto estão registrados; se aprovado, cada arco tem cenas, regras, consequências e testes próprios. Sistema de amizade ou uma frase romântica não encerra a implementação.

Encerrado em 24/11/2026 pela coordenação na revisão de escopo. O romance segue em expansão. O contrato registra candidatos da bíblia, escolhas, recusa, continuidade da amizade, agenda e persistência dos arcos, com critérios para preservar os 18 capítulos e as lembranças sociais existentes. Produção de cenas e definição do elenco de cada arco dependem da aprovação do recorte. [Encaminhamento dos arcos](22_escopo_e_contratos.md#encaminhamento-das-expansões)

### BL-059 Detalhar plataformas e expansões condicionadas

Etapa: E7 | Prioridade: P3 | Estado: Concluído | Responsável: Produto e plataforma

Depende de: BL-006, BL-022.

Entrega: detalhar a decisão de BL-006 sobre plataformas adicionais, localização extra e conteúdos além do escopo principal, com requisitos, custo e estratégia de manutenção. Acesso/SDKs e restrições de plataforma são avaliados em E0/E1; se incluídos, desdobrar validação final com BL-051/053 e adicionar as dependências aos marcos correspondentes. Não esconder esses compromissos no rótulo genérico de multiplataforma.

Concluído quando: há decisão explícita por alvo/conteúdo; desenvolvimento aprovado recebe dependências e verificação específicas. SDK, acesso a plataforma, certificação e publicação não são presumidos a partir da Godot.

Encerrado em 24/11/2026 pela coordenação na revisão de escopo. A primeira versão mantém os seis alvos e o português brasileiro. Consoles, idiomas adicionais e conteúdo de expansão têm condições de aprovação, insumos para estimativa e responsabilidades de manutenção registrados no contrato. BL-054.01, BL-055.01 e BL-055.02 preservam as verificações nativas da primeira versão. [Encaminhamento por alvo e conteúdo](22_escopo_e_contratos.md#encaminhamento-das-expansões)

### BL-009.03 Validar descoberta da mina sem orientação externa

Etapa: E7 | Prioridade: P1 | Estado: Planejado | Responsável: QA e produto

Depende de: BL-009.01, BL-009.02, BL-019.03, BL-071, BL-072.

Entrega: roteiro de observação humano que não revela caminho/localização; registrar onde a pessoa hesita, interpreta a entrada e entende Rony.

Concluído quando: uma pessoa encontra e atravessa a entrada, entende bloqueio/retorno sem explicação verbal, README ou bot. Usar a rota da primeira incursão integrada em BL-019 e a versão disponível para a revisão final.

Registro 20/10/2026: parcelas funcionais prontas para observação; não há sessão humana executada neste lote. Descobrir com ajuda do roteiro automatizado não vale como aceite.

Registro 20/10/2026: sessão normal pelo título preparada com `./tools/play.ps1 -DiscoveryPlaytest`, save/preferências separados, sem injeção de rota/itens/flags. Sammy respondeu **“Ainda vou testar”**. Cartão continua Pronto, sem inferir observação humana ou conclusão de BL-009.

Registro 21/10/2026: Sammy informou **“Entrei na mina”** e apresentou problemas observados lá dentro. Acesso humano confirmado; cartão passa a Em revisão. Ainda não há relato explícito de descoberta apenas pelas pistas internas, hesitações ou retorno à superfície; não inferir esses resultados nem pedir repetição integral do teste já feito. A aparência da entrada/primeiro piso volta ao aceite de BL-019/022.

Esclarecimento de 21/10/2026: **“Eu entrei no jogo e já estava ao lado da mina.”** A sessão observada começou junto à entrada, sem percurso de descoberta confirmado. Caminho de abertura/slot e retorno não foram informados; não atribuir a partida nova, save específico ou mudança automática de spawn. O feedback do interior continua válido; o critério de descoberta pelo início permanece aberto.

A [comparação gráfica da bifurcação](evidence/e1_discovery_approach_20261111/README.md) confirmou que a casa encobre o começo da placa atual. Na candidata, o nome fica inteiro no acostamento e os trilhos continuam da curva até a boca da Aurora. Jogo normal e candidata passaram 41 verificações cada, com 7.174 eventos e o mesmo percurso de entrada bloqueada, diálogo com Rony, descida e retorno. A candidata também passou na [cena normal com a espada ativa](evidence/e1_discovery_approach_20261111/native_approach_sword01.json), com 14 capturas e o mesmo percurso nas duas versões. A [sinalização entrou no jogo normal](evidence/e1_discovery_next_gate/local_wayfinding_release01.json) após 84 suítes e a restauração dos 31 relatórios. A captura pós-instalação repetiu as 41 verificações e o mesmo percurso de entrada e retorno. O percurso de descoberta por uma pessoa continua em revisão.

Sammy esclareceu que chegou à entrada caminhando, sem testar o percurso da história. O relato confirma que encontrou a entrada. O ponto de partida, as pistas usadas e a volta à superfície ainda não estão confirmados.

Em 20/11, Sammy adiou a observação humana. O próximo ensaio usará o título e o progresso separado do modo de descoberta, com registro da entrada, das pistas utilizadas e do retorno.

Após a publicação da mineração revisada, o lançador de descoberta voltou a abrir o título, iniciar uma nova história pelo prólogo e salvar no slot separado em teste automatizado. A observação da descoberta e do retorno segue pendente. [Verificação do lançador](evidence/e1_discovery_next_gate/published_launcher_smoke01.json)

Registro 20/11/2026: Sammy moveu este playtest para E7. A coordenação conferiu que o modo separado abre pelo título. Falta registrar o caminho observado, as pistas que a pessoa usou, as hesitações e a volta à superfície. [Verificação do lançador](evidence/e1_discovery_next_gate/published_launcher_smoke01.json)

Em 25/11/2026, a rodada final recebeu `./tools/play.ps1 -E7Playtest descoberta` para observar a Aurora na campanha atual. O comando abre o título com um perfil próprio. [Rodada final](evidence/e7_rodada_final/README.md)

### BL-009 Tornar navegação e objetivos compreensíveis

Etapa: E7 | Prioridade: P1 | Estado: Planejado | Responsável: UX e level design

Depende de: BL-002, BL-006, BL-007, BL-009.03.

Entrega: entradas, caminhos, saída, nomes de região, sinais do ambiente e dicas de objetivo coerentes. Indicar condições de passagem no próprio mundo e corrigir a causa de acesso de BL-002. Atravessar a entrada aberta da dungeon deve usar movimento; interação fica para conversar ou escolher elevador, sem menu obrigatório para cruzar uma porta.

Concluído quando: um jogador reconhece onde pode entrar e voltar, descobre a primeira dungeon sem ler o README e entende bloqueios reais; nenhuma porta ou rota exige uma tecla não comunicada. O mapa ajuda a orientação sem substituir a leitura do cenário.

Registro 20/10/2026: travessia e blockout de orientação entregues nas parcelas abaixo. Descoberta humana, arte final e demais objetivos continuam abertos; o épico conserva as dependências de escopo e ações completas.

Registro 20/11/2026: Sammy transferiu este aceite e o playtest de BL-009.03 para a E7. A coordenação conferiu a implantação da [travessia e da sinalização](evidence/e1_discovery_next_gate/local_wayfinding_release01.json). O aceite aguarda a observação humana de descoberta e retorno.

### BL-022.03 Observar o playtest da fatia

Etapa: E7 | Prioridade: P1 | Estado: Planejado | Responsável: Coordenação e QA

Depende de: BL-022, BL-071, BL-072, BL-100.

Entrega: observar pelo menos uma pessoa que não implementou a fatia, partindo de Nova história e seguindo apenas objetivos e pistas do jogo. Registrar duração, primeira pista, hesitações, uso das ferramentas, pedidos e recompensas, entrada na Aurora, incursão e retorno.

Na incursão, observar se quem joga reconhece quando pode repetir o golpe e quando precisa acompanhar um inimigo que recuou. A bancada reproduziu tanto a pressão durante a recuperação quanto o arco livre com o lodo fora do alcance. [Medições da cadência](evidence/e7_comparativo_stardew/rodada-10-dias.md#lunavale--combate-em-ensaio-dirigido)

Se o toque no fim da recuperação for interpretado como falha de alcance, testar o armazenamento de um único toque numa janela curta. O golpe deve começar quando a recuperação terminar, consultar alcance e parede no contato e cancelar ao pausar, trocar de sala ou trocar de equipamento. Segurar o botão conserva o comportamento atual.

Concluído quando: o percurso observado demonstra compreensão dos objetivos, descoberta sem ajuda externa e retorno seguro. O registro identifica a versão testada, as fricções e o reteste das falhas críticas encontradas. A sessão inicial é estimada em 20–30 minutos. [Guia de playtest](evidence/e2_bl022_revisao01/README.md#como-jogar-e-registrar)

### BL-022.04 Registrar o aceite artístico da fatia

Etapa: E7 | Prioridade: P1 | Estado: Planejado | Responsável: Direção de arte e Sammy

Depende de: BL-022, BL-060, BL-061, BL-062, BL-063, BL-064, BL-065, BL-066, BL-067, BL-068, BL-069, BL-070, BL-071, BL-072.

Entrega: Sammy revisa a fatia em movimento e avalia a coerência entre cenários, interiores, interface e personagens, a escala de construções e móveis, a leitura dos gestos das ferramentas e a identidade de Lunavale.

Nos interiores, usar as casas de Amélia, Ema e Iara e Nara como amostra para verificar se a planta e a composição dão pistas de quem mora ali e se a luz acompanha o horário externo. [Pontos de inspeção e capturas](evidence/e7_comparativo_stardew/rodada-10-dias.md#interiores-de-lunavale-a-comparar-nas-visitas)

Na ida e na volta entre a fazenda e a praça, conferir se a carta e o cenário usam o mesmo marco de chegada. O poço comunitário é a primeira opção para testar a silhueta. [Travessia jogada e hipótese visual](evidence/e7_comparativo_stardew/rodada-10-dias.md#aplicações-do-primeiro-dia-em-lunavale)

Concluído quando: o parecer identifica a versão, os trechos observados e as correções pedidas. O cartão encerra após confirmação de Sammy de que o conjunto está alinhado à direção artística pretendida, com os ajustes necessários retestados. [Comparativos e critérios](evidence/e2_bl022_revisao01/README.md#critérios-da-candidata-revisada)

## Critérios visuais e uso do PixelLab

O PixelLab foi confirmado ativo em 20/10/2026: 977 gerações remanescentes no plano e 20 de bônus diário indicadas pela ferramenta. É uma fotografia do saldo, não orçamento estimado da produção. Nenhuma geração foi iniciada no planejamento nem neste lote E0: a direção/kit piloto continuam com dependências abertas. Custos dependem do tipo de job, tamanho e retentativas; não assumir uma geração por asset.

Fluxo obrigatório para cada família: referência e função → amostra mínima com um clipe → integração no mapa e revisão em movimento → completar direções/variantes em lotes pequenos → lote seguinte. Câmera, escala e contato são verificados já no primeiro piloto. Anotar consumo antes/depois do piloto e limitar o lote por quantidade/custo antes de disparar. Não comprar créditos automaticamente nem expandir uma família rejeitada. Essa regra organiza produção e retrabalho; a autorização de acesso ao PixelLab já foi dada por Sammy.

Antes de aceitar: comparar as faces visíveis de casas e props, contato com o chão, densidade dos clusters, bordas e transições do terreno, proporção entre pessoa/porta/móvel, luz e sombra, pivô e empunhadura, silhueta a 1× e repetição perceptível. Iluminação ou pós-processamento não corrigem uma perspectiva estruturalmente errada. A mistura de ângulos deve ser resolvida na fonte ou substituída.

Gerar com IA não dispensa direção: composição espacial, escolha de variantes, detalhes narrativos, cor e ritmo precisam ser intencionais. O objetivo é parecer um lugar desenhado e habitado, não uma vitrine de imagens independentes.

## Evidências de partida e referências internas

- [História original](../luna_vale_historia.md): referência narrativa; os pedidos diretos de Sammy governam a execução.
- [Inventário histórico de implementação](07_conteudo_implementado.md), [revisão 0.6](19_revisao_06.md) e [rotinas locais](20_rotinas_npc.md): descrevem a base existente, sem encerrar os novos relatos.
- [Mundo e elenco](01_biblia_do_mundo.md), [campanha](02_campanha_e_dialogos.md), [sistemas](03_sistemas_e_balanceamento.md), [arte](05_direcao_de_arte.md): design a reconciliar com as decisões de E0/E1.
- `scripts/main.gd`: entrada/ação/interação, diálogo e coordenação ainda concentrados; `scripts/world.gd`: rotas e marcadores; `scripts/npc_routine.gd`: destinos por faixa; `scripts/hero_tool_catalog.gd` e `scripts/equipment_visuals.gd`: corpo/ferramenta.
- `test-results/revision_06_report.json`: histórico de 21 suítes e rota automatizada de 18 marcos em 27/09/2026. Não é aprovação visual ou funcional do playtest atual. Evidências críticas futuras precisam sobreviver ao diretório ignorado, conforme BL-004.
- [Evidências de entrada E0](evidence/2026-10-20_dungeon_input.md), [ferramentas e contratos](evidence/2026-10-20_tools_and_handoff.md), [capturas](evidence/e0_review.json) e [recuperação local](evidence/2026-10-20_recovery.md): marcos da execução 0.6.1-e0, com limites explícitos.
- [Resultado da execução E0](evidence/2026-10-20_e0_resultado.md) e [regressões finais](evidence/2026-10-20_regressions.json): o que foi integrado e verificado neste lote; os estados e prioridades permanecem apenas neste backlog.

## Registro de decisões

| Data | Decisão | Efeito |
|---|---|---|
| 20/10/2026 | Reclassificar a base 0.6 como protótipo em revalidação | Reabrir acesso, ferramentas, NPCs e unidade visual; não chamar o projeto de alpha completa |
| 20/10/2026 | Um backlog canônico e etapas com critérios de passagem | Revisões históricas não gerenciam a fila futura |
| 20/10/2026 | Provar uma fatia antes de ampliar lotes de arte e conteúdo | Direção e pipeline validados antes de produzir sete mapas e todo o elenco |
| 20/10/2026 | Usar PixelLab com referência, piloto e revisão integrada | Capacidade disponível vira produção dirigida, sem repetir geração em massa desconexa |
| 20/10/2026 | Manter distribuição para depois da qualidade do projeto-fonte | Planejamento multiplataforma preservado, sem exportações nesta etapa |
| 20/10/2026 | Tratar a dungeon relatada como falha de descoberta, conforme esclarecimento de Sammy | Não inferir softlock nem atribuir a executável antigo; reteste humano permanece necessário |
| 20/10/2026 | Desdobrar baseline/diagnósticos/contratos e correções em parcelas verificáveis | Apenas as causas e APIs confirmadas liberam correções pontuais; épicos abertos continuam bloqueando expansão e passagem de etapa |
| 20/10/2026 | Usar caverna provisória para testar forma, orientação e travessia | Acesso funcional não é aceitação do cenário; arte final depende da direção, câmera e kit piloto |
| 20/10/2026 | Preservar o defeito visual da enxada/picareta em BL-011 | Regras corrigidas não justificam encerrar a reclamação de animação; pose/empunhadura exigem piloto próprio |
| 20/10/2026 | Sammy confirma solo primeiro e coop/romance em expansão; desktop/Web/Android/iOS obrigatórios | Revisão 1.1 de escopo substitui a hipótese mobile; tela/toque/suspensão entram na base e na fatia, provas por aparelho e exportações continuam em E6 |
| 23/11/2026 | Sammy transfere o playtest e o aceite artístico de BL-022 para a E7 | BL-022 conclui a entrega técnica e libera os cartões dependentes da E3. BL-022.03 e BL-022.04 preservam o aceite humano e artístico. |
| 24/11/2026 | Sammy transfere as quatro sessões humanas de campanha e vida livre para a E7 | BL-048 encerra a preparação técnica. BL-048.01 mantém a observação e os retestes após a beta. |
| 24/11/2026 | Sammy transfere a observação de acessibilidade para a E7 | BL-050 conclui a entrega técnica e BL-048.01 registra as sessões com jogadores com necessidades diferentes. |
| 24/11/2026 | Sammy transfere os testes em Mac, Android físico e iPhone para a E7 | BL-054 e BL-055 encerram a entrega técnica e liberam BL-056. BL-054.01, BL-055.01 e BL-055.02 preservam as verificações nativas antes do aceite de distribuição. |
| 24/11/2026 | Sammy concentra os testes e o levantamento de melhorias no fim da E7 | BL-057 a BL-059 encerram o encaminhamento de expansão. A revisão final registra ambientação e demais achados no backlog, com os aceites humanos, artísticos e de hardware ainda abertos. |
| 25/11/2026 | Sammy pede revisão de fauna, bosque, bordas e Mochila | Reabertura de BL-060, BL-061, BL-063 e BL-068. A Mochila e o reteste conjunto entram em BL-069 e BL-070. Os seis cartões encerraram após correção e regressão, e BL-022.04 passou a depender da revisão integrada. |
| 25/11/2026 | Coordenação prepara a rodada final com a campanha atual | BL-071 entrega seis perfis isolados pela cena de distribuição. Os cartões de observação e aceite continuam na E7. |
| 25/11/2026 | Sammy pede que a revisão de jogabilidade continue | BL-072 entrega a planta dos pisos da Aurora e do Abismo, a pista contextual da primeira colheita e avisos dentro do Diário. |
| 25/11/2026 | Sammy pede uma comparação jogada com Stardew Valley | A referência foi jogada do título à primeira manhã. As sessões de Lunavale reproduziram os achados de BL-073 a BL-076. |
| 26/11/2026 | Sammy amplia a exploração da referência até o décimo dia ou a cobertura proposta | A segunda sessão retomou a fazenda fictícia no dia 1. O diário registra a limitação de movimento e as pendências. BL-077 entra em triagem pela leitura de capturas. |
| 26/11/2026 | Sammy autoriza controle por clique numa cópia isolada da referência | A partida volta a avançar. A primeira saída e o plantio jogados acrescentam exemplos para BL-073 e BL-075. BL-078 entra em triagem pelo percurso da fazenda. |
| 26/11/2026 | Sammy autoriza a retomada pela tela privada | A sessão chega à vila e à mina no WSL. O comparativo registra os casos de comércio, a luta e o retorno pela escada. BL-079 entra em triagem pela revisão dos primeiros pisos. |


Registro de passagem 20/10/2026: todos os cartões E0 e suas parcelas concluídos; ver [evidência do gate](evidence/2026-10-20_e0_gate.json). Diagnóstico não encerra defeitos de experiência. E1 começou por BL-007 e BL-010, com BL-008/013/011/012/014 aguardando suas dependências.

## E8 · Festas e paisagem de Lunavale

Início em 05/12/2026 às 01h28 de Brasília. A meta reserva pelo menos dez horas efetivas às três fases. A medição considera o tempo de trabalho da equipe no projeto, contando uma única vez as frentes simultâneas. A coordenação registra as atividades e os resultados no [diário da E8](evidence/e8_festivais/README.md). As partidas usam perfis próprios. Os critérios de integração passam pela campanha de distribuição da Godot. Sammy avaliará depois da entrega. Os aceites de E7 seguem na etapa correspondente.

### BL-105 Estudar a participação em festas jogáveis

Etapa E8.1 | Prioridade P0 | Estado Concluído | Coordenação e pesquisa. Depende de BL-031.

- **BL-105.01 · Stardew Valley · Concluído.** Entrar em duas festas distintas, participar das atividades, conversar com moradores, examinar mercadorias e preços, observar a entrega dos prêmios e a volta à rotina. Anotar preparação do save, controles, tentativas, horários, resultados e o que cada decisão pode ensinar. [Diário](evidence/e8_festivais/stardew/README.md)
- **BL-105.02 · Feira do Milênio · Concluído.** Percorrer os espaços da praça, identificar cada interlocutor e suas variações antes e depois do encontro com Marle. Registrar três partidas completas por minijogo, incluindo as modalidades da tenda, e acompanhar as consequências narrativas. Manter uma matriz de interlocutores e uma de tentativas com evidência do resultado. [Diário](evidence/e8_festivais/chrono/README.md)
- **BL-105.03 · Voz dos jogadores · Concluído.** Relacionar elogios e dificuldades concretas às escolhas de ritmo, recompensas, repetição e narrativa de ambos os jogos. Documentar a procedência e os limites de cada relato. Cruzar com os personagens e capítulos de Lunavale. [Caderno do escritor](evidence/e8_festivais/narrativa/README.md)
- **BL-105.04 · Campanha atual · Concluído.** Registrar o que o jogador encontra nas quatro festas existentes, seus acessos, silhuetas, interações, itens, calendário, saves e desempenho. Fechar a síntese com uma decisão verificável para cada observação adotada. Os [percursos, calendário e capturas](evidence/e8_festivais/base/README.md), as [conversas](evidence/e8_festivais/narrativa/encontros.md), o [estudo dos locais](evidence/e8_festivais/base/largos.md) e as [medições de GPU](evidence/e8_festivais/base/medicoes.md) já estão registrados. Os quatro estudos foram concluídos em 05/12/2026. A coordenação verificou 148 estados e 57 conversas de Stardew e reproduziu o percurso de Chrono Trigger com 181 quadros idênticos. A [síntese](evidence/e8_festivais/sintese.md) libera o design definitivo.

### BL-106 Conceber cinco novas festas

Etapa E8.2 | Prioridade P0 | Estado Concluído | Design e narrativa. Depende de BL-105.

[Calendário e peças de coleção](evidence/e8_festivais/design/README.md) · [Regras e gestos](evidence/e8_festivais/design/brincadeiras.md) · [Roteiro dos moradores](evidence/e8_festivais/design/roteiro.md) · [Contrato de integração](evidence/e8_festivais/design/integracao.md). Depois de afastar as bancas da ferraria, as [1.512 aproximações ao Correio](evidence/e8_festivais/design/largos_revistos.json) ficaram livres nos terrenos estudados. Após a montagem será preciso repetir com os atores e objetos.

Definir para cada festa data, local, convite, anfitriões, gesto principal, desafio, prêmio e uma razão para retornar em outro ano. Escolher datas compatíveis com as quatro festas existentes e as estações de 14 dias. Dar a pelo menos uma festa uma consequência legível na história, respeitando o capítulo conhecido pelo jogador. Revisar cada proposta à luz das partidas e dos depoimentos.

### BL-107 Integrar a primeira festa à campanha

Etapa E8.2 | Prioridade P0 | Estado Concluído | Programação, arte e narrativa. Depende de BL-106.

[Percurso na campanha](evidence/e8_festivais/integracao/jornada_principal.json) validado em 05/12. Da tela de título até a conversa de Célia, a jornada cobriu 2.652 entradas simuladas e 61 verificações, incluindo a restauração da partida. [Regras da partida](evidence/e8_festivais/jogos/correio/README.md), [diálogo e mercado](evidence/e8_festivais/integracao/README.md), [praça e álbum](evidence/e8_festivais/atelier/ensaios/post/README.md), [trilha e gestos](evidence/e8_festivais/som/piloto.md).

Percorrer aviso, chegada, conversa voluntária, instrução, partida, resultado, prêmio, loja e saída pelo jogo normal. Validar a primeira festa com teclado, controle e toque simulado, tamanhos de janela distintos e movimento reduzido. Conferir save anterior, mochila cheia, preço, saldo, cancelamento, reentrada e ano seguinte. Usar o piloto para decidir como as próximas quatro festas compartilham calendário e persistência.

**BL-107.01 · Preservar a fluidez nas chegadas · Concluído.** A [validação após integração](evidence/e8_festivais/desempenho/README.md) encontrou os mesmos 530 percursos e 5.979 alvos. No ensaio de seis pessoas indo à praça, o pico de cálculo caiu de 174 para 4,7 ms. A verificação com bancas montadas faz parte de BL-107. Verificar a navegação com os mesmos pontos de passagem e a seleção de moradores com os mesmos alvos, reduzindo o custo dos cálculos. Exercitar a chegada de um grupo para a festa e o retorno de Otávio à pensão. [Medições anteriores](evidence/e8_festivais/base/medicoes.md)

**BL-107.02 · Evitar pausa na apresentação dos moradores · Concluído.** [Medidas após integração](evidence/e8_festivais/atelier/ensaios/post/tempos_apos.json) e [ensaio das passadas](evidence/e8_festivais/desempenho/passadas/README.md). A [medição do Correio](evidence/e8_festivais/atelier/ensaios/post/README.md) identificou um pico mediano de 109,13 ms quando chegaram três pessoas. Antecipamos a integração de BL-109.06 para antes do aceite do piloto. Comparar a mesma visita com a mesma população, confirmar a procedência do custo, verificar as imagens finais de todas as direções, a memória e a inclusão no pacote. Usar o mesmo relógio e testar a rota desde a porta da fazenda.

### BL-108 Completar as cinco festas e o mercado

Etapa E8.2 | Prioridade P1 | Estado Concluído | Programação, arte e narrativa. Depende de BL-107.

Cada uma das cinco festas novas precisa de cenário e movimento próprios, atividade com regras e decisões diferentes, moradores com falas específicas, uma recompensa exclusiva de participação e resultado claro. Integrar mercadorias exclusivas com utilidade identificável, preço visível e aquisição persistente. Revisar a ambientação sonora e as reações dos personagens. Registrar uma sequência jogada de cada festa, incluindo repetição e saída antecipada.

**BL-108.01 · Integrar melhor as quatro festas anteriores · Concluído.** A [visita pelas quatro tradições](evidence/e8_festivais/tradicoes/README.md) passou nos cenários novos. A [revisão de elenco](evidence/e8_festivais/narrativa/turnos/README.md) integrou as chegadas, a prioridade das conversas, os gestos e o retorno no ano seguinte. As 113 aproximações na área de conversa de Célia selecionaram a própria moradora. As datas e os prêmios dos saves antigos permanecem. Corrigir a disputa entre Célia e a mesa comunitária. Ocultar referências ao pacto antes da descoberta. Revisar a participação de Rony quando está comprometido com a escolta. Escrever conversas de festa que mudem depois da atividade e no retorno anual. Revisar postos e sinalização com a mesma linguagem de arte das cinco festas novas, preservando as regras e os recibos anteriores. Percorrer a rota dos dois lados de cada posto, verificar que E alcança a pessoa esperada e confirmar que a campanha segue acessível. Esta revisão integra o aceite de BL-108. [Diagnóstico](evidence/e8_festivais/base/README.md)

**Aceite do conjunto em BL-108.** As [quatro brincadeiras seguintes](evidence/e8_festivais/jogos/README.md) passaram por 4.423 verificações e foram registradas em movimento. As [quatro jornadas de dois anos](evidence/e8_festivais/integracao/temporadas/README.md) partiram do título, só dormindo na cama para avançar. O [teste de moradia e horários](evidence/e8_festivais/narrativa/turnos/README.md) identificou e corrigiu uma recusa ao gravar na presença de visitantes de outras regiões. As peças da estante reproduzem a escolha de cada edição. O calendário da campanha recebeu as quatro datas restantes em 05/12 às 07h48 UTC, após a [avaliação da arte em movimento](evidence/e8_festivais/atelier/ensaios/conjunto/README.md) e as [gravações de som](evidence/e8_festivais/som/filmes). As cinco festas ficaram acessíveis junto às quatro anteriores. O ensaio passou 42.231 verificações de circulação, 13.697 de autoria, 5.368 das páginas, 301 dos convites e das bancas. O som misturado preservou 68 dos 68 contatos. A comprovação com calendário comum e 18 datas é objeto do BL-109.

### BL-109 Percorrer o calendário por dois anos

Etapa E8.2 | Prioridade P0 | Estado Concluído | QA e coordenação. Depende de BL-108.

**BL-109.06 · Medir o movimento dos moradores nas cinco festas · Concluído.** O [teste alternado](evidence/e8_festivais/desempenho/cinco/README.md) reduziu a entrada da região em todos os pares, mediana de 194–292 ms para 73–113 ms conforme o lugar. Ao abrir um menu, 192 de 192 poses de caminhada agora persistem. Os 20.788 quadros dos percursos mantiveram as trajetórias. As pausas de entrada de região seguem em BL-113. Integração antecipada ao BL-107.02. Confirmar no conjunto de festas e nos casos de troca de região. O [estudo das passadas](evidence/e8_festivais/desempenho/passadas/README.md) identificou picos de 61,58 ms ao carregar uma animação. O protótipo preservou as 7.385 composições e limitou o pior quadro a 12,14 ms na mesma máquina. Verificar pixels, memória, tamanho distribuído, dependências e tempos sob a população de cada lugar.

**BL-109.07 · Facilitar visitas futuras sem tocar no progresso pessoal · Concluído.** Os [passeios](evidence/e8_festivais/passeios/README.md) passaram no calendário publicado com cópia independente por edição. Foram 266 verificações em cada sistema, Windows e Linux. Acrescentar uma opção de passeio isolado ao lançador ou oferecer comando equivalente. Poder começar perto da abertura de qualquer festa, distinguir o perfil de ensaio do perfil de campanha e regressar à execução normal. Testar a separação em disco e documentar datas, acesso, compra e visita do ano seguinte.

**Percurso de dois anos concluído.** [Diário de 112 dias](evidence/e8_festivais/calendario/README.md) desde o título. As 111 noites e os 18 encontros aconteceram no mesmo progresso, com 85.143 entradas e 1.813 verificações. A [revisão gráfica do calendário publicado](evidence/e8_festivais/atelier/ensaios/conjunto/README.md) produziu 91 registros idênticos aos do ensaio.

**BL-109.08 · Investigar a preparação do áudio inicial · Concluído.** A [preparação de 36 faixas](evidence/e8_festivais/carregamento_audio/README.md) preserva todos os dados e metadados. Em Nova história, a mediana de cinco execuções por versão passou de 412 para 41 ms. O pacote de ensaio ganhou cerca de 1,1 MB. Reprodução verificada em Windows, Web e Android emulado. [Regressões de calendário e campanha](evidence/e8_festivais/calendario/regressao.json). O perfil da campanha indicou custo de síntese repetida. Medir se a preparação dos sons invariáveis antes da distribuição melhora a abertura. Comparar os resultados na saída final, memória, carregamento e impacto em Web e aparelhos pequenos antes de decidir pela integração.

**BL-109.09 · Unir a pista da fazenda e o destino da festa no mapa · Concluído.** A [visita ao mapa](evidence/e8_festivais/mapa/README.md) confirma sinalização, local e horário. O aviso de venda que cobria a agenda foi corrigido. Verificar que a região adquira o selo da festa atual e mostre o local, a janela de participação e condições de viagem. Preservar as descobertas vinculadas à história, a leitura em tela compacta e a descrição acessível. Remover a indicação depois do encontro.

Conferir acesso pelo mapa, descoberta pela agenda e no mundo, horários de abertura e encerramento, recorrência, progresso e compras após recarregar. Testar falha, sucesso, desistência, mudança de região e retomada. Comparar os quatro eventos anteriores e os cinco novos. Inspecionar texto grande, controles, custo de quadro e arte em movimento. Este percurso libera a revisão do mundo.

**BL-109.01 · Carregar os movimentos de moradores sem interrupção · Concluído em BL-107.02.** O [ensaio de distribuição](evidence/e8_festivais/desempenho/passadas/correio/README.md) documenta as imagens e os tempos. O teste de população em todos os bairros permanece em BL-109.06. Revisar a abertura dos conjuntos de caminhada quando uma pessoa entra na área. Comparar os pixels, quadros, direções, duração e tempo de carregamento. Manter a compatibilidade do inventário de distribuição.

### BL-110 Definir a linguagem da paisagem

Etapa E8.3 | Prioridade P1 | Estado Concluído | Direção de arte. Depende de BL-109.

O [percurso real da forja](evidence/e8_festivais/paisagem/casario/piloto/percurso.json) passou nas três horas previstas com 1.098 atualizações de movimento e 28 verificações de trajeto, oclusão e retorno. O desenho mantém a perspectiva superior e a profundidade ao atravessar a rua. Terreno, vegetação, casas e luz foram testados em conjunto. Ver os vídeos da [manhã](evidence/e8_festivais/paisagem/casario/piloto/amanhecer.mp4), da [tarde](evidence/e8_festivais/paisagem/casario/piloto/tarde.mp4) e da [noite](evidence/e8_festivais/paisagem/casario/piloto/noite.mp4).

As [referências e os sete estudos originais](evidence/e8_festivais/paisagem/README.md) definem telhados, materiais, vegetação, pátios e circulação. A praça é o piloto jogável. A [revisão da câmera e das fachadas](evidence/e8_festivais/paisagem/casario/README.md) fixa a projeção superior de Lunavale. Observar cumeeiras, copas, aberturas de chaminés e poços, degraus e pés do personagem. Para aceitar, caminhar diante e atrás das construções, validar contato no alicerce, visibilidade através de coberturas e entrada pela soleira. Cada frente produz suas camadas e precisa validá-las juntas, com retorno pela rua da forja, em horários distintos, antes de expandir.

A [auditoria da arte em execução](evidence/e8_festivais/base/procedencia.json) identificou pedidos de arbustos emprestados nas sete regiões, postes e cercas na praça, cercas no lago e cultivos em Verdelume. Repetir a auditoria depois da substituição. Estudar cenários de Core Keeper, Children of Morta, Stardew Valley e Chrono Trigger. Revisar em cada região silhuetas, profundidade, escala, vegetação, transições, materiais, orientação e focos de luz. Escolher uma rota-piloto e comparar enquadramentos equivalentes ao amanhecer, ao entardecer e à noite.

### BL-111 Compor vegetação e marcos regionais

Etapa E8.3 | Prioridade P1 | Estado Concluído | Arte e mundo. Depende de BL-110.

Organizar bosques, clareiras, bordas e caminhos por região. Produzir vegetação e objetos coerentes com o ângulo, escala e paleta do vale. Revisar todos os exteriores e transições com interiores e minas. Validar as rotas de NPCs, árvores cortáveis e plantadas, oclusão pelo tronco, portas, pesca e solo cultivável em saves anteriores. Comparar as mesmas posições antes e depois.

O [casario](evidence/e8_festivais/paisagem/casario/README.md), a [vegetação](evidence/e8_festivais/paisagem/vegetacao/README.md) e o [terreno](evidence/e8_festivais/paisagem/terreno/README.md) estão ativos em `scenes/release.tscn`. Na versão principal, 39 construções e marcos, 31 trajetos de ida e volta, 217.600 amostras de acesso e 42.231 verificações de alcance das cinco festas. A cena também passou pelo Linux com 31 trajetos completos, feira, banca, missão e inventário. A continuidade da paisagem nos interiores e nos pisos subterrâneos tem critérios próprios abaixo.

### BL-112 Recriar luminárias e iluminar o vale

Etapa E8.3 | Prioridade P1 | Estado Concluído | Arte e renderização. Depende de BL-110.

As [medições e os percursos da luz](evidence/e8_festivais/paisagem/luz/README.md) cobrem as sete áreas com 155 vistas, 803 quadros de movimento e 1.762 verificações. Reflexos, chaminés, brasas, vidros, sombras e leitura do rosto acompanham as fontes e o relógio. O acréscimo mediano da luz foi 0,54 ms no processamento gráfico e 1,08 ms no quadro completo, na RTX 3060 Ti. A integração e o desempenho nos demais dispositivos são verificados no BL-113.

Substituir as luminárias com brilho pintado. Distinguir estrutura, fonte emissiva e luz no entorno. Fazer a sombra de contato assentar no chão, respeitar obstáculos e preservar a leitura do personagem. Inspecionar transições horárias e climáticas e a mesma rota de dia e de noite. Medir tempo de quadro, chamadas de desenho e memória nas mesmas condições da linha de base.

Na [Noite dos Caldos](evidence/e8_festivais/paisagem/luz/caldos.webp), cinco lanternas e a fornalha iluminam o rosto dos participantes e a neve. A prova de 196 verificações compara 28 imagens, incluindo mudança de hora e de data com a cena aberta, modo reduzido e repetição no segundo ano. Fora do evento as imagens continuam iguais.

### BL-111.01 Dar continuidade às casas ao atravessar a porta

Etapa E8.3 | Prioridade P1 | Estado Concluído | Arquitetura e mobília. Depende do piloto BL-110 e da integração exterior BL-111.

A câmera superior deve manter coesão entre a fachada e a casa habitada. O [levantamento das plantas](evidence/e8_festivais/paisagem/interiores/plantas.json) cobre 29 ambientes residenciais ou de trabalho e as duas ampliações da casa da fazenda. Projetar paredes, janelas, pisos, móveis e objetos coerentes com cada ocupante. Respeitar soleiras, corredores entre anexos, progressão, itens na casa e alcance de cada interação. Produzir os pilotos de Célia e da forja e comparar depois cada cenário com a vista anterior. Validar a ida e a volta, a circulação dos moradores e as condições de acesso antes de habilitar a nova arte.

As [31 plantas habitadas](evidence/e8_festivais/paisagem/interiores/README.md) estão na campanha. Os moradores têm locais de trabalho ajustados à mobília. A equipe testou a estante nas três plantas da fazenda, o resgate das lembranças, a luz, a progressão dos objetos e o alcance depois de restaurar uma partida.

### BL-111.02 Levar a linguagem da paisagem ao subsolo e aos santuários

Etapa E8.3 | Prioridade P1 | Estado Concluído | Arte de ambientes. Depende de BL-111.

Confrontar o campo de visão na entrada e na primeira sala e prolongar o material do paredão pelo percurso subterrâneo. Rever profundidade e legibilidade em pisos da Aurora, plantas do Abismo e nos três santuários. Preservar identificação de saídas, minérios, criaturas e pistas narrativas. Aceitar após comparar capturas em movimento e testar travessias, mineração, combate, quebra-cabeças e geração dos pisos.

Os [três santuários](evidence/e8_festivais/paisagem/profundezas/README.md) e os [36 andares](evidence/e8_festivais/paisagem/profundezas/minas/README.md) entraram na campanha. Paredes em planos distintos e portais com escadarias projetadas para a câmera superior preservaram as 599.040 posições de colisão das minas. Há filmes de combate e retorno. A revisão do carregamento dos 265 inimigos preservou 108 quadros completos. O custo de gerar um andar ainda pode superar um quadro.

### BL-112.01 Iluminar os interiores a partir dos vãos reais

Etapa E8.3 | Prioridade P1 | Estado Concluído | Arte e renderização. Depende de BL-112 e das plantas do BL-111.01.

Projetar a luz diurna a partir das vidraças desenhadas para cada casa. À noite, usar fontes que existam no cenário. Manter as sombras presas à base, conferir o contato e a leitura de móveis e personagens ao passar sob os efeitos. Validar as mesmas salas em horários distintos e o custo em quadros na câmera normal e no modo reduzido.

A [iluminação dos interiores](evidence/e8_festivais/paisagem/interiores/luz/README.md) foi revista em 620 vistas e 597 quadros da câmera. As 1.180 verificações cobrem 67 suportes, 52 vidros e 314 projeções de móveis. O acréscimo mediano nas salas foi de 0,10 ms por quadro e 0,17 ms de GPU. O alcance e o desenho foram revistos nas plantas mobiliadas.

### BL-112.02 Dar volume à neve sobre o casario

Etapa E8.3 | Prioridade P1 | Estado Concluído | Arte e renderização. Depende de BL-111 e BL-112.

A cobertura deve acompanhar os planos expostos ao céu na câmera superior. Mostrar acumulação nas águas dos telhados, preservando bordas, chaminés em uso, vidraças e portas. Diferenciar telhas, palha, vidro e construções com fornalha acesa. Verificar legibilidade das portas e transparência atrás de casas nas sete regiões, de dia e à noite. Medir tempo de carregamento e memória em relação ao clima seco.

As [40 coberturas de inverno](evidence/e8_festivais/paisagem/casario/inverno/README.md) estão na campanha. O registro inclui dia, noite, degelo e passagem atrás da casa. A composição foi repetida após corrigir a continuidade entre datas e passou 2.824 verificações. A prancha usa 3,53 MiB RGBA.

### BL-111.03 Abrir a porta durante a travessia

Etapa E8.3 | Prioridade P1 | Estado Concluído | Arte e movimento. Depende do BL-111 e das plantas do BL-111.01.

Usar os vãos de todas as fachadas e seu respectivo piso interno. Projetar o giro da folha da porta para a câmera superior, coordenar a abertura com a aproximação e o fechamento com o retorno. Respeitar travas narrativas antes de revelar o interior. Validar com caminhada, corrida e passagem horizontal. Preservar área física da soleira, tempo da travessia automática e ordem de desenho do personagem.

A [prova das soleiras](evidence/e8_festivais/paisagem/casario/soleiras/README.md) passou 442 verificações em cada horário, com 124 travessias a pé e em corrida. A câmera mostra o piso da sala enquanto a folha gira. Há um filme com oito casas e pranchas das passagens à noite.

### BL-111.04 Assentar as casas no terreno visto da rua

Etapa E8.3 | Prioridade P1 | Estado Concluído | Arte e arquitetura. Depende de BL-111.01 e BL-111.03.

A câmera superior mostra a espessura do piso na parede sul. Apoiar cada planta sobre seu material estrutural e conservar a escadaria externa no retorno. Trocar o fundo chapado por uma vista discreta do quintal que corresponda à estação e à região, na posição real da soleira. Conferir o contorno dos anexos, o contraste do interior, o custo em memória, as dimensões da planta e os acessos nas 31 entradas.

Os [quintais por estação](evidence/e8_festivais/paisagem/interiores/entorno/README.md) entraram na campanha. Passaram 2.776 checagens em 248 vistas, com 40.417.360 pixels dos cômodos preservados. A maior das plantas usa 1,77 MiB de texturas adicionais para a alvenaria e a vista exterior.

### BL-112.03 Fazer a neve e as poças reagirem à passada

Etapa E8.3 | Prioridade P2 | Estado Concluído | Arte de movimento. Depende de BL-111 e BL-112.

Vincular as marcas à mesma fase do passo que orienta a animação e o som. Alternar pés, ajustar o espaçamento na corrida e projetar a sola no plano do chão. Restringir pegadas à neve e pequenos respingos às poças, conservando o piso seco. Diferenciar botas, patas e pés de Rony. Verificar a chegada em outro mapa, troca de estação, pausa, redução de movimento, passagem de moradores e limite de custo. Sem mudanças de regras ou de salvamento.

As [marcas das passadas](evidence/e8_festivais/paisagem/terreno/passadas/README.md) estão na campanha normal. Foram 214 checagens jogadas e mais 84 na prova de materiais, com filmes em três climas. O piso seco e a água aberta ficaram intactos. As marcas têm limite de 96 e acompanham a fase dos passos do protagonista.

### BL-111.05 Tornar os destinos visíveis entre copas e fachadas

Etapa E8.3 | Prioridade P1 | Estado Concluído | Arte e circulação. Depende de BL-111.

As [placas dos caminhos](evidence/e8_festivais/paisagem/casario/placas/README.md) têm pictogramas próprios, posição junto à via e profundidade medida ao pé do poste. Conferir placas e legendas nas rotas reais, preservar os vãos e acessos, verificar as quatro estações. As 204 medições de área visível passaram sem encobrimento. Após mover a placa oeste da praça, passaram as 50 verificações de percurso nos dois horários.

### BL-113.01 Reduzir as pausas nas travessias

Etapa E8.3 | Prioridade P1 | Estado Concluído | Engenharia e desempenho. Depende de BL-111 e BL-112.

Medir o tempo de preparar a região e desenhar o primeiro quadro de festas, mapas vazios e casas. Identificar os trabalhos repetidos, limitar retenção de texturas e coletar memória em um retorno prolongado. Repetir o mesmo percurso após cada correção. Preservar a disposição de recursos coletáveis, o estado dos NPCs e os pixels da imagem.

Na [prova de travessia](evidence/e8_festivais/paisagem/travessias/README.md), o tempo mediano do quadro de entrada caiu de 60,19 a 22,44 ms. O percurso foi repetido em modo sequencial, incluindo as cinco festas. Foram 128 travessias e 788.592 comparações de terreno e recursos. A memória de texturas no título caiu de 344 a 218 MiB. Na repetição final, com as casas mobiliadas e outra partida em execução, as medianas foram de 118,21 para 48,40 ms na chegada a uma região e de 26,34 para 20,39 ms na entrada nas casas. O retorno à rua teve variação pequena nos dois sentidos. O [primeiro cálculo de rotas](evidence/e8_festivais/paisagem/travessias/inicio/README.md) foi reduzido depois de 3.089.280 comparações sem diferença. Os picos de entrada ainda excedem o tempo de um quadro.

### BL-113.02 Verificar a memória das animações nos dispositivos

Etapa E8.3 | Prioridade P1 | Estado Concluído | Engenharia e dispositivos. Depende do BL-113.01.

A [primeira prova portátil](evidence/e8_festivais/paisagem/portatil/README.md) confirmou no Chrome e no Android emulado os recursos, a iluminação, o minijogo de cartas e o salvamento. A vara e as ferramentas ainda retêm grandes áreas transparentes. Ensaiar compactação preservando todos os pixels e a origem de cada movimento. Abandonar qualquer proposta que prejudique a aparência ou cause pausa perceptível no primeiro uso. Documentar as variantes avaliadas e repetir os percursos nos dois ambientes.

A [política de memória das ferramentas](evidence/e8_festivais/paisagem/portatil/ferramentas/README.md) conservou os quadros e a origem de cada ação e liberou 35,59 MiB de memória gráfica estimada. A [prova das cinco festas](evidence/e8_festivais/paisagem/portatil/festas/README.md) corrigiu uma sobreposição do botão de correr. Na [versão integrada](evidence/e8_festivais/paisagem/portatil/atual/README.md), passaram 171 verificações em cada ambiente com 3.087 recursos e 40 capturas. O desempenho em aparelhos físicos continua na etapa de avaliação por dispositivo.

### BL-113 Validar a experiência integrada

Etapa E8.3 | Prioridade P0 | Estado Concluído | QA e coordenação. Depende de BL-111, BL-112, BL-111.01, BL-111.02, BL-111.03, BL-111.04, BL-111.05, BL-112.01, BL-112.02, BL-112.03, BL-113.01 e BL-113.02.

Jogar as rotas comuns e as cinco festas com a nova paisagem, revisar capturas e animações, comparar desempenho, corrigir regressões e repetir os casos afetados. Registrar o tempo efetivo, as limitações das medições e as decisões de arte. Encerrar após concluir os critérios de todas as fases e a duração solicitada.

**Encerramento em 05/12/2026, às 20h30 de Brasília.** O [guia da E8](evidence/e8_festivais/entrega/README.md) reúne os percursos, comandos, imagens e limites. A série final de [dois anos completos](evidence/e8_festivais/longevidade/README.md) passou em 1.813 verificações após 111 noites e 18 festas, com os mesmos resultados das três séries de controle. A conferência de 17.949 arquivos confirmou que a versão jogada corresponde à do projeto. Passaram as [65 execuções Windows e dez Linux](evidence/e8_festivais/entrega/regressoes/README.md), as [28 provas da campanha](evidence/e8_festivais/paisagem/campanha/README.md) e as [342 verificações portáteis](evidence/e8_festivais/paisagem/portatil/atual/README.md). O [diário](evidence/e8_festivais/README.md) registra mais de 10 h 15 min incluindo as partidas de validação, excluindo a pausa e contando os trabalhos simultâneos uma vez. Permanecem os aceites humanos e em aparelhos físicos já previstos na E7. O custo inicial das rotas, os picos de travessia e a cadência do navegador continuam documentados para a revisão de desempenho por dispositivo.

## E9 · Interface e estabilidade

Início em 05/12/2026 às 22h10 de Brasília. O [diário](evidence/e9_interface/README.md) e a [direção permanente](27_direcao_permanente.md) orientam a etapa. As frentes de estabilidade, HUD, itens e menus avançam em paralelo. A investigação do processo aberto preserva os dados do jogador. Os pilotos de interface entram na campanha após comparação com a versão da E8. As validações desta etapa são independentes dos testes humanos adiados.

### BL-114 Eliminar o congelamento na antecipação de recursos

Etapa E9 | Prioridade P0 | Estado Concluído | Independente. A correção pode entrar assim que validada.

Preservar a sessão aberta e o progresso. Registrar a cadeia de espera a partir do processo, reproduzir em isolamento e verificar a causa no percurso do lago. Comparar correções sem alterar arte, movimento ou salvamento. Repetir sob mudanças de ritmo, cancelamento de antecipação e retorno ao título, com tempo limite externo e teste de progresso contínuo. Guardar somente evidência sanitizada.

[Relatório de diagnóstico e correção](evidence/e9_interface/estabilidade/README.md) e [prova de duração](evidence/e9_interface/estabilidade/registro/resistencia.json). Impasse reproduzido duas vezes. Mudança na campanha normal validada em 64 mil pares adversos, 14 travessias em perfis isolados dos dois salvamentos, 100 voltas e 400 chegadas no percurso. Imagens equivalentes e originais preservados.

### BL-115 Fixar os critérios de produção e levantar a interface

Etapa E9 | Prioridade P0 | Estado Concluído | Depende da direção de arte aprovada na E8.

Documentar as referências, o método de autoria, a câmera, a escrita, a experiência, os limites técnicos e a prova de conclusão. Vincular a direção aos pontos de entrada do projeto. Inventariar as telas pela campanha, registrar quem as abre, o que precisa ser lido e como se volta. Capturar estados normais e compactos antes de alterar.

[Direção permanente](27_direcao_permanente.md) vinculada às instruções de desenvolvimento. [Levantamento inicial](evidence/e9_interface/levantamento/README.md) com 93 capturas da campanha, medidas e pontos de abertura.

### BL-116 Definir materiais, tipos e componentes compartilhados

Etapa E9 | Prioridade P1 | Estado Concluído | Depende do levantamento inicial do BL-115.

Produzir piloto de uma página com a paisagem real atrás. Definir escala, materiais por uso, letras com acentos e símbolos, contraste, estados de foco, pressão e inatividade. Manter o texto fora das imagens e largura variável. Registrar procedência, custo e comparação em escala nativa. Provar a separação entre HUD, luz do mundo e modal.

[Materiais, letras e estampas](evidence/e9_interface/atelier/README.md). 84 regiões de desenho e 68 faixas de ilustração, verificações de contraste, glifos e composição. Comparação de custo de 320 aberturas e reserva limitada de vistas.

### BL-117 Recompor os instrumentos da HUD

Etapa E9 | Prioridade P1 | Estado Concluído | Depende de BL-115 e do piloto do BL-116 para integrar.

Conferir localização, hora, clima, recursos, tarefa, atalhos, avisos, pesca, combate e controles táteis. Preservar visibilidade do personagem e da pista de interação. Testar amanhecer, chuva, noite, mina, poucos recursos, slots vazios, troca de dispositivo e área segura. Verificar custo de atualização em movimento.

[Relatório e filme](evidence/e9_interface/hud/README.md). 2.640 configurações, 191 gestos, nove percursos. A ativação conjunta e nova prova na campanha integram o BL-123.

No modo normal, 191 verificações de entrada, 2.640 composições e 11 percursos de compatibilidade passaram. A HUD ocupa medianas de 12,05% no teclado e 22,03% no toque. A pescaria manteve a boia visível. [Registros](evidence/e9_interface/hud/registro/normal.json).

### BL-118 Construir o estojo de viagem e as telas de itens

Etapa E9 | Prioridade P1 | Estado Concluído | Depende de BL-115 e do piloto do BL-116 para integrar.

Manter uma mochila com sete atalhos livres, organização por arrasto, teclado, controle e toque, inspeção de item, equipamento e venda. Corrigir recortes no baú e na cozinha. Incluir coleção e reserva. Testar cancelamento, quantidade, falta de espaço, saldo, mudança de tamanho e restauração de foco e itens após salvar.

[Resultados da mochila e do comércio](evidence/e9_interface/mochila/RESULTADOS.md). 265 verificações de interação, 261 estados, nove configurações. A revisão continuada de transferências e persistência será na campanha normal do BL-123.

No [ensaio do jogo normal](evidence/e9_interface/mochila/RESULTADOS.md) passaram 219 verificações de mochila e casa, 55 de comércio e 24.165 de geometria em 261 estados. As três fileiras dos bolsos e os sete atalhos podem ser organizados. A última posição foi recuperada após salvar.

### BL-119 Rever a pausa, as opções e os controles

Etapa E9 | Prioridade P1 | Estado Concluído | Depende de BL-116.

Diferenciar continuar, levar algo, consultar e ajustar. Dar à pausa uma vista do lugar atual. Verificar o caminho de ida e volta em todas as ações, remapeamento, conflito, saída e confirmação, legibilidade na largura compacta e manutenção das preferências. Conferir a passagem do prólogo aos controles.

[Pausa, opções e comandos](evidence/e9_interface/opcoes/README.md). 1.176 formas de pausa, 26.346 verificações. Percursos gráficos de remapeamento e tela. Retorno de foco e atalho direcional ao mapa preservados.

A rodada da [campanha normal](evidence/e9_interface/resultado.json) passou nos dez roteiros e manteve as fontes estáveis durante a coleta. [Galeria](evidence/e9_interface/levantamento/galeria.html).

### BL-120 Encadernar o diário e dar voz aos encontros

Etapa E9 | Prioridade P1 | Estado Concluído | Depende de BL-116 e das regras narrativas do BL-115.

Cobrir missão ativa, pedidos voluntários, histórico, correio, pessoas, aniversários e conversas com retrato. A página deve responder quem pediu, o que fazer e o que mudou. Conferir variações por capítulo, textos extensos, três opções, leitura ampliada, foco, recusa e retomada sem antecipar revelações.

[Cadernos e conversas](evidence/e9_interface/escrita/README.md). 18 gravuras, 24 moradores, gestos por pessoa e correspondência com privacidade. Série de nove sessões e 1.211 estados. Repetição na campanha normal no BL-123.

O [lote de escrita](evidence/e9_interface/escrita/publica/resumo.json) foi repetido na campanha normal. Célia apresenta o pedido, recebe a entrega e a consequência aparece na horta. As opções de conversa e diário preservam o contexto e as vozes dos moradores.

### BL-121 Desenhar o atlas do vale e a carta da mina

Etapa E9 | Prioridade P1 | Estado Concluído | Depende de BL-116 e das plantas da E8.

Conferir a posição do jogador, as ligações reais, os pontos e a legenda da região e do piso. Diferenciar localização atual e seleção. Verificar áreas ainda desconhecidas, portas e travessia na direção indicada, escala compacta, texto ampliado e navegação por quatro dispositivos.

A carta geográfica e os arredores passaram por 12 entradas de superfície, 103 destinos, 24.347 posições intermediárias e 36 pisos em três expedições do Abismo. As rotas respeitam as quinas das galerias. [Provas](evidence/e9_interface/cartografia/).

No jogo normal, 3.371 verificações de cartografia, 136 vistas, traçado local sobre a malha caminhável e percurso completo de ida e volta à mina. [Relatório e limites](evidence/e9_interface/cartografia/README.md).

### BL-122 Harmonizar comércio, casa e páginas especiais

Etapa E9 | Prioridade P1 | Estado Concluído | Depende de BL-116. Coordenação com BL-118 e BL-120.

Inventariar as chamadas de painel genérico, atribuir material e hierarquia conforme a função. Priorizar comércio, criação, descanso, confirmações e leitura de histórias. Preservar a direção própria do título, do filme e dos jogos de festa. Verificar preço, saldo, ação desabilitada, recibo, cancelamento, listas longas e ofertas por região.

[Casa, plantio e oficina](evidence/e9_interface/casa/README.md) e [comércio](evidence/e9_interface/mochila/README.md). Plantas clicáveis e estoque nas receitas, confirmação de compra em todos os balcões. O conjunto será repetido na campanha normal.

Rodadas públicas aprovadas para [casa e mobília](evidence/e9_interface/casa/README.md), [sementes, cozinha e comércio](evidence/e9_interface/mochila/RESULTADOS.md) e páginas especiais na [galeria pareada](evidence/e9_interface/levantamento/galeria.html). A confirmação da compra foi estendida às mercadorias dos balcões.

### BL-123 Integrar e provar a experiência completa

Etapa E9 | Prioridade P0 | Estado Concluído | Depende de BL-114 a BL-122.

Repetir o percurso do congelamento, a bateria de menus, o calendário e uma campanha com progresso separado na versão de distribuição. Inspecionar as imagens em 1×, os retornos, a área segura e a acessibilidade. Comparar desempenho, memória e liberação de recursos em uso prolongado. Verificar os arquivos em desktop, navegador e emulação disponível. Registrar a fidelidade visual, os resultados, os limites de cada prova e o estado dos aceites humanos adiados. A conclusão depende dos resultados na partida.

Em 06/12 às 03h02 UTC, ativamos as páginas na campanha normal depois de corrigir um erro de foco que surgiu em 480 trocas rápidas. Começou a rodada de verificação pública. [Diário](evidence/e9_interface/README.md).

[Prova final da campanha](evidence/e9_interface/longevidade/RESULTADOS.md) com 112 dias e 18 eventos em cada versão. Os cinco sistemas de consulta e suas páginas internas preservaram consequências e progresso. [65 percursos de regressão](evidence/e9_interface/regressoes/README.md) e [781 verificações nos pacotes](evidence/e9_interface/portatil/README.md). A validação final detectou e resolveu a seleção de cena histórica no editor, a redução das letras no Android e o encerramento pelo botão Voltar. [Filme](evidence/e9_interface/filme/README.md), [galeria comparativa](evidence/e9_interface/levantamento/galeria.html) e [conferência](evidence/e9_interface/conferencia.json). Permanecem os aceites humanos e físicos da E7.

## E10 · Trilhas e sonorização da campanha

[Levantamento, prioridades e critérios de escuta](evidence/e10_sonorizacao/README.md). A direção parte das cinco composições e do som material das festas. A rotina da fazenda, a vida social e o perigo subterrâneo pedem repertório próprio e espaço para os sons das ações.

### BL-124 Inventariar o áudio da campanha atual

Etapa E10 | Prioridade P0 | Estado Concluído | Referência BL-107 e E9 publicada.

Localizar trilhas, variação, silêncios, ambientes, efeitos e estados da mistura na campanha normal. Registrar o uso compartilhado de sons, o que falta e as prioridades por situação. [Mapa e sonda](evidence/e10_sonorizacao/README.md).

### BL-125 Corrigir transições e proteger sinais de interação

Etapa E10 | Prioridade P0 | Estado Concluído | Depende de BL-124.

Abertura fria e retorno ao título seguem a mesma regra. Prólogo, festa e exploração entregam o áudio à cena seguinte. Visitas rápidas preservam continuidade. Mordida, perigo e dano mantêm legibilidade quando há efeitos simultâneos. Provar volume independente, foco, pausa, retomada e carregamento em perfil privado.

Concluído na campanha normal. O título e o prólogo separam a sessão de jogo. A música e o ambiente preservam controles independentes. A fisgada e o aviso têm prioridade sobre sons incidentais.

### BL-126 Compor a primeira manhã e sonorizar a rotina

Etapa E10 | Prioridade P0 | Estado Concluído | Composição depende de BL-124. Integração depende de BL-125.

Compor temas de Casa do Recomeço/fazenda e praça. Desenhar passos, solo, água, colheita e madeira com tomadas variadas. Gravar ida e volta pelo caminho, incluindo abrigo, diário, tempo claro e chuva. Validar composição, costura, transição, créditos e sincronismo pela comparação com a rotina atual e com a referência das festas.

Concluído na campanha normal. Fazenda, praça e casa têm composições próprias. Passos por material, cultivo e madeira usam tomadas variadas. [Registro de efeitos](evidence/e10_sonorizacao/efeitos/resultado.json).

### BL-127 Compor Aurora e distinguir os efeitos de mineração, combate e pesca

Etapa E10 | Prioridade P0 | Estado Concluído | Depende de BL-125. Integrar com o padrão de gravação e aprovação do BL-126.

Criar tema próprio para a Aurora, distinguindo exploração e ameaça. Atribuir timbres a minério, impacto, ruptura, queda, saque, aviso, golpe, dano e derrota. Concluir linha, boia, mordida, recolhimento, escape e rede. Validar pelo percurso completo com sons concorrentes e por uma passagem que termine sem captura.

Concluído na campanha normal. A Aurora tem faixa própria. A prova de ações passa por lançamento, mordida, recompensa, lascagem e quebra do cobre, espada no ar e com contato e dano recebido.

### BL-128 Dar paisagem sonora ao restante do vale

Etapa E10 | Prioridade P1 | Estado Concluído | Depende de BL-126 e BL-127.

Estender repertório a Lago/Brejo, Bosque/Verdelume, Pedra Clara e Abismo. Criar variações por contexto, interiores, dia/noite, clima, fauna, margem e fontes de ofício. Dar sons próprios a baú, mochila, comércio, portas, cozinha e marcos narrativos. Cada faixa, efeito e silêncio precisa fazer sentido no lugar e na história. Verificar aproximação, afastamento e reentrada em cada família.

Concluído na campanha normal. Nove arranjos ao todo e 29 gravações de ambiente e fauna. [Casas, clima, fontes e biomas](evidence/e10_audio/ambientes/README.md).

### BL-129 Validar e integrar a sonorização no jogo normal

Etapa E10 | Prioridade P0 | Estado Concluído | Depende de BL-125 a BL-128.

Comparar gravações com ganho pareado e as mesmas ações. Conferir sinais reconhecíveis, preservação das festas, níveis independentes, falhas de reprodução, arquivos exigidos e custo de memória e carregamento. Validar a campanha empacotada e atualizar créditos e backlog.

[Resultados e provas](evidence/e10_sonorizacao/producao.md). Os dois pacotes passaram 204 recursos. O Chrome reproduziu o filme, a fazenda e a retomada e ficou em silêncio ao voltar ao título. Os próximos playtests podem avaliar o equilíbrio dos timbres e a legibilidade em fones, mono e aparelhos físicos.
