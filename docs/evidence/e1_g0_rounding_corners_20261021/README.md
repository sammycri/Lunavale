# Sonda nativa estreita — cantos de arredondamento

**A cadeia permanece retida, inclusive com G0 virtual.** Na fase fixa .4700, nenhuma das quatro poses serve em todas as quatro origens capturadas. O domínio anterior de8 origens era uma medição finita útil, mas insuficiente para planejar uma cronologia global garantida. Não se alterou arte, socket, tolerância, perfil, relógio, runtime ou resultado histórico.

`attempt01/` passou a integridade: **300 verificações,48 avaliações,zero falhas/erros/avisos e90 fontes antes/snapshot/depois idênticas**. Nenhum Godot gráfico, importação, input/caminhada ou geração foi executado.

## Domínio fixado antes da execução

Fases **.4224/.4226/.4700**, sem deslocamento dos pés. Cada origem foi formada no motor por `Vector2(32,60)*(47/56)+Vector2(x,y)`, com x/y independentes em200.499 ou200.501. Não houve busca de pontos favoráveis. As quatro origens Vector2 resultantes são:

| Índice | x mundial | y mundial | Origem do retângulo corporal arredondado |
|---|---:|---:|---|
|0 |227.356140136719 |250.856140136719 |200,200 |
|1 |227.356140136719 |250.858154296875 |200,201 |
|2 |227.358154296875 |250.856140136719 |201,200 |
|3 |227.358154296875 |250.858154296875 |201,201 |

Usam-se os mesmos C1/G1/C2 decodificados, palmas/layers originais, perfil proposal02, MiningPose e SemanticRenderer reais, height47 e guarda2px. G0 continua **somente palmas planejadas P29,39/S36,37**, nominal .433, sem pele ou PNG próprios. Sua textura C1 serve apenas a bounds/resolver; não demonstra que os sockets virtuais existem no desenho. O probe verifica invariância de layers/sockets/pivô/registro, Stroke e ponta mundial em todas as avaliações.

`prepare.py`/`observer_derivation.patch` documentam apenas a mudança de domínio e campos diagnósticos de rounding sobre o observador anterior. Não criam um clip. A fase consultada é contexto de bind, não intervalo autoral. Recursos Texture2D nativos já importados são resolvidos sem novo import.

## Resultado real do Renderer

| Fase | C1 passa | G0 virtual passa | G1 passa | C2 passa | Uma pose comum às4 |
|---|---:|---:|---:|---:|---|
|.4224 |4/4 |3/4 |1/4 |0/4 |C1 |
|.4226 |3/4 |4/4 |3/4 |0/4 |G0 virtual |
|.4700 |0/4 |2/4 |3/4 |2/4 |**nenhuma** |

Em .4700, o tool.origin mundial é223,234 nas quatro consultas, enquanto o retângulo corporal tem os quatro arredondamentos da tabela. Por isso os erros relativos mudam. São os comandos efetivos do Renderer, não uma expectativa analítica de que os extremos seriam independentes.

Testemunhas .4700, erros P/S em pixels lógicos:

| Origem | G1 | C2 | G0 virtual |
|---|---|---|---|
|1 |.976281226 /.890557528, passa |2.575960875 /2.556100607, **recusa** |1.471738935 /.890557528, passa |
|2 |1.644118309 /2.158478498, **recusa** |1.442380071 /1.437358379, passa |2.700188160 /2.158478498, **recusa** |
|3 |1.789727688 /1.889995933, passa |2.438898802 /2.432133436, **recusa** |2.470529318 /1.889995933, **recusa** |

As duas origens1/2 já bastam para recusar a escolha de uma única pose nessa fase. Cada origem separadamente possui alguma pose válida; selecionar pelo contexto ocultaria o defeito em vez de resolver uma cronologia global. Não foi implementada essa seleção.

## Relação com o enclosure e os estudos anteriores

A coordenação encontrou exploratoriamente faixas conservadoras .42282..46907 para G0, término C1 .42233 e início C2 .47052. Esta sonda confirma um limite omitido pelo domínio antigo em .4700. O fato de C1 passar nos quatro cantos em .4224 e G0 em .4226 não refuta, por si, um enclosure conservador: uma condição suficiente sobre um conjunto maior não é necessariamente uma condição necessária destas quatro consultas. As fases entre .4224 e .4226 não foram executadas, e quatro frações não esgotam as possíveis. Não se declarou que as contas exploratórias sejam uma prova exata; fórmula, correlação dos rounds e guarda de deslocamento ainda exigem seu próprio gate.

O resultado anterior continua correto **nos seus101×56 contextos**, e não é reescrito. Os endpoints C1/G1/C2 também não são invalidados por serem inelegíveis em outras fases. G0 permanece uma hipótese de autoria, não uma pose aceita. Os arquivos dos dois índices anteriores foram novamente conferidos sem alteração no fechamento deste pacote.

Parecer independente: **reter o planejamento da cadeia global com estas quatro poses**. A grade anterior não garante a ponte; há agora testemunhas nativas concretas, sem necessidade de ampliar tolerância ou mudar a curva para obter uma conclusão. A sonda tampouco mede a extensão contínua da lacuna, todos os rounds, offsets próximos de .01, anatomia, ação em movimento, contato/LOS/dano ou extração. Nenhuma nova recomendação de timing, pixels ou job é consequência automática.

`attempt01/result.json` contém todas as48 observações, inclusive body/tool origins antes/depois do round. `sources_before.json`, snapshot e `sources_after.json` registram os bytes. `index.json` fecha só este estudo novo. Projeto e fontes normais continuam intactos.
