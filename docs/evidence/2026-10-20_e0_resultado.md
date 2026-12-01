# Execução E0 — fonte 0.6.1-e0

20/10/2026. Coordenação do agente principal, com frentes de regras/animação,
mundo/ferramentas e QA. Prioridades e estados continuam exclusivamente no
[backlog de produção](../21_backlog_producao.md).

## Correções integradas

A investigação incorporou o esclarecimento de Sammy: ele não encontrou as
dungeons. Isso confirma falha de descoberta; não demonstra softlock nem identifica
o executável/save do playtest original.

- A Mina da Aurora e o Abismo agora têm entrada provisória de caverna, boca
  escura, trilhos, lanternas e nome. Placas indicam a mina desde Lunavale;
  uma entrada fechada explica sua condição. A arte final continua pendente.
- Entradas e escadas são atravessadas pelo movimento. Permissões narrativas,
  guardiões e condição de progressão permanecem ativos. Chegada, recarga e
  cooldown não causam retorno imediato; E permite escolher o elevador.
- Ferramentas usam uma política comum de elegibilidade. Sementes/regador não
  coletam recursos nem colhem por acidente; minério exige picareta com uso de
  ferramenta. Materiais soltos, baús e colheitas usam interação.
- Agricultura comunica sucesso/recusa explicitamente. Contato de mineração
  aplica dano e custo uma vez; pausa, troca e transição não redirecionam nem
  executam uma ação abandonada. O alvo é revalidado antes do efeito.
- Revisão das capturas corrigiu oclusão do herói na entrada, versão ausente do
  título e uma placa redundante escondida pelo telhado.

## Verificação e rastreabilidade

A chamada final de `./tools/test.ps1` aprovou **24 suítes, sem erros ou avisos**.
O [resumo preservado](2026-10-20_regressions.json) contém resultados, hashes dos
testes/logs e identidade do fonte. Os testes usam slots exclusivos.

| Evidência | Resultado | Limite |
|---|---|---|
| [Percurso da dungeon](2026-10-20_dungeon_input.md) | 34 verificações e 6.938 eventos: título → Rony → mina → piso 2 → salvar/continuar → superfície | Bot conhece a geometria; não demonstra descoberta humana |
| [Ferramentas](2026-10-20_tools_and_handoff.md) | 201 verificações com 231 eventos; política pura tem 5.267 verificações | Estado/alvos preparados explicitamente; não é revisão completa das animações |
| Campanha legada | 18/18 marcos, 1.040 ações, incluindo Abismo e recarga | Navega por colisões e chama ações/botões diretamente; não é entrada normal |
| [Capturas nativas](e0_review.json) | 9 PNGs e 49 verificações, 1440×810 com área lógica 960×540 | Fixtures declaradas; quadro estático não aprova fluidez nem composição final |
| Backlog | 72 cartões/parcelas com metadados, critérios, links e dependências válidos | Estrutura válida não aprova o produto |

O teste de campanha foi adaptado para contornar escadas durante a exploração e
atravessá-las apenas quando pretendido. Os portais do jogo não foram desligados
para fazê-lo passar. O novo percurso de input não escreve posição nem concede
flags/recursos; ele obtém a permissão na conversa real com Rony.

A verificação rigorosa encontrou avisos intermitentes de áudio no encerramento
dos testes acelerados. O helper compartilhado para a cena, solta streams e
aguarda a liberação por referências fracas, com limite e falha explícitos. O
runner agora rejeita avisos. Isso corrige a confiabilidade do teste; não é
alegação de um novo sistema de áudio para o jogo.

## Estado que permanece aberto

E0 não foi encerrada. BL-006 e BL-003.02 estão prontos para escopo narrativo e
auditoria audiovisual; BL-005.03 completa os contratos após o escopo. A seleção
de evidências está fora de test-results, mas ainda sem rastreamento/commit Git.
Há [snapshots locais verificados](2026-10-20_recovery.md) para recuperação.

O golpe para baixo ainda tem alcance visual insuficiente: no caso medido, cerca
de 41 px da mão ao alvo contra 28–29 px desenhados. BL-011 exige pose/empunhadura
corretas no piloto, depois da direção artística/câmera. Corrigir elegibilidade
e custo não resolve esse defeito. O conjunto de cenário, NPCs e diálogo também
continua em produção. A descoberta sem ajuda precisa de observação humana.

A revisão identificou ainda perda potencial de recursos em capacidade extrema
de pilha e limite de moedas do baú; isso está registrado em BL-008/045 para
correção de integridade antes da expansão. Não está incluído como resolvido.

Não houve exportação, geração no PixelLab, acesso a saves pessoais ou mudança
do schema v3. Para testar estas alterações, abrir o project.godot atual na
Godot 4.7.2 e usar F5, ou `./tools/play.ps1`; conferir 0.6.1-e0 no título.
