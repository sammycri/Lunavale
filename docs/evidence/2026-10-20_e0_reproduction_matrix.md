# Matriz de reprodução E0 e preparação de integridade E1

20/10/2026 · fonte 0.6.1-e0 · Godot 4.7.2 stable official `ed1daf0bf`.
Evidência de BL-001, BL-004 e BL-005; preparação de BL-008.
Os estados, prioridades e dependências continuam exclusivamente no
[backlog canônico](../21_backlog_producao.md). Os códigos abaixo identificam
observações, não novos cartões.

O [registro JSON](2026-10-20_e0_reproduction_matrix.json) preserva a execução
observacional completa, o baseline de transações, as fixtures, os hashes do fonte
e os hashes das evidências referenciadas. Não houve exportação, acesso ao save
pessoal, geração de arte ou uso de GPU nesta frente.

## Fonte identificada e formas de entrada

O novo [harness observacional](../../tests/test_e0_reproduction.gd) passou
19 verificações de reprodução, com 1.888 eventos de entrada e 44,95 s simulados.
Ele instancia a cena de produção, entra por **Nova história**, fecha o prólogo
por teclado, anda da fazenda à vila, conversa por E e volta pelo menu a
**Continuar**, usando um slot exclusivo. Não concede progresso nem escreve a
posição dos moradores. A única fixture de horário posterior é declarada
explicitamente no caso da pausa por proximidade.

A execução foi registrada às 18:55:49 UTC. Os arquivos monitorados permaneceram
iguais durante o percurso:

- `main.gd`: `f0c25c927083e9dc2c7feec5c8ee387d1b4aee8e90a4a29c6bbe71f2d983803e`.
- `world.gd`: `9f41185bceb3a96381c791196bcf3d5531b40a7106d3cde9db3806904b9f6ac9`.
- Os demais hashes, incluindo driver, UI, rotina, Game e teardown, estão no JSON.

| Entrada | O que está identificado | Limite |
|---|---|---|
| F5 no projeto atual | `project.godot` aponta para `res://scenes/main.tscn` | Não foi executado fisicamente por este harness; depende do projeto e motor abertos no editor |
| `tools/play.ps1` | Resolve o motor e chama `--path` na raiz; `-GodotPath` permite fixar o binário | Sem argumento explícito, PATH/ambiente pode selecionar outro motor; o script não escolhe uma exportação |
| Harness atual | Motor 4.7.2 identificado; mesma cena instanciada com `--script`; eventos de teclado reais para o dispatcher da Godot | Headless, delta fixo e navegação que consulta geometria; não reproduz foco do SO ou habilidade humana |
| Bot de campanha legado | Percurso lógico da campanha e colisões | Chama ações e sinais de botões diretamente; não equivale ao percurso por input |
| Sessão histórica de Sammy | Esclarecimento: ele não encontrou as entradas das dungeons | Caminho, motor, save e Novo/Continuar desconhecidos; não atribuir o problema a executável antigo |

O [baseline anterior](2026-10-20_e0_baseline.json) identifica também artefatos
antigos existentes. Sua coexistência com o fonte **não demonstra** que Sammy
os tenha executado. Nenhum dos cinco relatos é encerrado por ausência da sessão
histórica.

## Cinco relatos, reprodução e responsáveis

### 1. Cenário incoerente — `scene_composition`

**Reprodução:** abrir a vila no fonte identificado; comparar oficina e casas na
[captura preservada](e0_town_sign.png). A oficina tem vista diagonal e contorno
mais marcado; as casas vizinhas têm fachadas quase frontais e tratamento de
volume diferente. Caminhos alinhados e placas funcionais não corrigem essa
incompatibilidade de perspectiva.

**Novo/Continuar:** o harness chegou à vila por caminhada e confirmou que a
recarga reconstrói as mesmas definições estáticas de asset, posição, tamanho,
cor, profundidade e colisão. A comparação exclui somente `occlusion_alpha`,
que muda com a posição do herói. Isso não é uma segunda captura renderizada.
O julgamento visual usa a imagem GPU preservada e seu manifesto.

