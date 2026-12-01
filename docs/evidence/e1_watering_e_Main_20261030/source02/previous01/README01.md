# BL-011.02 — piloto Main da rega E starter

**Fonte pronta, execução nativa e revisão óptica pendentes.** O autor não executou Godot. O ciclo rebaseado02, aceito no gate de fonte, permanece literal. Este piloto não publica nada no jogo normal e não amplia vistas ou materiais.

## Integração mínima de apresentação

`tests/review_main_watering_east01.gd` herda o Main normal e sobrescreve somente `draw_semantic_action`. Primeiro ele usa a composição normal do corpo/regador; depois acrescenta a água procedural nas chaves6/7. O ponto de saída vem de `SemanticRenderer.prepare(...).working_edge`, que é o bico elevado; a aterrissagem vem de `contact_expected`, o Q25 canônico do chão. A lata nunca é esticada ou movida até o piso. Sua distância ao chão é esperada, não um erro de picareta nem autoridade para efeito.

O padrão de gotas usa o relógio da ação congelada, não hora de parede, slot atual, material selecionado depois ou um novo relógio. Some nos preparos, depois290ms, no idle e no cancelamento. Pausar durante o fluxo deve congelar também as gotas. O efeito no solo e seu custo continuam exclusivamente nas funções normais Main/Game. Não há override de começo, contato, cancelamento, dano, energia, relógio ou `_draw` inteiro.

O harness adiciona somente o candidato `watering/right/starter` à cópia em memória do manifest semântico, preservando outros dados normais, e marca explicitamente `semantic_motion_preview`. Ao terminar, recarrega e compara o manifest normal integralmente. Nenhum JSON normal é escrito. Slot/material/facing são capturados pelo Main normal; o piloto não usa a seleção nova para mudar o desenho no meio da ação. A prova não modifica o catálogo em memória durante a ação nem pretende testar esse adversário adicional.

## Casos e oráculos

Default: nove casos,3taxas30/60/144×válido/vazio/incompatível, com duas regas por caso. Há entrada real pelos botões Nova história/Abrir a porta, depois uma arena de controle explicitamente limpa. O spawn é declarado; a aproximação de60Hz e o facing vêm de input real. Só depois é ajustado o delta da ação para a taxa do caso. Essa arena não é um passeio visual pelo mapa final.

No caso válido, o alvo nasce intocado. O jogador de teste usa tecla1+Espaço para arar e tecla2+Espaço para plantar. São as transações normais, com custo3+3 e uma semente consumida; nenhuma chamada direta a `Game.water`, `Game.farm_action` ou montagem manual de plot aprova a água. Em seguida usa tecla3+Espaço para regar. A primeira rega deve marcar o solo e custar3 em210ms; a segunda não pode repetir efeito/custo. O vazio é solo da fazenda ainda não preparado; o incompatível é uma pedraHP20 fora da fazenda. Ambos devem permitir o gesto completo, sem efeito/custo. O inventário e a pedra continuam intactos durante rega.

O oráculo independente de energia/rest/regen foi derivado do sucessor aceito de enxada: acumula expectativas próprias por tick, usa os contratos literais210/420ms e3energia e verifica a observação a cada passo. Não usa `spend_energy`, `farm_request`, o relógio Main ou o helper de render para produzir o resultado esperado. A recuperação700ms, fome, buff, capacidade e créditos discretos de regeneração continuam conferidos, inclusive na segunda rega. Preparações reais e fixture são registradas por caso.

Oito guardas adicionais: troca de slot/material/facing e aperto repetido durante ação; pausa antes do contato; pausa durante fluxo; cancelamento pela API normal de região; zeroenergia depois do cultivo real; fronteiras209999/210000/289999/290000/419999/420000µs; salvar/carregar progresso privado após rega real; e cancelamento pelo botão Menu principal. O cancelamento por região é identificado como prova de API, não passagem física por portal. Só o guarda de energia introduz a fixture adversária energia0/rest30 depois de preparar/plantar, de forma explícita.

O harness confere pose, densidade, duas pegas quando ativas, intent capturado e aterrissagem separada do centro da célula. No GPU, verifica também que a função real de desenho foi chamada e que a emissão gráfica ocorre apenas na fase de fluxo. Salva viewports960×540 originais a cada atualização de simulação selecionada, com posição/câmera e metadados; não retima nem acompanha o ator na imagem. O cartão final de decoder é separado dos frames ativos. Essas capturas não medem FPS em tempo real.

## Integridade e limites

`source_freeze01.json` registra os transitivos concretos de scripts, assets, cenas e classes globais da rota normal + piloto. Metadados históricos de revisão e relatórios não são dependências de execução e ficam fora dessa travessia. A primeira tentativa de travessia ampla de metadados foi interrompida antes de escrever manifest; seu leitor está em `source_graph_attempt01/`. A versão final limita os diretórios de runtime e guarda o próprio freeze separadamente, evitando um hash autorreferente. O harness verifica cada pin e compara hashes antes/depois. Cache `.godot`/imports não é fonte pinada; importar não é executar a suíte.

Todo progresso pertence a uma pasta privada exclusiva `user://watering_east_current_*`, instalada antes de criar Main. O teste recusa outro dono de override, nunca lê o save pessoal, restaura o override e preserva o arquivo privado para reprodução. Há teardown normal da cena/áudio. O relatório não deve ser chamado aprovado sem retorno nativo e consoles estritos sem erros/avisos.

Para GPU, o handoff propõe somente três casos válidos, um por taxa, mais os guardas sem imagens. Isso limita volume sem alegar cobertura gráfica dos outros seis casos. A rodada funcional default cobre os nove. O próximo revisor deve abrir imagens integrais e observar preparo, peso, bico/água, recuperação e a troca para o idle normal. Mesmo usando o mesmo PNG de identidade, o canvas96×84 da ação e64×64 do idle normal passam por arredondamentos de raster distintos; essa emenda exige julgamento da imagem real do Main.

Sem aceite artístico Main, tiers, outras vistas, terreno final, publicação ou conclusão de E1 neste handoff.
