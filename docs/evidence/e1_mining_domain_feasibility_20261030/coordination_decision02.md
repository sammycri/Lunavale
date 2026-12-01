# Próximo protótipo: apresentação capturada pela célula

Decisão da coordenação,30/10/2026. **Escolhida a alternativa1 para um protótipo isolado de dados/envelope**, preservando a seleção por célula inteira, gesto livre e movimento contínuo. A [contraprova](analysis01/note01.md) invalida a exigência anterior de uma única pose fixa por vista cobrindo todo o domínio. Não produzir a projeção B como suposta solução global.

O contrato de gameplay normal permanece intacto. `WorkIntent` continua escolhendo e congelando a célula; compatibilidade, LOS, energia, HP e recompensas continuam nativos. O novo planejamento visual não consulta recursos, IDs, alfa, espécie de pedra, tier ou tamanho do ocupante para escolher onde alcançar. A mesma célula vazia produz o mesmo plano do gesto. Uma eventual apresentação sem pose disponível precisa ser explícita; não aprova fontes antigas por fallback.

## Prova mínima antes de novas fontes

O candidato de dados usa uma região interior **20×20**, deslocada **6px** para dentro de cada borda do tile32. O foco é o ponto dessa região fechada mais próximo da origem capturada. Ele pertence à célula congelada e depende apenas dela e dos pés. Não é uma ponta obrigatória calculada a partir do minério: é um alvo de planejamento de atuação ainda sujeito à prova de anatomia e composição.

A apresentação captura foco, vetor contínuo, distância e vista em oito setores no começo do gesto. A vista acompanha a direção real desse esforço; pode diferir da direção usada para escolher o vizinho quando o ator está perto de uma quina. O corpo, suas pegas e a projeção da ferramenta terão autoria adequada a essa vista. Não mover pés/root/célula, deformar uma ferramenta ou fazer a mão deslizar num bitmap para alcançar o ponto. Equipamentos da família compartilharão o mesmo plano corporal e os mesmos marcos.

O recuo6 é um parâmetro explícito do protótipo, escolhido antes de novos resultados de pedra. Não é uma constante copiada de Stardew nem certificado de contato. O maior afastamento teórico para um vizinho é `sqrt(2)×(32+6)`, aproximadamente53,74 unidades; a menor distância possível ao foco é6. Isso exige comprovar um envelope humano e pode exigir poses próprias de alcance próximo/médio/distante. Não se afirma que esse envelope já existe.

Primeiro implementar **somente um módulo puro de planejamento e sua prova de domínio**, incluindo as duas origens da contraprova, oito direções, limites, negativos, ponteiro, frações e invariância a ocupação/tier. Sem rig, desenho, alfa, alteração de dano ou Main. Registrar o limite de precisão das coordenadas e os resultados; não transformar “ponto dentro do tile” em aprovação artística.

Depois dessa prova, escolher uma vista/starter e autorar uma pequena amostra de atuação dentro de um envelope declarado, com a ferramenta separada e duas pegas reais. A revisão humana da anatomia e a integração contra as posições originais precedem expansão. Se o envelope for inviável, registrar a causa e reavaliar o candidato antes de gerar famílias. A alternativa2 permanece documentada como possível revisão explícita da seleção; não foi implementada. A alternativa3 não foi escolhida para substituir contato convincente por uma faísca remota.

## O que este protótipo não encerra

Não garante contato com toda silhueta, oclusão, fluidez, acesso do seed82424,32 combinações, novos minerais, BL-007.08 ou E1. A consulta de Stardew sustenta separar seleção e desenho; não prova nossa adaptação, diagonais ou alcance. Fontes e testes dos contratos anteriores continuam preservados. Não há publicação parcial ou mudança no jogo normal por esta decisão.