**Esperado:** uma família de câmera, escala, densidade de pixel e iluminação
coerente no mesmo enquadramento. **Observado:** mistura ainda visível; aberto.
**Dono:** direção de arte e level design — BL-010, BL-012, BL-015 e BL-049.
Referências: `world.gd:164`, composição da vila; manifesto
[e0_review.json](e0_review.json). Aprovação exige amostra integrada no motor,
não uma comparação de hashes.

### 2. NPCs parecem estátuas — `npc_statue`

**Reprodução sem fixture de progresso:** Novo → caminhar até a vila → aguardar
10 s pela manhã; repetir após salvar/Continuar. Célia permaneceu em `(736,480)`,
com deslocamento de 0 px, zero das dez amostras em movimento e rota vazia.
O rótulo de atividade era “Cuidando da praça”. O controlador fornece idle/walk;
esse rótulo não prova uma ação de cuidar da praça.

**Reprodução da pausa:** após conversar e fechar o painel, fixar somente o relógio
em 12h. A 41,74 px do herói, Célia tinha uma rota pendente e não andou durante
2 s, embora nenhum diálogo estivesse aberto. Após o herói caminhar para longe,
ela se deslocou 144,30 px e voltou a andar.

**Esperado:** tarefas legíveis, chegada com atividade e interrupção intencional,
com retomada. **Observado:** destinos por faixa, idle entre deslocamentos e
pausa automática por proximidade. Não é correto concluir que nenhum NPC anda;
é correto atribuir a sensação de estátua a esses mecanismos e à ausência de
atividades visíveis.

**Dono:** gameplay de NPC, animação e narrativa — BL-018, BL-024, BL-025 e
BL-026. Referências: `main.gd:464` (`update_npcs`, raio de 65 px),
`npc_routine.gd:81` (faixas e destinos). Continua aberto para a fatia.

### 3. Conversa por menu padrão — `dialogue_menu`

**Reprodução:** aproximar-se de Célia por movimento, pressionar E e confirmar
“Até logo” pelo teclado. Repetir após Continuar.

**Observado nas duas entradas:** modal `screen_id="generic"` com fechar,
presente, gostos/lembranças, pedidos e despedida. Na primeira abertura, a amizade
passou de 0 para 8 e `talk_celia` tornou-se verdadeiro antes de selecionar
qualquer fala. Após recarga, permaneceu 8, respeitando a regra diária.

**Esperado:** fala/contexto e interação de personagem legíveis, com o momento
do evento narrativo definido; serviços podem ter menu próprio. **Observado:**
o fluxo usa o painel genérico e registra a conversa na abertura. Os controles
funcionam, mas isso não aprova a experiência.

**Dono:** UX de diálogo e narrativa — BL-017, BL-027 e BL-028.
Referências: `main.gd:928` (`show_npc`), `game_state.gd:208` (`talk`).
O contrato novo deve especificar se o evento é emitido na primeira fala mostrada
ou na conclusão, além de retorno/cancelamento e interrupção da rotina.

### 4. Dungeon não encontrada — `dungeon_discovery`

O esclarecimento do jogador confirma falta de descoberta, não um softlock
demonstrado. O [antes/depois preservado](2026-10-20_dungeon_input.md) distingue:

- Antes: caminhar na entrada não orientava sobre Rony nem atravessava depois
  da conversa; a alternativa antiga de E/menu não foi demonstrada impossível.
- Fonte atual: o percurso título → Rony no Brejo → Pedra Clara → piso 1 →
  piso 2 → salvar/Continuar → superfície passou 34 verificações e 6.938 eventos.
  Entrada fechada informa a condição; movimento atravessa a entrada liberada.
  Chegada, recarga e saída/reentrada durante cooldown foram exercitadas.

**Dono:** UX de navegação, level design e QA — BL-002, BL-009, BL-019 e BL-033.
**Aberto:** reconhecimento humano sem instruções e qualidade artística da entrada.
O piloto sabe onde ir; seu sucesso não prova que um jogador encontrará a mina.
Reproduzir a sessão antiga exata é um contexto desconhecido, não uma condição
para corrigir a falta de legibilidade já constatada.

### 5. Ferramentas bugadas — `tools`

A [matriz anterior](2026-10-20_tools_and_handoff.md) e o
[resumo de input](2026-10-20_tools_input_summary.json) preservam causas separadas:
semente/regador colhiam ou alcançavam coleta indevida; ferramenta incompatível
recebia feedback; ações precisavam de contato único e cancelável. A execução
final de regras/input passou 201 verificações com 231 eventos.

