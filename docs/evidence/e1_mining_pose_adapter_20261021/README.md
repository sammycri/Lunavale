# Corpo e trajetória capturada — adaptador opt-in

21/10/2026. `MiningPose.bind` liga a amostra corporal ao mesmo `MiningStroke` capturado pela ação. Não aceita alvo, IK ou mudança de sockets: altera apenas origem/rotação da ferramenta. A revisão declarada pelo clip, direção, anchors, canvas e posição do ator precisam coincidir. Variação de aparência com geometria igual permanece possível; o compositor ainda recusa palmas desencaixadas.

Main usa o mesmo preparo de pose no desenho comum e na partição de profundidade do minério. O relógio opt-in avança até o toque confirmado, sustenta a fase alcançada e retorna pelo prefixo completo. Cancelamento limpa a trajetória. O campo ausente conserva composição antiga; o campo inválido não recupera silenciosamente o rig anterior. Nenhuma trajetória ou família nova foi ativada no catálogo normal.

Unidade65passou, com a geometria estática N03/0,45 em origens fracionárias, negativos de revisão/direção/geometria/posição e landmarks do relógio no Main. Não anima o corpo nem simula caminhada. Os sete consoles anexos passaram: varredura158, input da trajetória177, sampler160, compositor130, movimento958, gesto livre358 e contato626. A ordenação16também foi executada separadamente. A revisão independente do adaptador ainda está em andamento.

`source_snapshot.json` e as21cópias foram coletados **depois** dessas verificações; não são uma baseline antes/depois delas. A observação independente terá seu próprio congelamento. A última regressão integral continua a rodada50documentada, anterior ao adaptador. O runner agora configura51 suítes, incluindo `test_mining_pose`; não se afirma que51já passaram em rodada integral.

O próximo consumidor é um único piloto corporal N03. Chaves precisam manter palmas reais no cabo durante a curva contínua; o adaptador não torna um corpo parado em animação correta nem aprova a família artística, outras direções, tiers ou E1.

Atualização: a [revisão por observador independente](../e1_mining_pose_adapter_review_20261021/README.md) encontrou uma comparação de tipos inválidos e a correção passou110 casos próprios. As tentativas01/02retêm as falhas;03passou com cache de autoria e04passou84com resolvedor normal após importação nativa. O agente atingiu capacidade depois de concluir04; coordenação conferiu os resultados e snapshots, aceitando somente integração técnica para pilotos. Não há rodada integral51ou família aprovada.
