# Contrato de integração das festas

Proposta para o piloto do Correio de Volta no BL-107. O [desenho das festas](README.md) define o conteúdo. A [síntese](../sintese.md) e os [ensaios dos lugares](../base/largos.md) fundamentam as decisões. Este contrato propõe interfaces a testar. A implementação começa após o encerramento do BL-106.

## Calendário e convite

| ID estável | Data e janela | Dia absoluto no ano 1 | Região | Pés da atividade / banca |
| --- | --- | ---: | --- | --- |
| `post` | Primavera 4, 10h–16h | 4 | `town` | (128, 496) / (272, 512) |
| `linen` | Primavera 13, 9h–15h | 13 | `grove` | (624, 704) / (880, 624) |
| `boats` | Verão 5, 13h–18h | 19 | `lake` | (1160, 536) / (976, 608) |
| `stones` | Outono 5, 15h–20h | 33 | `stone` | (872, 848) / (992, 832) |
| `broth` | Inverno 4, 16h–21h | 46 | `marsh` | (784, 608) / (640, 656) |

A montagem de arte do Correio recuou a atividade e a banca para afastar a silhueta do carrinho da ferraria. Repetir os testes de chão e interação nessas posições antes da integração. Cada edição é identificada pelo dia absoluto de `Game.day`, com repetição após 56 dias. A janela inclui o minuto de abertura e exclui o de encerramento. Consultar `Game.minutes` na carga, na troca de mapa, depois de dormir e ao retomar. O [calendário social](../../../../scripts/social_view.gd) já aceita várias datas. A consulta da campanha reúne os [quatro eventos E3](../../../../scripts/e3_festival_calendar.gd) e os cinco novos, ordenados por dia. A distribuição é 3, 2, 2 e 2. Preservar o filtro original no despacho de `_local_festival()` em [e3_resident_campaign.gd](../../../../scripts/e3_resident_campaign.gd). Enviar um ID novo a esse método faria o código consultar uma estação inexistente em `SeasonalFestivals.SITES`.

Na véspera, deixar um convite ilustrado num suporte à vista de quem sai da casa da fazenda. Examinar revela anfitrião, motivo, lugar, referência e horário. No dia, o mesmo convite diz “hoje” e o posto mostra a montagem antes da abertura. O aviso fica até o encerramento, sem gerar missão, repetir mensagens na passagem ou exigir leitura. Calcular a indicação de amanhã ou hoje pela data. Ela também está no calendário. Quem salvou na vila pode chegar direto ao largo. O posto informa o horário a quem chegou cedo.

## Responsabilidades

| Módulo em `scripts/festivals/` | Contrato proposto |
| --- | --- |
| `catalog.gd` | `event_on(day)` devolve definição ou vazio. `phase(day, minutes)` distingue ausência, montagem, abertura e encerramento. `invitation(day, minutes)` identifica a edição anunciada. As definições incluem preços e IDs de produtos. Manter locais e nomes em uma única fonte. |
| `stage.gd`, `world.gd` | O mundo herda `world_expansion.gd`. Recebe definição, fase, obra pública exposta e preferências da pessoa. Compartilha com a campanha as âncoras físicas de convite, jogo, banca, conversa e estante. Arte, colisão e interação derivam da mesma posição. Sem acesso à correspondência privada. |
| `campaign.gd` | Herda `e3_resident_campaign.gd` e passa a ser a base de [release_campaign.gd](../../../../scripts/release_campaign.gd). Cria o mundo das festas no modo expandido, reúne o calendário, consulta os alvos, integra rotinas e administra as telas. Preservar os caminhos de save e as cenas antigas. |
| Jogos | Recebem ID, edição, variante e preferências de controle. Emitem `finished(result)` ou `cancelled()` uma vez por tentativa. O resultado descreve desempenho e autoria. A campanha valida e guarda a obra. Os jogos ficam sem acesso de escrita ao save. |
| Narrativa | Consultas para convite, fala, instrução, resultado, reação e carta. Recebem ID, morador, estágio da história e somente os campos destinados a esse interlocutor. Devolvem texto e identificador de reação. A campanha registra a leitura ao apresentá-la. |
| `ledger.gd` e [Game](../../../../scripts/game_state.gd) | O registro valida e consulta as edições. Game cuida da transação que altera registro, dinheiro e mochila. Cenário e estante recebem uma visão pública. A consulta privada vai para a autoria do bilhete e a conversa da destinatária. |

