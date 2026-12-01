# Revisão visual independente — NE0/1/4/5

**Parecer favorável às quatro candidatas exatas, na arena declarada.** Não é publicação normal nem aceite do conjunto de 64 entradas. O revisor não é autor destas fontes e não executou Godot, janela ou geração de arte.

Foram lidos os quatro `candidate.json`, registros/pivôs e holds; os quatro recibos GPU e seus resultados reais; quatro pranchas estáticas de chaves; todas as 1.096 capturas sequenciais em 12 pranchas de recortes fixos 1×; as 12 sequências finitas em nearest 3×; 56 PNGs pontuais das emendas em 60 Hz, em quatro pranchas 3×; e os quatro PNGs originais `60_finite_idle.png` inteiros, 960×540, em 1×. Os outros 112 PNGs pontuais estão pinados e disponíveis, mas não foram abertos individualmente nesta leitura. Isso evita confundir o inventário de 1.264 PNGs com o alcance óptico observado.

A leitura temporal foi a sequência ordenada de PNGs e os relógios reais. Não há MP4 nesses diretórios e não se alega reprodução de vídeo em interface. As pranchas CPU são auxiliares literais dos PNGs GPU: crop de tela fixo `[432,220,560,332]`, sem recentrar o ator, trocar fundo, redesenhar, interpolar ou corrigir a câmera. O pequeno deslocamento na tela durante a parada acompanha a câmera; a posição no mundo fica fixa no contrato real do harness.

| Entrada | Atuação observada | Decisão restrita |
| --- | --- | --- |
| NE0 — R0→W0→idle, 40/65/75 ms | O braço aberto recolhe junto da perna livre. O assentamento encurta a silhueta sem inverter a passada; W0→idle fecha o apoio. | Aceita esta entrada. |
| NE1 — R1→W1→W0→idle, 35/40/55/75 ms | W1 conserva a mesma metade da passada; a bota livre recolhe para W0. Não aparece uma passada contrária extra. | Aceita esta entrada. |
| NE4 — R4→W4→idle, 40/65/75 ms | Braço e perna da outra metade assentam coerentemente. A mudança do plano da cabeça e da sobreposição das botas lê como estabilização, sem troca de personagem. | Aceita esta entrada. |
| NE5 — R5→W5→W4→idle, 35/40/55/75 ms | A passada inicialmente mais aberta comprime para W5 antes de W4; o breve hold de preparação é visível nas três taxas. Não há teleporte de pé ou passo reverso evidente nos PNGs. | Aceita esta entrada. |

Roupa azul, cabelo, alça diagonal e bolsa mantêm identidade nas quatro rotas. O repouso final é fechado e conserva direção NE; não mantém a passada aberta. A emenda de entrada conserva a pose da corrida, em vez de inventar uma fase intermediária. O fechamento em idle não acrescenta um solavanco visível após a última pose já assentada. O raster 30 Hz contém as fases necessárias nas três taxas de atualização; não foram inventados quadros para prolongar holds.

Pausa cobre o ator com o modal em parte das capturas: esses pixels não permitem certificar a pose escondida. O estado/relógio congelado é dado funcional do harness e a sequência visível depois de Continuar retoma o assentamento. Novo movimento e dash interrompem sem uma pose antiga persistir nos quadros seguintes examinados. A transferência de mapa é feita por API; a imagem após ela pode colocar o ator fora do crop fixo. Não há aceite visual de navegação, colisão de obstáculos, passagem de mapas ou cenário derivado desse caso.

Os resultados GPU são NE0 660, NE1 540, NE4 581 e NE5 619 verificações, sem falhas; os resultados headless são 319/333/319/333. Os recibos têm exit 0, logs OpenGL/NVIDIA e foco verdadeiro em todos os frames registrados. Os hashes antes/depois/current das fontes do harness coincidem no momento desta revisão. Estes números sustentam a procedência e o comportamento; o parecer artístico acima decorre dos pixels e da ordem das poses, não do placar.

`review01.json` fixa os quatro candidatos e os resultados. `input_pins01.json` pina fontes e todos os PNGs; `receipt_pins01.json` acrescenta logs/recibos/headless. `boards_manifest01.json` identifica os 36 auxiliares gerados, dos quais 28 foram abertos nesta revisão. As oito pranchas de emendas 30/144 Hz permanecem auxiliares não abertas; seus momentos também aparecem nas sequências completas. Outros ângulos, outras entradas NE já aceitas, parada em obstáculos, jogo normal e família completa exigem suas próprias decisões. Nenhum catálogo, PNG de produção, harness ou estado normal foi alterado.