**Ainda observado:** alcance visual insuficiente no golpe descendente da
enxada; reutilização do ciclo de corrida no dash; captura da rede concedida
antes da varredura visível, conforme a
[auditoria temporal separada](2026-10-20_e0_motion_audit.md).
Na picareta, a distância até a base do minério não prova sozinha ausência de
contato com sua face: falta definir o marcador semântico de impacto. As
gravações e fixtures da frente de animação complementam esta matriz; não
foram produzidas por este harness headless.

**Novo/Continuar e controles:** a auditoria temporal usa slots exclusivos e
registra Novo/Salvar/Continuar com atualização em 30/60/144 Hz e vídeos a
30 quadros/s. O [índice da auditoria](e0_motion_audit_index.json) preserva
também as duas falhas iniciais de posicionamento do mouse no harness GPU a
60 Hz e a reexecução focada corrigida; não apresenta a primeira tentativa
como aprovação. Teclado/mouse e eventos de joypad sintéticos não equivalem a
controle físico certificado. O teste de capacidade abaixo acrescenta
defeitos de integridade; não é uma repetição da aprovação visual.

**Dono:** gameplay e animação — BL-003, BL-007, BL-011, BL-016 e BL-019;
capacidade/persistência em BL-008/045. O relato amplo continua aberto.

## BL-008: baseline vermelho de integridade

[test_resource_transactions.gd](../../tests/test_resource_transactions.gd)
executou **35 verificações, com nove falhas esperadas antes da correção**.
Elas são defeitos abertos; o teste não foi incluído no marco anterior de 24
suítes verdes. O JSON desta matriz contém o relatório integral, com snapshots
antes/depois. Todos os saves foram exclusivos.

| Caso reproduzido | Observação | Consequência |
|---|---|---|
| Madeira com uma vaga para prêmio de duas; erva lotada | Coleta remove o recurso e concede XP/custo sem receber o item | Validar a transação inteira antes de remover, cobrar ou emitir sucesso |
| Cobre lotado, contato final | HP 1→0; energia 100→96; XP mineração 0→8; cobre permanece no teto | Recusa deve preservar recurso, HP, energia, XP e RNG |
| Baú com relíquia ou ensopado lotado | Parte do prêmio entra e o baú é removido | Prêmio composto precisa ser integral ou manter recompensa pendente |
| Baú com 999.999.971 moedas | Saldo vira 1.000.000.001; estado não passa na validação de save | Não gerar estado que o próprio salvamento recusa |
| Primário e backup corrompidos | `has_save()` retorna verdadeiro, mas `load_game()` falha | Disponibilidade de Continuar deve considerar save recuperável, sem apagar os corrompidos |
| Minério gerado parcialmente quebrado | `ore:1:1:false:0`, HP 2→1; salvar/Continuar volta a 2 | Definir e persistir o estado da expedição suportada |

**Controles positivos:** encaixe exato no teto recebe tudo uma única vez;
repetir interação não duplica prêmio; backup válido é recuperável; carga
inválida não muda o estado vivo. A colheita que sorteia bônus de dois itens
com uma vaga é recusada sem avançar RNG, perder planta ou XP; após liberar
duas vagas, recebe o mesmo bônus. Este último caso já funciona.

Fixtures de recursos: Game em memória reiniciado, local/posição definidos,
um alvo explícito a 28 px, recursos/insetos/inimigos ambientais removidos.
Coleta, mineração e salvar/Continuar usam `InputEvent` pelo driver. O controle
de RNG chama a transação agrícola diretamente e declara isso. O caso de dano
parcial usa um minério real do gerador e somente omite inimigos para isolar
mineração/persistência.

### Contrato proposto para E1, antes de expandir E4

1. **Transação autoritativa:** resolver itens, moeda, energia, HP/delta do alvo,
   XP, coleção e flags antes de confirmar; resultado explícito de recusa/sucesso.
   Não usar `Game.add()` sem retorno para decidir se a ação ocorreu. Em recusa,
   nenhum participante nem RNG avança. Escolher e registrar política para loot
   inevitável de combate ou recompensa narrativa quando a capacidade acabar;
   não inventar descarte silencioso.
