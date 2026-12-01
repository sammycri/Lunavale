# E0 — ferramentas, capturas e contratos do lote

Data: 20/10/2026. Fonte: **0.6.1-e0**. Motor: Godot
**4.7.2.stable.official.ed1daf0bf**. Esta entrega documenta uma regressão de
entrada/efeito e nove capturas da cena de produção. Não é vídeo, campanha
completa, início conduzido por uma pessoa, teste de descoberta nem aprovação E1.

O [resumo selecionado](2026-10-20_tools_input_summary.json) preserva contagens,
falhas anteriores e SHA256 atuais, sem o trace extenso. As
[preparações e capturas](e0_review.json) descrevem cada cena visual.
O [baseline geral anterior](2026-10-20_e0_baseline.json) é um registro separado:
não permite identificar qual executável, versão ou save Sammy usou originalmente.

## Resultado reproduzido

| Marco | Verificações | Eventos reais | Falhas |
| --- | ---: | ---: | ---: |
| Primeira matriz, antes de ToolActionRules integrado | 153 | 205 | 25 |
| Matriz isolada e ampliada, fonte final deste lote | 201 | 231 | 0 |
| Capturas GPU da cena de produção | 49 | 29 | 0 |

As **25 falhas são asserções, não 25 defeitos independentes**. A matriz inicial
reutilizava alguns alvos; uma coleta indevida fazia falhar verificações seguintes.
Depois, cada ferramenta inadequada recebeu um alvo independente, e foram
acrescentados casos de terreno vazio, recurso fora de alcance e rejeição antes
de iniciar animação. Por isso os dois totais de verificações não são idênticos.

A execução final da matriz simulou 33,6833 segundos em passos de 1/60 s.
Os processos finais de matriz e captura terminaram com código 0, sem erros ou
avisos. Tempo simulado/acelerado não mede duração de sessão humana ou desempenho.

O baseline reproduziu três famílias centrais de falha:

- Sementes, regador e picareta podiam colher uma planta madura.
- A seleção de ferramenta permitia coletar madeira, fibra, erva e baú por um
  caminho genérico de efeito.
- E podia minerar quando a picareta estava selecionada.

## Matriz observável e limites

| Caso | Contrato verificado por entrada normal |
| --- | --- |
| Terra sem preparo | Sementes, regador e picareta recusam antes da animação; nenhum consumo de semente ou energia |
| Enxada | Solo muda no contato, com um único custo de 3 de energia |
| Plantar | Consome uma semente escolhida; solo ocupado não consome novamente |
| Regar | Aceita terra preparada vazia; repetir a rega no mesmo dia não consome energia |
| Colheita | E colhe com picareta selecionada; enxada também colhe; sementes/regador/picareta não colhem |
| Mudança durante a ação | Seleção, direção e tier alterados após o início não mudam alvo, direção, tier visual ou força já capturados |
| Pausa e mapa | Pausa congela o contato; retomada o resolve uma vez; viagem pelo mapa cancela e libera o movimento |
| Recursos manuais | Madeira, fibra, erva e baú exigem E; ferramentas não concedem itens nem cobram energia |
| Mineração | E orienta sem bater; 4 + clique inicia; custo e dano ocorrem uma vez no contato; recurso ausente/distante não gera efeito |
| Espada | Dano capturado no início não muda com tier posterior; um ataque não acerta duas vezes |
| Pesca | Segurar o lançamento não captura; novo pressionamento com boia submersa captura; Esc cancela |
| Rede | Captura direta do inseto à frente, sem abrir um minigame; não duplica a coleta |

O contrato de “sem alvo, sem custo” acima aplica-se às ações agrícolas e de
picareta testadas. Não estabelece gratuidade para espada ou rede usadas no ar.
Esta matriz também não certifica combate completo, balanceamento, todos os itens,
todos os mapas, todas as direções visuais ou todos os dispositivos físicos.

### Entrada e preparações explícitas

[test_tools_input_flow.gd](../../tests/test_tools_input_flow.gd) usa
[real_input_driver.gd](../../tests/real_input_driver.gd): eventos
`InputEventKey`/`InputEventMouse` passam por `Input.parse_input_event`.
Título e prólogo usam Tab/Enter; ferramentas usam números, Espaço, E e clique;
pausa e mapa usam Esc/M e foco real. Não há chamada direta a `main.use_tool`,
`main.interact`, emissão de sinal de botão ou `grab_focus` pelo teste.

As 55 entradas de preparação registradas no resultado final incluem:

