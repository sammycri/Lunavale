# Interiores caminháveis — etapa 0.5

As duas casas têm plantas locais de verdade, com piso percorrível, móveis em camadas e saída por aproximação. `InteriorCatalog` descreve o espaço e os pontos de serviço; `InteriorRenderer` desenha a construção e os sprites. As ações, condições de acesso e salvamento continuam no controlador e no estado do jogo.

## Plantas e serviços

Todos os mapas usam limites de 1024 × 704, compatíveis com a câmera de 960 × 540. O espaço escuro fora dos cômodos não é chão utilizável.

| Região | Piso utilizável | Posição de entrada | Saída automática |
|---|---|---|---|
| `farm_house`, nível 0 | Quarto/sala de 448 × 352 | (416, 520) | Retorna à fazenda em (800, 480) |
| `farm_house`, nível 1 | Abre ala leste de 192 × 352 | Mantida | Mantida |
| `farm_house`, nível 2 | Abre escritório norte de 384 × 96 | Mantida | Mantida |
| `marsh_house` | Casa de 480 × 320 | (528, 496) | Retorna ao brejo em (1216, 460) |

A casa principal mantém cama, cozinha, baú, computador da infância e quadro de reformas nas mesmas posições durante as melhorias. A ala leste acrescenta mesa, poltrona e estante; o escritório abre uma área de leitura/trabalho. A Casa das Marés tem cama, cozinha, baú e o cantinho de Lume. Seu acesso exterior declara `requires_pet: true`, aplicado pelo controlador após a adoção.

Os marcadores usam os IDs `bed`, `kitchen`, `storage`, `house_upgrade`, `computer` e `pet_bed`. Móveis decorativos não anunciam ações inexistentes. Nenhum NPC é colocado sobre a porta.

## Contrato da integração

`InteriorCatalog.build(region, house_level)` retorna:

- `bounds`, `rooms` e `outline`: dimensões, união dos retângulos de piso e contorno da construção.
- `props`: objetos com `interior_prop: true`, `asset`, `pos`, `size`, `sort_y`, `ground` e `footprints`.
- `obstacles`: bases físicas consolidadas; os volumes superiores dos móveis ficam fora da colisão.
- `markers`: pontos onde o personagem consegue permanecer para acessar os serviços.
- `spawn`, `portals` e `exterior`: entradas seguras, gatilhos por posição e destinos de retorno.

`draw_floor(owner, data)` desenha paredes e tábuas. `draw_prop(owner, prop, art)` entra na mesma ordenação por pés usada pelo protagonista. Tapetes, almofada do pet e janelas são `ground` e ficam atrás dos personagens. Móveis sólidos ordenam pela borda inferior de sua base. O renderer respeita `occlusion_alpha` fornecido pelo controlador.

A colisão compara os quatro cantos do corpo de 18 × 10 pixels com a união dos cômodos. Isso mantém juntas entre alas abertas e impede atravessar o canto recortado do escritório. O personagem de referência mede 47 pixels de altura visual. A cama tem uma base profunda correspondente ao colchão; estantes, fogão, baú e bancada colidem apenas na sua parte apoiada no chão.

## Arte e escala

Os oito móveis novos estão na fonte original `assets/art/farm_v5/furniture_source.png`, acompanhada de `furniture_atlas.json`. A geração e a proveniência pertencem ao pacote de arte da etapa 0.5. Os recortes são `AtlasTexture`; os PNGs originais não foram redesenhados, mascarados ou retocados por código. Mesa, computador e quadro reutilizam as fontes originais aprovadas de `outdoor_v3`.

Piso e parede são construção nativa da Godot: tábuas de 64 × 16 pixels, juntas deslocadas, rodapé e reboco dividido por madeira. Essa geometria representa materiais arquitetônicos; todos os móveis reconhecíveis vêm de sprites. A Casa das Marés usa madeira e reboco ligeiramente mais frios, mantendo o conjunto visual das casas.

## Verificação

`tests/test_interiors.gd` passou 532 verificações sem ler ou escrever saves pessoais. A suíte cobre as quatro plantas, conectividade de todo o piso, cada marcador, proporção dos sprites, colisão nas bases, passagem atrás dos móveis, estabilidade dos serviços nas reformas e integração com `ValeWorld`.

