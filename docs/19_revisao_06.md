# Revisão 0.6 — pessoas, encontros e lembranças

O foco desta etapa é dar continuidade aos moradores fora das missões de entrega. A produção segue em Godot, sem exportações de executáveis.

## Rotinas no mundo

Os moradores recebem destinos definidos para manhã, almoço, tarde, noite e chuva, dentro de seu mapa habitual. Pontos de trabalho, mesas, clareiras e varandas substituem o passeio repetido em torno de um único ponto. Clóvis permanece na oficina e fica imóvel antes do reparo.

Uma mudança de horário altera o destino, nunca a posição instantânea. O personagem percorre uma rota verificada contra a geometria do mundo, a 26 pixels por segundo. O movimento mantém os pés fora de obstáculos e água; a animação usa a distância efetivamente percorrida. Ao chegar, o morador volta ao repouso. Quando o jogador se aproxima, ele para para permitir a conversa.

Essas rotinas ainda acontecem nos exteriores. Abrigo significa varanda, copa ou arco acessível, não um novo interior. Os NPCs não atravessam mapas nem simulam trajetórias enquanto sua região está descarregada. Suas posições ficam preservadas durante a sessão; voltar à região retoma o percurso até o destino atual. Ao carregar uma partida ou começar outra, partem dos pontos de referência. Não são agendas completas de casa e emprego com viagens entre vilas.

## Presentes e aniversários

Cada um dos 24 moradores tem presentes favoritos, agradáveis e indesejados, reações próprias e um aniversário. Itens da história não podem ser entregues. A seleção não consome nada; o jogador confirma a entrega de uma unidade.

| Gosto | Amizade por presente | No aniversário |
|---|---:|---:|
| Adora | 18 | 36 |
| Gosta | 12 | 24 |
| Neutro | 6 | 12 |
| Evita | 0 | 0 |

Há um presente por morador por dia. A conversa diária continua concedendo oito pontos. Amizade não ultrapassa 100. O aviso mostra o ganho efetivo quando a relação já está perto do limite. O limite diário fica salvo e só é renovado ao dormir; abrir e fechar menus ou recarregar o jogo não permite repetir o presente.

O diário abre **Moradores e aniversários**. Ali é possível consultar papel, região, atividade prevista, amizade, gostos, aniversário e o que já foi feito naquele dia. O calendário mostra os 14 dias de cada uma das quatro estações. Clóvis entra no elenco social somente depois de ser reparado.

## Conversas que podem ser lembradas

Cada morador tem dois encontros dialogados, aos 40 e 80 pontos de amizade. São 48 cenas curtas autorais, com duas respostas por encontro. O segundo encontro exige concluir o primeiro. A conversa é iniciada presencialmente pela interação com o morador; consultar seu perfil à distância não concede amizade nem conclui encontros.

As falas avançam por páginas e o jogador escolhe uma resposta. A escolha fica salva e determina a resposta daquele morador. Sair antes de escolher não completa a conversa. Depois, o perfil permite reler a lembrança com a escolha registrada, sem conceder recompensas repetidas.

São encontros em painéis de diálogo, não cutscenes com encenação corporal. As escolhas mudam a resposta e a lembrança, sem ramificar a campanha principal. O [elenco social](18_elenco_social.md) documenta os temas e gostos de cada personagem.

## Salvamento

O formato passa a v3, acrescentando `gifted_today` e `social_events`. O caminho permanece `user://lunavale_v1.json`. Saves v1 e v2 são migrados, preservando o progresso anterior, cultivos e baús. A validação rejeita moradores desconhecidos, escolhas inexistentes e sequências de encontros impossíveis antes de aplicar o estado.

## Limites mantidos

As animações de 22 moradores continuam em quatro direções. Não há festivais jogáveis nesta revisão, romance, móveis livres, novos interiores comerciais ou viagens de NPC entre mapas. Equipamentos mais variados, dungeons autorais maiores e validação em dispositivos continuam parte da produção pendente.

## Evidências

As 21 suítes passaram. Nesta etapa, foram 3.425 verificações do catálogo social, 2.298 do estado social, 4.991 da navegação, 80 da integração dos menus e 41.903 do movimento contínuo do controlador. A campanha terminou novamente em 18/18 capítulos, com 1.042 ações e 20,7 minutos simulados, sem conceder recursos ou flags de progresso.

O teste antigo do passeio de Rony procurava movimento em uma oscilação de 24 segundos. Ele foi atualizado para o horário real de almoço, mantendo as verificações de colisão, avanço da animação, pausa e aproximação do jogador. A primeira execução conjunta parou nessa expectativa antiga; após a correção, todas as nove suítes restantes passaram. O relatório agrega os logs aprovados da mesma revisão.

Também foram corrigidos o foco prematuro que escondia a primeira linha de listas, a seleção perdida ao voltar do calendário e a mensagem de presente repetida por cima da conversa. O aviso de falha de salvamento permanece visível.

O relatório final de execução, sete capturas da cena principal e o vídeo da rotina na praça ficam em `test-results/revisao_06.html`. Capturas usam estados preparados e saves isolados. As cenas sociais são exercitadas por testes específicos; não há alegação de um playthrough humano de todas as 48 conversas.
