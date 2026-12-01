# BL-011 — intenção de trabalho e aproximação física

Revisão funcional retomada em **20/10/2026**, após o desligamento do computador. Resultados deste pacote usam exclusivamente o perfil provisório `legacy_rock_33x30_geometry_v1`. Não aprovam a arte do minério, o piloto de enxada, a animação legada ou a conclusão de E1. O estado de produção permanece no [backlog único](../../21_backlog_producao.md).

| Verificação | Resultado | Escopo |
|---|---:|---|
| WorkIntent | 2.137 checks | Oito setores, Q a 25 unidades, floor negativo, tipos e revalidação |
| Contato integrado | 620 checks / 406 eventos | Solo e face mineral por eventos sintéticos, 30/60/144 atualizações |
| Movimento | 933 checks | Regras do controlador; cobertura de clipes legados não é aprovação visual |
| Ferramentas | 202 checks / 231 eventos | Entrada, elegibilidade, contato e cancelamento |
| Transação/persistência | 253 checks | Recusas atômicas, dano parcial e retomada por título |
| Espaço visual | 2.888 checks | Física, água, enquadramento, LOS, navegação e Continue |
| Integração | 682 checks | Rotas físicas e mineração progressiva nos 12 pisos, além das regressões existentes |
| Campanha scriptada | 18/18 missões; 1.042 ações | Progresso obtido pelo harness existente de colisão/callbacks, sem conceder flags ou recursos |

Todas essas rodadas terminaram sem falhas ou avisos. Logs, relatórios originais e hashes estão em [index.json](index.json). A rodada final da campanha monitora 11 fontes antes/depois, sem alterações: [campanha final](campaign_after.json). Ela registra 20,885 minutos simulados; tempo simulado não é tempo de jogo humano nem benchmark.

## O que foi verificado

A ação mantém origem, direção, família, tier, região, célula e Q durante o golpe. Troca de slot/tier ou tentativa de movimento não reescreve o contato. Solo recebe efeito no ponto capturado; a picareta valida a cabeça elevada contra a face exposta, com LOS que ignora somente o próprio alvo. Não há autoapontar para o centro do recurso nem raio de 56 unidades substituindo o contato.

Mover/remover/substituir o alvo, bloquear o LOS, alterar a revisão, trocar de região ou deslocar fisicamente o ator em 0,1 px invalida o efeito sem cobrança/recompensa. O último caso também confirma que o controlador não reposiciona o herói para recuperar um golpe antigo. Pausa congela relógio e efeito; retomada confirma uma única vez.

O helper de aproximação apenas planeja. Integração e campanha seguem os pontos por `world.move_actor`; os fluxos de entrada usam o driver normal de eventos. Nenhum desses caminhos atribui posição durante um golpe para encaixar a ferramenta. A fixture de transação agora caminha até a face de um depósito gerado antes de minerar e salvar/continuar.

Nos12pisos, o caminho às escadas precisa funcionar antes de minerar. Salas opcionais são exploradas progressivamente: uma aproximação alcançável leva a contatos reais, esgotar minério abre corpo/AStar, e o flood é recalculado. A fixture remove combate/portais automáticos e repõe energia por golpe para isolar geometria; não representa uma campanha de sobrevivência. A campanha scriptada separada mantém combate e progresso obtido pelo próprio fluxo.

## Falhas anteriores e diagnóstico

O [resultado anterior de contato](fixture_w_before.json) tinha três falhas de montagem: na orientação W, o minério colocado em `origin + heading *25 +(4,11)` tocava a base do corpo. O fixture passou a usar `(2,11)`, mantendo Q, alcance e geometria de produção. Nenhuma colisão foi reduzida para fazê-lo passar.

A [campanha anterior](campaign_before.log) parou em 5/18, no depósito `ore:3:1:false:9`, posição `(304,208)`, dia 3 / piso 1 / semente 81427. A investigação descartou a hipótese de face inexistente: o [probe](grid_origin_probe.json) encontrou 77 aproximações conectadas mesmo com todos os minérios frescos e a máscara dos portais. Esse probe não reconstrói os recursos já removidos da campanha.

A causa era o planejador do teste: a posição física válida `(1066,458)` arredondava para a célula de 8 px `(133,57)`, sólida. O AStar recebia essa origem inválida e não encontrava nenhum caminho. O bot agora escolhe uma âncora de grade conectada e o loop de caminhada existente percorre fisicamente o primeiro waypoint. A rodada final registra cinco desses casos; no primeiro, a âncora efetivamente escolhida foi `(1072,456)`. Não houve alteração de runtime, teleporte ou concessão de progresso para corrigir essa falha.

O [log interrompido da integração](interrupted_integration.log) contém bytes NUL do desligamento e não possui conclusão utilizável. Está preservado como artefato inválido, nunca como PASS. A rodada posterior válida está em [integration.log](integration.log).

## Limites

Eventos são injetados pelo teste; não certificam teclado físico, toque em aparelho ou descoberta humana. A campanha existente usa callbacks de UI e não deve ser apresentada como percurso humano ou integralmente dirigido por InputEvent. Os checks de movimento verificam regras e dados legados, sem aprovar idle, cadência, empunhadura ou dash próprio.

O minério novo do kit ainda não estava integrado nesta revisão. Ao trocar base/face/altura/pivô, atualizar o planejador para derivar amostras do perfil entregue e repetir as provas afetadas. Os offsets de amostragem usados aqui pertencem à face provisória antiga. O relatório de campanha contém hashes antes/depois; os demais relatórios identificam as fontes na conclusão ou no índice de empacotamento, sem fabricar uma captura prévia que não foi feita.
