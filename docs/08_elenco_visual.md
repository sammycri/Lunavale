# Elenco visual original — segunda produção

**Registro histórico:** esta página descreve a segunda produção. O contrato vigente será definido pelos cartões BL-010/011/025 do [backlog único](21_backlog_producao.md): oito direções, escala coerente, revisão temporal e atividades próprias. Folha gerada ou catálogo válido não equivalem a animação aprovada.

O elenco usa 24 projetos visuais individuais, sem troca de cor de quatro arquétipos. As identidades foram produzidas com a ferramenta image_gen integrada, a partir dos papéis de `content.gd`, e preservadas nas folhas de animação seguintes. O protagonista mantém a identidade do atlas original de Lunavale.

## Identidades

| NPC | Silhueta e sinais próprios |
| --- | --- |
| Célia | Coque grisalho, xale vinho, saia creme e cesta de pão |
| Bento | Corpo largo, cabeça raspada, barba negra e avental pesado |
| Iara | Trança longa, chapéu turquesa com pena, capa e botas amarelas |
| Nilo | Corpo esguio, cachos ruivos, colete verde e bolsas de sementes |
| Dora | Coque castanho, blusa laranja, avental de cenoura e colher |
| Amélia | Corte violeta reto, óculos redondos, casaco lilás e livro |
| Lia | Chapéu de campo, cabelo louro, colete de bolsos e rede |
| Téo | Criança de cachos negros, capa amarela e jardineira azul |
| Otávio | Capacete com lanterna, barba grisalha e uniforme acolchoado |
| Mara | Cabelo branco assimétrico, monóculo, poncho ametista e gemas |
| Rui | Bigode ruivo largo, gorro, colete listrado e corda |
| Clóvis | Cerâmica marfim, juntas de bronze, visor ciano e ombro com musgo |
| Nara | Bandana azul, colete salva-vidas laranja e uniforme náutico |
| Gaspar | Barba branca, boné de marinheiro, suéter e pequena rede |
| Sora | Cabelo índigo angular, estrela, casaco longo e telescópio |
| Baltazar | Chapéu terracota largo, cabelo grisalho e bolsa de cartas |
| Ema | Boina rosa, cabelo ondulado, poncho e bolsa de retalhos |
| Davi | Dreadlocks presos, braços descobertos e cinto de carpinteiro |
| Rony | Sapo de olhos dourados, tabardo azul, lenço vermelho e ombreiras |
| Joana | Tranças grisalhas em coroa, casaco creme e bolsa de cuidados |
| Flora | Coque de tranças com flores, jardineira verde e muda |
| Caio | Cachos louros, roupa acolchoada de apicultura e luvas |
| Sol | Cabelo cobre espetado, lenço laranja e tubo de mapas |
| Inês | Tranças longas, xale tecido e grande cesto de coleta |

## Uso no Godot

`scripts/npc_visual_catalog.gd` separa identidade de simulação. Cada entrada fornece caminho, retângulos de atlas, direções realmente disponíveis, altura de origem estável e velocidade de animação. `frame_rect`, `frame_indices`, `draw_size` e `animation_frame` são a API de integração. `pivots` fornece o centro estrutural do tronco/quadril na faixa de 45–65% de altura, com base vertical nos pés; evita deslocar o corpo quando um braço aumenta a largura do recorte. `foot_pivots` guarda uma segunda medição pela faixa inferior de 20% para auditoria. O consumidor mantém a escala proporcional e usa filtro nearest. Não deve impor a mesma largura a todos os personagens.

Os PNGs gerados são preservados sem edição. A ferramenta pode distribuir figuras fora da grade pedida; por isso `build_catalog.py` mede componentes alfa acima de 100 em vez de supor células perfeitas. O script grava somente metadados e exige 24 figuras por folha. `frame_rects.json` permite auditar as coordenadas. Espaços transparentes possuem alpha zero, embora alguns visualizadores mostrem o RGB oculto do fundo.

## Animação e limites de qualidade

Os 24 NPCs e o protagonista possuem folhas direcionais individuais com quatro linhas: frente, costas, esquerda, direita; seis poses por linha. O catálogo ativo contém 600 quadros e cadência de 12 fps. A escala usa a maior altura de origem do personagem, evitando esticar cada pose para uma altura fixa. Todos os 25 desenhos direcionais ativos foram inspecionados individualmente. Duas saídas iniciais que trocaram identidades (Nilo por Iara, Joana por Ema) foram rejeitadas e regeneradas com descrições explícitas. A captura visual em movimento continua necessária para detectar troca de acessórios, poses semelhantes, deslizamento dos pés e diferenças de enquadramento. A existência de 24 recortes não equivale a certificação de animação perfeita.

Os manifests em `assets/art/npcs/` registram ferramenta integrada, prompts exatos, fontes e destinos. Não foram usados PixelLab, compra de créditos nem exportações de executáveis nesta produção.

## Cobertura de movimento na E3

Os 24 moradores têm repouso, partida, caminhada e parada nas oito direções na prévia E3. Rony e Clóvis usam o repouso de oito vistas do catálogo direcional e a marcha revisada da prévia. [Cobertura dos 24 moradores](evidence/e3_bl025_rui_sol_baltazar01/cobertura_24.json)

Cada morador tem ao menos um gesto de trabalho e um gesto de interação em jogo. As folhas cardinais do catálogo comum mantêm a integração do modo base. O BL-026 amplia os horários, os eventos e as alternativas de encontro. [Catálogo de moradores](../scripts/npc_visual_catalog.gd) · [Controlador de movimento da E3](../scripts/e3_resident_campaign.gd) · [Rotinas](../scripts/vertical_slice_routines.gd)

