# Lunavale — Inventário da campanha compacta

**Revalidação aberta em 20/10/2026:** o [backlog único](21_backlog_producao.md) registra os problemas de cenário, ferramentas, ciclo de vida/conversa dos NPCs e acesso às dungeons encontrados no playtest. A tabela abaixo descreve implementação e verificações históricas; não encerra esses relatos nem significa aceitação da experiência. Prioridades e trabalho futuro são mantidos somente no backlog.

**Data da auditoria:** 27/09/2026. **Natureza da entrega:** revisão 0.6 da campanha compacta em Godot, com sistemas funcionais simplificados e conteúdo de produção ainda planejado. Não é o jogo comercial completo especificado pelo usuário. A presença de um recurso no código não substitui teste de jogabilidade, avaliação visual ou validação em cada plataforma.

Este inventário resulta da leitura de `main.gd`, `game_state.gd`, `world.gd`, `content.gd`, `minigame.gd` e `dungeon_generator.gd`. Os documentos 01 e 02 continuam sendo projeto de mundo e roteiro ampliado. Quando o roteiro descreve um sistema mais elaborado que o código, o estado atual é o deste inventário.

Na E7, a Mina da Aurora ganhou três encontros comuns e um poço de pesca no piso 3. A campanha tem oito inimigos comuns, três guardiões e dezesseis espécies de peixe, distribuídas entre Lago Sereno (6), Brejo Manso (6) e poço (4). [Combates da Aurora](evidence/e7_aurora_variedade/README.md) · [Coleção ilustrada](evidence/e7_peixes_do_vale/README.md)

## Conteúdo presente no código executável

