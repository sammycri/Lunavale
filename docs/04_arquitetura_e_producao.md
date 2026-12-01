# Lunavale — Arquitetura e produção

**Sequência vigente em 20/10/2026:** prioridades, contratos entre frentes e critérios de passagem são mantidos no [backlog único](21_backlog_producao.md). O texto abaixo é o design inicial; sinais, schemas e mínimos artísticos propostos não devem ser confundidos com a implementação atual nem substituir a revalidação do protótipo.

Documento de planejamento v1. A entrega inicial é uma campanha compacta executável, com início e conclusão, que demonstra os sistemas centrais. O ecossistema expandido descrito nos documentos é o alvo de produção; não é correto confundir uma primeira versão jogável com um jogo comercial polido e certificado.

## Decisões de tecnologia

Godot 4.x, GDScript e renderizador Compatibility; usar a versão efetivamente instalada e registrada no README da entrega. Resolução lógica 960×540 para interface, pixel art com filtro nearest, escalonamento inteiro opcional, câmera e sprites ajustados a pixels para impedir cintilação. Tile de 32 px na versão compacta. Renderização 2D, atlas, nenhuma dependência de shader obrigatório.

Alvos: Windows, Linux e macOS no desktop, Web quando exportação e isolamento exigidos estiverem configurados, Android/iOS após interface touch e testes de memória. Compatibilidade de engine não comprova funcionamento em todos os alvos. Assinatura de macOS/iOS, SDK Android e publicação nas lojas são etapas externas. Controles em InputMap: mover, interagir, atacar, ferramenta, inventário, missão, pausa, confirmar/cancelar; não prender regras de jogo a teclas físicas.

## Separação de responsabilidades

O projeto compacto pode concentrar apresentação em um controlador para permitir entrega verificável. A expansão deve extrair componentes à medida que testes os estabilizam, evitando hierarquia abstrata sem uso real.

| Camada | Responsabilidade | Proibição |
|---|---|---|
| Dados de conteúdo | NPCs, falas, missões, receitas, itens | Ler teclado ou mover nós |
| Estado persistente | Inventário, flags, XP, mundo, relógio | Guardar referências a Node |
| Simulação | Regras e transações determinísticas | Depender de resolução/renderização |
| Mundo | Colisão, interação, entidades, mapas | Definir texto de história duplicado |
| Apresentação | UI, áudio, partículas, câmera | Cobrar moedas por conta própria |
| Persistência | Validar, migrar, serializar, recuperar | Carregar objeto executável do save |

Sinais previstos: `inventory_changed`, `quest_progressed`, `day_started`, `relationship_changed`, `region_changed`, `player_defeated`. Identificadores de conteúdo estáveis, sem usar nomes traduzidos como chave. Uma função de comando executa ações atômicas; menus emitem intenção, recebem resultado com razão de falha e atualizam feedback.

## Geração procedural

`DungeonGenerator extends RefCounted`, sem autoloads nem dependência de cena. `generate(world_seed: int, floor_index: int, endless: bool = false) -> Dictionary`. Índice de andar inicia em 1. Campanha normaliza para 1–12; modo infinito aceita índices positivos, mas limita crescimento numérico de HP.

Resultado: `width=40`, `height=26`, `tiles` como linhas de inteiros, `spawn` e `exit` como `Vector2i`, `ores` com `{cell,kind,hp}`, `enemies` com `{cell,kind,hp}`, `chests` com `Vector2i`. Campos auxiliares podem registrar semente, índice, versão e modo. Tipos de minério: copper, iron, crystal. Tipos de inimigo: slime, bat, machine, guardian.

Salas retangulares conectadas na ordem por corredores largos garantem um componente. Busca em largura identifica escada distante e reserva um caminho inteiramente livre entre entrada e saída. Distribuição usa RNG local e Fisher–Yates; não usar `Array.shuffle()`, que depende do RNG global. Conteúdo sorteado tem células distintas e não ocupa caminho reservado. Piso 4/8/12 contém exatamente um guardião de campanha; modo infinito apresenta guardião a cada quatro níveis.

`validate_floor(data) -> bool` verifica formato, bordas, posições, componente conectado, escada alcançável com objetos bloqueantes, exclusividade de spawns, tipos/HP e regras de chefe. Validar na suíte e na construção de conteúdo. O runtime deve falhar de forma segura se um dado de geração for inválido: abortar entrada, preservar save e mostrar mensagem recuperável; nunca travar jogador em mapa incompleto.

Persistência de dungeon: armazenar semente original e versão do gerador com deltas de minério removido, baú aberto, inimigo derrotado e elevador. Se a versão do algoritmo mudar, migrar/guardar o grid visitado, ou explicitamente regenerar apenas após saída segura. Não aplicar deltas por índice de lista após mudar algoritmo.

