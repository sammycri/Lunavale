# Rodada final da E7

A sessão começa no título da campanha atual de Lunavale. Os seis perfis usam a cena inicial da distribuição e abrem o código-fonte na pasta principal do projeto. Cada perfil tem seu próprio save e suas próprias preferências. As gravações ficam em `user://playtests/e7/<perfil>/`. [Lançador](../../../tools/play.ps1) · [Cena da campanha](../../../scenes/release.tscn)

## Abrir uma sessão

Na pasta principal, execute um comando por sessão. Escolha **Nova história** na primeira vez e **Continuar** quando voltar com a mesma pessoa. Combine uma revisão comum do projeto para toda a rodada e identifique a revisão de cada reteste.

| Sessão | Comando | O que registrar |
| --- | --- | --- |
| Descoberta da Aurora | `./tools/play.ps1 -E7Playtest descoberta` | Primeira pista usada, hesitações, reconhecimento da entrada, travessia e retorno à superfície. |
| Fatia inicial | `./tools/play.ps1 -E7Playtest fatia` | Primeiros objetivos, aquisição e uso de ferramentas, pedidos, recompensas e primeira incursão. |
| Campanha A | `./tools/play.ps1 -E7Playtest campanha-a` | Sessão independente, com atenção aos primeiros objetivos e à primeira colheita. |
| Campanha B | `./tools/play.ps1 -E7Playtest campanha-b` | Sessão independente, com atenção a dungeons e progressão no meio da campanha. |
| Campanha C | `./tools/play.ps1 -E7Playtest campanha-c` | Sessão independente, com atenção à conclusão e às escolhas após o epílogo. |
| Vida livre | `./tools/play.ps1 -E7Playtest vida-livre` | Atividades escolhidas, primeiras compras, troca de atividade e tempo gasto esperando ou repetindo. |

Compartilhe somente o comando e o convite para jogar seguindo as informações do jogo. Guarde as tarefas e os critérios abaixo com quem observa. Para comparar acessibilidade, registre as opções escolhidas, a tarefa, onde houve dificuldade e o resultado do reteste. [Protocolo de observação](../e5_bl048_sessions/README.md) · [Ficha](../e5_bl048_sessions/registro-modelo.md)

## O que observar

- **Navegação e fatia.** Registre o ponto de partida e se a pessoa entendeu como entrar e voltar usando as pistas do jogo. Uma sessão pode contribuir para os dois cartões quando o registro cobrir todos os critérios. [BL-009.03](../../21_backlog_producao.md#bl-00903-validar-descoberta-da-mina-sem-orientação-externa) · [BL-022.03](../../21_backlog_producao.md#bl-02203-observar-o-playtest-da-fatia)
- **Economia.** Compare o que pessoas diferentes escolheram fazer na campanha e na vida livre. Registre a primeira compra, a fonte de renda, o motivo de trocar de atividade e onde a repetição passou a parecer obrigatória. [BL-045.01](../../21_backlog_producao.md#bl-04501-observar-caminhos-econômicos-com-jogadores)
- **Abismo.** Retome um perfil de campanha que já tenha chegado ao pós-jogo. Observe expedições com sementes diferentes e registre decisões de rota, confronto, mineração, saque, retirada e como a pessoa entendeu a renovação da expedição. [BL-034.01](../../21_backlog_producao.md#bl-03401-observar-variedade-e-escolhas-no-abismo)
- **Parecer artístico.** Use a mesma revisão para observar ambiente, escala, interface e gestos em movimento. Identifique a área, a direção do personagem ou a ação quando anotar um trecho. [Referência da candidata revisada](../e7_revisao_2511/README.md)

O roteiro para Mac, Android físico e iPhone identifica separadamente o pacote, a arquitetura, o aparelho e a sessão. Os registros da RC4 correspondem à E6. [Testes nativos](../../26_distribuicao.md#testes-nativos-da-e7)

## Validação técnica

A bancada abre Nova história e Continuar pelos botões do jogo, verifica o save e as preferências de cada perfil e abre a Mochila após a partida. Usa dados descartáveis. Os playtests humanos, o parecer artístico e os testes em hardware real têm seus próprios critérios no backlog. [Roteiro automatizado](../../../tests/test_e7_playtest_slots.gd) · [Resultados](validacao.txt)