| Área | O que está presente | Limite concreto |
|---|---|---|
| Jornada principal | Prólogo textual, 18 marcos, diálogo de conclusão de cada marco, restauração da Raiz-Mãe, conversa final com Célia e permanência no mundo | Cenas em painéis de texto; não há direção cinematográfica, escolhas dramáticas ramificadas ou sequência de créditos produzida |
| Mapa | Sete mapas externos: fazenda, Lunavale, Bosque, Lago, Brejo, Pedra Clara e Verdelume; rotas automáticas, viagem rápida e interiores das duas casas por portas automáticas | Mapas compactos; os demais edifícios ainda usam serviços por painel |
| NPCs | 24 NPCs nomeados com identidade gráfica exclusiva; destinos por manhã, almoço, tarde, noite e chuva, percorridos fisicamente com pausas perto do jogador; posições preservadas na sessão | Rotinas dentro do mapa de origem, com abrigos externos; sem viagens entre mapas, casas individuais ou simulação fora da região ativa |
| Diário | Objetivo do marco atual, dicas e conclusão manual quando a condição foi cumprida | O jogador precisa abrir o diário e concluir cada marco; ações podem ocorrer antes e são reconhecidas por flags |
| Pedidos | 12 entregas opcionais que consomem itens e concedem dinheiro, XP e amizade | Entregas simples, não os arcos pessoais encenados do roteiro; quadro/diário permite entregar à distância |
| Fazenda | Canteiro de 8 × 6 células; seis culturas, sementes selecionáveis, estações, dormência, rega/chuva e três culturas com rebrote; fases gráficas próprias | Sem fertilizante, irrigação construída ou pomar produtivo; somente o canteiro fixo é cultivável |
| Cozinha e crafting | Quatro refeições na cozinha com preparo em lote; engrenagem com Bento; converter nabo em sementes | Seis receitas, sem produção em fila ou árvore extensa de fabricação |
| Galinheiro | Adotar uma galinha, alimentar com semente, receber dois ovos após dormir; leite pode ser comprado de Nilo | Um animal representado; sem vaca ou produção própria de leite |
| Mochila e menus | Grade com 33 artes de itens, categorias, ordenação, detalhes, consumo, venda em quantidade, equipamentos e habilidades; início, pausa, opções e dois baús persistentes com transferência por quantidade | Sem arrastar objetos, capacidade por slots ou remapeamento de teclas; não há suporte touch completo |
| Recursos | Coleta de madeira, pedra, ervas, flores e fibras nos mapas; renovação diária | Madeira é coletada de objetos no chão; não há ciclo completo de derrubar e replantar árvores |
| Mineração | Minérios de cobre, ferro e cristal; depósitos com resistência; baús com itens e dinheiro | Três tipos de minério; fabricação não exige uma cadeia extensa de fundição |
| Equipamento | Três melhorias compradas com Bento; melhora conjunta de espada, picareta e proteção | Não há inventário de armas com atributos distintos nem escolha independente de peças |
| Habilidades | Combate, cultivo, mineração, pesca e natureza; até nível 10 | Bônus numéricos, sem árvores de talentos ou especializações mutuamente exclusivas |
| Combate | Ataque em tempo real, direção, esquiva, energia, invulnerabilidade breve e avisos visuais antes de ataques | Quatro categorias de inimigo: slime, morcego, máquina e guardião; diferenças de IA ainda limitadas |
| Mina da Aurora | Doze pisos gerados, chefes nos pisos 4, 8 e 12, checkpoints e retorno à superfície | A geografia também é procedural; marcos narrativos fixos não significam salas desenhadas individualmente |
| Três santuários | Interações nos mapas de Verdelume, Lago e Pedra Clara; requerem Clóvis; cada um apresenta pista e sequência de três símbolos; acerto permite entregar materiais e restaurar a conexão | Puzzles textuais em painel. Não são três dungeons próprias nem puzzles espaciais de canais, pilares e comportas; errar reinicia a sequência sem consumir recursos |
| Clóvis | Revelado após vencer o guardião do piso 8, reparado com seis tipos de componente, libera santuários e revelação familiar | NPC na oficina de Pedra Clara; não acompanha o jogador com IA de combate ou puzzles |
| Pet | Acolher Lume na Casa das Marés após o piso 4 dá o selo narrativo. Na prévia E3, Lume acompanha com marcha e farejo, indica uma relíquia opcional no Brejo e pode ficar em casa. A escolha e a coleta persistem | O ponto de farejo disponível fica no Brejo Manso. As interações de vínculo fazem parte da expansão do conteúdo |
| Casa secundária | Interior caminhável com cama, cozinha, baú próprio e canto de Lume, liberado após adoção | Móveis fixos; sem catálogo de decoração ou reforma desta casa |
| Pesca | Oito espécies registráveis; habitat, horário, chuva e raridade filtram encontros; lançamento, beliscadas e afundamento da boia no cenário; recolher no afundamento registra a espécie e concede dois peixes genéricos | Sem iscas, variações sazonais ou representação visual individual de cada peixe; raridade reduz a janela da fisgada e habilidade amplia a tolerância; duração e beliscadas variam a cada lançamento |
| Alternativa à pesca | Iara vende peixe por 80 ouros | Permite avançar na adoção e santuário sem vencer o minigame; dinheiro pode ser obtido por coleta e venda |
| Insetos | Oito espécies registráveis: seis borboletas e dois vaga-lumes; habitats e horários condicionam encontros; rede captura diretamente em cone à frente do jogador, com alcance e linha de visão, sem minigame | Representação visual dividida entre borboletas e vaga-lumes, não oito sprites próprios; sem stealth real, vento ou soltura explícita |
| Coleção | Caderno de 16 espécies com contagem de descobertas/encontros, pistas de habitat e horário, condição de chuva e nota descritiva após descoberta; contador de relíquias | Sem museu físico ou recompensas de coleção completa; compra de peixe não registra uma espécie |
| Relações | Gostos individuais, aniversário, um presente por NPC/dia, conversa diária e pedidos; 48 encontros aos 40/80 pontos com duas escolhas, resposta própria e replay da escolha salva | Cenas em painéis, sem encenação exclusiva; escolhas mudam a resposta, sem ramificar a campanha; sem romance |
| Sobrevivência leve | Fome reduz dano e regeneração; energia regenera; comida recupera atributos; ensopado concede bônus temporário | Sem morte por fome. Derrota na mina cobra dinheiro limitado e retorna à fazenda conservando itens |
| Calendário | Horário, dias, chuva determinística, quatro estações de 14 dias e calendário de 24 aniversários consultável pelo diário | A “feira” semanal continua sendo um presente de quatro sementes, não festival jogável |
| Casa principal | Interior com quarto/sala, cozinha, baú e computador; duas melhorias abrem ala leste e escritório, aumentam energia e mudam fachada | Mobília fixa; sem colocação livre ou catálogo decorativo |
| Pós-jogo | A entrada do Abismo das Memórias em Pedra Clara abre após o reencontro final com Célia. Na prévia da expansão, cada expedição V3 tem 24 pisos, três biomas e um guardião a cada quatro pisos. Descansar preserva o percurso, e confirmar uma nova expedição troca a semente | A cena normal conserva o gerador legado. A revisão humana da variedade e das escolhas da V3 está em BL-034 |
| Salvamento | Save local JSON, escrita temporária, cópia de segurança, validação de dados e recuperação | Um perfil local; sem nuvem, slots múltiplos ou migração entre versões major testada |
| Entrada | Teclado, mouse e mapeamentos de controle; pausa durante painéis | Controles móveis completos e ergonomia em todos os controles ainda não estão certificados |