A integração confirma portas exteriores nos três níveis da casa, acesso à Casa das Marés somente após adoção, retorno sem rebote, deslocamento real até o gatilho e suporte dos quatro cantos nas junções de cômodos.

Executar com `-- --render` usa o renderer real da Godot e grava oito imagens em `test-results/interiors`: cada planta limpa e sua prancha de contatos. São 540 verificações nesse modo, incluindo as oito gravações. As pranchas de contatos mostram um segundo personagem apenas como amostra de ordenação atrás da cama; esse personagem não existe no mapa de produção.

As capturas dessas pranchas são visões completas de 1024 × 704 para revisão da planta. A câmera, os menus domésticos e o fluxo de entrada/saída da cena principal são verificados separadamente pela integração do controlador.

## Casa das Marés na prévia da E3

A prévia preserva a planta, o acesso após a adoção e os serviços da casa. Ema atende fora enquanto a casa aguarda o reparo. Após a adoção, ela passa pelo batente pareado para trabalhar abrigada e cuidar da cesta de Lume. O armário de roupa e a cesta têm arte própria e bases físicas, com passagem atrás do armário. A pausa seca na passarela e o retorno na chuva foram ensaiados em jogo. [Capturas e teste](evidence/e3_bl024_ema01/README.md)

## Cobertura dos serviços na prévia da E3

