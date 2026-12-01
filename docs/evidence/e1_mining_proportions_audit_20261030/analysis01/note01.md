# Proporção e alcance: referência estática versus Lunavale

A hipótese é **parcialmente sustentada**: nos recortes medidos, nosso herói é menor relativamente à célula. Isso aumenta o esforço proporcional do foco53,74, mas não explica sozinho as fontes ruins nem prova impossibilidade anatômica. Nenhum contrato ou critério foi alterado.

| Medida | Lunavale | Stardew da instalação autorizada |
| --- | --- | --- |
| Tile mundial |32 |64 |
| Quadro nativo do corpo |64×64 |16×32 |
| Escala de composição |47/56 |4 |
| Canvas de destino, com transparência |53,714×53,714, arredondado54×54 |64×128 nominal |
| Altura alfa do idle S/E na fonte |56/56px |27/28px, somente camada base |
| Altura visível ideal após escala |47/47 unidades |108/112 unidades |
| Altura visível por tile |1,46875 |1,6875/1,75 |

Os quatro idles próprios foram resolvidos pelos mesmos overlays do catálogo; SE tem55px alfa→46,161 unidades e N54→45,321. Os quatro recortes privados conferem os hashes/medidas já registrados; S/N têm27px de base e E/W28. **47 é nosso parâmetro relativo à referência56, não a altura do canvas64.** Compará-lo diretamente com o quadro128 da referência mistura medidas. Em S/E, a comparação de alfa dá aproximadamente13%/16% menos altura por tile aqui. É comparação da nossa arte vestida com a base privada sem composição de cabelo/roupas/ferramenta: não uma medição de gameplay completo. As alturas em mundo são fórmulas; não medi uma nova captura Godot nem rastros subpixel.

Nosso pivô gráfico é(32,60), REG0 em S/E/SE; N usa REG(0,2). Na referência, StandingPixel é o centro inteiro da bbox normal sem montaria48×32. Isso **não** certifica um pivô na bota desenhada. O renderer usa origens/posições por vista/etapa; não medi um pivô universal de corpo ou palma na cena composta.

O foco distante do nosso protótipo é53,740 unidades:1,679tile e1,143vez a altura visível47. O fallback direcional da referência, desde o centro da bbox, produz64 N/S e72 E/W:1/1,125tile. Em unidades proporcionais a tile32, seriam32/36, sem serem receita de arte. O ramo especial tem80/88; o clique tem outros ramos de vizinhança por eixo. Portanto esses números não são alcance máximo universal, raio físico ou distância bota→ponta. A picareta própria atual tem palma→pixel metálico de38,833nativos→32,592unidades projetadas, não uma medida3D nem alcance desde os pés. A distância equivalente da ferramenta visível de Stardew permanece **não certificada** nesta auditoria.

A cadeia estática comprova seleção de ponto lógico e resolução por célula/objeto ou footprint do clump, separadas do desenho. O trecho de efeito inspecionado não exige interseção do metal opaco com toda silhueta de pedra. **Não foi comprovada promessa de ponta tocar toda pedra em toda posição contínua; também não foi observada uma cena completa que prove a ausência desse contato.** Não usar esse limite para aceitar nossos vãos. A referência tem quatro vistas; nossas oito continuam requisito.

Alternativas para decisão explícita, preservando tiles iguais, pedras1×1/2×2, gesto livre e movimento contínuo:

1. **Rever a proporção global de arte** mantendo tile32/neighbor8. Altura visível54–56 apenas igualaria a razão da base medida; não é recomendação pronta nem prova de contato. Exige direção de arte, personagem/equipamentos/ambientes/oclusão e perfis versionados, sem aumentar uma pose isolada ou esticar ferramenta.
2. **Rever nosso seletor de ponto lógico contínuo**, com efeito no tile inteiro. Preserva o pedido do usuário, mas muda explicitamente a regra mais forte que nós adotamos: mesmo vizinho dos pés para qualquer fração. Não copiar32/36 cegamente nem voltar ao vetoR2. Novo domínio/indicador e contato humano precisam de piloto/regressões próprios.
3. **Manter escala e seleção e comprovar um envelope de apresentação próprio**, com suportes viáveis. O foco máximo e a stance continuam não aprovados; não gerar mais famílias a partir de endpoint ou aceitar as três fontes retidas. A folga dos apoios perto de obstáculos é parte necessária dessa prova.

Recomendação: escolher primeiro a direção de escala/seleção/envelope antes de novo job corporal. Três desenhos ruins são evidência das tentativas, não contraprova de todas as anatomias. Nenhuma destas alternativas relaxa automaticamente o gate visual. Leitura estática apenas, DLL instalada re-hash igual7f1e5b8e…,31 fontes literais,14 controles sem falhas. Código privado/CIL/arte não foram copiados para a evidência; só medidas, conceitos e hashes.