O ponto de contato proposto é `Catalog.event_on(day)`, com campos `id`, `name`, `season`, `day`, `opens`, `closes`, `region`, `location`, `activity`, `game_pos` e `stall_pos`. O campo `day` é local à estação, como no calendário E3. O dia absoluto acompanha a tentativa. `Campaign.create_world()` cria `world.gd`, que usa o catálogo para posicionar estruturas imutáveis. Mudança de estado altera o aspecto do cenário sem reinstalar os apoios. O jogo abre com `begin(id, day, previous, options)`, sendo `previous` a obra pública da última edição anterior, ou vazio. `finished(result)` devolve `score`, `distinction` e `work`. Os campos de `work` e a escala de `score` dependem de cada jogo. `cancelled()` não devolve resultado. Não repetir nomes ou coordenadas nas implementações de cada brincadeira.

## Abrir, jogar, cancelar e voltar

1. Montar as bases uma vez por dia e região. A abertura muda o aspecto do posto e a chegada dos moradores. No encerramento, devolver os moradores à rotina. Recalcular rotas só quando necessário. Ao carregar sobre uma base nova, procurar o chão livre mais próximo na mesma área. Resolver antecipadamente conflitos com canteiros, árvores plantadas, portas e personagens necessários à missão, preservando o que pertence ao save.
2. `find_nearest()` consulta os alvos usuais. Comparar com as âncoras acessíveis pela distância ao ponto de contato. Em empate, preservar a porta ou a tarefa já disponível. Banca e atividade são alvos próprios. Revalidar distância, região, data, horário, modal, pesca e ação do herói no momento de interagir. Moradores usam a própria identidade e caminhada. A atividade permanece disponível quando o NPC precisa atender à campanha.
3. Examinar abre uma apresentação com “Participar” e “Continuar o passeio”. Iniciar exige novo gesto. Usar `ui.modal`, que já suspende relógio, ações do herói e controles de toque do mundo. A contagem da prova começa com os controles liberados. Pausa e perda de foco conservam a tentativa. Cancelar devolve a pessoa ao mesmo lugar sem debitar nada ou guardar resultado. Trocar de região durante o passeio é uma viagem normal, com reentrada até o fechamento.
4. Associar a tentativa a número temporário, ID, região e dia de origem. Desligar seus sinais ao fechar, iniciar outra, mudar de região ou carregar. Recusar sinais antigos e ignorar cliques duplicados. Qualquer conclusão válida, mesmo fraca, entrega a lembrança anual e mostra motivo, reação e destino. Na repetição, separar manter a melhor marca de escolher a obra a expor. A pessoa pode preferir uma versão com pontuação menor.

## Registro, compras e casa

Usar bloco opcional `festival_book` na versão 5, seguindo o padrão de `home_decor`. Omitir se vazio, iniciar vazio em jogo novo e ao carregar v1–v5 sem o bloco. Integrar nos caminhos de criação de snapshot, instalação, validação e recuperação. Nenhum registro nasce só por inspecionar o convite ou a banca.

| Campo por edição | Regra |
| --- | --- |
| `editions[absolute_day]` | Chave decimal canônica. Conferir data válida para um dos cinco IDs e anterior ou igual ao dia salvo. Uma entrada esparsa por edição, criada ao concluir, comprar ou confirmar a decisão privada. |
| `first`, `shown`, `best` | A primeira obra é o recibo da lembrança anual. A exposta começa igual à primeira. A melhor marca pode melhorar em repetição. Compra sem jogar deixa esses campos ausentes. A estante pode consultar anos anteriores. |
| Obra | Marca, distinção e dados curtos específicos. Carimbo público do postal, motivo e posição da estampa, trajetória e marcas do barco, sequência de pedras e pausa, porção e acabamento do caldo. Guardar IDs e números limitados. Fixar os limites com o autor dos jogos antes de gravar. Excluir texto traduzido, textura e histórico de comandos. |
| `food_sold`, `piece` | Estoque anual de comida e peça permanente. A aquisição da peça ocorre em uma única edição por festa. No ano seguinte, restaurar o alimento e liberar a nova lembrança de participação. |
| `letter` | Só em `post`, com intenção `arrived`, `coffee` ou `kept`. Ausente significa decisão em aberto. Após confirmação, conservar a primeira carta enviada mesmo se outra edição tiver nova intenção. |
| `echo_seen` | Marcar reação apresentada. Liberar em conversa comum a partir do dia seguinte. Apresentação de personagem, entrega e missão urgente têm prioridade. Reação adiada continua pendente. Preferir a edição recente se as anteriores não foram comentadas. |

