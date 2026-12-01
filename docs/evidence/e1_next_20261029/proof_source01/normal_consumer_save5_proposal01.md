# Próximo consumidor normal: Save5 preservando explorações V1

29/10/2026. Proposta de implementação para BL-012.03, complementar ao `generation_codec_integration_plan03.md` de 22/10. Este documento não publica V2 ou minerais e não altera constantes ou consumidores. O backlog único continua sendo `docs/21_backlog_producao.md`.

## O que o incremento atual já prova

`DungeonProofSession` já grava/lê layouts V2 e deltas em arquivos exclusivos de teste, com contexto completo externo e controles de recusa. A nova projeção `DungeonFloorView.prepare` da coordenação prepara minério, baú e inimigo sem modificar o layout canônico; 18 layouts V1 e World com navegação/colisão passaram no ensaio `world02`. Essas fontes podem compor a próxima integração. O envelope de prova **não** se torna o formato do save: ele não contém inventário, campanha, XP, RNG, recibos ou recompensas pendentes.

Faltam o registro versionado de Game, o carregamento de um progresso real e o efeito de ferramenta/recompensa no Main. Um teste que fornece `resource_hp` manualmente permanece evidência de persistência de dados, não de gameplay.

## Esquema proposto e invariantes

O save normal passa para versão 5 somente quando houver consumidor/validador/fixture compatíveis. Os demais campos do `Game.pack` continuam com seus significados atuais. `dungeon_state` ganha schema 2 explícito; schema 1 continua sendo lido pela lógica V1. Não acrescentar campos aos records V1 de sete campos nem impor schema 2 ao leitor V4.

Uma exploração fixa, antes do primeiro piso, `generator_version`, seed efetiva decimal, dia, modo e, em V2, política, SHA do terreno, capacidades canônicas completas e tamanhos solicitados. Cada piso fixa também seu índice, layout/digest e deltas. A descrição de exploração serve aos **andares não visitados**; inferir a versão pelo record do andar atual é insuficiente. Não misturar V1 e V2 na mesma exploração.

Proposta concreta de estrutura interna: schema 2 contém uma tabela `explorations`, com entrada por contexto seed/dia/modo. Cada entrada possui o descritor imutável, `legacy_records` e `layout_envelopes`, com apenas uma das duas famílias ativa pela versão. Em V1, `legacy_records` preserva os records originais de sete campos sem reordenar ordinais ou mudar namespaces `g1:...`; em V2, `layout_envelopes` contém envelopes do codec regenerativo, com especificação completa. Não duplicar HP/removidos entre o envelope e outro mapa persistente. O `removed` plano de Game continua sendo uma projeção do namespace ativo, nunca a autoridade para outro piso ou outra versão.

O contexto do registro deve corresponder a `world_seed + record.day*997` calculado como inteiro antes da serialização; o limite atual de `world_seed` ±(2^53−1) permanece. Sementes efetivas nos descritores são strings decimais canônicas. A versão/política/capacidades desconhecidas provocam recusa preservando arquivo e estado, sem usar o gerador corrente como fallback.

V4 válido vira, em memória, uma exploração **V1**, inclusive para futuros andares. A migração não dorme, não reseta dia/piso, não retorna à superfície e não entra em `_recover_generator`. Um load sem save é somente leitura; o primeiro save posterior pode gravar versão 5 com backup válido, sem atualizar o significado do progresso.

## Mapa mínimo de alterações futuras

| Fonte atual | Mudança limitada necessária |
| --- | --- |
| `scripts/dungeon_persistence.gd` | Manter leitor schema 1/V1. Criar facade versionada nova com validação schema 2, descritor de exploração, registro de piso e enumeração de roster pela versão. A lógica V1 usa gerador congelado e digest histórico. Contexto completo validado precede IDs/deltas. |
| `scripts/game_state.gd:14` | Subir `SAVE_VERSION` somente junto do conjunto funcional. A lista de versões aceitas em `_validate_save_data` deve tornar-se explicitamente `[1,2,3,4,5]`; trocar apenas a constante rejeitaria os próprios V4. |
| `scripts/game_state.gd:769–809` | `current_dungeon_namespace`, `register_dungeon_floor` e reconstrução de caches recebem o descritor fixado, em vez de `Generator.GENERATOR_VERSION` global. Chave de cache vincula versão/especificação/digest. Reconstrução ausente nunca regenera pela versão corrente. |
| `scripts/game_state.gd:811–895` | Preservar uma única transação de recurso: autorização do ID/kind, capacidade, energia, redução de HP, remoção e recompensa. Generalizar somente a origem do roster/contexto; não criar dano/recompensa paralelos no novo módulo. IDs V1 ficam iguais. |
| `scripts/game_state.gd:904–954` | `unpack` continua validar/migrar tudo antes de aplicar. Migrações V1–V3 usam explicitamente gerador V1 congelado. V4 preserva o estado schema 1 semanticamente dentro do novo estado V1; não remapeia por célula, tamanho ou ordinal parecido. |
| `scripts/game_state.gd:966–1047` | Separar `_valid_v4_state` e validação V5 da dungeon, compartilhando a validação dos campos de recompensa/exterior sem assumir que todo `version>=4` usa schema 1. Rejeitar versões futuras antes de qualquer escrita. |
| `scripts/game_state.gd:1104–1208` | `save_game` e `load_game` validam compatibilidade pela versão do registro. Preservar JSON real→`.tmp` validado→backup→rename. V4/V1 suportado passa sem cair em recuperação que limpa deltas; casos desconhecidos recusam e preservam original. |
| `scripts/world.gd:391–419` | Gerar/obter o piso pelo descritor da exploração e registrar via facade versionada. Usar `DungeonFloorView` para converter **minério e baú**, mantendo layout nativo intacto; evitar uso obrigatório de `ore.cell` para V2. |
| `scripts/world.gd:421–443` | Reusar footprint integral e IDs compartilhados já existentes. Quebra libera as quatro células, sem liberar vizinho ou parede. Fonte visual/geométrica maior deve ser aprovada antes de selecionar capacidades normais. |
| `scripts/main.gd:703–710` | Instanciar inimigos pela projeção correspondente, inclusive posição e HP, em vez de sempre `e.cell`. Preservar IDs, bloqueios de guardião, eventos e rota de recompensa já existentes. |
| Nova história e sono | Escolher explicitamente o descritor de uma **nova exploração**. Enquanto arte/capacidades/integração V2 não passam seus gates, padrão normal permanece V1. Nunca promover uma exploração salva por reler o catálogo atual. |

