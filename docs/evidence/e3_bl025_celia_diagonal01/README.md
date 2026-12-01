# Estudo de repouso diagonal de Célia

O primeiro ensaio do BL-025 compara as duas vistas-piloto com as poses sul e leste que o jogo já usa. A linha superior tem 48 px de altura, a escala usada no mapa. A inferior amplia os mesmos pixels para revisão. [Comparação](comparacao.png) · [Folha atual](../../../assets/art/npcs/celia_directions_v3.png)

- A primeira tomada SE foi retida porque o rosto aponta para o lado esquerdo da tela.
- A primeira tomada NE foi retida porque a cesta aparece no braço contrário ao da referência em relação ao corpo.
- A segunda tomada SE aponta para a direita e mantém a cesta do outro lado do tronco. A vista é candidata a continuar. A próxima revisão precisa conferir a abertura da pose entre sul e leste e os apoios no chão durante a caminhada.

O estudo cobre repouso estático. O aceite em jogo exige movimento, encaixe com as oito vistas e gestos de ocupação.

| Origem | SHA-256 da imagem gerada |
| --- | --- |
| Primeira tomada SE e NE | `ccb898947df0788faade6dc46f9b693a0980f4ac3cc9d4a772b39663c37a27d3` |
| Segunda tomada SE | `ee0346bc6ca8ac6f6cc170700780ef38c979956e98b03a6551348b34e28cc8e9` |

As fontes foram produzidas com ImageGen a partir das quatro vistas originais de Célia. O comparativo usa máscara de alpha em 128, recorte dos limites e redimensionamento por vizinho mais próximo.

## Caminhada sudeste

O primeiro ensaio de caminhada tem seis poses com a cesta no lado correto e um único fator de escala para todos os recortes. As poses 1 e 4 têm o mesmo apoio visível. A 3 e a 6 também repetem a perna suspensa. Em sequência, Célia parece repetir a mesma passada. A candidata ficou retida pelo critério de alternância do BL-025. A próxima tomada deve começar pelos dois contatos opostos e pela pose de passagem de cada perna. [Comparação a 1× e 3×](marcha_seis_poses.png)

Fonte ImageGen com SHA-256 `03bb79d0e2a91b2fba3b5507f4bb9ee60822809b733245a14ae65e49c5e26a2f`. A fonte foi recortada em seis células, com alpha em 128 e altura mediana de 48 px para a comparação. As bases estão alinhadas para mostrar o apoio de cada desenho.

## Revisão isolada de contatos

Duas tomadas independentes preservaram roupa, rosto e cesta entre o repouso e os contatos. Mesmo ampliando os mesmos pixels de jogo, o sapato da frente ficou com uma projeção quase igual nas duas. A ligação de cada bota com a saia continua ambígua. Retive o par para revisão. A próxima produção deve fixar o tronco e desenhar os dois apoios em uma grade de chão comum, com a origem de cada perna visível na referência de montagem. [Contatos a 1× e 3×](contatos_se.png)

| Fonte gerada | SHA-256 |
| --- | --- |
| Contato 1 | `acfa260660809105a0c1a02dc740fc6418f78e27bcff41cf0896e1ffc197a60a` |
| Contato 2 | `2e433753008cd9a34845c10ea4648a933c15c7dd66f9b7c024d91dc5375d161d` |

## Contatos com referência de chão

A grade de 64 × 64 px fixa a posição do tronco e distingue o pé que está perto da câmera do que está atrás, mantendo a cesta no braço de trás. Com a grade, o contato B ganhou um pé de trás visivelmente separado. A leitura de A e B já difere a 48 px. O par é candidato para registrar os pivôs e construir as passagens entre os apoios. O movimento e a emenda ainda precisam ser vistos em jogo. [Grade de montagem](grade_apoios_se.png) · [Comparação a 1× e 3×](contatos_guiados_se.png) · [Fonte transparente](contatos_guiados_fonte.png)

