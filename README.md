# Lunavale — Raízes do Amanhã

Uma aventura de ação e vida no campo sobre reconstruir um lar e devolver propósito à criação. Feita em **Godot 4.7.2 / GDScript / Compatibility**, em português, baseada na história original em `luna_vale_historia.md`.

Quem desenvolve o jogo deve começar pela [direção permanente](docs/27_direcao_permanente.md) e pelo [backlog único](docs/21_backlog_producao.md). A [E9](docs/evidence/e9_interface/README.md) está integrada à campanha atual. O [curta Cinco para a praça](docs/evidence/e9_interface/filme/cinco_para_a_praca.mp4) mostra a interface em movimento. A [galeria local](docs/evidence/e9_interface/levantamento/galeria.html) compara 31 situações com a versão anterior. A [investigação de estabilidade](docs/evidence/e9_interface/estabilidade/README.md) registra a correção do congelamento perto do lago.

O [fechamento da E1](docs/evidence/e1_closure_20261030/critical_path02.md) registra os aceites e a transferência do playtest humano de descoberta da mina para a E7.

**Jogar a campanha atual.** Na pasta principal do projeto, execute `./tools/play.ps1` no PowerShell ou `godot --path .` em um terminal com Godot 4.7.2. No editor, abra `project.godot` e pressione **F5** para rodar o projeto. As três opções usam `res://scenes/release.tscn` e o mesmo progresso de campanha nessa instalação. Se jogava a E1 pela abertura direta antiga, use `./tools/play.ps1 -LegacyE1` ou `godot --path . res://scenes/main.tscn` para continuar no perfil histórico. [Prova de abertura e perfis](docs/evidence/e9_interface/inicio/README.md)

**Começar ou continuar.** No título animado, **Nova história** começa com o filme sobre a volta ao vale. **Rever prólogo** permite assistir novamente quando há uma campanha salva. **Continuar** recupera seu progresso no perfil de distribuição. Se você jogava com `-E3Preview`, use esse mesmo parâmetro para retomar o save da prévia. Para abrir um save da versão histórica da E1, use `./tools/play.ps1 -LegacyE1`. [Partidas e diferenças entre perfis](docs/26_distribuicao.md)

**Sessões da E5.** Na pasta principal do projeto, use `./tools/play.ps1 -E5Playtest campanha-a` para abrir a campanha atual em um perfil separado. Escolha **Nova história** na primeira sessão e **Continuar** para retomar. [Perfis e guia do playtest](docs/evidence/e5_bl048_sessions/README.md)

**E6 concluída.** A rodada RC4 da `0.8.0-beta.1` abre a campanha pelo título e guarda o progresso separado da prévia. Os testes em Mac, Android físico e iPhone estão na E7. [Fechamento da E6](docs/evidence/e6_distribuicao/README.md) · [Pacotes e controles](docs/26_distribuicao.md)

**Refinamentos da E7 no código-fonte.** A campanha inclui a Mochila unificada, saídas nos limites, animais silvestres raros, manejo de árvores, clima, interiores e combate no Abismo. Os últimos ajustes também mudaram a feira, o cais, a leitura das placas e as conversas conforme lugar e horário. `-E7Playtest` abre a campanha em perfis próprios para observação. [Comparação jogada e imagens](docs/evidence/e7_comparativo_20_dias/README.md) · [Perfis e roteiro da E7](docs/evidence/e7_rodada_final/README.md)

Na Aurora e no Abismo, o comando de mapa agora abre a planta do piso. O Diário acompanha o estado da primeira colheita. [Capturas e resultados](docs/evidence/e7_bl072_orientacao/README.md)

**Ferramentas da E5.** Enxada, sementes, regador, picareta, vara e rede usam quatro vistas de ação no jogo normal e na prévia da expansão. Caminhada, corrida e mira conservam as oito direções. A revisão da picareta capturou 224 golpes nos quatro materiais e nos quatro formatos de rocha. [Capturas e matriz](docs/evidence/e5_bl049_pickaxe_matrix/README.md)

