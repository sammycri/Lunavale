# BL-033 — Elevador e três faixas de terreno

## Descidas e marcos

O guincho de Pedra Clara tem um painel do elevador, indicado na placa da estrada, no livro de Otávio e no mapa. A primeira incursão começa a pé na boca da Aurora. Quando o jogador alcança os pisos 4, 8 e 12, o painel acende um indicador e libera o destino correspondente. A volta pela escadaria norte permanece disponível quando o guardião está ativo. O elevador retoma a mesma instância da expedição do dia e permite repetir o confronto.

[Painel junto ao guincho](02_guincho_piso_08.png) · [Pisos 4 e 8 alcançados, com o 12 trancado](03_painel_piso_08.png) · [Os três destinos disponíveis](03_painel_piso_12.png)

| Ensaio | Cobertura |
| --- | --- |
| [Descida e elevador na prévia E3](descida_e_elevador.txt) | Nova história, oferta fechada, conversa presencial com Rony, entrada a pé, descidas reais até o Núcleo, bloqueio por guardião nos pisos 4 e 8, passagem 8→9 condicionada a Clóvis e à comunidade. Retorno, gravação e recarga no exterior antes de retomar os pisos 4, 8 e 12 pelo guincho. A identidade da expedição e o guardião sobrevivem ao retorno. Um baú aberto a pé no piso 4 continua recolhido e o pagamento ocorre uma única vez. |
| [Escadarias](regressao_das_escadarias.txt) | Parede norte, rota alcançável, cancelamento, confirmação e recuperação após Continuar. |
| [Pedra Clara](regressao_de_pedra_clara.txt) e [interiores](auditoria_dos_interiores.txt) | Terreno exterior, ligação entre fachadas e mina, pontos de entrada e destinos dos moradores. |
| [Fatia E2 com teclado](regressao_da_e2.txt) e [com toque simulado](regressao_da_e2_com_toque.txt) | Nova história, aquisição das ferramentas e retorno pela escadaria do segundo piso. |

O [ensaio de integração](../../../tests/test_e3_exteriors.gd) usa `--e3-preview --aurora-progression`. Ele remove o combate ambiente e prepara as vitórias sobre os guardiões e as permissões narrativas apenas depois de conferir as travas na caminhada. O percurso valida a descida, a reentrada e o acesso ao Núcleo. O combate final, os santuários e a cena de Clóvis têm cobertura própria nos cartões dependentes.

## Terreno da Aurora

| Pisos | Tratamento integrado | Captura |
| --- | --- | --- |
| 1–4 | Ardósia da primeira incursão e iluminação mais quente junto às passagens | [Piso 1](04_terreno_piso_01.png) |
| 5–8 | Lajes desgastadas, juntas de alvenaria e relevos nas faces da parede | [Piso 5](04_terreno_piso_05.png) |
| 9–12 | Rocha azul-escura com raízes nas fendas e conduítes embutidos nas paredes | [Piso 9](04_terreno_piso_09.png) |

Os materiais seguem as células de chão e parede existentes. As texturas novas usam o ImageGen integrado com a ardósia de Lunavale como referência de densidade. Os registros de [alvenaria](../../../assets/art/e4_aurora/aurora_masonry.provenance.json) e [rocha profunda](../../../assets/art/e4_aurora/aurora_bedrock.provenance.json) contêm as instruções completas, os hashes e a preparação em 256×256 para células de 32 px. A preparação usou a mesma técnica de espelhamento em quatro quadrantes do piloto E2 e conferiu igualdade dos pixels nas bordas opostas. As faces das paredes são desenhadas a partir da máscara de piso.

O PixelLab documenta tilesets top-down conectáveis de 32 px e opções de transição para paredes. O conector do PixelLab não estava disponível nesta sessão. [Documentação de tilesets do PixelLab](https://www.pixellab.ai/docs/tools/create-tileset)

O BL-033 continua com as arenas dos pisos 4, 8 e 12, as cenas espaciais da Câmara Azul e do Núcleo e a variedade de recursos e perigos das três faixas.
