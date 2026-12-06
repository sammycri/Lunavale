# Ateliê das festas

O [desenho do calendário](../design/README.md) explica quem acolhe cada visitante. Este caderno acompanha a passagem da ilustração para o cenário, o objeto em uso e a lembrança na casa. As [provas do Correio](ensaios/post/README.md) mostram o primeiro ciclo em escala de jogo.

## Do papel para a rua

A telha, a folha e a vela são marcas legíveis mesmo sem cor. Baltazar precisa conseguir apontar a mesma marca no malote e na carta. O couro vermelho, verde ou azul ajuda a localizar o destino. Cada malote tem duas regiões no atlas, a bolsa completa e a aba dianteira. A carta desliza entre elas. A marca escolhida no final é desenhada pelo mesmo método na prova de Téo, na estante e no álbum. O papel de Amélia acrescenta uma folha de fundo com uma andorinha. A carta destinada a Célia percorre outra mesa e fica no diário pessoal.

As [duas vistas da banca](originais/post_world_01.png) compartilham os pés. No dia da festa, erguer a lona sobre a mala, colocar amostras no carrinho e esticar a corda entre as coberturas. Formar o arco da corda pelo peso dos tecidos. Cada bandeirola tem quatro faixas que se deslocam a partir de uma borda presa. Gotas aceleram até se desfazer no pavimento, e uma pétala se desprende do ramo da mala de vez em quando. O ajuste de movimento reduzido conserva os sinais de abertura e as marcas. As tábuas não se deformam com o vento.

O primeiro estudo situou o carrinho sobre o acesso visual à ferraria. Recuamos a banca para criar uma passagem nítida. A [vista do coreto](originais/post_gazebo_01.png) foi criada a partir da própria gravura do jogo, depois de perceber que Téo se referia a um edifício que não existia na praça. A [plataforma e o telhado](../../../../assets/art/festivals/post_gazebo.png) são partes separadas. O corrimão e cada coluna têm contato próprio. Os degraus levam a um espaço aberto. Quando o visitante participa, uma prova fica presa à grade, onde pode ser examinada em outras datas. A estante fica sobre a parede à esquerda da janela e mantém os móveis das três reformas nos mesmos lugares.

## Produção e procedência

As imagens foram produzidas com geração de ilustração a partir de descrições próprias, seleção visual e composição para Lunavale. Os arquivos em [originais](originais) guardam imagem e descrição de cada proposta. A primeira mesa do Correio, com chuva fixa na pintura, ficou no estudo. Escolhemos uma janela limpa para a chuva ser animada separadamente. O núcleo do jogo recebe os recortes preparados, sem acesso aos originais. Nenhuma imagem de jogo de referência compõe os atlas.

O [índice do ateliê](atlas.json) especifica a região fonte, o tamanho visível e a paleta. O preparo apara a transparência, ajusta a resolução uma vez e mantém borda livre de pelo menos dois pixels. Algumas peças têm recortes auxiliares, como o couro da aba. A cobertura de objetos do mundo é indexada em blocos de quatro pixels para o toque e a visibilidade de quem passa atrás. O jogo consulta essa máscara em memória. A abertura no centro do coreto mantém o personagem visível entre as duas colunas. As regiões da imagem são carregadas na primeira utilização e compartilhadas entre a rua, a brincadeira e o álbum.

Com Python, Pillow e NumPy, executar a partir da pasta do projeto.

```sh
python docs/evidence/e8_festivais/atelier/preparar.py assets/art/festivals --index scripts/festivals/atlas.gd
```

Abrir o projeto na Godot para importar as folhas ou usar a importação habitual do editor. Depois, conferir conteúdo, origem, tamanho, nome de cada região, borda e transparência. O segundo comando recompõe a arte em uma pasta temporária e compara todos os pixels e máscaras com o material em uso.

```sh
python docs/evidence/e8_festivais/atelier/auditar.py --output docs/evidence/e8_festivais/atelier/auditoria.json
```

A [auditoria](auditoria.json) registra os originais selecionados e os respectivos tamanhos na distribuição. As imagens e descrições do ateliê são material de desenvolvimento e ficam fora do inventário de lançamento. Para os eventos seguintes, conservar a escala, o material e a marca de cada objeto em todas as aparições. Conferir os movimentos em tomadas próximas e na distância real do passeio.

## As cinco festas prontas para a visita

O [ensaio do conjunto](ensaios/conjunto/README.md) reúne os cinco passeios, os convites, as mesas de comparação e a estante. Passaram 42.231 verificações de circulação, 13.697 de autoria e apresentação, 5.368 de leitura das páginas e 301 de compra e convite. Neste ensaio o ateliê tem 46 originais selecionados, 40 folhas e 195 regiões. O jogo usa 3.540.081 bytes dessas imagens no projeto, equivalentes a 12,16 MiB de RGBA caso sejam todas abertas. A auditoria recompõe cada folha por pixel.