A fonte ImageGen usa a segunda pose de repouso e a grade de montagem. SHA-256 `ead788acfb4b85289d82a6e5a4f2afe0b75899f73e999af766863ef73ddbce0f`.

## Passagens e primeiro ciclo sudeste

O primeiro ciclo encadeia contato A, passagem A, contato B e passagem B. As quatro células têm 64 × 64 px, um único fator de escala e pivô em (32, 60), com a base alinhada ao mesmo chão. A comparação a 48 px mostra o passo mais estreito entre os contatos. A prévia de quatro quadros usa 170 ms por quadro. O próximo ensaio liga a fase à distância percorrida e verifica o deslizamento dos pés, a volta à pose de repouso e a emenda. [Comparação](passagens_guiadas_se.png) · [Fonte das passagens](passagens_guiadas_fonte.png) · [Folha registrada](celia_se_piloto_atlas.png) · [Prévia em GIF](celia_se_piloto.gif) · [Pivôs e fontes](registro_piloto_se.json)

## Ensaio no controlador

O teste `--celia-se` carrega a folha apenas no processo de diagnóstico. Usou a navegação real da praça e avançou a fase pela distância percorrida no controlador de moradores. A sequência passou duas voltas completas de 0 a 3 com passos abaixo de 0,8 px por atualização. As quatro capturas mostram os dois apoios e as passagens dentro da cena.

A parada ainda vira Célia para o repouso frontal existente. A revisão artística segue aberta para integrar a pose de repouso diagonal, medir a continuidade do apoio no chão e avaliar a emenda em movimento. [Recortes do percurso](controlador01/comparacao.png) · [Contato A](controlador01/quadro_0.png) · [Passagem A](controlador01/quadro_1.png) · [Contato B](controlador01/quadro_2.png) · [Passagem B](controlador01/quadro_3.png) · [Repouso](controlador01/repouso_atual.png) · [Resultado gráfico](controlador01/validacao_grafica.txt) · [Teste](../../../tests/test_e3_exteriors.gd)

## Parada na mesma diagonal

O repouso sudeste foi recortado da segunda tomada SE. A imagem conserva os 48 px e o pivô (32, 60) da marcha. No mesmo caminho da praça, o teste repetiu dois ciclos de quatro quadros e verificou por 60 atualizações que Célia manteve o rumo sudeste, o chão e a posição ao parar. A revisão em movimento ainda precisa conferir o deslize no contato, as mudanças de direção e os gestos de ocupação. A folha e o repouso pertencem ao ensaio privado. [Repouso registrado](celia_se_repouso.png) · [Captura em jogo](controlador02/repouso_sudeste.png) · [Resultado gráfico](controlador02/validacao_grafica.txt) · [Pivô e origem](registro_piloto_se.json)

## Viradas entre leste, sudeste e sul

O ensaio percorreu três segmentos consecutivos da praça e registrou as vistas antes e depois de cada virada. A fase e o deslocamento ficaram contínuos, com passos abaixo de 0,8 px a cada atualização. As capturas a 1× e 3× mostram a cesta no lado mais próximo da câmera na arte leste existente. Ela passa para o outro braço na composição sudeste com a pose atual. A arte sul e o piloto sudeste colocam a cesta no braço esquerdo de Célia, que será a referência para corrigir a vista leste.

O ciclo sudeste percorre 30 px por volta e tem quatro desenhos. A borda inferior opaca dos quatro recortes termina na linha 59, enquanto o pivô avança cerca de 5 px em Y por fase na diagonal. Ainda falta acompanhar cada sola em contato ao longo da passada. A virada em jogo e a qualidade do apoio continuam como critérios de aceite da arte. [Comparação a 1× e 3×](viradas01/comparacao.png) · [Posição e fase](viradas01/validacao_grafica.txt)

## Nova referência de repouso leste

