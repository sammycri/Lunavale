# Os caminhos do vale ao longo do ano

A pintura dos sete exteriores está integrada à campanha normal junto dos jardins, das fachadas e da luz. O [backlog de produção](../../../../21_backlog_producao.md) registra a entrada no jogo normal. A [galeria anual](resultados/galeria/ano.webp) mostra as quatro estações na mesma posição de câmera. As [vistas de manhã e de noite](resultados/galeria/dia-noite.webp) incluem também as outras frentes da paisagem. As capturas vieram da cena jogável da Godot em uma área de trabalho privada.

## O que mudou em cada lugar

| Lugar | Como o terreno ajuda a contar a história do lugar | Registro |
|---|---|---|
| Fazenda | O quintal de cascalho liga a casa à saída. Há palha e pegadas no terreiro das galinhas, uma trilha mais estreita no pomar e um círculo de apoio sob o baú. A área de cultivo continua livre. | [Primeira neve](resultados/galeria/geada.mp4) |
| Praça | Treze vias seguem as portas reais. A paginação do calcário muda em torno do poço, onde cada fiada forma um anel. A curva ao norte começa depois do ponto onde chega o viajante de Pedra Clara. | [Praça no outono](resultados/galeria/praca.webp) |
| Bosque | A trilha de terra encontra as raízes da figueira e se bifurca antes do arco. Folhas acumuladas e pequenas pedras abrem espaço entre os troncos. | [Vista da trilha](resultados/galeria/bosque.webp) |
| Verdelume | A estufa, as colmeias e a soleira das Folhas se ligam por calçamento claro. Há três canteiros de madeira com tomilho, camomila e lavanda. A floração e a queda de folhas acompanham as copas próximas. | [Viveiro](resultados/galeria/verdelume.webp) |
| Lago Sereno | A margem de seixos desce até a água turquesa. Os pilares e a viga do cais escurecem o fundo. Na área de remendo há uma rede com boias de cortiça, agulha e fio. Ondas, espuma e a faixa de luz da tarde se movem no sentido da margem. | [Cais de dia](resultados/galeria/cais.mp4) e [reflexo do lampião](resultados/galeria/lampiao.mp4) |
| Brejo Manso | As passarelas sobre estacas têm tábuas gastas no centro, juntas em ângulo, pregos e sombras no vão. Na várzea, a água rasa responde aos passos. O poço de pesca tem água mais escura e nenúfares. | [Travessia sob chuva](resultados/galeria/brejo.mp4), [passos sob os ciprestes](resultados/galeria/ciprestes.mp4) e [mapa](resultados/galeria/brejo-manso.webp) |
| Pedra Clara | Três patamares de calcita se tornam xisto perto do Abismo. A via estreita continua por baixo do limiar da Aurora e curva até o guincho. Dois marcos entalhados em xisto vigiam o santuário dos Ecos. | [Aproximação](resultados/galeria/forja.mp4) e [mapa](resultados/galeria/pedra-clara.webp) |

A [primeira praça](primeira-praca/town-0-590-mapa.png) registra o momento em que havia apenas piso novo. A comparação com os [estudos das sete regiões](../estudos) ajudou a distinguir o que dependia do calçamento, do casario, das copas e das sombras. Os planos da campanha orientaram o desenho final. Uma curva no desenho conceitual só entrou quando servia à posição de uma porta ou ao encontro de duas vias.

## Geometria e jogo salvo

O [levantamento](levantamento.json.gz) foi extraído no jogo anterior. As posições das soleiras, saídas, percursos, áreas de água e deques orientam as [máscaras de pintura](mascaras.py). As [distâncias aos caminhos](planos) permitem à vegetação preservar as vias. A praça originalmente fazia uma curva cedo demais antes da entrada norte. O retorno em `(800,96)` caía fora do calçamento. Depois do ajuste, os [69 centros de entrada, contato, chegada e aproximação](resultados/routes.json) ficam dentro da via conectada da respectiva região. A menor margem medida é de 9 px. A prova verifica continuidade do piso pintado. A física tem um teste independente.

O paredão foi a única mudança de área caminhável feita pelo terreno. A base sólida acompanha a borda sul dos mesmos afloramentos usados na pintura. A geometria é compartilhada com as cópias usadas pela navegação dos moradores. Uma posição antiga dentro da rocha é recuperada perto do sopé. Diante das minas, o personagem reaparece além do alcance do gatilho para decidir quando entrar. As portas, requisitos de história e chegadas já válidas se mantêm. As poças rasas dos ciprestes são transitáveis. A área profunda de pesca conserva o polígono original.