- `Game.new_game()` em memória e `set_region` para o **spawn inicial de cada caso
  independente**; posição/facing não são apresentados como uma caminhada.
- Remoção de recursos, insetos e inimigos ambientais do caso, mantendo a
  geometria e as colisões do mundo; recursos locais conhecidos ficam a 28/32 px,
  e o alvo fora de alcance fica a 140 px.
- Dois `Game.sleep_day()` para envelhecer o cultivo, com a rega intermediária
  feita por entrada. Isso não testa cama, passagem narrativa ou campanha.
- Restauração do mesmo cultivo maduro antes de cada rejeição e colheita
  independente, evitando resultados em cascata.
- Mudança direta do tier depois de iniciar a ação, como estresse do snapshot;
  isso não representa aquisição real de melhoria.
- `visited_town=true` apenas para expor a viagem existente no menu do mapa.
- Um inimigo passivo de 100 HP no exterior para isolar o dano da espada e um
  inseto à frente para isolar a rede. Não são encontros naturais certificados.

Os saves usam diretórios exclusivos `user://tools_input_<processo>_<tempo>` e
`user://e0_review_<processo>_<tempo>`. O teardown libera entradas, para os players de áudio e remove somente o
slot criado pelo processo. A matriz final usa o helper SceneShutdown: desativa
a cena, espera antes/depois de destruí-la e confere a liberação por referências
fracas, com limite de 2 s. As capturas mantêm o encerramento declarado no script. Nenhum save pessoal foi carregado ou alterado; não houve exportação.

## Nove capturas finais

Render nativo **1440×810**, com área lógica **960×540**, OpenGL Compatibility
na RTX 3060 Ti. Os PNGs originais foram preservados sem recorte, pintura,
redimensionamento posterior ou recompressão; cada arquivo está abaixo de 1,2 MB.

| Arquivo | O que mostra |
| --- | --- |
| [e0_title.png](e0_title.png) | Título com versão 0.6.1-e0 no rodapé |
| [e0_town_sign.png](e0_town_sign.png) | Placa “Mina da Aurora ↑” na saída norte de Lunavale |
| [e0_mine_locked.png](e0_mine_locked.png) | Entrada fechada, corrente e aviso sobre Rony; herói permanece visível |
| [e0_mine_unlocked.png](e0_mine_unlocked.png) | Mesma entrada liberada, com orientação para caminhar pelos trilhos |
| [e0_mine_floor1.png](e0_mine_floor1.png) | Piso 1 após atravessar a entrada usando W, sem E nem menu |
| [e0_hoe_contact.png](e0_hoe_contact.png) | Canteiro preparado no contato, alvo e seleção na barra |
| [e0_resource_rejected.png](e0_resource_rejected.png) | Regador diante de madeira; aviso real pede E, sem consumo |
| [e0_mining_contact.png](e0_mining_contact.png) | Contato da picareta, depósito de 2 HP reduzido a 1 HP e custo real |
| [e0_manual_harvest.png](e0_manual_harvest.png) | E concede um nabo com a picareta ainda selecionada |

O [script](../../tests/render_e0_review.gd) cria os estados locais declarados no
JSON: posição inicial próxima da placa/entrada, `talk_rony=true` na cena aberta,
um recurso solto, um depósito de cobre e um nabo maduro. A tela de rejeição
mostra o regador; a mesma execução verifica antes a rejeição de sementes.
Essas cenas **não mostram uma pessoa descobrindo o percurso nem uma conversa
real que concedeu a permissão**. O percurso automatizado independente, com
conversa real com Rony e sem flags injetadas, está na
[evidência de acesso à mina](2026-10-20_dungeon_input.md).

Na primeira inspeção, a versão era sobrescrita pelo texto de navegação do
rodapé e o desenho da entrada ocultava o herói junto da corrente. A integração
corrigiu ambos; as nove imagens foram refeitas com o fonte final. A ordenação da
entrada passou de `at.y-10` para `at.y-60`, correspondente à parte alta/fundo.
O render aguarda a expiração real dos avisos entre casos; não esconde elementos
da UI para fabricar uma imagem limpa.

A entrada, o interior e as escadas da mina são **blockout funcional de
legibilidade**, não um kit artístico final. As capturas também deixam visível
a distância restante entre ferramenta e alvo. Quadros estáticos não aprovam
fluidez, oito direções, dash ou troca contínua de equipamento.

## APIs e contratos mínimos deste lote

### Intenção, transação e apresentação

`ToolActionRules` é `RefCounted` com consultas estáticas:

```gdscript
farm_request(game, cell, tool, interaction=false, seed_id="") -> Dictionary
resource_request(resource, tool, interaction=false) -> Dictionary
```

O resultado comum contém `allowed`, `kind`, `operation`, `reason`,
`reason_code`, `action`, `harvesting`, `energy_cost` e `tool`. Agricultura
acrescenta célula/semente/cultivo; recursos acrescentam `resource_kind`.
Consulta não altera inventário, energia, RNG, terreno ou recurso.

Slots de entrada permanecem estáveis: `0 hoe`, `1 seeds`, `2 watering`,
`3 pickaxe`, `4 sword`, `5 rod`, `6 net`, correspondendo às teclas 1–7.
Minérios conhecidos são `stone/copper/iron/crystal`; os soltos conhecidos são
`wood/herb/flower/fiber`, além de `chest`. A integração continua responsável
por alcance, linha de visão, pertencimento ao mapa, bloqueios de ação e
existência do alvo.

`Game.farm_action_result(cell, tool, seed_id="")` retorna
`{success, operation, reason_code, message}`. `farm_action(...) -> String`
permanece como adaptador compatível. A transação revalida antes de modificar
o estado; o som de sucesso depende de `success`, e não de texto ou ausência
de exceção. Colheita confere o limite da pilha antes do commit e restaura
o estado do RNG se a quantidade sorteada não couber.

`main` consulta antes de apresentar uma ação e revalida no contato. A ação
captura ferramenta, alvo, facing, tier e, para mineração, força. A fila de
contato é consumida **antes** dos callbacks para impedir duplicação.
Cancelamento de mapa limpa fila, temporizadores e estados de combate.
Essa regra de transação não constitui uma aprovação dos sockets ou frames.

### Mapas, portais, chegada e gates

`world.boundary_transition(feet) -> Dictionary` retorna uma rota válida ou
dicionário vazio. Mantém saídas de borda dos exteriores e adiciona volumes
de portal. Os dados usados neste lote são:

| Campo | Significado |
| --- | --- |
| `id`, `kind` | Identidade da transição; entradas e escadas usam `kind="dungeon"` |
| `trigger: Rect2` | Volume físico de ativação por caminhada |
| `target`, `arrival: Vector2` | Região e posição de chegada |
| `floor`, `endless` | Piso e modo de expedição, quando aplicáveis |
| `requires`, `locked_reason` | Flag de acesso e orientação legível quando bloqueada |
| `barrier: Rect2` | Barreira física da entrada fechada, expandida pelo corpo |
| `gate` | `"descend"` encaminha a regra de progressão da escada |
| `label` | Apresentação, quando a rota fornece um rótulo |

São campos opcionais conforme o tipo da rota; não é exigido que toda saída de
borda antiga tenha todos eles. O exterior requer `talk_rony` para a mina e
`home` para o Abismo. Guardião vivo bloqueia descida; no piso 8 da mina finita,
também são necessários `Game.clovis` e `community`. O piso 12 finito oferece
o núcleo, sem portal para um piso 13.

A chegada marca os portais cujo volume já contém o herói. O latch bloqueia
retorno imediato até sair do volume. Sua limpeza ocorre **antes** da guarda
de cooldown de 0,35 s, permitindo sair e reentrar durante esse intervalo.
A pesca suspende a transição. A lógica de gate é compartilhada com a descida
por interação antiga; os testes de percurso estão a cargo do QA de acesso.

### Persistência preservada

O formato continua em **SAVE_VERSION 3**; o lote não adicionou schema de save
nem invalida v1/v2/v3. Região, posição, `current_floor`, `endless_run`,
`deepest`, permissões e inventário continuam sob `Game`.

O fluxo existente grava `.tmp`, descarrega e valida, preserva `.bak` somente
a partir de um primary válido e então renomeia. O carregamento tenta primary
e backup validando os dados. `has_save()` ainda consulta existência, não
validade: dois arquivos inválidos podem expor “Continuar”, embora o carregamento
recuse os dados. Isso permanece distinto de perda silenciosa de progresso.

## Responsabilidade e entrega entre agentes

| Frente do lote | Responsável | Arquivos/saída |
| --- | --- | --- |
| Integração e gameplay | Root | `main.gd`, `world.gd`, `game_state.gd`, ajustes de título, marcos de entrada e suíte geral |
| Regras puras e auditoria geométrica | `animacao_arte` | `tool_action_rules.gd`, `test_tool_action_rules.gd`, adaptação do bot `test_campaign.gd`; sem geração de arte neste lote |
| Driver e percurso normal da mina | `qa_movimento` | `real_input_driver.gd`, `test_dungeon_access_flow.gd`, helper de encerramento e seis suítes legadas, evidência de acesso |
| Matriz de ferramentas, capturas e este handoff | `cenario_coerente` | `test_tools_input_flow.gd`, `render_e0_review.gd`, evidências `e0_*` e resumo selecionado |