A tomada de perfil mantém a mão direita livre. A cesta aparece parcialmente à frente da cintura, no braço esquerdo mais distante. A candidata conserva 48 px de altura e pivô (32, 60), com os dois pés em repouso. A comparação com as duas vistas vizinhas permite usar a pose como referência para desenhar o passo leste. O teste de viradas acima ainda usa a caminhada leste atual. [Comparação](referencia_leste01/celia_leste_repouso_revisao.png) · [Sprite candidato](referencia_leste01/celia_leste_repouso.png) · [Prompt e registro](referencia_leste01/celia_leste_repouso.json)

## Caminhada leste com a cesta no braço esquerdo

A nova folha usa a pose leste de repouso como referência de perfil e a mesma escala do sudeste. O controlador renderizou os quatro quadros no percurso da praça. A cesta agora permanece junto ao braço esquerdo ao virar de leste para sudeste e a mão direita continua livre. A fase da passada segue a distância percorrida. [Prancha](caminhada_leste01/prancha.png) · [Comparação das viradas](caminhada_leste01/controlador/comparacao.png) · [Fonte e prompt](caminhada_leste01/registro.json) · [Teste com `--celia-east`](../../../tests/test_e3_exteriors.gd)

A comparação da borda inferior das solas mede a diferença de posição entre os dois contatos e suas passagens. A leitura é feita nos recortes, com 7,5 px de avanço do pivô por quarto de ciclo. A emenda, o apoio em movimento dentro de cada quadro e as demais vistas seguem em revisão. Os desenhos atuais pertencem ao ensaio isolado. [Medições das solas](caminhada_leste01/apoios.json) · [Resultado gráfico](caminhada_leste01/controlador/validacao_grafica.txt)

## Apoio B da passada leste

A revisão inseriu um desenho entre o segundo contato e a passagem, conservando os quatro quadros anteriores. As trocas de quadro acompanham o deslocamento medido na sola. A sola B, que recuava 3,5 px entre as duas amostras da versão anterior, variou 0,17 px e 0,00 px nas entradas dos dois quadros seguintes no ensaio a 60 Hz. A velocidade do morador e os 30 px percorridos a cada ciclo foram preservados. [Prancha](leste_apoio01/prancha.png) · [Pivôs, tempos e prompt](leste_apoio01/registro.json) · [Medições](leste_apoio01/controlador/validacao_grafica.txt)

O clipe reúne vinte capturas do mesmo percurso na praça, com uma captura a cada dois passos de simulação. Ele remostra os pixels do jogo a 3×. A medida descreve as entradas dos quadros do apoio B. A estabilidade entre essas entradas, a emenda do ciclo e as vistas restantes seguem em revisão. [Passada capturada](leste_apoio01/controlador/passada.gif) · [Teste com `--celia-east-support`](../../../tests/test_e3_exteriors.gd)

## Apoios completos da vista leste

A revisão anterior alinhava a sola na entrada de três quadros. Entre trocas, o desenho permanecia imóvel em relação ao corpo e avançava com ele. A estimativa em pixels, com passos de 44 px/s a 60 Hz e arredondamento da origem como no jogo, apontou até 8 px de oscilação em uma fase de apoio da folha de cinco desenhos.

A nova folha conserva as cinco poses de tronco e a cesta no braço esquerdo. As pernas e botas são compostas em 30 posições de 1 px por passada. O pé apoiado recua dentro da célula enquanto o corpo avança no mundo. O outro pé levanta, passa e volta ao chão para assumir o apoio seguinte. O pivô continua em (32, 60) à altura de 48 px na praça. [Folha leste](leste_sola02/celia_leste_atlas.png) · [Fonte, poses e registros](leste_sola02/registro.json) · [Composição reproduzível](../../../tools/compose_celia_east_support.py)

| Frequência de simulação | Amostras durante duas passadas | Maior oscilação da sola em um apoio |
| --- | ---: | ---: |
| 30 Hz | 40 | 1 px |
| 60 Hz | 81 | 1 px |
| 144 Hz | 196 | 1 px |