## Ações reais da campanha

Não é necessário conversar com o NPC sugerido pelo contexto literário quando o objetivo é um ponto de interação. O diário foi alinhado à ação concreta abaixo.

| Marco | Ação real |
|---|---|
| 1 — Retorno | Conversar com Célia em Lunavale |
| 2 — Terra | Colher pelo menos três nabos; o contador é retroativo |
| 3 — Rumores | Conversar com Bento em Lunavale **e Iara no Lago Sereno** |
| 4 — Rony | Conversar com Rony no Brejo Manso |
| 5 — Entrada | Entrar no primeiro piso da Mina da Aurora |
| 6 — Piso 4 | **Derrotar o guardião**, não apenas alcançar o piso |
| 7 — Lume | Interagir com **Casa das Marés**, no leste do Brejo, e pagar seis madeiras e um peixe; Ema não é a interface de adoção |
| 8 — Piso 8 | **Derrotar o guardião**, revelando Clóvis na oficina de Pedra Clara |
| 9 — Reparo | Retirar chip na interação do computador da fazenda; criar engrenagem em Bento; interagir com **Clóvis** e entregar quatro cristais, quatro ferros, seis fibras, engrenagem, selo da casa e chip |
| 10 — Despertar | Conversar com Clóvis restaurado; a interface de reparo pode já registrar essa conversa ao ser reaberta |
| 11 — Folhas | Interagir com o santuário em Verdelume, ordenar Semente → Raiz → Folha e entregar três nabos e duas flores |
| 12 — Águas | Interagir com o santuário no Lago, ordenar Nascente → Corrente → Retorno e entregar dois peixes |
| 13 — Ecos | Interagir com o santuário em Pedra Clara, ordenar Escutar → Aguardar → Responder e entregar uma engrenagem e dois cristais |
| 14 — Família | Conversar com Clóvis após os três santuários |
| 15 — Comunidade | Entregar três ensopados na **Mesa comunitária** da praça; Dora não é a interface da entrega |
| 16 — Núcleo | Alcançar o piso 12; a passagem após o piso 8 exige Clóvis e comunidade |
| 17 — Restauração | Vencer o guardião do piso 12 e usar a interação da Raiz-Mãe |
| 18 — Lar | Conversar com Célia após a restauração; concluir as páginas pendentes no diário |

As três conexões podem ser restauradas em qualquer ordem no mundo. O diário apresenta a sequência Folhas → Águas → Ecos e reconhece ações já realizadas. O final atual é uma cena textual com retorno ao mundo. O combate de estabilizar três condutos durante uma arena, descrito no roteiro de produção, não está implementado: depois de vencer o guardião, a restauração é feita por um botão.

## Caderno de espécies

