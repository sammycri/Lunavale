# A/B literais e duas derivações gratuitas C1/D2 — revisão estática

Foram autoradas **duas poses corporais**, C1 e D2, por PixelLab Workbench gratuito. A e B são os PNGs originais. Os oito resultados Workbench são duas composições e seis camadas daquelas mesmas poses, não oito desenhos corporais. Zero jobs de geração, zero incluídas, US$0. O orçamento original E continua4/6 consumidas; as2 restantes não receberam nova autorização.

## O que as pranchas mostram

`ABCD_native_1x.png` e `ABCD_native_4x.png` usam os pixels nativos dos corpos64×64. `ABCD_CPU47_1x.png` e `ABCD_CPU47_4x.png` são **composição CPU/Pillow de inspeção a47/56**, com canvas corporal arredondado54×54; não são captura do Main, certificação do raster Godot, teste de controle ou aceite de colisão. O padding comum é32,44 nos quatro painéis; não há registro por bbox nem deslocamento particular de pés. Corpo e ferramenta conservam pixels, densidade e anchors próprios.

| Chave | Fonte/palmas | Ferramenta rígida e leitura pretendida |
|---|---|---|
|A|Idle original literal; P real29,46. Segunda mão não vinculada.|−65°, ferramenta carregada atrás do corpo. A mão original cobre a madeira; nenhuma nova arte de A.|
|B|Bruta00 literal; P real41,23; secundária livre/inativa.|−20°, corpo cobre o cabo e o metal emerge acima da cabeça. Preparação alta e inerte; não oferece um alcance ativo.|
|C1|Corpo C bruto, braços próprios; P30,37 /S37,7274;34,9294.|75°, ponta lógica19,1395;−16,1928. Punhos descem à frente da cintura/peito baixo; a mandíbula fica livre.|
|D2|Corpo D bruto inclinado, braços próprios; P36,98275;41,99571 /S44,71016;39,92516.|75°, ponta lógica25,−12. Cotovelo próximo dobra abaixo do ombro e o antebraço cruza à frente do abdômen; o distante dobra à direita e desce ao grip.|

Os ângulos, pontas e camadas desta prancha descrevem quatro **estáticas**. Não definem cronograma, curva ativa, recuperação, primeira colisão, tolerâncias de grip entre quadros ou transição A→B→C1→D2. C0/primeiroativo50° está fora do trabalho.

## Máscaras e anatomia

Em C1, o punho alto foi substituído por uma orelha/contorno curto de mandíbula e pelo pescoço/colarinho que ele encobria. O cabelo e toda a faixa y0..24 continuam literais. A restauração local y25..32 está explicitada pixel a pixel em `C1/request.json`, com RGBA anterior esperado. Nenhum bloco de cabeça foi copiado/deslocado para preencher a região. O braço próximo dobra à esquerda da camisa e traz o cuff creme para P; o braço distante nasce na região frontal do ombro e retorna ao grip S. O volume dos dois punhos é pele real em camada própria, separado dos pixels do rosto.

Em D2, os dois braços altos antigos foram removidos e o trecho inferior de mandíbula/colarinho encoberto pelo punho foi reconstruído. A faixa da cabeça até y23 permanece literal. Os únicos dois pixels alterados em y24 são45,24 e46,24, de manga/contorno do braço distante antigo, sem tocar cabelo, olho ou testa. O braço próximo liga ombro≈31,34 a cotovelo≈29,43 e retorna a P; o distante parte de≈37,33, dobra à direita≈46,33 e alcança S. São decisões de desenho, não uma promessa de IK ou comprimentos exatos certificados.

Cada derivação mantém **todos os pixels corporais y45..63 da sua fonte bruta**, incluindo solas, joelhos inferiores e pontos de apoio. As mudanças de heel já presentes nas brutas em comparação ao idle permanecem declaradas em `../INSPECTION.md`; preservar a bruta não aprova automaticamente esse apoio artístico. Coluna, inclinação e pernas não foram arrastadas, escaladas ou automatizadas a partir do E11 antigo. Fora da união explícita das máscaras de restauração/braços houve zero mudanças.

## Camadas e cabo

`body_base.png` restaura somente o corpo sob os braços; `arms.png` contém a nova articulação completa; a recomposição dos dois coincide visualmente com `composite.png` em todos os pixels. `hands_front.png` é um subconjunto RGBA exato dos braços/cuffs/palmas, com zero pixels de cabeça ou corpo duplicado. Os recortes de frente contêm cuff/antebraço somente onde necessários para envolver o cabo. Não são dois pontos de pele acrescentados num socket.

A ferramenta é a mesma PNG40×56 original, SHA25969ee7cd68f26c16ab0708c7d5bc8d8740d14cad2b8039449f96a3403da338. Primário14,32; secundário14,24; aresta24,9. Em C1/D2, a partição da mesma vista é y0..32 à frente e y33..55 atrás do corpo, ambas com o **mesmo transform e anchor original**. Não há buraco, sobreposição de recortes, mudança de comprimento ou ferramenta embutida no corpo. Palmas/cuffs exatos voltam à frente do cabo. A/B usam a ferramenta inteira atrás, com a mão original no corpo cobrindo a madeira.

## Leitura e gates

No exame autoral, C1/D2 eliminam os punhos junto à orelha e preservam a inclinação de coluna/joelhos mais convincente das brutas. Em D2 o gesto baixa as mãos de forma clara em relação a B. A leitura do braço distante e do cuff em47px ainda precisa do parecer de coordenação: isso é uma candidata, não um aceite automático porque os sockets caem em pele.

Primeiro gate: parecer artístico destas quatro estáticas, incluindo restauração de orelha/mandíbula, conexão de mangas, duas pegadas e apoio. Somente depois, se aceito, holds no Main real. O ciclo h3 anterior permanece retido e congelado; nenhuma aprovação ou geometria dele foi transferida.