2. **Identidade persistente:** salvar versão do gerador, seed da expedição,
   modalidade, piso e IDs dos objetos. A versão 1 já existe nos dados gerados,
   mas não no save. IDs atuais dependem de dia/piso/modalidade/índice; não aplicar
   deltas de um gerador incompatível ao mesmo índice de outro layout.
   A direção aceita pela coordenação preserva os IDs legados do gerador 1 sob
   namespace explícito de versão/seed/dia/piso; não exige converter índices
   para coordenadas. A seed efetiva legada é `world_seed + day * 997`.
3. **Estado da expedição:** para o gerador já suportado, salvar dano parcial
   de minério e a política de HP/inimigos/removidos. Registrar o que reinicia
   ao dormir, sair da mina e ser derrotado. Em versão incompatível, rejeitar ou
   recuperar de maneira explícita; não improvisar uma migração silenciosa.
4. **Compatibilidade:** preservar leitura v1/v2/v3, backup e falha de escrita;
   fixtures de migração devem declarar o estado que antigos saves não tinham.
   Dados desconhecidos ou incompatíveis precisam de validação antes de aplicar.
   A evolução proposta é v4, aceitando versões 1/2/3/4 e rejeitando versões
   futuras sem mutação. Em gerador incompatível, o contrato deve provar cópia
   preservada e retorno seguro à entrada com aviso, antes de qualquer nova
   geração. Essa direção foi alinhada; sua implementação ainda não começou.
5. **E4:** expansão de biomas, tabelas de loot, pisos, novos inimigos e variações
   procedurais vem depois. O contrato de identidade e integridade do conteúdo
   já existente é E1; não adiar essa base para BL-034/035.

Riscos ainda não cobertos pelo novo teste: teto em recompensas de quests,
loot de combate/guardiões, overflow de coleção, interrupção durante escrita,
mudança real de versão do algoritmo e todas as políticas de derrota. A leitura
encontrou incrementos diretos em `complete_quest`, `deliver_side` e loot de
combate; devem entrar no contrato antes de declarar BL-008 completo.
Outros achados por leitura, ainda sem casos adicionais nesta bateria:
`upgrade`/`adopt_pet` emitem `changed` via `consume` antes de finalizar os demais
campos; `add` aceita IDs desconhecidos; `consume` pode inserir um ID desconhecido
com custo zero; `buy` não protege IDs narrativos, embora a loja não os ofereça.
Revisar as fronteiras da API sem quebrar a receita atômica já existente.

## Recuperação, integração e limites de encerramento

O [marco local recuperável](2026-10-20_recovery.md) tem ZIPs com hashes/CRC
verificados; a restauração deve ocorrer numa pasta nova, nunca sobre trabalho
alheio. A matriz referencia essa verificação anterior; não executou restauração
nem leu saves pessoais. No momento desta captura, `git ls-files` retornou zero
arquivos. O coordenador é responsável pelo versionamento local de fechamento;
esta evidência não afirma que já exista commit ou backup externo.

Cada runtime continua com editor único. Os dois harnesses novos e esta matriz
são entregas de QA; não alteram ações, mapas, UI ou Game. A revisão independente
dos [contratos de entidade/diálogo/agenda e integração](../22_escopo_e_contratos.md)
foi concluída nas seções 1–8. Os ajustes sobre idempotência de interação,
retorno de salvamento e chegada com latch foram conferidos no documento.
Essa aprovação documental não constitui implementação, novo teste de gameplay
ou aprovação humana da experiência; a integração E1 continua condicionada
ao fechamento E0 pelo coordenador.

Os testes usam [scene_shutdown.gd](../../tests/scene_shutdown.gd): stop/remoção
das referências de áudio, 100 ms antes da exclusão, mínimo real de 350 ms depois
e verificação por `WeakRef` com limite de 2 s. Os avisos continuam visíveis e
não são suprimidos.

E0 pode registrar causas, limites e donos sem fingir uma sessão humana.
Esta matriz não aprova composição, vida dos NPCs, diálogo, diversão, fluidez
ou descoberta; também não muda os critérios de E1/E2 nem os estados do backlog.
