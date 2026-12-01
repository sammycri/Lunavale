# Recursos pequenos próprios — fontes prontas para Main experimental

22/10/2026, BL-012.03. As fontes selecionadas são `copper/take01`,
`iron/take01` e `crystal/take02`. Pedra continua no piloto anterior, literalmente.
Os três insumos receberam parecer visual nativo favorável. Altura/face/impacto,
metal/faísca e o ciclo em Main ainda dependem dos gates da coordenação. Nenhum
catálogo normal, perfil corporal, Main, teste ou gerador foi alterado nesta frente.

`technical_bundle02.json` é um handoff **não runtime**: contém os quatro caminhos
de variantes e suas definições, hashes das fontes/artefatos e a prancha literal.
Não publica família nem aprova os tamanhos grandes. O texto do bundle preserva
o instante de seu freeze, ainda anterior ao parecer final nativo do cristal.

| Fonte selecionada | Variante pendente | Altura autorada |
| --- | --- | --- |
| Copper take01 | `copper/take01/variant_pending01.json` |10|
| Iron take01 | `iron/take01/variant_pending01.json` |13|
| Crystal take02 | `crystal/take02/variant_pending02.json` |8,5|

Cada pasta de take selecionada tem PNG nativo de 40×40, NPZ de camadas, receita do
servidor, recibo/ID, dados de RGBA/alpha e guardas de geometria. As receitas próprias
estão em `<kind>/recipe_authored01.json` para cobre/ferro e na pasta take02 do
cristal. Os arquivos já foram recuperados e estão congelados para importação.

As medidas reais de alpha cabem no tile de 32×32 pelo mesmo retângulo raster de 34×34.
Os quatro extremos de quantização±0,5 em X/Y foram conferidos. Apoio é o centroide
real do polígono autorado, não o centro do bbox. As alturas descrevem planos
autorados e sua projeção; não são profundidades em 3D reconstruídas do canal alpha.
Faces reais têm73/68/26 amostras internas opacas, respectivamente.

Ferro exigiu corrigir somente metadados: o suporte planejado [7,28] e o candidato [8,28]
estavam transparentes, assim como uma região [12,11] encerrada pela face planejada.
O par simétrico [9,28]/[31,24] e a face conservadora interna preservam apoio [20,26],
impacto [20,13], altura 13 e todos os pixels. `measured01.json` preserva o resultado
original contra o plano; a geometria corrigida está em `geometry_guards01.json`.

Crystal take01 foi retido porque prismas quase verticais terminavam na mesma
faixa e a frente contínua lia como recipiente. Fonte, NPZ, receita e prancha01
continuam intactos. Take02 muda inclinações/profundidades, inclui uma emergência
frontal baixa e interrompe as raízes com rocha própria. Sua face medida é o plano
azul inclinado do prisma principal, não o host encoberto do plano inicial. Impacto
22,17 e raiz visível [20,27] têm 10 pixels de separação vertical; o registro autorado
8,5 mantém a escala raster 0,85. Isso não prova que a faísca coincida com o metal
em todos os gestos; Main decide sem mover ator, ferramenta ou alvo.

`family_native02.png` e `family_6x02.png` mostram pedra|cobre|ferro|cristal02, sem
resize na fonte. As quatro células do atlas foram comparadas pixel a pixel com
as fontes, sem discrepância. A ampliação é retorno literal do Workbench.

`ledger.json` preserva IDs/recibos/retornos de quatro desenhos próprios, duas
junções e duas inspeções. Todas as oito operações são exatas e gratuitas:
**0 gerações AI / US$0**, sem fallback pago nem orçamento antigo emprestado.
Próxima etapa: compiler e Main opt-in pela coordenação, depois autoria dos
tamanhos grandes conforme dependências do backlog. Sem publicação nesta entrega.
