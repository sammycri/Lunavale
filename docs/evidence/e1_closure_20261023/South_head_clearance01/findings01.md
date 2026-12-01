# S0/S1 — limites reais de oclusão para a proposta

**A guia de bico S0≈(45,6;17,1) continua dentro da alpha do cabelo.** O encaixe alto≈(45,37;7,91) está livre, mas a proposta ainda não tira a ponta/curva da cabeça. S1 também precisa ser reprojetado: sua ponta antiga≈(44,86;19,09) continua no cabelo. Não aprovar essas guias como solução ou transformá-las em soquetes.

Inspeção fonte somente, sem motor, arte nova ou fitting. Dados em `inspection01.json` SHA `5610e39b862b4ee3e61c5b09196da1abe290be43a6826493c89ef6399509bd8e`; mapa exato em `alpha_map01.txt`. A leitura usou Sfixture f18c, body_base `485b40b2dd4a14024f7080c58c09737b1a0ae1d4db8a9600f0d36654e3bccf84` e hands_front `5903306853277a11f427723b8e837208be6f98c4f763cb327675e2c5e3308528`, frames0/1.

## Pontos e vizinhanças nativas64×64

| Guia consultada | Célula nativa | Alpha/cor real | 3×3 opacos | 5×5 opacos | 7×7 opacos |
|---|---|---|---:|---:|---:|
|S0 encaixe≈(45,37;7,91)|[45,7]|body0, mãos0|0/9|0/25|0/49|
|S0 bico≈(45,6;17,1)|[45,17]|body RGBA[61,30,23,255], mãos0|7/9|17/25|30/49|
|S1 ponta antiga≈(44,86;19,09)|[44,19]|body RGBA[25,10,7,255], mãos0|8/9|18/25|31/49|

As células ao redor não são um desenho hipotético: são consultas à alpha original em janelas centradas na célula que contém a guia. O grande volume opaco descarta avaliar somente o centro do bico. Há espaço acima da cabeça para o encaixe/dorso, mas a descida estreita perto dessas pontas entra na massa corporal.

## Fronteira externa real da cabeça

Tabela do pixel opaco mais à direita na união corpo/mãos; o valor marca **limite da silhueta existente**, não uma coordenada recomendada de arte. Não há margem incluída. Em todos esses trechos extremos, a camada presente é body_base; mãos_front termina mais à esquerda.

| Linhas nativas y | S0: último x opaco | S1: último x opaco |
|---|---:|---:|
|11|42|44|
|12|43|43|
|13|45|44|
|14|44|44|
|15|45|44|
|16–17|45|45|
|18–19|46|45|
|20–21|46|44|
|22|45|43|
|23–24|45|42|

Por exemplo, [46,17] é transparente em ambas as fases, mas S0 já alcança x46 nas linhas18–21. Portanto nem um ponto isolado transparente adjacente prova que uma curva espessa passe livre. O mapa completo x34–52/y0–28 conserva recortes/concavidades reais e identifica B=corpo, F=mãos, X=ambos. Não foi inventada uma máscara semântica de cabelo: a fonte separa body_base de hands_front; os pixels marrons da cabeça foram identificados pela posição e RGBA reais. A oclusão é determinada pela alpha dessas camadas, independentemente do nome anatômico.

## O que acontece em1×/2× no rig atual

O cálculo usa o corpo **arredondado** do Renderer: destino54×54, origem(−27,−50), escala ferramenta47/56, origem S0(−6,−39), S1(−7,−39), rotação75,9637565°. Mantém body0/mãos20 à frente de ferramenta−10. Foram consultados os centros dos pixels de saída contra essa alpha corporal; **não** foi renderizada uma ferramenta nova inexistente.

- Hipótese do plano S0 local[23,13]: em1× o centro projetado fica aproximadamente(10,997;−35,031) relativo aos pés; em2×(21,994;−70,061). O pixel de saída que o contém amostra body[44,17], RGBA[70,35,27,255]. Entorno3×3 de saída1×: **9/9 opacos**; entorno5×5 de saída2×: **25/25 opacos**. A ponta e sua vizinhança imediata continuariam atrás do cabelo. A diferença para a célula-guia[45,17] vem das duas quantizações já existentes, sem alterar coordenadas.
- O encaixe consultado como local[14,11] fica livre em1× e2×, inclusive os mesmos entornos3×3/5×5. Isso é uma consulta ao ponto do plano, **não** prova de que um novo encaixe/volume inteiro esteja aprovado.
- Ponta S1 factual local[24,13]: saída1×≈(10,201;−34,216),2×≈(20,401;−68,433), body amostrado[44,18], RGBA[14,6,5,255]; entornos **9/9 e25/25 opacos**. A passagem S0→S1 não está resolvida mantendo simplesmente a ponta antiga de S1.

A consulta ao corpo é exata para a alpha e a regra declarada de arredondamento/nearest do destino corporal; não é teste GPU de um novo cabeçote. A cobertura final de uma curva depende de todos os pixels que o artista ainda irá desenhar, de sua projeção e do raster real. Justamente por a região atual estar coberta, uma ponta imaginada ali não autoriza a silhueta futura.

## Observações para a autoria

Manter o problema em volume/projeção, não esconder em máscara, tempo ou profundidade global. Conceber a face/curva externa completa junto à massa da cabeça e à passagem S0→S1, verificando espessura, bico principal e contraponta em47px. O encaixe alto dispõe de espaço, mas a descida precisa ser desenhada fora da massa opaca com margem suficiente para borda/espessura/rasterização; os mapas informam o obstáculo sem escolher por fitting onde a nova ponta deve ficar. Não deslocar automaticamente a aresta ao primeiro pixel transparente nem pôr toda a ferramenta à frente do cabelo.

Após desenho real, medir aresta/anchors observados e ler1×/2× com corpo e adjacentes. Se não houver uma projeção rígida convincente com as mãos atuais, devolver necessidade de autoria corporal/rig; não forçar o sólido a salvar as guias. Nenhuma fixture, soquete, PNG ou gate de execução foi criado/alterado nesta inspeção.