Os 16 registros são separados dos 33 itens de inventário. Pescar identifica uma espécie e acrescenta dois recursos genéricos `fish`; capturar inseto identifica a espécie e acrescenta um recurso `butterfly` ou `firefly`. Usar ou vender o recurso não apaga o registro histórico. Comprar peixe de Iara serve às receitas e à campanha, mas não preenche o caderno com uma descoberta que não ocorreu.

| Grupo | Espécies e condições |
|---|---|
| Lago Sereno — peixes | Lambari-de-cobre: qualquer hora; Carpa-espelho: dia; Peixe-lanterna lunar: noite; Acará-de-vidro: qualquer hora |
| Brejo Manso — peixes | Bagre-de-barro: qualquer hora; Cascudo-dos-juncos: dia; Enguia-fita azul: noite; Douradinho-da-chuva: qualquer hora com chuva |
| Inseto comum | Borboleta-manteiga: qualquer região externa, horário e clima |
| Borboletas locais | Borboleta-da-horta: fazenda, dia; Borboleta-vitral: Lunavale, dia; Borboleta-de-musgo: Bosque, qualquer hora; Borboleta-de-orvalho: Verdelume, dia; Borboleta-de-quartzo: Pedra Clara, qualquer hora |
| Vaga-lumes | Vaga-lume-do-lago: Lago Sereno, noite; Vaga-lume-azul do brejo: Brejo Manso, noite |

Noite começa às 18h e também inclui horas anteriores às 06h; o dia normal da campanha começa às 07h. Chove a cada quarto dia. Há um peixe sem restrição de horário/clima em cada local de pesca e uma borboleta comum disponível em todos os exteriores. Apenas uma espécie do catálogo depende de chuva. Nenhuma espécie rara é requisito da campanha.

Raridades de 1 a 3 recebem pesos relativos 3, 2 e 1 entre espécies elegíveis. Peixes são sorteados ao iniciar a pescaria; insetos usam a identificação do ponto de encontro e o conjunto elegível atual. Raridade reduz a janela de fisgada, respeitando um mínimo de 0,8 segundo; habilidade de pesca amplia essa janela. A rede não possui minigame: captura pelo alcance, direção e linha de visão. Os nomes não descobertos ficam ocultos, mas pistas de onde/quando procurar continuam visíveis.

## Diálogo condicionado

O campo `lines` permanece como banco cotidiano padrão. `lines_early`, quando presente, serve para o estado anterior ao despertar de Clóvis; `lines_late`, quando presente, serve após a restauração da Raiz-Mãe. A seleção da interface deve priorizar `lines_late` quando `restored`, depois `lines_early` quando Clóvis ainda não está ativo, e usar `lines` como fallback.

Clóvis recebeu falas iniciais de descrição de um corpo inativo; não deve emitir falas conscientes antes do reparo. Bento não menciona “seu robô” no banco padrão inicial. Amélia fala de registros sem antecipar que a marca da família pertence a um acordo. Isso reduz revelações prematuras; não constitui um sistema completo de diálogos contextuais por clima, estação e história individual.

## Revisão de física e animação

As colisões usam a área dos pés: troncos estreitos, bases dos prédios e pilares separados nos arcos. Telhados e copas não são paredes. A ordenação visual usa a base física; estruturas que cobrem o protagonista ficam parcialmente transparentes de forma gradual. O movimento em subpassos evita atravessar paredes em frames longos.

A espada possui seis poses por direção e aplica contato aos 0,12 s do golpe de 0,34 s. Os quatro inimigos possuem seis poses próprias; suas vistas são frontais em três quartos, sem quatro conjuntos direcionais distintos. O catálogo e o cache de texturas separam simulação, desenho e memória por mapa.

## Elementos de rascunho