O ensaio usa a própria borda opaca das botas, a posição do controlador e o arredondamento do desenho. As amostras cobrem quatro apoios, a troca de pé e a passagem do último quadro ao primeiro. A captura usa o chão da praça como referência e dura uma passada. As transições de tronco e braço e a correção da sola sudeste seguem em revisão antes de compor o lote completo. A folha permanece no ensaio isolado. [Captura da passada](leste_sola02/passada.gif) · [Amostras a 3×](leste_sola02/quatro_amostras.png) · [Medições do controlador](leste_sola02/validacao_grafica.txt) · [Reteste da revisão anterior](leste_sola02/reteste_versao_anterior.txt) · [Teste com `--celia-east-ground`](../../../tests/test_e3_exteriors.gd)

## Apoios completos da vista sudeste

O piloto de quatro desenhos terminava com a borda opaca das botas na mesma linha da folha durante toda a passada. Como o pivô avança em X e Y, a borda avançava até 11 px em Y durante um apoio na estimativa a 60 Hz. A nova folha usa 30 posições no ciclo de 30 px. A base de cada bota recua nos dois eixos durante o contato. A bota próxima e a distante têm trajetórias e contornos próprios. Cinco desenhos deixam a sola de apoio encoberta pelo avental. Nas outras 25 posições, o teste conferiu os pixels visíveis no atlas. [Folha sudeste](sudeste_sola02/celia_sudeste_atlas.png) · [Fonte e posições](sudeste_sola02/registro.json) · [Composição reproduzível](../../../tools/compose_celia_diagonal_support.py)

| Frequência de simulação | Amostras durante duas passadas | Maior oscilação em X | Maior oscilação em Y |
| --- | ---: | ---: | ---: |
| 30 Hz | 40 | 1 px | 1 px |
| 60 Hz | 81 | 1 px | 1 px |
| 144 Hz | 196 | 1 px | 1 px |

O ensaio na praça percorreu leste → sudeste → sul. O controlador continuou avançando a fase e manteve a escala e o pivô ao trocar de vista. A parada manteve o repouso sudeste por 60 atualizações. As medidas de apoio são do trecho em linha reta da diagonal. A captura em movimento registra uma passada a partir de 43 amostras reais do viewport. O movimento de tronco e braço nas emendas, os apoios durante as viradas e as demais vistas seguem em revisão. As folhas leste e sudeste permanecem no ensaio isolado. [Passada na praça](sudeste_sola02/passada.gif) · [Apoios e viradas a 3×](sudeste_sola02/apoios_e_viradas.png) · [Parada](sudeste_sola02/repouso_sudeste.png) · [Medições gráficas](sudeste_sola02/validacao_grafica.txt) · [Retestes](sudeste_sola02/validacao_sem_janela.txt) · [Teste com `--celia-se-ground`](../../../tests/test_e3_exteriors.gd)

## Repouso nas oito direções

As novas poses nordeste, noroeste e norte mostram as costas e mantêm a cesta no braço esquerdo. No nordeste, só a borda da cesta aparece atrás do tronco. No noroeste e norte, a cesta aparece junto ao quadril esquerdo. A pose sudoeste mostra o rosto voltado para a esquerda da tela, a mão direita livre e a cesta do lado direito da imagem, no braço esquerdo de Célia.

A folha conserva os desenhos leste e sudeste já registrados. As poses sul e oeste vieram dos quadros de repouso da folha original de Célia e foram alinhadas pelos pés. As oito células têm 64 × 64 px, altura visível de 48 px e pivô comum em (32, 60). [Prancha de origem a 1× e 3×](repouso_familia01/oito_vistas.png) · [Folha](repouso_familia01/celia_repouso_atlas.png) · [Fontes, recortes e prompts](repouso_familia01/registro.json)

O controlador percorreu um segmento reto em cada rumo e manteve a direção, a posição e o desenho de repouso por 60 atualizações depois de parar. As oito vistas foram capturadas no viewport da praça. O ensaio isolado valida repouso, escala e orientação. As passadas que faltam e os gestos de ocupação continuam no BL-025 antes de integrar a família ao catálogo. [Capturas na praça](repouso_familia01/repousos_na_praca.png) · [Resultado gráfico](repouso_familia01/validacao_grafica.txt) · [Retestes](repouso_familia01/validacao_sem_janela.txt) · [Teste com `--celia-idle-family`](../../../tests/test_e3_exteriors.gd)