Houve um editor por arquivo compartilhado. Mudanças de regra foram combinadas
antes da integração; filhos não editaram `main/world/Game` neste subtrabalho.
Nenhum agente tomou testes locais como autorização para encerrar toda a etapa.

## Pendências que esta entrega não fecha

- **BL-011 — gesto e contato visual:** a auditoria geométrica de leitura do
  agente de animação encontrou um caso frontal válido com cerca de **41 px**
  da mão ao alvo, enquanto os pixels da enxada alcançam no máximo **28 px**.
  É um contraexemplo localizado, não uma medição de todas as direções. O rig
  de `main.draw_character` aponta a ferramenta ao contato, mas limita o fator
  de comprimento projetado a no máximo 1; validar a permissão de uso não elimina
  essa diferença. Os assets/equipamentos não foram refeitos. Permanecem piloto
  difícil, sockets, alcance, gestos semânticos, direções, tiers e vídeo contínuo.
- **BL-005 — baseline e integração completos:** este documento fixa interfaces,
  autoria e hashes do lote. Não é um snapshot recuperável de todo o projeto,
  contrato completo de entidades/diálogos/assets nem prova de rollback.
  Rastreamento local, recuperação e contratos globais continuam com a coordenação.
- **BL-013 — convenção visual e física completa:** 960×540 lógico, 1440×810
  de captura, herói nominal de 47 px e correção local da entrada são o contexto
  deste teste. Não homologam escala/câmera final, sombras, oclusão de todo o mundo,
  tremulação, todas as resoluções ou todos os arcos/casas/copas.
- **BL-008/BL-045 — coleta não atômica com inventário cheio:** em
  `main.resolve_resource_hit`, o recurso pode ser marcado removido e a energia
  já consumida antes de `Game.add` recusar uma pilha cheia; o retorno não é
  tratado e a apresentação ainda pode indicar sucesso. Baú acrescenta dinheiro
  sem a mesma proteção de limite. A correção de colheita agrícola não resolve
  essa transação de recursos/baús. Precisa pré-validação/commit atômico e regressão
  específica; não foi silenciosamente incluída como resolvida.
- Descoberta humana da mina, roteiro narrativo natural, produção artística,
  ciclo completo de NPCs e campanha por entrada normal continuam fora desta
  evidência. O piloto do QA conhece o mapa; as capturas usam fixtures declaradas.

## Identidade do fonte e reprodução

O [resumo JSON](2026-10-20_tools_input_summary.json) contém SHA256 completos
dos scripts, configuração, dados de equipamento, resultados e nove PNGs.
Snapshot de hashes atualizado em **2026-10-20T18:28:49.643021+00:00**, após a bateria
final de 24 suítes. Os PNGs preservam a última captura nativa do mesmo fonte
de gameplay; somente o encerramento dos testes mudou depois da captura. Alguns identificadores abreviados:

| Arquivo | SHA256 — prefixo |
| --- | --- |
| `project.godot` | `593746DB78921CA8` |
| `scripts/main.gd` | `F0C25C927083E9DC` |
| `scripts/world.gd` | `9F41185BCEB3A963` |
| `scripts/game_state.gd` | `4D897220C5A1C5DC` |
| `scripts/tool_action_rules.gd` | `6040E37631C9B6D3` |
| `tests/test_tools_input_flow.gd` | `157DE68186E6382B` |
| `tests/render_e0_review.gd` | `BC3F54A508D78D82` |

Esses hashes identificam o fonte atual inspecionado. O hash do baseline de
ferramentas identifica o resultado anterior preservado, sem alegar que todo
o runtime antigo foi reconstruído independentemente.

```powershell
Godot_v4.7.2-stable_win64_console.exe --headless --path . --script tests/test_tools_input_flow.gd
Godot_v4.7.2-stable_win64_console.exe --path . --script tests/render_e0_review.gd
```

O segundo comando exige GPU e atualiza os nove PNGs/e0_review.json. Antes de
usá-lo simultaneamente com outro agente, combinar a janela de captura.
O resumo selecionado e seus hashes devem ser renovados quando o fonte ou os
arquivos de evidência mudarem.