A coluna de locais registra o acesso físico de trabalho, atendimento ou cuidado na prévia. As moradias e os pontos de descanso da prévia estão na seção seguinte. A agenda completa e as paradas itinerantes seguem no BL-026. Use a [bíblia do mundo](01_biblia_do_mundo.md) para acompanhar as funções e o [BL-024](21_backlog_producao.md#bl-024-construir-interiores-e-conexões-para-serviços-e-moradia) para conferir o aceite e as capturas.

| Região | Locais integrados | Serviços a integrar |
| --- | --- | --- |
| Fazenda do Recomeço | Casa do Recomeço, com os serviços domésticos da campanha | Reformas e decoração seguem no BL-046 |
| Lunavale | Casa de Célia, ferraria de Bento, loja e moradia de Nilo, cozinha e moradia de Dora e Téo, arquivo e moradia de Amélia, Escola Comunitária e correio com quarto de pernoite | Paradas da rota semanal de Baltazar no BL-026 |
| Bosque dos Sussurros | Sala e quarto de Lia e abrigo cartográfico de Sol com quarto de hóspedes | Pontos de visita compartilhados pelas rotas |
| Pedra Clara | Posto dos Mineiros, ateliê e quarto de Mara, depósito de Rui, pensão dos trabalhadores e oficina de reparos | Descoberta na Câmara Azul e transferência de Clóvis no BL-033 e BL-028 |
| Lago Sereno | Banca de Iara, casa de Iara e Nara, oficina de Nara e Gaspar, Taverna do Lago, observatório e quarto de Sora e caixa postal do lago | Pontos abrigados de convívio entre as rotas |
| Brejo Manso | Abrigo de Rony, Casa das Marés, casa de Ema, oficina e moradia de Davi e posto com quarto de Joana | Pontos das visitas comunitárias, convívio e correspondência |
| Verdelume | Viveiro e quarto de Flora, apiário e quarto de Caio, triagem e casa de Inês | Pontos abrigados de visita comunitária e correspondência |

## Moradia e descanso

A Casa de Célia tem quarto e balcão de chá. Bento tem um catre na ferraria. Rony se recolhe junto ao leito no abrigo. A pensão de Pedra Clara indica os pontos de descanso de Otávio e Rui e oferece uma cama funcional ao jogador. A Casa das Marés preserva a cama, a cozinha e o lugar de Lume.

Dora e Téo têm quartos ligados ao salão da cozinha. A cômoda de receitas de Dora e o armário de desenhos e brinquedos de Téo dão identidade a cada quarto. O ensaio confirmou que os moradores chegam a pé, que a recarga mantém suas posições e que a cozinha e o retorno à praça continuam disponíveis. [Capturas e ensaio](evidence/e3_bl024_dora_home01/README.md)

Davi se recolhe no quarto a oeste da oficina, junto ao baú de mantas que ele fez. O batente interno liga o quarto à bancada e à maquete. O ensaio acompanhou Davi pelos dois lados do batente e testou a recarga antes de voltar à oficina pela manhã. [Capturas e ensaio](evidence/e3_bl024_davi_home01/README.md)

A moradia de Amélia ganhou uma entrada própria na alameda a sudoeste do arquivo. Ela se recolhe junto à mesa de remendar livros, está localizada no mapa e volta a pé ao arquivo pela manhã. [Capturas e ensaio](evidence/e3_bl024_amelia_home01/README.md)

Nilo tem um quarto ligado à loja. A escrivaninha guarda contas, pacotes e a balança de grãos. O ensaio verificou o trajeto noturno, a recarga, o retorno ao balcão e a disponibilidade da loja e do recebimento. [Capturas e ensaio](evidence/e3_bl024_nilo_home01/README.md)

Iara e Nara dividem uma casa na margem, entre a banca e a oficina de barcos. Cada irmã tem quarto e móvel próprios. O ensaio acompanhou as duas voltando para casa, recarregou na moradia e verificou o retorno a pé aos dois locais de trabalho. [Capturas e ensaio](evidence/e3_bl024_lake_sisters_home01/README.md)

Gaspar toma chá na taverna a oeste da oficina e se recolhe no quarto ligado ao salão. Sora fica junto da luneta até mais tarde e segue para o quarto a leste. Os ensaios conferiram os trajetos, as duas recargas, o quadro de travessias e o caderno de observações. [Capturas e ensaios](evidence/e3_bl024_lake_rest01/README.md)

Mara recolhe-se no quarto ao norte do ateliê depois da visita ao mirante e da triagem de amostras. Lia tem um quarto a oeste da sala de campo e mantém o encontro na trilha antes de emprestar a rede. Os ensaios conferiram o trajeto pelo batente, a recarga e a retomada do pedido e do caderno. [Capturas e ensaios](evidence/e3_bl024_mara_lia_home01/README.md)

Ema mora a leste da Casa das Marés e usa a passarela para chegar à sua porta. A adoção libera o trabalho de Ema e a cesta de Lume na Casa das Marés. Joana se recolhe no quarto a oeste da bancada de ervas e volta à triagem pela manhã. Os ensaios conferiram as duas recargas, as passagens físicas e a retomada dos serviços. [Capturas e ensaios](evidence/e3_bl024_ema_joana_home01/README.md)

Flora se recolhe no quarto a oeste do viveiro. Caio tem quarto a leste do apiário. Inês passa pela varanda de sua casa próxima ao apiário e volta à triagem ao amanhecer. Os três móveis pessoais se ligam às ocupações dos moradores. Os ensaios conferiram o trajeto, a recarga e a retomada da loja, do caderno e da triagem. [Capturas e ensaios](evidence/e3_bl024_verdelume_home01/README.md)

Sol usa o quarto de hóspedes do abrigo enquanto trabalha no Bosque. Baltazar pernoita no Correio de Lunavale entre os turnos da praça. Os ensaios recarregaram no quarto com a folha de campo e a carta em andamento. No BL-026, Sol e Baltazar saem desses interiores para cumprir suas rotas semanais e voltam pelas mesmas portas. A folha de campo e o livro do correio ficam disponíveis durante a ausência. [Quartos e recarga](evidence/e3_bl024_travelers01/README.md) · [Agenda e viagens](evidence/e3_bl026_estradas01/README.md)

O BL-024 foi concluído após a revisão das soleiras, do mobiliário e dos destinos físicos dos 24 moradores. [Fechamento e auditoria dos 29 interiores](evidence/e3_bl024_travelers01/README.md#critérios-de-conclusão)

## Agendas ligadas aos serviços

A escola comunitária, a cozinha de Dora e o arquivo podem servir a Téo em diferentes horários. O correio de Baltazar deve usar pontos de entrega consistentes com sua rota semanal. A oficina de Clóvis abre após o guardião do oitavo piso. A bancada conta as peças e o mostrador registra o despertar, que persiste na recarga. A descoberta na Câmara Azul e o trajeto até a oficina compõem o próximo trecho da campanha. [Capturas e ensaio](evidence/e3_bl024_clovis01/README.md) A rotina multirregional completa e as alternativas para encontros de missão são validadas no BL-026.