## Caminhada de costas

Norte, nordeste e noroeste têm quatro desenhos de tronco cada, com xale, cesta e mão livre registrados a partir das três vistas de repouso. A composição preserva a cesta no braço esquerdo. No nordeste, o corpo encobre boa parte da cesta. No norte e noroeste, ela permanece visível junto ao quadril. O recorte do avental separa as botas originais para compor o apoio e o avanço da perna livre em 30 posições por vista. [Fonte original registrada e prompts](caminhada_costas01/fonte.json) · [Prancha](caminhada_costas01/prancha.png) · [Composição reproduzível](../../../tools/compose_celia_rear_support.py) · [Folha e medições de pose](caminhada_costas01/registro.json)

| Vista | Sola visível nos desenhos | Oscilação máxima em X | Oscilação máxima em Y |
| --- | ---: | ---: | ---: |
| Norte | 25 de 30 | 0 px | 1 px |
| Nordeste | 24 de 30 | 1 px | 1 px |
| Noroeste | 25 de 30 | 1 px | 1 px |

As medições são dos trechos retos na praça, a 30, 60 e 144 Hz. Cada trecho verificou quatro apoios e a passagem entre duas voltas da folha. A sequência nordeste → norte → noroeste aplicou as três vistas com fase contínua e terminou no repouso noroeste. Os quadros encobertos pela saia continuam com o contato registrado no atlas. [Passadas na praça](caminhada_costas01/passadas.gif) · [Viradas e repouso](caminhada_costas01/curvas_e_repouso.png) · [Resultado gráfico](caminhada_costas01/validacao_grafica.txt) · [Retestes](caminhada_costas01/validacao_sem_janela.txt) · [Teste com `--celia-rear-family`](../../../tests/test_e3_exteriors.gd)

Célia tem candidatas de caminhada em cinco rumos. Sul, sudoeste e oeste continuam em produção. A revisão das transições de tronco e braço, dos contatos nas viradas e dos gestos de ocupação precede a integração da família.

## Sul, sudoeste, oeste e ensaio das oito vistas

Sul, sudoeste e oeste receberam quatro poses de tronco por direção. A cesta continua no braço esquerdo. A composição usa bota frontal nas vistas sul e sudoeste, com o contorno de perfil no oeste. Os corpos e a cesta do oeste vieram de desenhos próprios. A folha registra 30 posições por direção, com quatro, quatro e oito pixels na base de apoio, respectivamente. [Desenhos e prompts](caminhada_frente01/fonte.json) · [Prancha](caminhada_frente01/prancha.png) · [Composição reproduzível](../../../tools/compose_celia_front_support.py) · [Folha e registro dos apoios](caminhada_frente01/registro.json)

| Vista nova | Sola visível nos desenhos | Maior oscilação em X | Maior oscilação em Y |
| --- | ---: | ---: | ---: |
| Sul | 24 de 30 | 0 px | 1 px |
| Sudoeste | 28 de 30 | 1 px | 1 px |
| Oeste | 30 de 30 | 1 px | 0 px |

As oito vistas passaram pelo mesmo ensaio de trechos retos a 30, 60 e 144 Hz, com oscilação de até 1 px por eixo. O trajeto em circuito selecionou as oito vistas, conservou a fase nas sete trocas e terminou no repouso nordeste. A placa da praça encobre parte da pose sudoeste na captura da virada. O clipe do trecho reto mostra a vista livre. [Passadas na praça](caminhada_frente01/novas_passadas.gif) · [Oito vistas no circuito](caminhada_frente01/oito_viradas.png) · [Resultado gráfico](caminhada_frente01/validacao_grafica.txt)

