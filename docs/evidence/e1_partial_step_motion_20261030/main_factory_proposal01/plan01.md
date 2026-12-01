# Fábrica de World e próximo diagnóstico R2 — proposta somente

Nenhum `.gd`, Core, Main, World ou catálogo normal foi escrito neste lote. Os textos `.gd.txt` não são scripts carregáveis nem foram compilados. A aplicação aguarda dispatch da coordenação depois dos gates correntes de sementes/rega.

## Alteração mínima proposta em Main

O patch literal troca apenas `world = WorldScript.new()` por `world = create_world()` e acrescenta a função `create_world() -> ValeWorld`, cujo retorno padrão continua `WorldScript.new()`. A função fica antes de `setup_inputs`. Não copia `_ready`, não troca um World já configurado e não altera sua ordem de inicialização, ligação à arte, camada, filhos, navegação ou referências das rotinas.

`factory_recipe01.json` conserva os hashes do Main atual e do resultado previsto com CRLF preservado. Se o Main mudar legitimamente nos gates anteriores, a coordenação deve rebasear as duas edições e gerar outro hash; não sobrescrever mudanças alheias nem usar o hash antigo como autorização de patch. O teste padrão continua criando exatamente um `ValeWorld`; somente o Main opt-in retornaria `world_partial_step01.gd` pela fábrica.

## Fonte R2 própria e ligação correta

`cell_reach_r2.proposed.gd.txt` é clone literal do R8 puro, com duas diferenças: raio2 e schema próprio `review_only_cell_reach_R2_binding02`. Não conhece ocupante, World, PNG, alvo visual ou recompensa. O schema R8 anterior não pode validar uma ligação R2.

`ReviewMainR2_SE02.proposed.gd.txt` herda diretamente do Main normal. Não depende do ReviewMainR8 nem de seu sidecar. Tem três overrides de alcance (`begin_tool_action`, `mining_preview`, `mining_target_cell_snapshot`) e dois leitores de ligação (`r2_snapshot`, `r2_binding_snapshot`), além da fábrica e dos dois overrides de apresentação SE.

O ponteiro bruto solicitado precisa ser congelado: o WorkIntent deliberadamente não guarda um ponteiro distante recusado, então olhar apenas seu `pointer_point` depois permitiria fallback indevido. A proposta usa contexto R2 próprio em duas etapas:

1. Antes da chamada síncrona a `super.begin_tool_action`, registra uma admissão provisória do intent recebido e ponteiro bruto. Durante essa chamada, o Main atribui `active_work_intent` e chama o preview virtual; só uma admissão com `RangeR2.matches` do intent ativo pode atendê-lo.
2. Ao retornar com sucesso, cria a ligação final a partir do **active_work_intent realmente comprometido por Main**, mantendo o mesmo ponteiro solicitado. A admissão é apagada. Falha ao iniciar preserva a ligação anterior. Não reconstrói o intent com `work_sequence+1` depois do compromisso.

Admissão atual tem precedência sobre uma ligação de sessão antiga com sequência/origem coincidentes. Toda leitura ativa revalida identidade, origem, região e decisão pelo R2 puro. As cópias entregues ao observador são profundas. Durante repouso, o preview é ao vivo. Cancelamento herdado esvazia o intent ativo; uma ligação antiga fica inerte e não pode selecionar um alvo de outra sessão. Não se altera intent, captura da família, tier congelado, relógio, efeito, custo, resolução de HP ou concessão de loot.

## Apresentação SE limitada ao contato

A proposta reutiliza o cache puro SE02 aceito. `_se02_active` restringe hero/picareta/SE/starter/47px e a chave2 da família publicada. Os corpos e ferramentas dos outros quadros continuam no caminho normal. `draw_semantic_action` desenha os comandos existentes; `semantic_mining_layers` usa o alvo comprometido apenas para ordenação e partição. Não move a pose até a pedra, muda Q25, alonga a picareta ou consulta alpha para permitir dano.

