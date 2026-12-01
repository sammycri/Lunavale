# Playtest de campanha e vida livre

Este protocolo organiza a observação humana do BL-048.01 na E7 na prévia da expansão. O ponto de partida é a campanha fechada na E4. A pessoa joga com os controles, as pistas e o relógio normais. As sessões da descoberta da mina, da fatia, do Abismo e da economia têm registros próprios na E7. [Backlog do BL-048.01](../../21_backlog_producao.md#bl-04801-observar-campanha-e-vida-livre-com-jogadores)

## Preparar as sessões

Use três participantes independentes na campanha. Reserve o quarto perfil para uma sessão focada em vida livre. Associe cada perfil ao mesmo participante do começo ao fim do seu percurso. Trabalhe na mesma revisão durante a rodada e registre a revisão de cada reteste.

Execute o comando correspondente na pasta principal de Lunavale. Cada comando abre o título com progresso e preferências próprios. Na primeira vez, selecione **Nova história**. Nos encontros seguintes, use **Continuar** com o mesmo perfil. Os comandos da tabela são alternativas para abrir uma sessão por vez.

| Perfil | Comando | Foco |
| --- | --- | --- |
| `campanha-a` | `.\tools\play.ps1 -E7Playtest campanha-a` | Campanha, partindo do título |
| `campanha-b` | `.\tools\play.ps1 -E7Playtest campanha-b` | Campanha, partindo do título |
| `campanha-c` | `.\tools\play.ps1 -E7Playtest campanha-c` | Campanha, partindo do título |
| `vida-livre` | `.\tools\play.ps1 -E7Playtest vida-livre` | Decisões espontâneas, a partir da abertura |

A rodada final usa a cena de distribuição do código-fonte atual e perfis exclusivos da E7. Os comandos `-E5Playtest` continuam disponíveis para repetir os ensaios históricos da E5. [Plano da E7](../e7_rodada_final/README.md)

Distribua a observação do início, meio e pós-jogo pelas trajetórias da campanha. As janelas podem ocorrer em dias diferentes, retomando apenas o progresso daquele participante. Registre quanto da campanha foi observado em cada janela. Se a pessoa interromper o teste, guarde o ponto em que parou e o motivo que ela declarou. Uma desistência por bloqueio continua sendo um achado.

## Ler para quem vai jogar

Compartilhe o comando do perfil e a mensagem abaixo. Reserve a ficha e os pontos de observação para quem acompanha a sessão.

> Jogue como jogaria por conta própria, seguindo as informações que encontrar no jogo. Enquanto joga, conte o que está tentando fazer e o que espera que aconteça, se estiver à vontade. Você pode fazer uma pausa ou encerrar quando quiser.

Observe também participantes com necessidades distintas de acessibilidade. Abra as opções se a pessoa pedir ajustes ou durante uma janela reservada a essa verificação. Registre o que ela escolheu, que comando ou informação procurou e a tarefa que conseguiu concluir com texto ampliado, efeitos reduzidos, remapeamento ou pesca assistida. Preserve a preferência e a configuração usadas quando retestar. [Opções verificadas](../e5_bl050_controls/README.md)

Na sessão de vida livre, acrescente esta frase.

> Quando estiver em controle do personagem, escolha o que gostaria de fazer. Você pode mudar de ideia ou trocar de atividade a qualquer momento.

## Acompanhar e registrar

Registre a revisão apresentada à pessoa, o perfil de progresso, o dispositivo e a forma de controle usados. Use um código de participante e uma categoria de familiaridade com jogos do gênero. Peça concordância com as anotações e mantenha apenas dados necessários para reproduzir as observações. Use a ficha como registro padrão. [Ficha de observação](registro-modelo.md)

Comece a medir o tempo ao confirmar **Nova história** ou **Continuar**. Inclua no tempo ativo a leitura de diálogos e menus e a espera dentro do jogo. Registre pausas pessoais e interrupções externas em separado. Quando ocorrer cada evento, anote o tempo, o lugar, a pista ou comando em uso e o que a pessoa esperava. Deixe em branco os marcos ausentes e registre o trecho efetivamente observado.

| Janela | O que observar |
| --- | --- |
| Abertura | Quando a pessoa consegue explicar o primeiro objetivo com as próprias palavras. Como encontra a atividade inicial e quando conclui a primeira colheita. |
| Exploração e meio de campanha | Quando identifica uma entrada de dungeon e decide atravessá-la. Como reconhece retorno, próximos passos e recompensas. Onde hesita, repete comandos ou percorre um trecho sem saber o que procurar. |
| Encerramento e pós-jogo | Se entende o que terminou e por que continuar. O que escolhe após o epílogo. Registrar a transição para uma atividade pós-jogo quando ocorrer. |
| Vida livre | Qual atividade escolhe, por quanto tempo permanece nela, quando troca e o motivo. O que faria em outra sessão e o que sentiu como espera ou repetição. |

Observe primeiro. Quando houver hesitação, pergunte «O que você está tentando fazer agora?» ou «O que esperava que acontecesse?». Se a pessoa pedir auxílio ou ficar bloqueada, anote a situação antes de ajudar. Registre o instante, as palavras ou a ação exata, se o auxílio foi pedido ou oferecido e se ele permitiu seguir. Marque a primeira realização antes ou depois do auxílio. Reserve objetivos, dicas de rota e comandos específicos para o momento em que houver necessidade de intervenção.

Ao terminar, peça que a pessoa descreva o trecho que mais quis continuar, onde perdeu o ritmo e o que voltaria a fazer por vontade própria. Guarde exemplos concretos ao lado das opiniões. Registre problemas de clareza mesmo quando o comando ou a rota tiverem funcionado.

## Fechar e retestar

- Registre os achados no backlog com o perfil, a revisão, o ponto da jornada, como reproduzir, o que ocorreu, o impacto e o responsável. Vincule o resultado do reteste a cada cartão de problema.
- Use os tempos reais e os relatos para revisar as metas de duração. Preserve o relógio e a progressão da candidata ao comparar as rodadas.
- Confirme as três sessões independentes da campanha e a sessão de vida livre sem bloqueio crítico. Cada registro identifica perfil, auxílio e cobertura. Uma regressão automatizada pode reproduzir a falha e confirmar a correção técnica. O aceite da experiência vem da observação humana.

Sammy transferiu as quatro sessões para a E7. O BL-048 concluiu a preparação técnica e o BL-048.01 aguarda a observação humana.