Nas trocas do circuito, a posição medida da sola mudou de 2,24 a 5,39 px na tela com o mesmo pé marcado como apoio. Os maiores deslocamentos ocorreram de leste para sudeste e de sudeste para sul. O ajuste nas viradas, a transição de tronco e braço e os gestos de ocupação seguem antes da integração da família. [Medições das trocas](caminhada_frente01/validacao_sem_janela.txt) · [Retestes](caminhada_frente01/regressoes.txt) · [Ensaio com `--celia-walk-family`](../../../tests/test_e3_exteriors.gd)

## Apoio do pé nas viradas

O ensaio separa tronco, perna livre e bota de apoio. As camadas recompõem exatamente os 240 desenhos da caminhada no repouso da correção. A folha recortada reúne 270 camadas únicas em 512 × 254 px. Na virada com o mesmo pé apoiado, o controlador visual mantém a sola no ponto em que ela tocou o chão e refaz a dobra entre o quadril e o tornozelo. O tronco, a cesta e a perna livre acompanham o pivô do personagem. A próxima troca de pé libera a correção. [Camadas e geometria](apoio_curvas01/registro.json) · [Composição reproduzível](../../../tools/compose_celia_turn_layers.py) · [Controlador visual no ensaio](../../../tests/celia_turn_presentation.gd)

O circuito a 60 Hz registrou 0 px de deslocamento do mesmo pé de apoio nas sete viradas medidas. O ensaio anterior registrava de 2,24 a 5,39 px nessas trocas. Foram compostas 76 poses corrigidas com pixels de sola visíveis. Nos quatro pares de captura comparados, cabeça e parte superior do corpo ocupam os mesmos pixels. A reversão fora de alcance foi exercitada separadamente e liberou o apoio para evitar esticar a perna. [Comparativo das viradas](apoio_curvas01/comparacao.png) · [Duas viradas em movimento](apoio_curvas01/duas_viradas.gif) · [Resultado gráfico](apoio_curvas01/validacao_grafica.txt) · [Medições sem janela](apoio_curvas01/validacao_sem_janela.txt) · [Regressões](apoio_curvas01/regressoes.txt)

O protótipo roda com `--celia-turn-lock` no ensaio isolado da prévia E3. A revisão do movimento de tronco e braço e dos gestos de ocupação continua antes de integrar Célia ao catálogo. [Teste do circuito](../../../tests/test_e3_exteriors.gd)

## Cumprimento e preparo do chá

Célia ganhou dois clipes com quatro poses registradas no pivô dos pés. O cumprimento frontal dura 0,72 s, com a mão direita livre e a cesta no braço esquerdo. A aproximação pela frente inicia o gesto uma vez. A distância libera um novo cumprimento e o botão de interação abre a conversa. No turno de chuva, o ciclo de 1,69 s começa quando Célia chega à estação de chá. A vista nordeste mostra o bule e a xícara enquanto ela os inclina e recolhe. A rotina leva Célia ao caderno no horário seguinte. [Prancha dos gestos](gestos01/prancha.png) · [Folha e tempos](gestos01/registro.json)

| Cena | Evidência |
| --- | --- |
| Aproximação pela praça | [Cumprimento](gestos01/cumprimento_na_praca.png) · [Quatro poses em movimento](gestos01/cumprimento.gif) |
| Trabalho na cozinha | [Chá no balcão](gestos01/cha_no_balcao.png) · [Quatro poses em movimento](gestos01/preparo_do_cha.gif) |
| Mudança de estação | [Célia de volta ao caderno](gestos01/volta_ao_caderno.png) |

O ensaio partiu de Nova história em progresso temporário, acompanhou a caminhada da praça até a cozinha no quarto dia e selecionou horários de trabalho pelo relógio do jogo. Ele confirmou quatro poses em cada gesto, os pés parados enquanto os braços atuam, o repouso após o cumprimento, a interação do diálogo e a saída do preparo quando a agenda muda. O modo `--celia-activities` segue isolado. A continuidade de tronco e braço durante a marcha ainda faz parte do BL-025 antes de integrar o conjunto. [Resultado gráfico](gestos01/validacao_grafica.txt) · [Retestes](gestos01/regressoes.txt) · [Ensaio de Célia](../../../tests/celia_activity_preview.gd)