O observador de metal/pedra deve ficar no harness como medição independente usando o witness puro já existente e os comandos reais; não é callback de gameplay. Registra também a partição realmente aplicada e os efeitos normais. Este primeiro diagnóstico mantém FX herdada: não confundir um contato melhor com aprovação do posicionamento das faíscas. A mudança instantânea K1/K2/K3 do still continua um enxerto diagnóstico, não aprovação do ciclo inteiro.

## Primeiro ensaio Main após autorização

Proposta inicial de nove sessões privadas: SE × `centro`, `primeiro R2 elegível`, `primeira colisão` × ações30/60/144Hz. A navegação inicial continua a60Hz e112px/s, como os diagnósticos anteriores. É uma matriz3taxas de ação, não3×3 de navegação e ação. A simulação World anterior já variou taxas/velocidades, mas não substitui futuras provas Main dessas combinações.

Cada sessão abre título/prólogo por InputEvent, mantém todos os inimigos/recursos gerados e o piso V2 real. A instalação dos dois perfis de cobre é a mesma revisão isolada anterior, sem mudar IDs, HP ou distribuição. Caminha do spawn até a célula externa pela rota normal, vira SE por movimento e registra a posição realmente atingida. Não posiciona o herói para acertar uma arte.

- **Centro:** usa apenas a aproximação inicial e inicia o gesto; o esperado é R2 recusado, sem custo/dano/recompensa, com gesto livre e entrada legível na interface.
- **Primeiro R2:** desde a mesma rota, avança por input e para na primeira elegibilidade, sem escolher um instante posterior mais conveniente. Consulta depois o ocupante da célula realmente escolhida e exige o cobre esperado; não corrige célula ou espera por outro alvo.
- **Colisão:** avança por input até a primeira restrição real do movimento, conserva a célula/heading observados e testa o golpe. Se a célula/raio não atender ao cenário esperado, retém o caso, sem deslocar o ator ou relaxar a regra.

O cronograma independente deve usar os valores publicados SE475ms/contato190ms, não o default genérico420/210 de ActionDefinitions. Registrar K1 anterior, K2 e K3 posterior com viewports originais, incluindo os três rates de ação: até27 imagens para os nove tripletos. O esperado nos dois casos próximos deste recorte de navegação é HP2→1 e custo4 único, sem loot de minério parcial. O contato geométrico e o gap de pixels são resultados observados, nunca condições de dano.

Guardas mínimas antes de ampliar: ligação final igual ao intent ativo/pendente; preview inicial com ocupante correto já dentro do compromisso; ponteiro distante não vira fallback; movimentar ponteiro/slot/tier/facing durante a ação não muda o compromisso; tentativa recusada de começar outra ação preserva a ligação ativa; pausa congela e retoma; cancelamento por mapa/título e nova sequência não reaproveitam contexto antigo. Guardar progresso apenas no namespace privado e restaurar os catálogos normais.

## Limite já conhecido do World

O ensaio World registrou6002 verificações sem falhas e324 aproximações. Em312, a primeira restrição ainda tinha a célula R2 elegível do minério; em12 casos (diagonais,30Hz,420px/s), o deslizamento por eixo mudou a seleção para outro quadrante do mesmo minério e a distância à **nova célula** recusou R2. A primeira elegibilidade existiu antes. Esses dados não significam minério inacessível, tampouco aprovam a experiência de chegar ao bloqueio. O próximo foco Main é deliberadamente menor; não encerra a cobertura global de alcance, dash, outras vistas/tamanhos, arte ou BL-007.08.

## Ordem de execução

1. Coordenação termina os gates de sementes/rega e autoriza editar fontes.
2. Rebaseia/aplica a fábrica mínima; confirma o World padrão na inicialização/Continue e a propriedade normal de rotinas.
3. Materializa os textos R2/ReviewMain em novos caminhos de revisão, sem tocar R8/S4 anteriores; compila e testa os bindings puros.
4. Executa os nove casos Main novos em headless, depois as capturas; revisão independente do contato/seleção/FX e limites reais.
5. Só depois decide se a hipótese merece expansão. Não publica alcance, World ou família parcial por causa deste plano.