- O [teste de física](../../../../../tests/test_landscape_terrain.gd) passou em **1.049 verificações**. Incluiu **217.600** posições em malha de 8 px e **17.810** consultas junto à linha de pesca. Em Pedra Clara, **2.227** posições por estado ficaram dentro do novo paredão. As **4.454** recuperações dos dois estados terminaram em solo acessível, fora dos gatilhos. As duas aproximações frontais continuaram alcançáveis. Dez sementes de mundo mantiveram os recursos e insetos esperados. Os [dados por região](resultados/physics.json) discriminam os casos.
- O [ensaio do material](pigmento_vivo.gd) encontrou marcas próprias das quatro estações em cada região ao comparar o mesmo chão com e sem as camadas sazonais. Nos dois corpos de água, parar o relógio deixou **zero pixels alterados**. O vento elevou a atividade da superfície e a opção de efeitos reduzidos a diminuiu. Um passo no banhado alterou 444 pixels no quadro da crista. Após o assentamento a diferença voltou a zero. Quatro amostras de borda por mapa permaneceram opacas. Veja os [valores do renderizador](resultados/motion.json).
- As [seis caminhadas](resultados/movie.json) acionaram a entrada normal pelo processo privativo da Godot. Cada uma registrou 100 passos de simulação a 60 Hz, com imagem a cada quatro passos. No banhado, houve 61 quadros sobre superfície rasa e nenhum contato com água profunda. Os vídeos exibem os 25 quadros registrados a 15 Hz. O [acervo](acervo.py) conferiu as dimensões e o número de quadros após a codificação. A revisão anual gerou **112 imagens** entre quatro estações, dois horários, sete regiões e duas escalas.
- Os [testes relacionados](resultados/regressao.json) cobrem terreno anterior, horta, bosque, árvores colhíveis e locais de festa. As interações narrativas dinâmicas, o solo cultivado, os recursos e as construções continuam na camada do mundo.

## Pintura, movimento e iluminação

A pintura original mede 1600 × 1088 px de área jogável com mais 192 px de continuação de cada lado. O chão ocupa uma única superfície sob os objetos ordenados pela altura dos pés. A faixa além da continuação se repete apenas fora do espaço jogável. Assim, ampliar a tela preserva a imagem até suas extremidades. As tábuas e trilhos ficam na camada de chão. Os marcos, as portas e o guincho preservam a ordenação dos objetos.

A [paleta regional](pigmentos.py) usa 256 pigmentos. Uma página de cor por estação acompanha o mesmo mapa de índices. A camada de [deposição sazonal](estacoes.py) acrescenta pétalas perto das árvores floridas, folhas depois da queda e neve no lado menos pisado da trilha. No inverno, o centro da via fica mais descoberto e o paredão retém neve em suas faces superiores. A chuva umedece o chão conforme o relevo e produz círculos nas poças. A versão com terreno pintado dispensa a camada anterior que desenhava retângulos idênticos na neve e mais um jogo de círculos na chuva. Os efeitos de precipitação continuam ativos.

A [água](../../../../../scripts/landscape/terrain/water.gdshaderinc) combina marcas de crista em velocidades diferentes, profundidade até a margem, reflexão do céu e dos apoios e brilho do lampião junto ao deque. A origem fica na posição real do vidro do poste mais perto do cais. O tempo vem do relógio de cena e para com os menus. O balanço acompanha vento e preferência de movimento reduzido. Na névoa de chuva, a contribuição da luz do sol diminui. O banhado raso só reage quando o pé toca um pixel de água.

Os [pigmentos compilados](../../../../../scripts/landscape/terrain/pigments.gd) são planos de índice R8, paleta RGBA8, clima RG8 ou RGBA8 e marcas sazonais R8. Cada área decodifica seus próprios planos ao chegar. A simulação de moradores fora do mapa dispensa essas texturas. Ao entrar em um interior, os planos do exterior são liberados. Os dados brutos dos quatro planos são 3.335.232 bytes em uma área seca e 3.700.288 bytes numa área com água, antes das pequenas texturas compartilhadas e da alocação do driver. O [inventário](resultados/inventory.json) contém os dez recursos necessários. O conjunto soma **8.869.308 bytes** no projeto. As fontes e as imagens de revisão ficam em documentação, fora dos recursos do jogo.

## Custo medido e limites

A [comparação gráfica](resultados/perfil-raster.json.gz) retirou a camada mais recente de vegetação, casas e iluminação dos dois lados para isolar o terreno na mesma campanha. Foram três duplas em ordem alternada, 21 cenários por execução, 25 quadros de aquecimento e 125 medidos em cada um. A placa foi uma RTX 3060 Ti com OpenGL de compatibilidade, sem sincronização vertical e com áudio simulado. São **15.750 quadros**. A tabela usa a mediana entre as três execuções por cenário e depois a mediana entre cenários.

| Medida | Antes | Pintura na primeira embalagem |
|---|---:|---:|
| Quadro típico | 8,268 ms | 7,343 ms |
| Percentil 95 do quadro | 9,662 ms | 8,987 ms |
| Percentil 95 na GPU | 0,804 ms | 0,644 ms |
| Chamadas de desenho | 377 | 254 |
| Bytes em texturas no processo | 394.247.230 | 377.285.062 |
| Configuração de região | 45,343 ms | 48,027 ms |