## Missões e diálogos

Máquina de estados com bloqueada → disponível → ativa → concluída; ações finais são idempotentes. Pré-requisitos usam AND/OR explícitos de IDs. Objetivos: conversar, possuir/entregar, colher, capturar, alcançar andar, derrotar guardião, reparar e estabilizar. Entregar itens desconta inventário e conclui objetivo em uma transação. Objetivo de descoberta registra evento persistente para aceitar conclusão mesmo se jogador explorar antes de receber a missão.

Itens narrativos têm armazenamento separado ou marcador protegido. Recompensa é concedida uma vez, mesmo após carregar no frame seguinte. Conversa obrigatória não depende de relação opcional. Identificador da fala e condição de desbloqueio permitem auditoria de continuidade. Créditos somente após estabilização final; save registra conclusão antes de apresentar tela final para evitar duplicação de recompensa.

## Salvamento versionado

Envelope JSON com `schema_version`, `game_version`, `generator_version`, `saved_at`, `world_seed`, `player`, `inventory`, `quests`, `relationships`, `farm`, `world`, `collections`, `settings`. Vetores convertidos em pares numéricos; proibir Variant/objetos desserializados de arquivos arbitrários. Validar tipos, limites, IDs e coordenadas antes de aplicar qualquer parte do estado.

Fluxo: snapshot consistente → serializar arquivo temporário em `user://` → reabrir e validar JSON → preservar último save válido em backup → renomear temporário para principal → atualizar metadados. Verificar códigos de erro e manter último arquivo válido se escrita falhar. Autosave em descanso, saída segura e conclusão de objetivo; evitar salvar no meio de transação ou dano. Salvar configurações independentemente de progresso.

Migrações puras em sequência v1→v2→v3; versões futuras desconhecidas são recusadas sem sobrescrever arquivo. Inventário inválido conserva itens reconhecidos e registra diagnóstico local. Posição inválida retorna à fazenda; flags de capítulo inconsistentes são reconciliadas por missões concluídas. Nunca alterar silenciosamente um save futuro.

## Co-op planejado

O texto base permite até quatro jogadores; implementação robusta é um marco posterior ao solo completo. Não anunciar co-op funcional se não estiver implementado/testado. Autoridade do anfitrião para inventário, dano, relógio, missões e RNG; clientes enviam comandos com sequência e recebem snapshots/deltas. IDs persistentes de entidades e ações idempotentes previnem duplicação.

História compartilhada, XP individual, ferramentas pessoais, baú comunitário. Diálogo de trama exige confirmação do grupo ou opção de assistir depois; desconexão não perde item crítico. Descanso por consenso. Relógio continua em menus individuais; minigame é local com resultado validado pelo anfitrião. Testar latência, perda de pacotes, jogador saindo durante entrega, duas colheitas simultâneas e save do anfitrião.

## Arte, animação e áudio

Direção: pixel art contemporânea legível, luz azul cristal clara em contraste com verdes/marrons aconchegantes. Usar Miaupocalipse como referência somente após localizar materiais reais; não alegar equivalência sem vê-los. Kit mínimo coerente: personagem 4 direções com idle/andar/agir, tiles de grama/terra/água/rocha, casas, planta em estágios, quatro monstros, retratos centrais e ícones com silhuetas distintas.

Atlas com padding, pivôs consistentes, áreas de colisão independentes do desenho, paleta limitada e exportação nearest. Luz e partículas opcionais para dispositivos modestos. Evitar ruído visual, pixel de tamanhos divergentes e objetos interativos indistinguíveis do cenário. Áudio separado em música/ambiente/efeitos/interface, transições por região e aviso de ataque com sinal visual equivalente.

## Sequência de produção e aceitação

1. Bíblia: ler história, definir regiões, NPCs, arco, missões, economia e contratos. **Saída:** documentos revisáveis antes da implementação.
2. Núcleo jogável: movimentação, câmera, colisão, interação, inventário, diálogo e mapa. **Saída:** entrar/sair de regiões sem teleporte inválido.
3. Ciclo cotidiano: plantar, regar, dormir, colher, vender, comprar, cozinhar, habilidades. **Saída:** recuperar dinheiro e recursos a partir de estado pobre.
4. Expedição: gerar mina, minerar, atacar, inimigos, bosses, loot, recuperação. **Saída:** 2.400 pisos validados + testes de casos limites.
5. Campanha: Rony, casa/pet, Clóvis, memória familiar, Núcleo e pós-jogo. **Saída:** partida nova até créditos e controle devolvido.
6. Atividades de natureza: pesca de boia no mundo e captura direta com rede, ambas com coleção persistente. **Saída:** timing da fisgada, cancelamento e alcance/direção da rede verificados; nenhum minigame de insetos.
7. Persistência/UI: saves, corrupção, retomar, objetivos legíveis, configurações. **Saída:** reload em cada capítulo preserva o estado.
8. Polimento: arte consistente, animação, som, responsividade, economia. **Saída:** playtests externos com problemas graves resolvidos.
9. Plataformas: exportar e testar executável real em cada alvo. **Saída:** resultados, limitações e controles documentados.
10. Expansão: conteúdo sazonal, relações profundas, festivais, animais, co-op. **Saída:** cobertura de cada sistema; não contar planejamento como entrega.