## Revisão jogável de Célia

```powershell
./tools/play.ps1 -CeliaReview
```

Escolha **Nova história** ou retome com **Continuar**. A sessão salva em `user://playtests/e3_celia_review/state.json`. Na praça, aproxime-se de Célia pela frente para observar o cumprimento. Em manhãs de chuva, acompanhe-a até a cozinha para ver o chá no balcão e a passagem para o caderno.

A prévia usa 240 quadros de caminhada, oito poses de repouso e os gestos de cumprimento e de chá. A mesma cabeça foi registrada nos 30 quadros de cada direção para manter o coque e o rosto alinhados durante a passada. A caminhada e a correção do pé nas curvas compartilham esse registro. As poses existentes de ombros e braços foram reaproveitadas e ainda precisam de revisão de continuidade em movimento antes da publicação. [Poses da passada](revisao_jogavel01/poses_da_passada.png) · [Folhas e metadados](../../../assets/art/e3_celia_motion/celia.json) · [Composição reproduzível](../../../tools/compose_celia_preview.py)

O roteiro automatizado partiu de **Nova história**, abriu uma conversa, acompanhou Célia da praça à cozinha no quarto dia e retomou o progresso no mesmo interior. O teste gráfico e o teste sem janela registraram 2.719 quadros simulados e 2.020 eventos de entrada em cada execução. Nesse roteiro, Célia caminhou em seis direções, com 1.012 atualizações de caminhada e 18 correções de apoio. O circuito isolado da praça já cobre as oito direções. [Caminhada na cozinha](revisao_jogavel01/caminhada_na_cozinha.gif) · [Cumprimento](revisao_jogavel01/cumprimento.png) · [Chá](revisao_jogavel01/cha.png) · [Cozinha após continuar](revisao_jogavel01/cozinha_apos_continuar.png) · [Validação gráfica](revisao_jogavel01/validacao_grafica.txt) · [Validação sem janela](revisao_jogavel01/validacao_sem_janela.txt) · [Regressões](revisao_jogavel01/regressoes.txt)

## Continuidade do tronco e dos braços

O mesmo comando `./tools/play.ps1 -CeliaReview` abre a marcha revisada. Cada vista usa um desenho de referência, com o pescoço e a barra da roupa registrados. O pulso livre acompanha a passada oposta e a cesta oscila junto ao braço que a sustenta. Os dois movimentos amostram a mesma fase dos pés e fecham o ciclo no mesmo ritmo. [Comparativo da passada](continuidade_marcha01/oito_passadas.gif) · [Prancha de poses](continuidade_marcha01/comparativo.png) · [Composição reproduzível](../../../tools/compose_celia_preview.py)

Contando pixels do tronco que mudam de um desenho para o seguinte, o maior salto por vista caiu da faixa de **387–492** para **93–166**. Na emenda do ciclo, a faixa caiu de **387–479** para **71–141**. Os 240 desenhos preservam as posições de apoio, a geometria da perna e os pixels das botas. Todas as vistas mantiveram ou ganharam quadros com sola visível. [Medições por vista](continuidade_marcha01/medicoes.txt)

No Godot, a revisão passou o percurso da praça à cozinha, o cumprimento, o chá e a recarga. Após voltar pela porta, o circuito controlado na praça percorreu os 30 quadros de cada uma das oito vistas da própria prévia e acionou 76 correções de apoio. O roteiro passou com renderização gráfica e sem janela, com 3.095 quadros simulados e 2.384 eventos de entrada por execução. [Oito vistas na praça](continuidade_marcha01/circuito_na_praca.png) · [Percurso na cozinha](continuidade_marcha01/percurso_na_cozinha.gif) · [Teste gráfico](continuidade_marcha01/validacao_grafica.txt) · [Teste sem janela](continuidade_marcha01/validacao_sem_janela.txt) · [Teste de regressão do apoio](continuidade_marcha01/regressao_apoio.txt)