O maior percentil 95 da pintura em uma execução foi 12,295 ms. Houve um pico individual de 22,075 ms durante a sequência medida. A primeira apresentação inclui preparação de outras partes da campanha e chegou a mais de dois segundos em alguns processos. Os números de jogo contínuo excluem essa preparação.

O aumento na configuração motivou o [ensaio de formatos](resultados/formats.json). Em sete repetições por área, a mediana do carregamento isolado das texturas caiu de 8,046 ms no recurso comprimido pela Godot para 4,170 ms com um fluxo Zstd por plano. O conjunto caiu de 10.304.890 para 8.869.524 bytes naquele ponto. Foram comparados todos os bytes das 31 texturas antes e depois. A correção da via norte da praça ocorreu em seguida. Uma reconstrução independente repetiu os [31 conteúdos finais](resultados/payloads.json) exatamente.

Houve ainda uma [segunda medição de configuração](resultados/transicoes.json.gz) em três duplas sem janela, com seis passagens em ordem rotativa pelos sete mapas. Desconsiderando a primeira rodada de cada processo, a mediana entre regiões passou de 48,434 para 46,091 ms. Fazenda e lago tiveram aumento, as demais reduziram. Isso ainda excede 16,67 ms na troca da região. A prova de GPU de jogo contínuo corresponde à primeira embalagem dos mesmos pixels, antes do ajuste final da curva da praça. A prova posterior sem janela mede a preparação no processador. As medições não abrangem Web, Android ou iOS físicos. A inspeção visual desta frente foi feita pela equipe em capturas. O aceite humano continua no planejamento geral.

## Fontes e reprodução

A [pesquisa de composição](../../base/composicao.md) resume as visitas registradas pela equipe. As imagens oficiais de [Core Keeper](https://store.steampowered.com/app/1621690/Core_Keeper/) ajudaram a estudar a separação entre água, margem e caminho. As de [Children of Morta](https://store.steampowered.com/app/330020/Children_of_Morta/) orientaram a organização de áreas de luz e sombra. A escolha de materiais do vale e as posições de cada via são originais. As quatro pranchas de autoria produzidas para esta frente são [calcita](calcita.png), [pedra dos Ecos](escuta.png), [carvalho](pranchas.png) e [remendo da rede](remendo.png). Os arquivos de texto de mesmo nome registram os pedidos de geração. A pintura combina essas pranchas com pincéis programados para o chão, os trilhos, o plantio e o movimento da água.

As referências técnicas são os [materiais 2D da Godot](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/canvas_item_shader.html), os [formatos de Image](https://docs.godotengine.org/en/stable/classes/class_image.html) e a [compressão de PackedByteArray](https://docs.godotengine.org/en/stable/classes/class_packedbytearray.html). A compilação usada nos ensaios foi a Godot 4.7.2. A reconstrução usa Python, Pillow, NumPy e SciPy. A fonte inclui as posições das espécies de [gardens.json](../../../../../assets/art/landscape/vegetation/gardens.json), para que as folhas caiam junto às copas reais.

Na raiz do projeto, o primeiro comando reconstrói a arte temporariamente e compara os pixels com os arquivos versionados. A opção `--write` atualiza os recursos após modificar a arte. A opção `--transcode` exige igualdade dos pixels antes de substituir a embalagem. Os demais comandos geram controles com progresso separado. As capturas gráficas deste laboratório usam a área privada do Windows.

```powershell
$lugar = "docs/evidence/e8_festivais/paisagem/terreno"
$godot = (Get-Command godot).Source
$fora = Join-Path $env:TEMP ("vale-estudo-" + [guid]::NewGuid().ToString("N"))
python "$lugar/reconstruir.py" "$godot"
python "$lugar/percursos.py"
python "$lugar/estudio.py" "$godot" "$fora/ciclo" --all --seasons --night --completo
python "$lugar/estudio.py" "$godot" "$fora/caminhada" --ensaio=caminhar --completo
python "$lugar/estudio.py" "$godot" "$fora/inventario" --ensaio=inventario --completo --sem-janela
python "$lugar/custos.py" "$lugar/resultados/perfil-raster.json.gz"
```

Para comparar outra revisão, use `--original` e a variante de terreno padrão em duas saídas de `--ensaio=tempos`. A opção `--completo` inclui a composição de luz, vegetação e fachadas. O [teste da superfície animada](pigmento_vivo.gd) pode ser iniciado com o [lançador privado](../../base/capturar_windows.py). O [teste físico](../../../../../tests/test_landscape_terrain.gd) usa um diretório temporário indicado em `APPDATA` e `LUNAVALE_E8_PROFILE`. A [checagem dos percursos](percursos.py) aceita um novo levantamento por meio de `--observed` para comparar uma revisão das portas com o piso antes de repintar.
