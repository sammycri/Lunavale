# Viabilidade da projeção SE — decisão antes de novas fontes

**A combinação corpo/pegas05 + ferramenta atual está demonstradamente inviável no centro original. Não está demonstrado que toda postura humana com essa ferramenta seja impossível. Recomendo um piloto B de projeção própria com cabo útil maior, mantendo a sobra curta depois da palma.** Nenhuma nova arte, rig, código ou comparação simulada de uma ferramenta candidata foi produzida nesta nota.

## O que o ensaio realmente decidiu

O corpo05 recebeu aceite artístico restrito e passou tecnicamente nos mesmos nove casos. No contexto real, os três vãos foram **15,2643 / 6,0828 / 4,4721 px**, respectivamente centro, antigo primeiro elegível e primeira colisão. A cabeça metálica permaneceu visível; não foi um erro de foco, cache, oclusão ou faísca ausente. O dano independente da apresentação não converte esses vãos em acerto visual.

As duas palmas05 estão em `(46,53)` e `(53,57)`. A projeção publicada tem pegas `(14,32)`/`(14,24)` e ponta `(20,14)`. A distância rígida pega→ponta é aproximadamente **18,974 px nativos**, ou **15,924 px lógicos** à escala 47/56. O trecho útil até o metal é curto; a sobra já curta abaixo da mão não é o trecho que precisa crescer.

No centro original, a origem de ferramenta registrada foi `(925,333)`. A borda opaca mais alta da rocha começa em y356; portanto qualquer metal precisa vencer pelo menos 23 px verticais a partir daquela pega. A cabeça regional ativa aprovada está no retângulo local `[8,10]..[21,19]` do recorte, considerando células fechadas. O maior raio possível dessa região em relação à pega é `sqrt(7²+22²) × 47/56 ≈19,376 px`. Mesmo reservando 1,5 px conservadores para raster/arredondamento, ele fica abaixo de 23 px. **Só girar a arma na mesma palma não resolveria esse centro.** E girá-la livremente ainda quebraria a segunda pega, cuja direção já é determinada pelas duas mãos.

Esse limite é específico das palmas05 e da cabeça ativa catalogada. Não é uma prova anatômica universal: baixar/aproximar as mãos com outra articulação de ombros/quadril pode ampliar o alcance. Não existe aqui um modelo biomecânico certificado nem exploração completa de poses humanas que permita chamar todas elas de impossíveis. As fontes03/04, porém, mostraram empiricamente o risco de conseguir extensão à custa de braços longos/paralelos, pelve apagada e botas escondidas. Não recomendo voltar a empurrar o corpo indefinidamente para compensar o comprimento da ferramenta.

## Opção B proposta, ainda sem desenho

Primeiro experimentar **somente uma projeção SE/starter de contato**, própria de Lunavale. O corpo05 pode ficar literal para isolar a variável: dois pés/root, cabeça, bolsa, roupas e palmas permanecem congelados. O comprimento maior será desenhado de verdade entre a cabeça metálica e a pega, com espessura/contorno próprios e perspectiva coerente; nunca `scale_y`, deformação do atlas ou deslocamento da ferramenta para uma pedra.

Esboço dimensional para revisão antes da autoria:

| Parte | Candidato inicial de design |
| --- | --- |
| Canvas da ferramenta | 48×64 nativos, sem alterar 64×96/P32,60 do corpo |
| Pega principal/segunda pega | `(20,50)` / `(20,42)`; vetor entre pegas continua `(0,−8)`, compatível com as palmas05 |
| Cabeça metálica | Cerca de 16×11 nativos, mantendo a leitura/material próprio; bico orientado para o chão na vista SE |
| Eixo/cabo útil | Aproximadamente 34–36 nativos entre colar metálico e pega inferior; autoria de uma ferramenta fisicamente mais comprida |
| Sobra depois da palma inferior | 3–5 nativos; candidato de término em torno de y54, não cabo longo pendurado |
| Ponto metálico de esboço | `(28,12)` é uma hipótese de desenho, não um destino obrigatório ou ponto deduzido de minério |
| Escala de desenho em jogo | 47/56 uniforme, como as demais fontes; nenhuma escala por eixo ou por alvo |

As coordenadas do esboço precisam acompanhar o metal que realmente for autorado. Se esse perfil não produzir uma picareta convincente ao lado do herói em 47 px, deve ser retido antes de qualquer teste de mapa. Comprimento útil maior e sobra curta na mão são requisitos distintos; encurtar a sobra não obriga a cabeça da ferramenta a ficar colada à mão.

Não prometo que esses números eliminem os três vãos: não preparei nem medi uma ferramenta candidata contra a rocha. Não há tamanho escolhido por busca de gap zero, alteração de pivô, ajuste de mãos por alvo ou aumento invisível da região metálica. A cabeça e o cabo novos precisam ser pixels reais de uma ferramenta própria, não um witness maior sobre a imagem pequena antiga.

## Limites da inspiração e próxima decisão

A referência estática de mineração já autorizada sustenta ferramenta separada com recortes/origens/projeções adequados por vista. Ela não fornece uma medida certificada de pés→ponta para nosso SE ou um comprimento universal a copiar. Os pontos lógicos 32/36, obtidos por redução dimensional da referência, não são comprimentos da arma e não entram nesta proposta.

Sequência mínima, se Root autorizar B:

1. Autorizar o esboço dimensional ou um sucessor declarado. Desenhar apenas a ferramenta SE/starter pelo Workbench manual gratuito; corpo05 literal, sem família/tiers/ciclo.
2. Rever a picareta própria isolada e nas duas palmas05 em 47 px e ampliações literais; exigir metal legível, duas pegas reais, cabo rígido e sobra curta. Medir o ponto resultante **depois** de congelar pixels/rig. Nenhuma pedra nessa escolha inicial.
3. Somente após esse gate artístico, executar novamente os mesmos três pés R3, mesmo seed 82424/minério, tempos nativos 475/190, intenção/célula/LOS/custos/dano intocados. Novo compositor pode aceitar a nova geometria declarada; não impor o antigo Q25 nem fazer fitting.
4. Registrar gap/oclusão/contato do bitmap real. Se algum falhar, reter o candidato e decidir conscientemente o próximo desenho; não mover personagem, minério, collider ou autoridade. Somente um contato aceito permite discutir transições, tiers ou outras vistas.

Fonte05, seus 425 pinos, os resultados nativos e todos os predecessores permanecem íntegros. Esta nota não autoriza autoria nem fecha BL-007.08/E1.