Não é necessário reescrever o gerador V1 nem trocar sua constante para 2. O dispatcher explícito já seleciona ambos e recusa versões desconhecidas. Não derivar capacidade de arte a partir de geometria sintética que passou no teste.

## Primeira prova de integração requerida

Primeiro slot temporário separado usando `Game.save_override` e fluxo real `Game.pack/save_game/load_game`, sem abrir ou regravar o progresso pessoal. Configuração V2 fixa `82424`, dia 1, story/andar 1, cobre 1×1/2×2. O Main deve gerar e registrar o piso com o descritor, caminhar até uma célula acessível do grande, usar a picareta e produzir HP2→1 pelo fluxo normal; depois salvar, destruir/reabrir a sessão, carregar e atingir outra célula para HP1→0. Conferir energia e contato únicos, ID/HP compartilhados, quatro células liberadas por navegação/colisão/caminhada, vizinho intacto, recompensa uma vez e terceiro gesto vazio sem duplicação.

Esse percurso só recebe aceite visual quando a arte grande de cobre tiver seu gate próprio. Enquanto usar geometria sintética, declarar a prova como funcional e separar os pareceres artísticos. Não alterar quotas V2 para inserir pedra extra como atalho para utilizar o PNG de pedra 2×2.

## Checklist V4 sem perda e contraprovas

1. Fixture V4 real, criado pelo código V4 preservado, com pelo menos dois andares: minério com HP parcial, outro minério removido e inimigo/baú removidos. Registrar as sementes, os digests, os IDs e os meanings originais antes da integração.
2. Preservar campanha, inventário, skills/XP, dinheiro, equipamentos, região/posição válida, exterior, coleções, social, RNG, `pending_rewards` e `reward_receipts`. Nenhum campo pode sumir por substituir somente `dungeon_state`.
3. Carregar V4 em nova instância sem escrever o arquivo. Conferir hash original, day/floor/mode, ausência do resultado `generator_recovered`, mesmos layouts/ordinais e significado de HP/removidos.
4. Entrar em um andar V1 **não visitado** daquela exploração e comparar integralmente com gerador/corpus V1; não permitir que receba V2 por estar faltando record.
5. Salvar explicitamente em slot isolado como V5, conferir `.bak` V4 válido, reabrir e repetir as comparações. Um load/save não pode promover V1 nem limpar deltas.
6. Repetir com V1/V2 de mesmas seed/day/floor/mode e IDs textuais parecidos; também com a mesma versão V2 e uma capacidade extra não solicitada. Contextos/digests diferentes recusam associação de deltas antes de mutar Game ou arquivo.
7. Adulterações re-hashadas: ordem/posição/tamanho de entidade, HP fora dos limites, delta alheio, removido simultâneo com HP, política/SHA/versão desconhecidos. Todos preservam sessão anterior e arquivo original, sem piso parcial.
8. Recompensas: salvar com prêmio pendente e recibo existente, reabrir e consumir uma vez; repetir interação e carregamento não duplica item/XP/dinheiro. Não usar apenas a idempotência de `removed` como prova de todos os recibos.
9. Arquivos: primário corrompido/backup válido, ambos inválidos, versão futura, erro antes/depois de criar temporário e falha entre backup/rename. Injeção de falha deve exercitar os ramos reais; sidecar ocupado não prova disco cheio ou power loss.
10. Importação, suites V4/campanha/dungeon/recursos/entrada/recompensa existentes e novas compatibilidades devem passar na fonte final, com revisão independente e hashes. O corpus V1 é o anterior; não regenerar expectativas depois da mudança.

Somente depois desse gate de consumo/persistência e dos gates artísticos pode-se publicar a nova família mineral e ativar capacidades/distribuição V2 normais. E1 permanece aberta; este plano não antecipa os conteúdos e sistemas de E2.
