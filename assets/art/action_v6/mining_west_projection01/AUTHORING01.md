# W starter — receita de ferramenta própria

23/10/2026. Preparada a partir de `plan01.json` da root e baseline59858, sem executar serviço, motor ou pintar PNG. As duas ampliações de referência são nearest de nossos arquivos E/north_long existentes e não são assets novos.

A leitura lateral da cabeça do piloto E é referência de construção: arco com ponta curva longa, contraponta curta, encaixe compacto, aço com planos e cabo com cauda próxima da mão. K0/K1 de W recebem arcos e faces próprios, mais próximos dessa leitura lateral que a projeção estreita de costas; a largura não vem de espelhar outro atlas. K1 fecha a cabeça uma linha em profundidade junto à rotação literal do avanço.

K2/K3 têm eixo localP18,35→S20,28; o cabo atravessa esse alinhamento até o encaixe aproximado24,14 e termina emy37. Cabeça oblíqua própria tem curva longa para a esquerda/superior e contraponta curta para direita/inferior, com faces diferentes das poses erguidas. A mesma ferramenta ocupa os dois slots porque pegas, rotação, profundidade e segmentos são idênticos; o assentamento vem da origem/corpo diferente, preservado no plano. Não reusar a arte NW nem fingir uma mudança de forma para criar um quinto desenho.

K4 usaP17,29/S20,23, crop40×44 e nova projeção de recolhimento, cauda até31. O corpo tem a segunda mão inativa e assim continua; a opacidade da guia localS, quando houver fonte, não certificará mão corporal. Nos demais quatro quadros a flag é ativa. K0/1 são40×56 e K2/3 são40×48, com padding transparente além dos crops menores em slots40×56. Pivôs, escala, giros, depth10, segmentos, camadas e proveniência corporal ficam literais.

São quatro desenhos em cinco slots, paleta própria de sete cores. A fonte PNG real deverá confirmar pegada opaca, conectividade da cabeça/cabo, cauda, material, crops e a perspectiva completa com os corpos. Nenhuma working-edge nova é inventada no preparo: será um endpoint factual após ler o PNG. As coordenadas da cabeça acima são decisões de desenho, não pontos calculados para acertar o contato canônico.

`tool01/request01.json` é a receita; `service_call01.json` contém argv pronto para execução pela root. Transporte final80ms, total480ms; gameplay permanece475ms e contato140ms. A root aguarda coordenação/feedback NE antes de rasterizar. Não há fonte, aceite independente, tiers ou publicação nesta preparação.