## Matriz de escopo e transparência

| Elemento | Núcleo compacto pretendido | Produção expandida |
|---|---|---|
| História | Prólogo, atos encadeados, final e continuidade | Cenas autorais, variantes e pós-jogo amplo |
| Regiões | Fazenda, vila, conexões e mina exploráveis | Interiores extensos e segredos ambientais |
| NPCs | Elenco e diálogos funcionais de progressão | Rotinas sazonais, amizade profunda e romance |
| Fazenda | Cultivo, comida, economia e melhoria | Animais, máquinas, decoração e estações |
| Dungeons | 12 andares e geração recorrente | Arenas autorais, puzzles e mais padrões |
| Minigames | Pesca e rede com registro | Catálogo amplo, clima e torneios |
| Salvamento | Save versionado e retomada | Várias posições, migrações históricas e nuvem |
| Plataformas | Projeto Godot portátil, alvo local testado | Exportações certificadas por plataforma |
| Co-op | Arquitetura prevista, sem afirmar entrega | Até quatro jogadores com testes de rede |

O relatório final da construção precisa registrar o que realmente existe e foi testado, mesmo quando diferente do pretendido nesta tabela.

## Plano de testes

**Procedural:** 200 sementes × 12 andares, validação estrutural, determinismo de repetição, conectividade total, caminho com objetos bloqueados, exclusividade de células, chefe apenas em marcos; mais andares infinitos, sementes negativas e entradas extremas. `tests/test_dungeon.gd` deve rodar com `godot --headless --path . --script tests/test_dungeon.gd` e exit code diferente de zero em qualquer falha.

**Transações:** compra sem saldo, crafting com ingrediente faltante, entrega repetida, inventário cheio, venda de item protegido; nenhuma falha pode cobrar parcialmente. **Persistência:** round-trip, arquivo truncado, JSON de tipo errado, esquema futuro, principal corrompido com backup válido e falha de escrita. **Campanha:** novo jogo até final usando somente ações públicas, sem flags de debug; cada objetivo tem fonte acessível dos recursos necessários.

**Mundo:** spawn fora da parede, bordas sólidas, personagem não atravessa água/árvore/casa, saída não sobrepõe NPC, inimigo não acerta através da parede, morte retorna controle, pausa suspende perigo. **Minigames:** êxito/falha/cancelar, teclas já pressionadas ao abrir, troca de foco, controle devolvido. **Acessibilidade:** fonte legível na resolução mínima, foco de controle/teclado, nenhuma informação somente por cor.

**Desempenho:** meta inicial 60 FPS desktop integrado com resolução 960×540 e menos de 16,7 ms por frame; 30 FPS é piso móvel a validar. Medir CPU/GPU e memória em hardware declarado, não presumir pela simplicidade visual. Atualizar IA distante em frequência menor; particionar por região; evitar criar texturas, RNGs ou varrer inventário inteiro em `_process`. Reaproveitar efeitos frequentes só quando profiler demonstrar necessidade.

## Registro de riscos

| Risco | Prevenção / recuperação |
|---|---|
| Missão exige item vendido ou consumido | Item protegido e reposição explícita |
| Jogador gasta todas as sementes/moedas | Coleta gratuita e pacote de emergência |
| RNG sem minério/saída | Recursos mínimos e rota reservada |
| Chefão inacessível/bloqueia corredor | Validação, retorno livre, arena com espaço |
| Conteúdo fora de ordem quebra trama | Eventos persistentes e pré-requisitos auditados |
| Save parcial | Temporário, backup, validação antes de aplicar |
| Performance ruim por desenho repetido | Atlas, cache, culling e profiler |
| Volume de conteúdo supera entrega | Campanha compacta declarada e marcos verificáveis |
| Arte sem referência do outro jogo | Registrar ausência, pedir/apurar referência sem inventar |
| Portabilidade presumida | Testar exportações reais e relatar alvos não testados |

Perfeição não é um resultado que uma ferramenta possa garantir. O compromisso de produção é critérios verificáveis, iteração com jogadores, estado recuperável e comunicação honesta sobre o que ainda falta.