A prévia da expansão tem progresso próprio. O BL-023 reúne sete exteriores jogáveis, com caminhos, pontos de interação e referências no mapa. [Praça de Lunavale e revisão conjunta](docs/evidence/e3_bl023_praca01/README.md) · [Fazenda do Recomeço](docs/evidence/e3_bl023_fazenda01/README.md) · [Bosque dos Sussurros](docs/evidence/e3_bl023_bosque01/README.md) · [Lago Sereno](docs/evidence/e3_bl023_lago_sereno01/README.md) · [Brejo Manso](docs/evidence/e3_bl023_brejo01/README.md) · [Pedra Clara](docs/evidence/e3_bl023_pedra01/README.md) · [Verdelume](docs/evidence/e3_bl023_verdelume01/README.md)

Na prévia E3, Célia tem partida, caminhada, parada e repouso em oito direções, além do cumprimento na praça e do chá na cozinha. `./tools/play.ps1 -CeliaReview` abre a mesma animação em um progresso separado para testes. [Célia na prévia E3](docs/evidence/e3_bl025_celia_diagonal01/README.md#primeira-passada-e-integração-na-e3)

Bento também tem locomoção em oito direções na prévia E3. Ele entra na ferraria a pé, trabalha na bigorna e alterna com a bancada. `./tools/play.ps1 -BentoReview` abre uma sessão com progresso separado. [Bento na prévia E3](docs/evidence/e3_bl025_bento01/README.md#transições-e-integração-na-e3)

Os interiores do BL-024 são acessíveis pela porta de cada fachada. Em Brejo Manso, o abrigo de Rony fica junto à entrada oeste e a Casa das Marés abre após a adoção de Lume. Na praça de Lunavale, a alameda a sudeste do poço leva à cozinha de Dora. [Banca de Iara](docs/evidence/e3_bl024_iara01/README.md) · [Casa de Iara e Nara](docs/evidence/e3_bl024_lake_sisters_home01/README.md) · [Loja de Nilo](docs/evidence/e3_bl024_nilo01/README.md) · [Moradia de Nilo](docs/evidence/e3_bl024_nilo_home01/README.md) · [Viveiro de Verdelume](docs/evidence/e3_bl024_flora01/README.md) · [Posto dos Mineiros](docs/evidence/e3_bl024_otavio01/README.md) · [Abrigo de Rony](docs/evidence/e3_bl024_rony01/README.md) · [Casa das Marés](docs/evidence/e3_bl024_ema01/README.md) · [Cozinha de Dora](docs/evidence/e3_bl024_dora01/README.md) · [Casa de Dora e Téo](docs/evidence/e3_bl024_dora_home01/README.md) · [Ateliê de Mara](docs/evidence/e3_bl024_mara01/README.md) · [Arquivo de Amélia](docs/evidence/e3_bl024_amelia01/README.md) · [Casa de Amélia](docs/evidence/e3_bl024_amelia_home01/README.md) · [Sala de Lia](docs/evidence/e3_bl024_lia01/README.md) · [Moradias de Mara e Lia](docs/evidence/e3_bl024_mara_lia_home01/README.md) · [Oficina de barcos e redes](docs/evidence/e3_bl024_boats01/README.md) · [Observatório de Sora](docs/evidence/e3_bl024_sora01/README.md) · [Taverna do Lago e quarto de Sora](docs/evidence/e3_bl024_lake_rest01/README.md) · [Oficina de Davi](docs/evidence/e3_bl024_davi01/README.md) · [Moradia de Davi](docs/evidence/e3_bl024_davi_home01/README.md) · [Posto comunitário de Joana](docs/evidence/e3_bl024_joana01/README.md) · [Moradias de Ema e Joana](docs/evidence/e3_bl024_ema_joana_home01/README.md) · [Depósito de Rui](docs/evidence/e3_bl024_rui01/README.md) · [Pensão dos Trabalhadores](docs/evidence/e3_bl024_boarding01/README.md) · [Apiário de Verdelume](docs/evidence/e3_bl024_apiary01/README.md) · [Moradias em Verdelume](docs/evidence/e3_bl024_verdelume_home01/README.md) · [Escola Comunitária](docs/evidence/e3_bl024_school01/README.md) · [Abrigo cartográfico de Sol](docs/evidence/e3_bl024_sol01/README.md) · [Correio de Lunavale](docs/evidence/e3_bl024_post01/README.md) · [Descanso de Sol e Baltazar e revisão dos interiores](docs/evidence/e3_bl024_travelers01/README.md) · [Oficina de Reparos](docs/evidence/e3_bl024_clovis01/README.md)

**Save5 integrado e aprovado — 29/10/2026:** Game/World/Main preservam a versão e o contexto de cada exploração; saves V4 conservam pisos/ordinais, HP parcial, removidos e progresso ao migrar. V1 continua a geração padrão. **Importação + 80 suítes passaram no checkout normal**, com 755 fontes estáveis e relatórios anteriores restaurados. O [gate independente final](docs/evidence/e1_save5_20261029/compatibility_source01/normal_publication_QA01.json) aprovou a publicação em 1.770 verificações sem falhas; o ajuste posterior de retorno do comando canônico passou por [protocolo focal de oito casos](docs/evidence/e1_save5_20261029/compatibility_source01/shim_protocol_QA01.json). A [promoção exata](docs/evidence/e1_save5_20261029/publication_source01/promotion01.json) e as evidências anteriores permanecem recuperáveis. Nenhum novo minério, distribuição V2 ou exportação foi publicado. [Execução e limites](docs/evidence/e1_save5_20261029/README.md).

Em 21/10, BL-007.05 publicou a [grade de 32 pixels, seleção por célula e ocupação 1×1/2×2](docs/evidence/e1_tile_reference_20261021/README.md). A picareta afeta o bloco indicado inteiro e o movimento continua livre. O [incremento seguinte](docs/evidence/e1_natural_approach_feedback_20261021/README.md) entrega aproximação natural, apontamento por mouse/toque e limpeza de feedback entre mapas/sessões. A [regressão desse incremento](docs/evidence/e1_mining_family_20261021/full_publication04_retry01_gate.json) passou 66 suítes e importação com a nova mineração ativa, sem falhas ou avisos. O backlog distingue aprovação funcional e artística; esses resultados antecedem o fechamento da E1.

**Mineração 8×4 publicada e aprovada desde 24/10:** inicial, cobre, ferro e lunar possuem oito vistas próprias, com corpo compartilhado e ferramentas substituíveis. O [gate final independente](docs/evidence/e1_closure_20261024/full_family_matrix_QA01/RELEASE_gate01.json) encerrou BL-011.05 após arte, rig, matrizes, troca/rollback e importação + 70 suítes daquele snapshot. As [falhas humanas E/S de 23/10](docs/evidence/e1_closure_20261023/E_S_human_projection_reopen01/capture_preservation01.json) e os [estudos anteriores](docs/evidence/e1_closure_20261023/E1_progress_20261023_03.md) continuam históricos, superados pelas correções publicadas. A [referência de poses/cadência](docs/evidence/e1_stardew_mining_motion_20261021/reference_motion.md) orientou movimento; sprites e código de Lunavale são próprios. Combate, desgaste/quebra e drops físicos mantêm seus cartões; descoberta humana da mina pelo caminho inicial continua pendente.

As bancadas `./tools/play.ps1 -MiningProjectionReview E` e `./tools/play.ps1 -MiningProjectionReview S` preservam as bases E02/S03 que corrigiram os prints, com [prancha e limites](docs/evidence/e1_closure_20261023/E_S_physical_root_review02.md). Para testar a família completa aprovada em uma sessão com progresso separado, execute `./tools/review-mining-tiers-v3.ps1`: F1 inicial, F2 cobre, F3 ferro e F4 lunar. O jogo normal aberto por `./tools/play.ps1` já usa essa família; não é necessário entrar em uma bancada para receber a correção.

**Piloto de cobre 2×2 — 29/10:** a captura gráfica dos 12 acessos terminou com foco válido. Os testes funcionais e a integridade das 1.092 imagens passaram, mas a [revisão visual independente](docs/evidence/e1_copper2x2_20261029/runtime_art_QA01/GPU_review01/review01.md) reteve o piloto por golpes no vazio e faíscas deslocadas. BL-007.08 investiga o encaixe entre célula anunciada, gesto e superfícies; BL-012.03 fica bloqueado por esse reparo. A aproximação em seis condições foi diagnosticada sem alterar o jogo normal. [Resultados recuperáveis e limites](docs/evidence/e1_copper2x2_20261029/runtime_execution01/README.md).

Os checkpoints anteriores de [46 suítes](docs/evidence/e1_final_regressions_46/README.md) e [54 suítes/rig](docs/evidence/e1_regressions_54_20261021_native_rig/README.md) preservam suas fontes e escopos históricos. Os pilotos E/S/N de enxada encerraram BL-011.01; não significam família completa publicada.

**Animações no jogo normal —30/10:** dash próprio nas oito vistas, roupa frontal,64 paradas da corrida, enxada8×4 e semeadura8 estão publicadas. A [semeadura completa](docs/evidence/e1_seed_publication_20261030/final_gate01.json) foi aceita no Main normal:192casos/73guardas,1992capturas e importação+82suítes sem falhas, com fontes estáveis e relatórios preservados. O último grão continua visível até aterrissar; estoque vazio não cria grãos e a muda aparece no momento visual correto. Basta jogar normalmente, sem modo de revisão. Naquele incremento, a execução integral82 foi feita pelo wrapperv8 e o encaminhamento passou AST/preflight real. O comando padrão agora usa84, após a rega completa descrita abaixo.

Os regadores8×4 foram [aceitos no controlador privado](docs/evidence/e1_watering_family32_Main_20261030/independent_Main_review01/review01.json), com288casos funcionais e48capturados/99guardas. A [família completa foi instalada no jogo normal](docs/evidence/e1_watering_publication_20261030/activation_preparation01/activation_receipt01.json) após aprovação do suporte e da integração; as matrizes288/48, a revisão visual e a importação+84suítes foram aprovadas no [fechamento da publicação](docs/evidence/e1_watering_publication_20261030/final_gate01.json). A família funciona sem flag especial, e o comando padrão de testes agora usa essa bateria84. MineraçãoS+efeito×4, cicloSE/R2×4 e K2SW têm aceites restritos; contato, aproximações e alcance geral permanecem abertos. A [espada em oito direções e quatro níveis](docs/evidence/e1_sword_full_gate/local_sword_release01.json) também está ativa. Use **5** e **Espaço** ou **clique esquerdo**. O contato da mineração e os demais critérios do [backlog](docs/21_backlog_producao.md) continuam em produção. Os candidatos incompletos ficaram nas bancadas daquela revisão.

A [correção da roupa na corrida frontal](docs/evidence/e1_south_clothing_input_20261021/README.md) integra a base atual: a alça/bolsa permanece nas oito poses e nas transições com andar/repouso. A revisão no Main usou117 capturas; publicação, movimento e transições passaram nos retestes focados. Os ciclos antigos de picareta E/N foram retidos por falta de peso corporal e legibilidade. A reabertura posterior de BL-011.05 foi encerrada pela família8×4 aprovada e publicada em24/10; as fontes antigas permanecem preservadas.

A [aproximação até a base do minério no contrato anterior](docs/evidence/e1_copper03b_natural_approach_20261021/README.md) mostrou que o ponto único podia passar além da face. O pedido posterior de mundo em blocos substituiu essa autoridade de dano pela célula inteira. BL-007.04 verifica a aproximação/indicador nesse contrato atual; os estudos antigos continuam históricos.

O [protótipo restrito E de contato contínuo](docs/evidence/e1_mining_stroke_candidate_20261021/README.md) é um estudo anterior preservado, com corpo cinza de referência. Não governa o dano normal por tile nem determina a animação nova; perfis experimentais continuam fora do jogo normal.

Para experimentar os candidatos com os controles normais, use `./tools/play.ps1 -AnimationReview`: título e progresso separados, dash nas oito vistas, enxada inicial E/S/N e 64 entradas aceitas de parada da corrida (oito direções × oito quadros de soltura). F8 alterna os candidatos e o catálogo normal em repouso. As64 paradas e o dash já estão no jogo normal; a sessão preserva o progresso separado e os pilotos de enxada E/S/N. Os smokes posteriores à publicação confirmaram restauração dos64 estados do catálogo normal. [Escopo e evidências](docs/evidence/e1_animation_session/README.md).

A bancada `./tools/play.ps1 -MiningFamilyReview` preserva a revisão dos oito starters, com tamanho real/2×, pausa, repetição e avanço1/60s. É um artefato de revisão parcial histórico, sem mapa/progresso; os [limites daquela prancha](docs/evidence/e1_closure_20261023/starter_family_review01/PLAN.md) não descrevem a cobertura do catálogo normal atual, que já contém32 combinações aprovadas. A sessão de quatro tiers indicada acima permite testar o conjunto publicado.

Para examinar o piloto norte histórico isoladamente, use `./tools/play.ps1 -MiningNorthReview`: revisão N/inicial em repetição, tamanho real/4×, pausa e quadros; Espaço golpeia, P pausa, setas mudam pose, R alterna repetição e Esc fecha. [Fonte e escopo do piloto](assets/art/action_v6/mining_north_human_pilot02/README.md). O catálogo normal atual usa o norte aceito no conjunto8×4; esta bancada não é uma nova publicação ou teste da família inteira.

A [nova fonte própria de cobre 2×2](docs/evidence/e1_copper_large_20261029/coordination_acceptance02.json) passou a [compilação e o piloto funcional no motor](docs/evidence/e1_copper2x2_20261029/runtime_execution01/README.md): dano parcial, dois Continue, remoção e recompensa única, além de 12 aproximações/36 gestos nas oito direções. As capturas de contato e oclusão foram concluídas e o piloto foi retido por divergência visual, conforme BL-007.08. A montagem desse ensaio foi retida. A revisão posterior integrou o cobre 2×2 e encerrou o BL-012.03. [Publicação de 20/11](docs/evidence/e1_mining_promotion_20261120/README.md)

A [preparação estática da enxada para oeste](docs/evidence/e1_hoe_w_20261029/coordination_acceptance04.json) recebeu aceite restrito como fonte, com corpo, mãos e ferramenta separados. Rig, contato, ciclo e tiers W continuam pendentes; os 12 pares completos E/S/N são preservados.

## Jogar

O curta [Um ano de festas](docs/evidence/e8_festivais/entrega/filme/README.md) mostra as cinco festas em 2 min 10 s de jogo, com música e som. O [caderno da E8](docs/evidence/e8_festivais/README.md) reúne as referências, as decisões de arte, as mudanças da paisagem e os testes de percurso.

Para visitar as festas em um progresso separado, abra o [roteiro ilustrado](docs/evidence/e8_festivais/passeios/README.md) com `./tools/play.ps1 -FestivalTour todos` no Windows ou `bash tools/festival.sh todos` no Linux. Escolha a parada e chegue na abertura. Ao voltar, você pode retomar a visita ou criar uma cópia para a edição do ano seguinte.

Na pasta principal do projeto, execute `./tools/play.ps1` e escolha **Nova história** ou **Continuar**. Se o seu progresso está na prévia da expansão, execute `./tools/play.ps1 -E3Preview` para voltar a esse perfil. Os pacotes da RC4 ficam em `builds/e6/rc4/`. [Perfis e pacotes](docs/26_distribuicao.md)

Para jogar a prévia da E2, execute `./tools/play.ps1 -E2Preview` e escolha **Nova história**. Caminhe até a porta da Casa do Recomeço para entrar. Na praça, a ferraria de Bento fica a oeste e a casa de Célia com estufa fica ao norte. As portas funcionam ao caminhar sobre a soleira. Pela saída sul da praça, siga ao Bosque dos Sussurros e atravesse o arco no caminho para o Brejo Manso. Rony indica Pedra Clara, ao norte da praça. Em Pedra Clara, siga a via de pedra e os trilhos até a Mina da Aurora. Segure **Shift** para correr. A prévia tem partida e preferências próprias.

A primeira versão será solo para desktop, Web, Android e iOS, conforme decisão de Sammy. Cooperativo e romance ficam para expansão. A base usa GDScript e Compatibility. O backlog registra os aceites de plataforma da primeira versão. [E7](docs/21_backlog_producao.md#e7-revisão-final-e-escopo-condicionado)

Para observar descoberta sem mexer no progresso pessoal, execute `./tools/play.ps1 -DiscoveryPlaytest`. Esse modo abre o título e a campanha normais em um slot separado e persistente; não concede itens, flags ou localização. Para observar o caminho inteiro, escolha **Nova história**. Use as pistas do jogo até voltar à superfície antes de ler as instruções de percurso abaixo. A placa e os trilhos da Mina da Aurora já estão no jogo normal. [Validação](docs/evidence/e1_discovery_next_gate/local_wayfinding_release01.json)

## Controles

| Ação | Teclado / mouse | Controle |
|---|---|---|
| Mover | WASD ou setas | Analógico esquerdo |
| Interagir | E / botão direito | A |
| Usar ferramenta / atacar | Espaço / botão esquerdo | X |
| Trocar ferramenta | 1–7 / Tab / roda | RB |
| Correr | Segurar Shift | Segurar L3 |
| Esquivar | Ctrl | B |
| Comer ensopado | Q | LB |
| Mochila | I | Y |
| Escolher sementes / ver estações | C | Pela mochila |
| Diário | J | Select |
| Mapa | M | Abrir pelo diário |
| Pausa / fechar janela | Esc | Start |

Enxada, sementes, regador, picareta, espada, vara e rede ocupam as sete posições da barra. Menus aceitam mouse, setas e confirmar. As ações de controle estão mapeadas, mas nenhum gamepad físico foi testado nesta máquina.

No toque, use o analógico e os botões Usar, Interagir e Esquiva; segure Correr. Mochila, Diário e Pausa ficam no alto. Toque nas ferramentas da barra para selecionar; toque novamente nas sementes para escolher o cultivo. Na pesca, solte Usar após lançar e pressione novamente quando a boia afundar. A exibição dos controles pode ser escolhida em Opções.

Selecione **4 + Espaço/clique esquerdo** para usar a picareta, inclusive no vazio. O indicador mostra a célula selecionada: mire uma célula vizinha com o mouse ou toque nela; mover o personagem volta à mira direcional. Teclado/controle usam o vizinho à frente em oito direções. Só um minério compatível nesse bloco, sem parede bloqueando, recebe o efeito. Enxada, sementes e regador compartilham a escolha de bloco e executam gestos fora de alvos válidos. Vara em terra não inicia pescaria nem cria peixe. Materiais soltos, baús e colheitas usam **E/clique direito**. Efeito recusado não cobra energia nem dá itens; picareta e agricultura cobram no contato válido. Ações canceladas antes dele não cobram o golpe. A nova arte das ações continua em BL-011.

A corrida tem animação própria nas oito direções e não gasta energia. A mochila traz categorias, detalhes, consumo, ferramentas e habilidades; Nilo e a caixa da fazenda permitem vender quantidades escolhidas. Música, efeitos e tela cheia ficam em **Opções**; as preferências são salvas separadamente do progresso.

## Primeiros passos

1. Saia da fazenda pelo leste e fale com Célia na praça. Abra **J** e conclua a primeira missão para ler a próxima página.
2. Nos canteiros da fazenda, use **1** para preparar, **2** para plantar e **3** para regar; **Espaço** executa cada ação no espaço à frente do personagem. Aponte com o mouse se preferir.
3. Caminhe até a porta para entrar em casa; interaja com a cama para dormir. Regue no segundo dia e durma novamente; então use **E** para colher os nabos maduros. A chuva também conta como rega. Missões não têm prazo.
4. Conheça Bento em Lunavale e Iara no Lago Sereno. O Bosque fica ao sul; Rony está no Brejo Manso, a leste do Bosque.
5. Após conversar com Rony, siga as placas para Pedra Clara, ao norte de Lunavale. No nordeste, a **Mina da Aurora** tem boca de caverna, lanternas, trilhos e placa com o nome. Caminhe pelos trilhos para entrar; as escadas também funcionam pelo movimento. A entrada fechada explica a condição necessária. Bento melhora equipamentos; leve comida e observe os avisos antes dos golpes.

O diário traz a localização e os materiais de cada objetivo. Há viagem rápida para locais já visitados. Na chegada da mina, **E** abre a escolha opcional de elevador para andares conhecidos; caminhar pela ascensão retorna à superfície. Recursos se renovam após descanso. A fome reduz desempenho, sem causar morte; a energia se recupera naturalmente. Uma derrota preserva os itens e cobra no máximo 50 ouros pelos cuidados.

## O que esta versão contém

- 18 capítulos com diálogos, final e continuidade após a campanha; 24 moradores e 12 pedidos secundários.
- Rotinas dos moradores por horário e chuva, com caminhos físicos e posições mantidas durante a sessão. Gostos individuais, aniversários, um presente diário por pessoa e 48 encontros de amizade com escolhas e lembranças persistentes.
- Sete mapas externos conectados, dois interiores caminháveis, 12 pisos procedurais da Mina da Aurora, três guardiões, três santuários com sequências de memória e um Abismo procedural após o final.
- Seis cultivos com estações e rebrote quando aplicável, quatro refeições preparáveis em lote, comércio, galinha e gato Lume. Duas casas com cama, cozinha e baú próprio; reformas ampliam a casa principal.
- Cinco habilidades, três melhorias de equipamento, combate em tempo real, esquiva, comida e energia regenerativa.
- Pescaria no cenário: lance, espere a boia afundar e recolha; rede que desce sobre o inseto para capturá-lo. Caderno de 16 espécies condicionado a região, horário e chuva.
- Transições automáticas nas bordas das estradas; colisões nas bases de casas, troncos e pilares dos arcos, com ordenação de profundidade e transparência gradual quando o cenário encobre o jogador.
- 24 NPCs com identidade própria. Herói, Rony e Clóvis usam repouso e caminhada em oito direções; o herói também tem corrida, dash, golpe e rega com equipamentos separados do corpo. Os outros 22 moradores ainda usam quatro direções; a auditoria de repouso e os limites estão documentados.
- Menus de início, pausa e opções; mochila com grade, categorias, ordenação e ações reais; ícones próprios para os 33 itens e barra ilustrada das sete ferramentas. Equipamentos mostram seus quatro níveis visuais.
- Música e efeitos originais sintetizados, pixel art original de personagens/casas e cenários adaptados do acervo de Miaupocalipse do usuário.
- Save versionado, validação de dados e cópia de segurança. Na Web, os saves pertencem ao navegador e à origem usada; não são compartilhados com o executável Windows.

O escopo atual usa seis cultivos, seis receitas totais e rotinas locais simples dos moradores. Romance, cooperativo, calendário completo de festivais, interiores dos demais edifícios, mais culturas/receitas e animações adicionais de trabalho e interação precisam de produção adicional. Os santuários são enigmas de interface, não dungeons independentes extensas. A entrada de caverna desta revisão é um blockout funcional; o cenário conserva assets incompatíveis em revisão. BL-011.05 concluiu a família de mineração publicada em 24/10. O encaixe visual com o novo cobre2×2 está em BL-007.08, sem invalidar automaticamente a família anterior. As demais famílias de ferramentas, o contorno de seleção sobre o ator e a integração visual consolidada continuam em BL-011.02/04.

Nilo e Flora vendem as novas sementes. Use **C** ou **Selecionar para plantar** na mochila. Fora da estação, cultivos aguardam sem morrer; tomate, milho e baga lunar rebrotam após a colheita. Nabos crescem o ano inteiro para preservar a campanha. O computador da infância agora fica dentro da casa principal.

Para pescar, equipe a vara no atalho que escolheu, aproxime-se de uma margem ou píer e lance. Quando a boia afundar, recolha com Espaço, clique ou X. Esc recolhe a linha vazia. Para capturar um inseto, equipe a rede, aproxime-se e golpeie quando ele estiver no alcance do aro. Você pode caminhar e correr em oito direções. O uso das ferramentas escolhe uma das quatro poses cardeais.

## Documentação

- **[Backlog único e ordem de produção](docs/21_backlog_producao.md)** — fonte vigente das próximas etapas, relatos abertos e critérios de passagem.
- [Resultado do primeiro lote E0 e limites](docs/evidence/2026-10-20_e0_resultado.md)
- [E0: acesso à mina por entrada normal](docs/evidence/2026-10-20_dungeon_input.md)
- [E0: ferramentas, contratos e limites](docs/evidence/2026-10-20_tools_and_handoff.md)
- [E0: capturas nativas e fixtures](docs/evidence/e0_review.json)
- [Revisão 0.6: pessoas, encontros e lembranças](docs/19_revisao_06.md)
- [Elenco social, gostos e conversas](docs/18_elenco_social.md)
- [Rotinas, rotas e desempenho dos moradores](docs/20_rotinas_npc.md)
- [Revisão 0.5: cultivos e vida dentro das casas](docs/17_revisao_05.md)
- [Plantas e colisões dos interiores](docs/16_interiores.md)
- [Revisão 0.4: corrida, menus e inventário](docs/15_revisao_04.md)
- [Revisão 0.3: movimento e equipamento modular](docs/14_revisao_03.md)
- [Filmagem e verificações de movimento](docs/12_qa_movimento.md)
- [Composição dos sete exteriores](docs/12_composicao_dos_exteriores.md)
- [Auditoria de repouso dos moradores](docs/13_auditoria_de_idle_dos_npcs.md)
- [Plano de construção](docs/00_plano_de_construcao.md)
- [Bíblia de mundo e elenco](docs/01_biblia_do_mundo.md)
- [Campanha e diálogos](docs/02_campanha_e_dialogos.md)
- [Sistemas e balanceamento](docs/03_sistemas_e_balanceamento.md)
- [Arquitetura e produção](docs/04_arquitetura_e_producao.md)
- [Direção de arte](docs/05_direcao_de_arte.md)
- [Áudio original](docs/06_audio.md)
- [Conteúdo implementado e limites](docs/07_conteudo_implementado.md)
- [Revisão 0.2: jogabilidade, animação e validação](docs/10_revisao_jogabilidade.md)
- [Elenco visual e animações](docs/08_elenco_visual.md)
- [Pesca e captura](docs/09_pesca_captura.md)
- [Validação histórica da versão 0.1](docs/08_validacao.md)
- [Origem das artes e prompts Imagegen](assets/art/PROVENANCE.md)

## Desenvolvimento e testes

```powershell
# Detecta Godot no PATH; ou passe -GodotPath C:\caminho\Godot_console.exe
./tools/play.ps1
./tools/test.ps1
```

Scripts de teste podem ser executados individualmente com `godot --headless --path . --script tests/test_state.gd` (substitua `godot` pelo executável instalado). Os testes isolam seus saves do progresso do jogador.

O teste de campanha é um controlador automático: navega pela malha de colisão, interage e aciona os botões reais. Não concede recursos ou flags de história. Ele comprova uma rota funcional, mas não mede diversão, legibilidade em todos os dispositivos ou tempo típico de uma pessoa jogando.

O save fica em `user://lunavale_v1.json`, com `.bak` na mesma pasta. No Windows a pasta base é `%APPDATA%/Godot/app_userdata/`, sob o nome do jogo. O motor salva a cada minuto de jogo, nas transições, ao descansar e em marcos importantes. O menu permite salvar manualmente. Nenhum teste usa o slot real do jogador.

As opções ficam em `user://preferences.cfg`. As suítes também isolam esse arquivo. Save v4 lê v1/v2/v3/v4, preserva dano parcial e identidade dos pisos e guarda recompensas excedentes. A mochila permite consultar/recolher o que ficou guardado. Versão futura desconhecida é recusada sem substituir os arquivos; mudança incompatível de gerador preserva uma cópia e recupera na entrada segura. As revisões em `test-results/revisao_06.html`, `revisao_05.html` e `revisao_04.html` são históricas; evidências selecionadas de 20/10 estão em `docs/evidence/`.

O teste novo de dungeon percorre título → Rony → mina → piso 2 → salvar/continuar → superfície com eventos reais de teclado, sem escrever posição nem conceder flags. Ele conhece geometria e destinos, portanto não comprova descoberta por um jogador sem ajuda. A matriz de ferramentas usa fixtures explícitas de alvo e estado. Capturas não substituem revisão das animações em movimento. A próxima passagem de etapa exige os critérios do backlog, além de regressões verdes.


### Revisão da mineração em desenvolvimento

Para experimentar a picareta própria de Lunavale ao norte dentro do jogo, execute:

```powershell
./tools/play.ps1 -MiningNorthPlaytest
```

Esse modo abre uma campanha com progresso separado e usa a candidata somente em norte/picareta inicial; as demais vistas e níveis continuam usando a versão normal. As teclas e missões são as do jogo. Para comparar quadros, pausar e reduzir a velocidade na bancada visual, use `./tools/play.ps1 -MiningNorthReview`. Não é necessário exportar o jogo.

O [backlog único](docs/21_backlog_producao.md) mantém os critérios pendentes: outras vistas, quatro níveis de equipamento, composição, pegadas e validação da família antes de publicação. O piloto N passou na revisão focal de Main; isso não encerra BL-011.05 nem representa aceite visual do usuário.

A candidata sul está disponível em bancada com `./tools/play.ps1 -MiningSouthReview`; passou na revisão dos dois ciclos e no piloto focal dentro do cenário. Esse modo também não altera a publicação normal.

Para testar a candidata sul dentro do jogo, use `./tools/play.ps1 -MiningSouthPlaytest`. O piloto passou na revisão focal com pedra/vazio nos dois catálogos, mantendo progresso separado; somente sul/picareta inicial usa a candidata.

Para testar as candidatas sudeste e sudoeste dentro do jogo:

```powershell
./tools/play.ps1 -MiningDirectionPlaytest SE
./tools/play.ps1 -MiningDirectionPlaytest SW
```

Cada comando abre uma sessão com progresso separado, usando a candidata apenas na direção escolhida e na picareta inicial. As demais vistas e melhorias usam o catálogo normal. Os dois pilotos passaram na revisão focal; isso permite experimentar e dar feedback sem publicar a família incompleta. Não há exportação nem alteração do seu progresso normal.
