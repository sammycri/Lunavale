# Revisão da fatia vertical

A validação técnica BL-022 foi encerrada em 23/11/2026. Por decisão de Sammy, o playtest e o parecer artístico ficam na E7 em [BL-022.03](../../21_backlog_producao.md#bl-02203-observar-o-playtest-da-fatia) e [BL-022.04](../../21_backlog_producao.md#bl-02204-registrar-o-aceite-artístico-da-fatia).

## Como jogar e registrar

Para observar a fatia na versão atual, execute `./tools/play.ps1 -E7Playtest fatia` na pasta principal de Lunavale e escolha **Nova história**. Jogue seguindo os objetivos e as pistas que aparecem no jogo. Reserve aproximadamente 20 a 30 minutos para a primeira sessão. **Continuar** retoma o progresso separado dessa sessão. Para reproduzir a candidata histórica da E2, use `./tools/play.ps1 -E2ReviewPlaytest`. [Plano da rodada final](../e7_rodada_final/README.md)

Registre no relato o ponto de partida e o tempo aproximado. Descreva a primeira pista que seguiu para a mina, como reconheceu a entrada, o que fez lá dentro e se conseguiu voltar. Anote onde ficou sem saber como avançar e se a origem, a entrega e a recompensa dos pedidos ficaram claras. Para o parecer artístico, diga se as proporções de casas, móveis e personagens, a ligação entre cenários e os gestos das ferramentas funcionam em movimento. Registre os pontos que ainda precisam mudar. Um relato interrompido ainda serve para reproduzir problemas.

A mesma sessão pode fornecer a observação do BL-019 se o relato incluir a incursão, o que foi coletado e a volta à superfície. Para observar só a incursão em outro progresso, o comando `./tools/play.ps1 -E2IncursionPlaytest` continua disponível. O aceite independente do BL-019 segue fora das dependências do BL-022.

## Registro da sessão

| Observação | Resultado |
| --- | --- |
| Sessão | Sammy jogou a prévia da E2 e enviou feedback em 22/11/2026. O relato não informa a duração. |
| Missões e diálogos | Célia soou pouco natural e difícil de entender. Um objetivo sumiu depois da ação, sem conclusão ou ganho perceptível. Algumas conversas pareciam tratar pedidos como já assumidos. |
| Fazenda e progressão | Ferramentas e sementes estavam disponíveis desde o começo. O plantio ficou limitado à área fixa. Sammy pediu obtenção progressiva do equipamento, com ferramentas ligadas a ações e à abertura da fazenda. |
| Mina e animação | Sammy relatou dificuldade para encaixar dois golpes de espada seguidos, poses norte/sul desproporcionais, ataques de inimigos estranhos e um baú representado por três faixas. Pediu a escadaria de saída na parede norte com confirmação antes de subir. O piso e o tipo do baú continuam por identificar. |
| Interface e janela | Menus sólidos e parecidos, ausência de mapa visual descoberto, texto de movimento persistente, inventário sem reorganização por arraste e área central encolhida na janela maximizada. [Captura enviada](10_playtest_janela_maximizada.png) |
| Parecer de ambientação | Revisão desfavorável. Casas e objetos pareceram pequenos em relação ao herói, os interiores precisavam de identidade própria e os animais pareciam estáticos. Em resposta, o BL-022 foi reaberto para reteste após as correções. |

A versão de 22/11 oferecia entrega sem aceite e usava um mapa em texto. A revisão posterior introduziu aceite voluntário e recibos no diário, mapa visual e janela responsiva. A reprodução do segundo golpe e do baú levou à revisão da meia-lua da espada e do visual dos baús dos dois primeiros pisos. [Pedidos](../e2_bl02001_pedidos01/README.md) · [Janela](../e2_bl02201_janela01/README.md) · [Espada e baús](../e2_bl01902_espada01/README.md) · [Cartões do playtest](../../21_backlog_producao.md#correções-da-e2-após-o-playtest-de-2211)

## Validação técnica

O teste integrado usou um progresso novo e os controles normais. Conferiu a lembrança do computador, a conversa com Célia, três nabos cultivados em dois dias de rega, a pista anterior de Iara, Bento e Rony. Na mina, derrubou um inimigo em posição natural com a espada inicial, quebrou cobre com a picareta e recolheu a recompensa caminhando. Depois da volta à superfície, carregou a partida pelo título e guardou, retirou, cozinhou e vendeu nabos. O teste escolhe trajetos por inspeção da geometria. [Teste integrado](../../../tests/test_e2_opening_story.gd)

A inspeção gráfica reuniu fazenda, praça, interiores, bosque, brejo, Pedra Clara e mina. A revisão da composição e da leitura em jogo fica no registro da sessão acima. [Rota visual](../e2_bl015_closure_20261120/README.md) · [Computador](../e2_bl020_historia01/01_o_computador.png) · [Rony](../e2_bl020_historia01/04_rony_no_brejo.png) · [Descida](../e2_bl019_piso01/10_escada_de_descida.png) · [Som e volume](../../../tests/test_e2_slice_audio.gd)

O percurso completo foi repetido com eventos de toque e arraste em modo paisagem, com margens de segurança simuladas. Os toques operaram o analógico, as ferramentas, a interação, os diálogos, a pausa, o carregamento e a venda. A rodada foi executada no Windows, sem janela e no Godot Compatibility. [Teste por toque](../../../tests/test_e2_touch_story.gd) · [Tela do computador](07_computador_toque.png) · [Combate e recompensa](08_mina_toque.png)

A revisão encontrou um bloqueio ao voltar à superfície pelo segundo piso. O capítulo da Aurora permanecia aberto mesmo após a travessia. A conclusão agora é registrada pela saída da campanha da Aurora, e a seta de retorno aparece nos pisos seguintes enquanto o capítulo está ativo. A variante `--return-via-level-two` reproduziu a falha antes da correção e passou depois. Ela desce a pé, salva e carrega no segundo piso, retorna a Pedra Clara e confere que o quinto capítulo avança com uma única recompensa. A saída direta do primeiro piso também passou, e a variante do segundo piso passou com toque simulado. [Saída do segundo piso](09_saida_do_segundo_piso.png) · [Teste do percurso](../../../tests/test_e2_opening_story.gd)

Em 23/11, a prévia recebeu o mapa visual, a ajuda de controles no prólogo e nas Opções, e as telas diferenciadas. Duas partidas novas completaram a história da fazenda à Aurora no Godot Compatibility em janela. A rota por teclado voltou pela escadaria do primeiro piso. A rota por toque simulado testou reposição das sementes de Célia e retorno pelo segundo piso após recarga. Um erro de desenho no primeiro quadro de um slime vinha da leitura de movimento antes da primeira atualização. O slime recém-criado começa visualmente em repouso, e a abertura da história e a incursão passaram novamente. [Mapa e menus](../e2_bl02202_interface01/README.md) · [Perfis das ferramentas em revisão](../e2_bl02101_perfis01/README.md)

A candidata revisada também passou pela rota integrada em janela usando o slot de revisão. O ensaio conferiu equipamentos conquistados, nova saída da mina, recarga, pedidos e recompensas após a revisão da enxada, da rega e da arte dos insetos. A verificação de ferramentas somou 200 casos em jogo com e sem alvo para picareta, rede e vara. O parecer de uma pessoa sobre a descoberta, a compreensão e a qualidade visual da versão revisada segue pendente. [Entrega dos nabos](11_entrega_de_celia_reteste.png) · [Confirmação de saída](12_confirmacao_de_saida_reteste.png) · [Ferramentas de campo](../e2_bl02101_campo01/README.md) · [Backlog](../../21_backlog_producao.md#bl-022-validar-tecnicamente-a-fatia-antes-da-expansão)

A bateria canônica passou 84 suítes da base, incluindo a campanha de 18 capítulos. O teste adicional de resposta do combate passou 59 verificações. Os fontes protegidos permaneceram estáveis e os 31 relatórios protegidos foram restaurados. [Recibo das regressões](regressoes_candidata.json)

O lançador PowerShell foi executado a partir de uma pasta externa ao projeto, no Godot 4.7.2 sem janela e com dados de usuário temporários. Os modos de prévia, incursão e revisão abriram e criaram respectivamente os diretórios `e2_vertical_slice`, `e2_incursion` e `e2_slice_review`, vazios até iniciar uma partida. A combinação dos dois modos de playtest foi recusada. [Lançador](../../../tools/play.ps1) · [Seleção do progresso](../../../tests/playtest_vertical_slice.gd)

## Critérios da candidata revisada

| Verificação | Evidência e estado |
| --- | --- |
| Abertura, cultivo, história, Aurora e retorno | Percursos técnicos completos por teclado e por toque simulado. Incluem equipamentos conquistados, aceite dos pedidos, entrega com recibo, saque e retorno após recarga. [Rota](../../../tests/test_e2_opening_story.gd) |
| Entrada, escadas, navegação e controles | Acesso a pé, retorno confirmado, mapa, janela e áreas de toque verificados. [Incursão](../../../tests/test_e2_mine_incursion.gd) · [Mapa e controles](../e2_bl02202_interface01/README.md) |
| Proporções, legibilidade e ambiente | Capturas e comparações da rota e das ferramentas disponíveis para revisão. [Escala e ambiente](../e2_bl01501_celia01/README.md) · [Enxada](../e2_bl02101_enxada01/README.md) · [Ferramentas de campo](../e2_bl02101_campo01/README.md) |
| Descoberta sem roteiro externo | Pendente em BL-022.03, na E7. Observar uma pessoa jogar a candidata revisada a partir de Nova história, seguindo as pistas internas, até a entrada e o retorno da Aurora. |
| Parecer artístico de Sammy | Pendente em BL-022.04, na E7. Registrar a leitura, a unidade do cenário e da interface, os gestos e as fricções encontradas. |