- Os sete exteriores têm composições próprias, mas compartilham partes do catálogo de objetos. Mais variedade de estruturas e revisão artística por região continuam necessárias.
- Os 24 moradores têm visuais exclusivos e seus sprites aparecem nas conversas. Herói, Rony e Clóvis têm repouso e caminhada em oito direções; outros 22 moradores usam quatro. O protagonista também tem corrida, dash, golpe e rega com equipamentos separados; gestos sociais, trabalhos específicos e retratos faciais dedicados ainda exigem produção.
- Algumas estruturas e representações de recursos ainda são simplificadas. Lume e os três níveis da casa já possuem sprites próprios. A qualidade final de pixel art e a correspondência ao estilo do Miaupocalipse precisam de revisão visual específica.
- Cenas aparecem como texto depois da conclusão manual do objetivo; personagens podem falar na cena sem estarem fisicamente juntos no mapa.
- O calendário de 14 dias por estação diverge do alvo de produção de 28 dias. Não é uma configuração artística definitiva.
- Há itens de catálogo ainda sem cadeia produtiva, como leite. A existência de um registro em `ITEMS` não significa uma atividade jogável completa.
- Personagens seguem horários e procuram abrigo externo na chuva, respeitando colisões e parando diante do jogador. A agenda ainda não inclui casas individuais, viagens entre regiões ou movimento fora do mapa ativo.

## Conteúdo planejado que ainda não integra esta campanha

Festivais com minigames próprios; eventos comunitários sazonais; romances; missões pessoais encenadas com ações no mundo; biblioteca de diálogos sazonais; interiores dos demais edifícios; decoração livre; variedade maior de culturas e animais além das seis culturas e galinha atuais; expansão do catálogo com sprites e comportamentos individuais; puzzles espaciais dos três santuários; companheiros com ações próprias; encontro encenado de Rony contra criaturas no Bosque; chefes distintos além do guardião básico; mistérios secretos trabalhados; equipamentos com escolhas; sistemas de acessibilidade completos; localização adicional; cooperativo de até quatro pessoas; suporte móvel completo e certificação em consoles.

O projeto usa Godot e APIs portáveis. Isso facilita exportação, mas não demonstra que builds Windows, Linux, macOS, Android, iOS ou web foram todos produzidos e testados. Cada plataforma precisa de build, teste de entrada, layout, desempenho, áudio e persistência. Console demanda requisitos externos e validação própria.

## Evidência de validação e limites

Na revisão 0.6, as 21 suítes passaram, incluindo catálogo dos 24 moradores e 48 conversas, estado social, 33 itens, navegação, movimento contínuo, física, menus, agricultura, pescaria e campanha. O percurso automatizado concluiu 18/18 capítulos em 1.042 ações, sem conceder recursos ou flags de progresso. Logs, capturas de produção e limitações da evidência estão registrados em `test-results/revisao_06.html` e `revision_06_report.json`; testes usam saves isolados.

A ampliação do caderno também passou na verificação de sintaxe: 16 IDs únicos, oito peixes, oito insetos, dois insetos noturnos, uma espécie de chuva e alternativas comuns foram conferidos. A leitura da integração confirmou registro no sucesso da pesca e da captura direta, filtragem de habitat/horário/clima e apresentação das pistas no caderno. Isso não é um teste empírico de completar as 16 capturas.

Esta auditoria é de código e conteúdo. Não certifica perfeição, diversão, duração, equilíbrio final ou ausência de bugs. O relatório principal de entrega deve indicar separadamente quais comandos de teste passaram, quais imagens foram inspecionadas e se houve uma partida completa sem comandos de debug. Quando o jogo mudar, atualizar este inventário em vez de manter promessas de sistemas apenas projetados.

Na revisão, foram encontrados e corrigidos pela integração: dica que colocava Iara na vila errada; fala consciente de Clóvis antes do reparo; compra e revenda com lucro imediato em itens básicos; ausência de alternativa comercial para o peixe exigido na história. Os objetivos de conteúdo também foram corrigidos para indicar a Casa das Marés, o próprio Clóvis e a Mesa comunitária como pontos de interação, além de explicitar os guardiões dos pisos 4 e 8. A inspeção não identificou uma dependência circular obrigatória entre os 18 marcos. Isso não substitui uma partida completa com entrada normal.
