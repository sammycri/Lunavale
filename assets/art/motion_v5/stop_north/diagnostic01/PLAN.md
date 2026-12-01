# Duas entradas N — diagnóstico e propostas CPU, 21/10/2026

Proponho testar **somente N/run3 e N/run7**, com as quatro fontes existentes de cada sequência. Não é aceite de atuação ou autorização de controlador. Nenhuma nova arte é necessária para experimentar estas duas hipóteses; se a compressão de W4 resultar em salto no movimento real, a lacuna será uma única pose de dupla plantada/assentamento N com cabeça e roupa literais, antes de ampliar qualquer lote.

| Entrada | Seleção proposta | Intervalos | Duração |
|---|---|---|---|
| N/run3 | R3 → R4 → W4 → idle N original | 40 / 40 / 80 / 60 ms | 0,22 s |
| N/run7 | R7 → R0 → W4 → idle N original | 40 / 40 / 80 / 60 ms | 0,22 s |

São sequências finitas de fontes literais: R4/R0 são os adjacentes das entradas correspondentes, não cobertura emprestada. Em N3 o apoio na esquerda da imagem termina de baixar, e a bota livre chega à dupla plantada W4; em N7 ocorre o apoio oposto. Não há retorno para outra pose de impulso após W4. Nos quadros CPU 1×/3× a alça diagonal/bolsa continuam presentes, os braços recolhem e a cabeça conserva a identidade vista por trás. Não há rosto frontal ou olhos para julgar nesta vista.

O principal gate é a compressão curta ao trocar da corrida para W4 e o assentamento final até idle. A cabeça/ombros mudam ligeiramente de altura e inclinação; não foi usado offset para esconder isso. As medidas de borda alpha ajudam a localizar, sem provar sola física: R3→R4 passa de [58,53] para [59,54]; R7→R0 faz [53,58]→[54,59]; W4 e idle terminam [59,59], tudo no espaço local registrado. Os pares são esquerda/direita da imagem, não comprimento de ossos. A proposta precisa revisão independente em sequência antes de qualquer input/controle.

## Metadados reais resolvidos

`inspect_sources.py` reproduz em CPU a resolução literal de `ActorMotionCatalog`: catálogo v3, actions, overlay v4, overlay v5, substituindo o clipe completo de cada estado/vista conforme `_merge_overlay`. Não executou Godot ou chamou `Motion.visual` nesta rodada. `resolved.json` guarda os clipes após essa resolução, os proprietários e os hashes efetivamente lidos; o observador confere também os metadados N que já haviam sido exportados pelo runtime na auditoria histórica de roupa, sem reescrever essa auditoria.

R3/R4/R7/R0 vêm do estado **run/up** substituído por v4, mesmo que o diretório legado dos PNGs se chame `hero/dash/up`. R usam rect (0,0,64,64), pivô (32,60), registro (0,2). W4 vem de **walk/up** v3 e mantém registro (0,4). Idle/up v3 usa registro (0,2). Esses dois pixels diferentes já pertencem aos clipes normais; não foram inventados nem ajustados para alinhar as propostas. A escala autoral é 56, preservada. Os boards mostram o canvas nativo com colocação literal e ampliação nearest, **não são capturas Main a 47 px**.

## Comparações que não entraram na seleção

Walk0..3 ou walk5..7 ainda conservam uma perna livre; podem prolongar o gesto sem concluir a dupla plantada. W4 oferece esse encerramento nos dois apoios e mantém a roupa normal. A recuperação do dash N v5 foi examinada separadamente: seu frame efetivo3 ainda abre uma perna, o4 muda mais a inclinação do tronco/cabeça e mantém antebraços próprios do dash; o5 é referência neutra. Não selecionei esses trechos só porque o dash foi aceito. Eles usam o recorte autoral (0,8,64,64) de PNGs maiores, registro (0,2); ignorar esse recorte produziria medidas falsas de altura/apoio.

Os quatro sheets `idle/run/walk/dash_1x/3x.png` documentam os insumos comparados. `shortlist_1x/3x.png` aproxima as alternativas. `source{3,7}_keys_1x/3x.png` e `source{3,7}_timeline30hz_1x/3x.png` mostram as propostas; recortes menores de N7 foram derivados dos próprios boards apenas para leitura, sem novos pixels de arte. As candidatas e fontes exatas estão em `source{3,7}_proposal01/`.

## Limites e próximo gate

Somente CPU/leitura: não houve pintura, geração, custo, Godot, janela gráfica, tween, atribuição de movimento mundial ou alteração de script/catálogo normal. Nenhum congelamento de Main/runtime foi solicitado durante a frente de preparo da coordenação. Os hashes identificam esta leitura, não uma promessa de estabilidade futura. Cobertura e AnimationReview permanecem 16/64, E/S; estas duas propostas N não contam como aceites.

Próximo gate proposto: revisão independente destas duas cronologias nativas; só depois, se autorizada, controle real com entrada exata N3/N7, registros literais e câmera/posição mundial distinguidas. Se W4 mostrar salto, recusar o encaixe e pedir a pose mínima, sem alterar registro, usar bbox ou interpolar pernas para forçar aceite. Não iniciar as outras seis entradas N agora.