Célia está integrada à prévia E3 com partida, caminhada, parada e repouso nas oito direções, cumprimento na praça e preparo de chá na cozinha. As poses compartilham escala e pivô. A primeira passada mantém o pé de apoio no chão até a troca. [Sessão de Célia e capturas](evidence/e3_bl025_celia_diagonal01/README.md#primeira-passada-e-integração-na-e3)

O primeiro lote do BL-025 é Célia e Bento. A praça e os interiores entregues no BL-024 permitem verificar a parada, as mudanças de direção e a chegada à cozinha e à ferraria pelas mesmas portas usadas pelo jogador. [BL-025](21_backlog_producao.md#bl-025-completar-arte-e-animação-dos-24-moradores)

Bento tem partida, marcha, parada e repouso nas oito direções na prévia E3, além da martelada própria na ferraria. O cinto mantém a bolsa no lado direito e o martelo no esquerdo nas vistas diagonais de costas. [Praça e ferraria em jogo](evidence/e3_bl025_bento01/README.md#transições-e-integração-na-e3)

Rony ganhou a anotação do diário de patrulha e Clóvis ganhou a inspeção de uma engrenagem. Os dois gestos estão ativos nas rotinas da prévia E3. Os dois também ganharam partida, caminhada e parada nas oito direções. A prévia mantém a alternância do mesmo pé nas curvas, com liberação do apoio quando ele fica fora do alcance da passada. [Abrigo, oficina e oito vistas](evidence/e3_bl025_rony_clovis01/README.md#oito-vistas-e-curvas)

Iara usa o caderno na banca e a vara no píer. Ela tem repouso, partida, marcha e parada em oito direções. No píer, anima o preparo, o lançamento, a espera e o recolhimento. A conversa interrompe o ciclo de pesca. [Capturas e testes de Iara](evidence/e3_bl025_iara01/README.md#pesca-no-píer)

Na prévia E3, o retrato de Iara toca a aba do chapéu e ergue a boia no empréstimo. Rony tem um gesto de aviso, e Clóvis leva a mão ao peito na primeira conversa após o reparo. [Retratos em jogo](evidence/e3_bl025_dialogos01/README.md)

Nara caminha em oito direções e enrola a corda junto ao casco na oficina. Na conversa sobre as amarras, mostra a ponta desfiada antes da entrega e o nó reforçado depois do reparo. O ensaio acompanhou a rotina entre a moradia, o cais e a oficina, com retorno na chuva. [Capturas e testes de Nara](evidence/e3_bl025_nara01/README.md)

Nilo caminha em oito direções, conta sementes no balcão e ergue um envelope no retrato de atendimento. A loja, a pausa na praça e as transições pelo quarto foram verificadas na prévia E3. [Capturas e testes de Nilo](evidence/e3_bl025_nilo01/README.md)

Flora caminha em oito direções, acomoda a terra em torno de uma muda na bancada e mostra uma flor na conversa sobre **Cores de volta**. A rota verificou travessias entre os canteiros e o viveiro, a entrega e o retorno ao trabalho na chuva. [Capturas e testes de Flora](evidence/e3_bl025_flora01/README.md)

Lia caminha em oito direções, escreve no caderno à mesa, ergue a rede no primeiro encontro e mostra o desenho de uma asa na conversa de **Asas no caderno**. [Capturas e testes de Lia](evidence/e3_bl025_lia01/README.md)

No apiário, Caio inclina um favo para examiná-lo e Inês separa sementes na bandeja. Os dois caminham em oito direções e mostram seus objetos nos retratos animados de conversa. [Capturas e testes do apiário](evidence/e3_bl025_apiario01/README.md)

Dora usa uma concha diante do fogão e arruma os ingredientes na bancada. Téo desenha à mesa e aponta as duas marcas da praça no retrato. Os trajetos da cozinha e da escola usam oito direções próprias. [Capturas e testes de Dora e Téo](evidence/e3_bl025_dora_teo01/README.md)

Joana amarra um feixe de ervas no posto e o ergue na conversa. Amélia vira a página do livro enquanto trabalha e mostra um diagrama no retrato. O posto e o arquivo têm percursos verificados de dia e na chuva. [Capturas e testes do posto e do arquivo](evidence/e3_bl025_joana_amelia01/README.md)

Davi acerta um encaixe com o malhete e mostra no retrato o vão da passarela. Ema dobra a manta de Lume na Casa das Marés e explica o pedido de madeira. Os dois caminham em oito direções, com travessias e regresso na chuva verificados nos percursos. [Capturas e testes de Davi e Ema](evidence/e3_bl025_davi_ema01/README.md)

Gaspar remenda uma rede e mostra o nó na conversa. Sora compara páginas, examina uma ocular e indica as marcas das correntes no retrato. Os dois caminham em oito direções entre as áreas do Lago Sereno. [Capturas e testes de Gaspar e Sora](evidence/e3_bl025_gaspar_sora01/README.md)

Otávio folheia o livro da Aurora e aponta o caminho no retrato. Mara gira o cristal na bancada e traça a fissura na conversa. As duas famílias caminham nas oito direções entre os interiores de Pedra Clara e o pátio. [Capturas e testes de Otávio e Mara](evidence/e3_bl025_otavio_mara01/README.md)

Rui vira uma etiqueta, Sol desenha na folha de campo e Baltazar compara envelopes. Bento ganhou a apresentação da ferradura ao abrir a conversa. [Capturas e testes de fechamento](evidence/e3_bl025_rui_sol_baltazar01/README.md)
