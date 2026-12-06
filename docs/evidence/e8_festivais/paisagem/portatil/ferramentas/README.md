# Memória das ferramentas

A nova história pode carregar todas as famílias de ações antes de entregar uma ferramenta ao personagem. As quatro vistas que o jogador vê precisam estar prontas para uso imediato. As folhas exclusivas de demonstrações diagonais ocupavam mais de um quarto da memória das ferramentas, embora esses desenhos só apareçam nas ferramentas de revisão. A caminhada e a corrida continuam nas oito direções.

## Mudança publicada

O carregador abre e valida as oito vistas, como antes. Depois de configurar as famílias, relaciona cada fonte aos desenhos que a usam. Uma folha compartilhada com qualquer ação cardinal fica residente. Para a vara, a rede, as sementes e os quatro materiais do regador, as fontes exclusivas das diagonais cedem a alocação gráfica. O perfil retém o caminho, as dimensões e a assinatura. Um ensaio que pede uma dessas vistas recebe o próprio recurso importado e o conserva nas consultas seguintes. Nenhuma arte, pose, coordenada, eixo de jogo ou tempo de impacto foi alterado.

O desenvolvimento revalida a assinatura do PNG antes de recuperar uma imagem. Um pacote verifica a existência e as dimensões da textura importada de acordo com o contrato do carregador. Uma fonte ausente ou incompatível produz uma resposta indisponível. O jogo conserva a validação inicial de todos os recursos, mesmo daqueles que vai dispensar. Logo, **esta é uma economia de memória residente**. A medição não demonstra redução do pico inicial, do número de arquivos do pacote nem do espaço de instalação.

| Família | Folhas liberadas | Pixels RGBA em MiB |
| --- | ---: | ---: |
| Vara | 4 | 12,00 |
| Rede | 40 | 6,33 |
| Sementes | 20 | 3,44 |
| Regador | 48 | 4,93 |
| Total | 112 | 26,69 |

Pelo monitor de memória de texturas do Godot, a liberação devolveu **37.318.272 bytes (35,59 MiB)** nas três plataformas. O monitor estima a alocação gráfica. A soma de pixels usa largura × altura × quatro bytes. Nenhuma das 112 imagens voltou a ocupar memória durante a passagem completa pelas quatro vistas cardeais. A prova seguinte pediu as quatro diagonais e recuperou as 112. As folhas de repouso continuam residentes, incluindo o final das trajetórias de recolhimento da vara.

## Comparação por renderização

O jogo constrói os comandos de desenho reais para todas as poses e todas as saídas para repouso da vara, as chaves da rede, as camadas de sementes com grão e todas as poses dos quatro regadores. A câmera percorre oito transformações, incluindo 1× e 2×, ampliações de 1,17×, 1,25×, 1,5×, 1,77× e deslocamentos de fração de pixel. A transparência alterna pelas poses. Cada desenho com a configuração publicada é comparado byte a byte a uma renderização usando os arquivos originais diretamente. A comparação ocorre no mesmo dispositivo para eliminar diferenças entre drivers. São **64 pares de imagens, 6.328 poses e 733.004.288 bytes comparados por dispositivo**. Cada uma das 5.571 verificações passou em cada execução.

| Execução | Preparo adicional na abertura | Consulta cardinal mais longa | 1º pedido de uma diagonal mais longo |
| --- | ---: | ---: | ---: |
| [Windows, RTX 3060 Ti](windows.json) | 3,510 ms | 12 µs | 4,191 ms |
| [Chrome, RTX 3060 Ti via D3D11](web.json) | 1,960 ms | 25 µs | 3,490 ms |
| [Android API 35 emulado, SwiftShader](android.json) | 2,548 ms | 164 µs | 11,178 ms |

As durações são amostras únicas de consultas à textura, sem incluir o desenho do quadro inteiro. O Android usou KVM e renderização por software. A GPU do Windows também executava uma jornada separada de campanha a 30 Hz. As verificações de igualdade são independentes dessas durações. A prova funcional de ações cardeais em Linux também passou com oito entradas na fazenda, rede, pescaria, picareta livre, corrida e rega, com teclado, controle e toque simulados. A prova unitária cobre 19 casos de seleção, partilha, arquivo ausente, assinatura inválida, dimensão incompatível e recuperação.

## Estudos que ficaram fora do jogo

Dois protótipos da vara agruparam 395 recortes em uma textura de 512×495. A diferença de arredondamento durante a amostragem tornou alguns contornos distintos em escalas fracionárias. [O primeiro](piloto/rod1.json) modificava o destino para cobrir a área útil e divergiu em 60 dos 64 conjuntos. [O segundo](piloto/rod2.json) mantinha o retângulo de destino e divergiu em 35 conjuntos. O código dos [ensaios](piloto) está separado da distribuição. A solução escolhida conserva todas as dimensões originais. A picareta mantém seu carregador próprio, pois as receitas de contato podem selecionar imagens diferentes conforme o minério, o material e o ponto de aproximação.

## Repetição

Na raiz do projeto, use `godot --headless --script res://tests/test_tool_sheet_residency.gd`. Para a prova gráfica, prepare uma pasta separada com `python docs/evidence/e8_festivais/paisagem/portatil/montar.py DESTINO --probe tools`. Importe o projeto nesse destino. O [roteiro](verificar.gd) será a cena inicial da cópia. No desktop use um diretório de saída em `LUNAVALE_E8_OUTPUT`. Para Android e Web use as instruções da [caminhada portátil](../README.md). Os resultados são gravados em `benchmark.json`. O executável publicado do Lunavale continua iniciando na tela de título.

A documentação do Godot descreve o [monitor de memória de texturas](https://docs.godotengine.org/en/stable/classes/class_performance.html) e a [recuperação de recursos do cache](https://docs.godotengine.org/en/stable/classes/class_resourceloader.html).
