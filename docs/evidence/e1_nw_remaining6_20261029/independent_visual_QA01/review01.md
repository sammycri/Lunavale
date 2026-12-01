# Revisão independente — NW0/1/2/4/5/6

**Favorável às seis candidatas exatas na arena do controlador.** O revisor não é autor das seleções NW. Nenhum motor/janela, geração, pixel de jogo ou catálogo foi executado/alterado por este revisor. Não há aceite herdado de NW3/NW7 ou NE, nem publicação normal ou aprovação da família inteira.

Leitura: seis pranchas de chaves 3×, candidatas/fontes/registros/holds; todas as 1.639 capturas sequenciais válidas em 18 pranchas de crops fixos 1× ; 18 sequências finitas em nearest 3× ; 84 PNGs pontuais de emendas 60 Hz em seis pranchas 3×; e seis originais `60_finite_idle.png` inteiros 960×540 em 1×. Foram abertas 42 das 54 pranchas auxiliares. As 12 pranchas de emendas 30/144 Hz estão disponíveis, não abertas separadamente. O inventário pinado contém 1.891 PNG originais, e não significa 1.891 arquivos abertos individualmente.

NW5 usa **gpu02**. NW5_gpu01 continua preservada e excluída: 92 quadros/falhas de foco, fontes estáveis, sem outro motivo de falha registrado. Os demais aceites usam gpu01. A exclusão é explícita no JSON, e nenhuma imagem da tomada inválida sustenta este parecer.

| Entrada e holds(ms) | Atuação observada e decisão restrita |
| --- | --- |
| NW0 R0→W0→idle,40/65/75 | Perna livre e braço assentam juntos; apoio final estreito, cabeça e alça conservam NW. Aceita a entrada. |
| NW1 R1→W1→W0→idle,35/40/55/75 | W1 recebe a passada e W0 recolhe, sem etapa para trás aparente ou corrida ainda aberta no repouso. Aceita a entrada. |
| NW2 R2→R3→W0→idle,35/40/65/75 | R3 recolhe o apoio da mesma metade antes de W0. O segmento adicional lê como recepção, sem reabrir ciclo ou dar impulso novo no lugar. Aceita a entrada. |
| NW4 R4→W4→idle,40/65/75 | Braços abertos descem para o corpo, a bota livre fecha e a bolsa mantém identidade. Aceita a entrada. |
| NW5 R5→W5→W4→idle,35/40/55/75 | W5 recebe a segunda metade, W4 assenta sem recuo aparente ou troca de personagem na compressão do tronco. Aceita somente a candidata exata e gpu02. |
| NW6 R6→R7→W4→idle,35/40/65/75 | R7 reduz a passada para a mesma base antes de W4. A bota elevada aproxima-se do corpo sem salto de apoio ou novo impulso evidente. Aceita a entrada. |

Plano da cabeça e sobreposição das botas mudam coerentemente com a estabilização; não vejo giro para a câmera e volta. Alça/bolsa ficam do lado correto, com fontes próprias NW. Nas três taxas as poses necessárias aparecem na captura 30 Hz; nenhum quadro foi inventado para preencher hold. O idle conserva direção e identidade, sem solavanco posterior à pose assentada.

As emendas visíveis de saída/entrada preservam a corrida própria. Movimento e dash deixam a parada nos quadros subsequentes examinados. Na pausa o modal cobre parte do ator: pixels cobertos não são certificados; o congelamento de relógio/posição é dado funcional e a retomada visível conclui a parada. A câmera continua assentando na tela enquanto o harness conserva posição mundial exata. Transferência por API pode pôr o ator fora do crop; não certifica navegação/apresentação de mapas.

GPU válidas: 660/540/564/581/619/649 verificações, zero falhas, foco verdadeiro em todos os quadros registrados e recibos exit 0. Fontes antes/depois coincidem; candidatas e PNGs permanecem iguais aos hashes do teste. O parecer artístico decorre dos pixels/ordem das poses, não do placar. A arena com calibração inicial por taxa não prova obstáculos, navegação, cenário ou jogo normal; sessão conjunta e 64 entradas continuam gates próprios.

O método temporal foi a ordem dos PNGs e relógios reais, sem alegação de reprodução de vídeo em interface. Os scripts de extração só fizeram crop fixo `[432,220,560,332]` e nearest, sem recentrar, redesenhar ou interpolar. Os dois manifestos/pins distinguem lote inicial de quatro e complemento NW5_gpu02 / NW6_gpu01. O JSON fixa candidatos, resultados, limites e exclusão. Nenhuma entrada foi modificada.
