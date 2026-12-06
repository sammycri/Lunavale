# Casario visto pela câmera de Lunavale

As sete regiões da campanha usam o novo casario. A casa da fazenda conserva o degrau e a janela do quarto nas duas ampliações. Célia cultiva ervas junto à janela, a estufa de Flora deixa ver a estrutura por trás do vidro e o estaleiro do lago tem o casco coberto pelo alpendre. A [primeira composição da praça](../../base/paisagem/town-dia-mapa.webp) e a [versão integrada](validacao/town-mapa.webp) mostram as mesmas ruas. As portas continuam nos pontos conhecidos pelo jogo.

| Região | Vista da área | Ao pé da construção | Atrás dela |
|---|---|---|---|
| Fazenda | [Mapa](validacao/farm-mapa.webp) | [Frente](validacao/house-frente.webp) | [Fundo](validacao/house-verso.webp) |
| Praça | [Mapa](validacao/town-mapa.webp) | [Frente](validacao/celia-frente.webp) | [Fundo](validacao/celia-verso.webp) |
| Mata | [Mapa](validacao/forest-mapa.webp) | [Frente](validacao/study-frente.webp) | [Fundo](validacao/study-verso.webp) |
| Lago | [Mapa](validacao/lake-mapa.webp) | [Frente](validacao/shipyard-frente.webp) | [Fundo](validacao/shipyard-verso.webp) |
| Pedreira | [Mapa](validacao/stone-mapa.webp) | [Frente](validacao/aurora-frente.webp) | [Fundo](validacao/aurora-verso.webp) |
| Brejo | [Mapa](validacao/marsh-mapa.webp) | [Frente](validacao/tides-frente.webp) | [Fundo](validacao/tides-verso.webp) |
| Verdelume | [Mapa](validacao/grove-mapa.webp) | [Frente](validacao/glass-frente.webp) | [Fundo](validacao/glass-verso.webp) |

Os mapas mostram a região inteira a partir de uma janela maior. Os pares de frente e fundo usam a janela de jogo de 960 × 540. A captura deixa o jogador visível e oculta o painel de comandos. A luz corresponde às 11h no relógio da campanha.

## Direção da câmera

O mundo continua bidimensional, com deslocamento em dois eixos. O desenho equivale a olhar para o norte, de cima e ligeiramente de frente. As verticais das portas permanecem verticais. A altura fica visível na fachada e a distância entre a frente da casa e o fundo aparece na extensão do telhado. Cumeeiras avançam no eixo norte/sul, chaminés mostram a boca, beirais projetam sombra e degraus mostram o piso. A abertura do poço deve permitir enxergar a água. A mesma orientação vale para árvores, toldos, bancos, bancas de feira, telhados de vidro e utensílios.

As versões individuais de fachada da primeira tentativa ficam guardadas nos originais para comparação. As pranchas com o sufixo `_angled` substituem a maioria delas depois de uma crítica à vista excessivamente frontal. As artes originais foram produzidas para Lunavale com geração de imagens e os textos de direção estão ao lado dos arquivos. As [medidas](pecas.json) são em pixels da imagem exibida no jogo. A compilação aplica a proporção compartilhada com o personagem de 47 pixels, verifica a projeção, recorta a silhueta e separa as vidraças. Luz, fumaça, fogo e sombras se posicionam por pontos próprios de cada construção.

## Movimento e leitura

O contato físico corresponde ao alicerce. O degrau da entrada associa a passagem pelo vão à porta correta. A profundidade no desenho depende da posição dos pés do personagem em relação à soleira. Atrás de uma parede, uma transparência local acompanha a cabeça e o corpo do personagem. Os cantos vazios da imagem são excluídos da decisão por uma máscara que representa a silhueta em blocos de quatro pixels. A transição perde intensidade à medida que se afasta do corpo.

## Verificação reproduzível

`preparar.py` usa Pillow, NumPy e SciPy para compilar a biblioteca a partir de `pecas.json`. O jogo só precisa das texturas e dos dados gerados. O roteiro [ver.gd](ver.gd) exige um perfil separado e uma pasta de saída. Percorre os exteriores, faz o trajeto até as entradas e confere profundidade e tamanho das fundações. Na execução com vídeo, grava duas vistas de cada objeto e uma do mapa por região. Com `--release` percorre a campanha padrão. A [prova no jogo normal](validacao/casario.json) registrou 39 construções e marcos, 31 percursos de ida e volta e 526 verificações sem falha. Inclui as duas ampliações, a porta de Clóvis depois da descoberta e a moradia do brejo após a adoção. O desenho das entradas da Aurora e do Abismo acompanha o paredão. O [arquivo de cores](validacao/rgb.json) confere as imagens em WebP com os pixels RGB das capturas originais.

O inventário de exportação agora segue os caminhos relativos de recursos citados nos scripts. A primeira verificação no Linux identificou cinco recursos da paisagem ausentes na lista, entre eles o material que mostra quem passa atrás das folhas. A correção está em `addons/lunavale_export/release_inventory.gd`. Repetir a confirmação dos recursos de luz, vegetação, fachadas e terreno para cada alteração de cena principal.

## Percurso da ferraria

[Manhã](piloto/amanhecer.mp4) · [Tarde](piloto/tarde.mp4) · [Noite](piloto/noite.mp4) · [Trajetórias e verificações](piloto/percurso.json)

O roteiro `rua.gd` pressiona e solta as ações direcionais do jogo. O jogador contorna a ferraria pelo lado direito, entra sob a cobertura, refaz o trajeto no sentido contrário e volta ao ponto de partida. Cada vídeo mostra a mesma posição inicial com a câmera normal e o relógio fixado. A trilha visual tem 20 quadros por segundo de um percurso atualizado a 60 por segundo. O ensaio integrado de 5 de dezembro percorreu 1.098 atualizações de movimento e aprovou 28 verificações sem falha. A trava de horário é restrita ao roteiro. O relógio da campanha segue sua rotina usual.