Na passagem para o repouso ainda há mudanças de silhueta do coque, do xale e da cesta, mais visíveis nas vistas leste e sudeste. A comparação mostra a marcha na linha superior e o repouso na inferior. O próximo ensaio deve conferir partidas e paradas reais antes de integrar Célia ao catálogo. [Comparação do repouso](continuidade_marcha01/marcha_e_repouso.png)

## Parada com dois apoios

O repouso da prévia usa o mesmo desenho de cabeça e tronco da caminhada em cada direção. A saia volta a cair sobre as botas, que ficam próximas do centro nas oito poses. A parada recolhe o pé livre, apoia esse pé e então assenta o outro. As três poses duram juntas 0,125 s no controlador. [Repouso anterior e revisado](parada01/repouso_comparativo.png) · [Prancha das oito direções](parada01/prancha_oito_vistas.png) · [Duas paradas na praça em câmera lenta](parada01/duas_paradas_na_praca.gif)

A verificação passou pelos 240 pontos de saída possíveis da marcha e pelas 720 poses de parada. Nos dois primeiros quadros de cada parada, a bota e o tornozelo do pé que vinha apoiado conservam os pixels e a posição. A cabeça mantém os mesmos pixels de caminhada a repouso dentro de cada direção. A marcha e os dois gestos conferem com as folhas da revisão anterior. [Verificação das folhas](parada01/verificacao_das_folhas.txt)

O roteiro gráfico e o teste sem janela passaram por 16 paradas na praça, duas fases em cada direção, seguidas de reinícios de marcha. Na parada depois da curva leste–sudeste, o apoio corrigido de (5, 2) px se manteve até o outro pé tocar o chão. Também passaram o percurso normal até a cozinha, os gestos e a recarga. A partida ainda entra diretamente na passada já aberta. As vistas de perfil e sudoeste deixam o salto da primeira passada mais aparente, e esse é o próximo ajuste antes de integrar Célia ao catálogo. [Teste gráfico](parada01/validacao_grafica.txt) · [Teste sem janela](parada01/validacao_sem_janela.txt)

## Primeira passada e integração na E3

`./tools/play.ps1 -E3Preview` carrega a família de Célia na praça e dentro da casa. O progresso usa o slot `user://playtests/e3_world/state.json`. O comando `./tools/play.ps1 -CeliaReview` continua disponível com seu slot separado e a mesma arte.

As oito partidas começam com a pose de repouso. O primeiro pé fica apoiado até o quinto pixel percorrido. O outro assume o peso e entrega a marcha normal após dez pixels. A primeira passada mantém o registro da cabeça e aumenta aos poucos o balanço do braço e da cesta. A folha tem 80 quadros de partida e 240 poses para paradas iniciadas durante essa transição. Os 240 quadros de marcha e as 720 poses de parada da revisão anterior conferem pixel a pixel. [Prancha das oito vistas](partida01/prancha_oito_vistas.png) · [Partidas leste e sudeste capturadas no Godot](partida01/partidas_na_praca.gif) · [Verificação das folhas](partida01/verificacao_das_folhas.txt)

O teste da prévia E3 partiu de **Nova história** e acompanhou o cumprimento na praça, o caminho até a cozinha no dia chuvoso, o preparo do chá e a recarga no mesmo interior. O circuito percorreu todos os 30 quadros da marcha em cada direção e acionou 59 correções de apoio. As 16 partidas e paradas conferiram os dez quadros de saída, a troca de apoio com até 1 px de oscilação por eixo e a entrada na marcha. A parada depois da curva conservou a correção de apoio até a troca de pé. A validação gráfica e sem janela passou, assim como a praça e os ensaios antigos de Célia. [Teste gráfico](partida01/validacao_grafica.txt) · [Teste sem janela](partida01/validacao_sem_janela.txt) · [Regressões](partida01/regressoes.txt)