Validar tipos, limites, data, autoria e produtos antes de instalar o arquivo. Diante de um bloco inválido, seguir a recuperação da cópia de segurança. Uma transação prepara a alteração em cópia dos campos afetados, confere estoque, saldo, capacidade e recibo, aplica e chama `Game.save_game()` uma vez. Emitir mudança e anunciar entrega após sucesso. Na falha, restaurar os campos, informar motivo e permitir repetir. `Game.buy()` já emite mudança, por isso a compra de festa precisa incorporar o estoque no mesmo passo, usando as verificações de capacidade existentes.

O [desenho de produção](README.md#o-que-se-leva-para-casa) define os dez produtos. Proponho 48 ouros para a peça permanente e 24 por alimento, com três unidades por edição. O preço de venda de um nabo é 24, referência inicial para aferir a compra no dia 4. Atividade e lembrança são gratuitas. A banca informa preço, quantidade, destino, efeito e motivo de indisponibilidade. A peça vai à estante, independentemente da capacidade da mochila. Cadastrar os alimentos em [Content](../../../../scripts/content.gd), [ItemCatalog](../../../../scripts/item_catalog.gd) e [Recipes.food](../../../../scripts/recipe_catalog.gd), com ícone, efeito, revenda inferior ao preço pago e consumo normal em atalho ou mochila. Sem espaço, conservar dinheiro e estoque. Na estante, uma peça adquirida aparece mesmo sem obra de participação.

A estante suspensa ocupa a parede de `farm_house` perto de (306, 260), livre nas três reformas. Sem peça nem obra, a parede fica intacta. Inspecionar revela data, origem e gesto escolhido. O envelope privado fica no diário pessoal. Escrever é independente de triagem e compra. Indicar destinatária e frase antes do envio. Voltar mantém a escolha em aberto. Quando o texto é guardado, Célia jamais reage como destinatária. Nenhuma decisão avança o índice da missão principal. A autoria deve ser compreensível após pular o filme.

## Provas de integração

| Modo | Condições |
| --- | --- |
| Sem janela | Nove datas nos anos 1, 2 e 6. Véspera, abertura −1 min, abertura, encerramento −1 min e encerramento. Quatro atividades E3 por comandos usuais. Obra inválida, sinal atrasado, cancelamento, saldo exato, estoque, compra repetida, pilha cheia, falha de gravação, carga antiga e recuperação. |
| Campanha isolada | Instanciar `scenes/release.tscn` com `save_directory` privado antes de `_ready`. Preparar dia e dinheiro, registrar preparação, usar entradas a partir da porta. Convite, passeio, recusa, erro, conclusão, compra, estante, sono, carga e reação de Célia no mesmo percurso. Comparar três intenções e ausência, filme visto ou pulado, missão urgente e ano seguinte. |
| Apresentação | Teclado remapeado, controle, toque, foco perdido, movimento reduzido, sem som e duas proporções horizontais. Inspecionar passagens e oclusão com chuva e luz de fim do dia. Registrar em movimento chegada, interação e resultado. Comparar [tempos de chegada e fechamento](../base/medicoes.md) nas mesmas rotas. |
| Distribuição | O [inventário de exportação](../../../../addons/lunavale_export/release_inventory.gd) segue caminhos literais e referências em JSON a partir das cenas e de Game. Conferir `collect()` para atlas, ícones, peças, jogos, áudio e estante. Garantir ausência de material de ateliê, estudos, saves e arquivos de terceiros. Validar recursos finais sem produzir instaladores. |

A prova isolada deve compartilhar a cena, os recursos e os controles da campanha que abre em `tools/play.ps1`. Só avançar às outras festas quando o percurso do Correio sustentar o resultado na casa e no reencontro.
