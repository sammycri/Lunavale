# A luz que atravessa a casa · BL-112.01

[Filme em movimento](cenas/interiores.mp4) · [Casas, primeira parte](cenas/casas1.webp) · [Casas, segunda parte](cenas/casas2.webp) · [Vistas nas quatro condições de tempo](cenas/vistas.json)

Na [casa de chá](cenas/celia_house_claro_manha.webp), a luz atravessa quatro painéis de vidro entre montantes de madeira. O desenho dos montantes se repete no piso à direita da mesa. Ao longo da tarde essa marca cruza a sala para o outro lado. Ao [cair da noite](cenas/celia_house_claro_noite.webp) o vidro se torna azul e a lâmpada presa à trave aquece a mesa. No [observatório](cenas/sora_observatory_claro_tarde.webp) o círculo da janela aparece nas tábuas. A [oficina](cenas/bento_workshop_claro_ocaso.webp) mantém brasa no forno e a [cozinha de Dora](cenas/dora_kitchen_claro_manha.webp) deixa escapar vapor pela tampa da panela nas horas de refeição.

O filme tem seis tomadas em 24,88 segundos. Duas aceleram o relógio para mostrar a travessia da luz. Chuva e neve ficam do lado de fora da janela. Há uma caminhada com o personagem na casa de fazenda. O [registro de filmagem](cenas/filme.json) identifica os quadros e a progressão em cada tomada. É uma captura silenciosa da candidata com a mobília instalada na data da prova.

## Construção

- Há 52 aberturas nas 31 plantas. Cada janela projeta o seu próprio desenho de vidro. Um plano acompanha o azimute do sol e é recortado no limite do piso ao qual a janela pertence. Uma parede de um anexo tem seu próprio piso. Dias encobertos reduzem a incidência direta, preservam a iluminação difusa e acendem os lampiões mais cedo.
- Escolhemos [67 posições de suporte](../suportes.json) nas traves, nichos e cantos das pinturas finais. A alça continua visível durante o dia. À noite a peça de vidro acende separadamente. Há quatro [modelos de lampião](suportes.png) originais para moradias, oficinas, portos e arquivos. Os suportes não ocupam a área de circulação. A luz chega primeiro à parede e depois ao piso, onde sofre obstrução pelos móveis.
- A sombra de cada móvel vem do recorte da arte que o morador usa, com contato junto ao pé e sombra inclinada. Foram 314 projeções de mobília na montagem inspecionada. Personagens usam os mesmos critérios de contato e reação a luminárias dos exteriores. Instalar um lampião de cobre na casa passa a iluminar o espaço ao redor. Recolhê-lo remove a fonte.
- Aberturas de forno acompanham as coordenadas do sprite da mobília. As chamas usam os horários das fachadas. O vapor da panela e o tremular do fogo são atenuados pela opção de efeitos reduzidos. Essa opção também elimina os grãos em suspensão, as gotas e os flocos animados na vidraça. A função lúdica do clima permanece acessível.
- A mesma superfície gráfica dos exteriores é reutilizada ao entrar e sair. Santuários, profundezas e espaços sem a nova pintura continuam executando sua iluminação própria. A [luz externa](../../luz/README.md) documenta o mecanismo compartilhado.

## Verificações

O [teste funcional](funcional.json) fez 1.180 verificações nas 31 plantas, incluindo as ampliações da casa, o movimento da projeção, a âncora das fontes, os fornos, a colocação e retirada de móveis e a passagem pelos santuários. A captura [percorreu 620 combinações](cenas/vistas.json) de local, céu e horário, mais 597 quadros em movimento. Há luz direta em pelo menos um piso de cada enquadramento. Na casa do brejo a prova habilita o companheiro da história para que a entrada esteja autorizada. A sessão inicial, antes desse ajuste, foi redirecionada pelo jogo para outro mapa. É um percurso automatizado da candidata.

As [máscaras originais](origens.json) juntas teriam 29,04 MiB se permanecessem todas abertas em RGBA. Os recortes dos vidros ocupam uma folha de 384 × 519 em LA8, 0,38 MiB de dados de cor e alfa em memória e 110.791 bytes no repositório. Cada casa só usaria uma das máscaras originais por vez. A [prova pareada](identidade.json) mostrou a mesma saída para os sete exteriores de manhã e de noite ao trocar a camada herdada. Nas 62 comparações dos interiores, o maior erro médio do atlas foi 0,00044 em 255 por canal. A maior diferença isolada foi 11. A diferença vem da filtragem nas bordas dos recortes.

O [ensaio de custo](custo.json) teve 31 montagens e 48 blocos de medição em seis casas, com 20 quadros de aquecimento e 90 medidos por bloco. A mediana da montagem da luz foi 0,34 ms e a mais lenta levou 11,91 ms. Para a comparação de cena ativa, alternamos duas vezes o efeito na mesma casa e horário. A diferença mediana foi 0,10 ms por quadro, 0,17 ms de GPU e 0,05 ms na CPU de renderização. O maior percentil 95 de quadro em uma sala iluminada foi 3,43 ms. O teste foi feito no Windows, em 960 × 540, com RTX 3060 Ti e outro percurso ativo na GPU. A [prova portátil](../../portatil/README.md) aborda o navegador e o emulador.

## Manutenção

Na raiz do projeto, use o [ambiente de captura](../../../base/capturar_windows.py) com Godot 4.7.2. Este diretório contém `capturar.gd --all --day --weather`, `filmar.gd`, `identidade.gd` e `medir.gd`. A opção `--public` seleciona a cena de distribuição nas capturas e na filmagem. `galeria.py` recebe os diretórios de captura e filmagem e monta o álbum com Pillow e FFmpeg. O ensaio funcional é `tests/test_interior_light.gd` com perfil descartável. Após a publicação, acrescentar `--inventory` à prova para conferir a coleção do pacote.

Ao mudar a arquitetura, confira a posição das traves em `../suportes.json`. Recrie os recortes com `vidros.gd` passando os caminhos de saída de `glass.res` e `origens.json`. O jogo usa a máscara de origem se a geometria de algum recorte não corresponder à pintura. A [orientação dos lampiões](suportes.txt) e sua [folha original](suportes.png) permitem recriar a textura instalada com `empacar.gd`, que recebe o caminho de saída `lamps.res`. Ambos os recursos finais estão em `assets/art/landscape/light/rooms/`. A preparação acontece fora da partida.



## Lamparina instalada na casa

A peça de cobre da casa de fazenda tem uma cúpula metálica, vidro e pé próprios no conjunto de móveis. Ao escurecer, seis filetes seguem a curva do vidro sob a cúpula. A luz aquece as tábuas ao redor do pé e reflete na borda da base. O efeito de movimento reduzido preserva o vidro aceso. A silhueta da peça instalada entra na mesma projeção de sombra dos outros móveis.

A prova alterna a [mesa sem a peça](cenas/lamparina_vazio.webp) e o [canto iluminado](cenas/lamparina_cobre.webp), além do amanhecer e dos efeitos reduzidos. Instalar e guardar a peça recompõem o campo antes do primeiro redesenho, inclusive com a simulação parada. Isso também corrige o caso em que viajar pelo mapa redesenhava a praça com as texturas de luz da fazenda. O [registro](cenas/lamparina_registro.json) tem as cinco vistas sem erros. A prova do mapa do vale passou com os 16 casos de teclado, controle e toque. A prova das 31 plantas, com inventário de recursos, passou nas 1.217 verificações após a integração da campanha de interiores.
