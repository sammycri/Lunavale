# Revisão de QA — aproximação, mira e feedback

21/10/2026. Leitura de código, testes e artefatos produzidos pela coordenação. Esta revisão não executou Godot, não modificou fontes/testes e não recapturou imagens. O teste de lifecycle foi autorado por este agente; a execução e o confronto antes/depois foram feitos pela coordenação. Não constitui aprovação de E1, animação, cenário ou aparelhos.

**Fechamento independente: ACEITE FUNCIONAL de BL-007.04, BL-007.06 e BL-007.07.** Full14 concluiu as 58 suítes e importação com exit0 informado pela coordenação, logs finais coerentes, zero erros/avisos e 353 fontes idênticas. Os seis stills finais foram inspecionados. Não há bloqueador funcional restante nesses três incrementos. E1 continua aberta; BL-011.05 fica apta a iniciar seu piloto próprio, sem herdar aprovação de ciclo ou arte.

## Situação dos três incrementos

- **BL-007.06 aceito:** correção mínima e confronto antes/depois rastreáveis; fonte final Full14 confirma 177 checks/136 eventos, zero falhas. A prova preserva pausa/mapa no mesmo contexto e encerra textos antigos em região, título, reload e nova história, sem repetir transações.
- **BL-007.04 aceito funcionalmente:** revisão02 distingue o tile apontado do mineral apenas tangenciado. Full14 confirma 8.935 checks/388 contatos; renderer final14 confirma 8.941 checks, zero falhas e três stills funcionais. Há 316 primeiros acertos e 72 reorientações por tecla reais. Natural01 e tentativas de compilação/falha permanecem retidas. Contorno N final/artístico continua em BL-011.04.
- **BL-007.07/mira API3 aceito funcionalmente:** os achados de emulação, orientação da rede e coordenada de evento foram corrigidos sem relaxar os testes. Fonte final Full14 confirma 400 checks/313 eventos; Pointer13 confirma 406/313, zero falhas e três stills coerentes. Documento25 e cartão007.07 descrevem API3, apontamento vizinho explícito e fallback.

## Feedback: reprodução e limites

`float_text` produz uma entrada com vida1,2s; `_draw` percorre `particles` sem filtro de região. A fonte anterior limpava marcas de contato e rastros em `set_region`, mas conservava esses textos. O patch acrescenta somente `particles.clear()` em `set_region` e `show_title`. Cancelamentos terminam antes dessa limpeza; menus que não mudam contexto continuam congelando o tempo, sem apagar feedback legítimo. Falha de load/save retorna antes de reconstruir a região/voltar ao título, portanto não limpa indevidamente a sessão que permaneceu aberta.

O reteste gera `tic` por Space sobre minério HP3, confirma HP2/custo4/sem loot ou XP e cruza a saída original farm→town segurando D. Não injeta partículas nem reposiciona o ator após começar o input. Na execução final, as travessias usam7/13/31 updates em30/60/144Hz; o texto ainda tinha0,7000/0,7167/0,7347s antes da troca e a região nova contém zero partículas. Pausa e mapa cancelado conservam vida/posição/relógio; título/Continuar usa menus reais. Reload sem título e nova história são APIs declaradas separadamente. A expiração natural e a regeneração continuam habilitadas.

Não apagar ou reclassificar as tentativas anteriores:

| Tentativa | Resultado | Interpretação |
| --- | --- | --- |
| before01 |22 falhas/167|Reprodução contra Main anterior; também contém problemas do primeiro harness. Não é um baseline limpo de todas as assertions.|
| after01 |5 falhas/167|Budget de24 updates era insuficiente em144Hz; duas comparações de Dictionary confundiam números JSON com quantidades alteradas.|
| after02 |2 falhas/167|Readbacks demonstram mesmas chaves/valores e somente int→float integral após load.|
| after03 |0 falhas/177|Budget em segundos e comparação estrita de quantidades; os dez casos adicionais recusam fração, negativo, bool/string, NaN/Inf, chave ausente/extra e quantidade diferente.|

A comparação final não usa truncamento nem tolerância: exige mesmas chaves, números integrais finitos não negativos e igualdade numérica. HP, dinheiro e remoção continuam verificados separadamente. Isso não homologa a aparência de textos nem o conjunto BL-011.04.

## Mira e rotas de input

`WorkIntent` revisão `work-intent-3-tile-aim` aceita um ponto explícito somente em uma das oito células vizinhas, com floor e subtração int64 para evitar wrap. Self/far finitos voltam ao vizinho direcional; NaN/Inf malformados recusam a captura. O sentinel positivo `Vector2.INF` continua sendo ausência de mira. O snapshot guarda o ponto literal/célula e a revalidação não consulta entidades nem redireciona para uma pedra próxima. O campo é opcional nas APIs e ausente dos saves.

Main transforma o toque pela transformação real do canvas. Na primeira implementação, clique/hover usavam o getter global do cursor, cuja divergência no renderer foi encontrada adiante. Ao iniciar uma ação de trabalho, o heading canônico capturado também governa o facing do gesto. Alterar o mouse durante o gesto atualiza no máximo a mira da ação seguinte: o efeito e o indicador ativo usam `active_work_intent`. `pointer_aim_available` impede mudar a captura de trabalho ocupada; a orientação idle de rede/espada é separada conforme a regressão descrita abaixo. Movimento, dash, troca de região, título e interrupção descartam a mira transitória. Não houve alteração de custo/HP/recompensa ou ampliação da ocupação/LOS nessa implementação.

Achados comunicados antes do reteste:

1. **Usar virtual herdava hover.** O adaptador emite `InputEventAction`; esse caminho não limpava o ponto anterior, contrariando a própria assertion do teste. A Main revista limpa somente a mira ao receber esse evento de uso. Space com hover permanece disponível; helds/ações não são soltos por esse ajuste.
2. **Pausa/inventário mantinham mira.** A conexão central existente é `ui.modal_changed`. A fonte revista limpa somente `pointer_work_point` ao abrir modal, sem limpar `particles`, sem chamar `release_gameplay_inputs` e sem alterar o gesto congelado.
3. **Título direto no harness.** `show_title()` apresenta o título, mas `save_and_title()` é que define `started=false`. A assertion não poderia exigir isso após uma chamada direta de `show_title` com gameplay ativo. O harness foi encaminhado ao caminho real de pausa/salvar/título, preservando a distinção entre API e input.

O guard de emulação mantém a proveniência do toque de mundo após release/recuperação e Main consulta esse guard em `_input` antes de GUI/uso. Ele suprime apenas MouseLeft com `DEVICE_ID_EMULATION`, não mouse físico. Novos toques substituem o guard do dedo; o guard de um controle virtual continua separado da GUI normal. Há caso explícito de mouse emulado chegando após a recuperação, que deve permanecer obrigatório no reteste.

**Achado adicional confirmado e corrigido, após o primeiro reteste focado:** a supressão anterior aceitava somente `InputEventMouseButton`. O helper `_emulated_mouse` envia antes um `InputEventMouseMotion` com `DEVICE_ID_EMULATION`; o motion correspondente a um botão virtual regravava `pointer_work_point` nas coordenadas do botão, embora o MouseLeft seguinte fosse suprimido. O teste anterior verificava sequência/timer/energia, mas não a mira. A coordenação acrescentou a verificação de pointer/preview limpos e reproduziu precisamente uma falha no `virtual_use_button` em `pointer_before07.log`/`pointer_before07/headless.json`:400 checks/313 eventos. Não se observou dano/recompensa extra nessa reprodução.

O patch08 segue a estratégia revisada: helper tipado `InputEvent`, ramos explícitos MouseMotion ou MouseButton LEFT, somente do dispositivo `DEVICE_ID_EMULATION`. A mesma proximidade existente de4px em `origin` ou `last` determina correspondência; nenhum guard correspondente significa passagem normal. Motion/MouseDown correspondentes são consumidos **sem remover ou atualizar o guard**; somente MouseUp LEFT correspondente o remove, conservando proteção contra Down tardio após recovery. Mouse físico, roda/direito e demais eventos passam intactos. Main consulta o helper também para Motion em `_input`, antes de GUI/hover. Novos toques continuam substituindo guards pelas regras existentes. Não se ignoram globalmente movimentos emulados nem se altera tolerância/dispositivo.

`test_pointer_work_input_08/headless.json` registra400/313/0, com22 fontes estáveis. Comparando os dois índices de input, somente `scripts/main.gd` e `scripts/touch_controls.gd` mudaram entre antes07/depois08: teste, metadados, quatro PNGs e demais dependências são idênticos. Os retestes08 do adaptador passaram197 checks/183 eventos e integração83/180. Aceite técnico focado da correção; a regressão integral e o renderer continuam obrigatórios antes do fechamento do cartão.

**Regressão de domínio encontrada no Full08:** `tests/test_net_contact.gd:154` exige que slot e facing de idle mudem por clique oposto durante a rede, enquanto corpo/equipamento/varredura ativos mantêm o snapshot original. `pointer_aim_available` passou a bloquear também essa orientação de idle durante `net_timer`/`attack_timer`. Full08 terminou com três falhas desse check em30/60/144Hz; o teste não deve ser relaxado. O log registra792 checks/265 eventos da rede e três falhas, portanto não é integral passada, embora campanha18/18 e suítes anteriores tenham passado.

A coordenação separou autorização para **guardar pointer** de autorização para **orientar idle**. Leitura favorável: `motion_snapshot` e os resolvedores usam `net_facing`/`sword_facing`, não o facing de idle, portanto este pode mudar durante rede/espada sem alterar o gesto ativo. A orientação continua bloqueada durante `tool_action_timer` e `dash_visual_timer`; guardar pointer continua sob a permissão estrita original. Os guards de início de ação e a distância mínima de4px continuam próprios, sem editar o teste154. A rodada focada09 passou rede792/265, ponteiro400/313, contato750, uso livre472, ToolsInput204 e pesca10987, sem falhas.

**Vínculo de versão importante:** os focados09 precedem o hardening recomendado de started/ausência de modal/fishing nulo na permissão de orientação. A Main seguinte acrescenta esses guards e tem SHA `6549ed37…`; os resultados09 não são renomeados como prova dessa versão posterior. Full10 dessa fonte foi interrompido pelo problema de cursor/evento, corrigido na Main `1f5e8626…`. Full14 valida esta última, preservando os guards e os snapshots ativos.

Vara mantém sessão/boia e não recebe `pointer_point`; espada/rede conservam suas varreduras. A suíte nova desativa a emulação automática somente no trecho de ScreenTouch e injeta o mouse emulado explicitamente nos casos controlados, depois restaura a configuração. Seu bloco `non_work_touch_domains` cobre **ScreenTouch bruto**, sem o mouse correspondente: não prova que tocar o mundo com emulação automática ligada deixa de executar a ação de espada/vara/rede. Também não cobre uma sessão de pesca completa. Esses limites não devem virar uma alegação de mudança/certificação desses domínios; as suítes existentes de pesca/rede/combate continuam necessárias.

Self/far no teste é comparado com o facing após o clique. Como o clique pode orientar o corpo antes do fallback, a prova é de fallback direcional sem metadado de ponteiro rejeitado; não de preservação do facing anterior. Não há autoaim por entidade. A necessidade de conferir coordenadas no renderer foi confirmada pela falha10 e pelo reparo11/13 abaixo; injeção de eventos em headless, isoladamente, não certifica cursor físico ou aparelho.

**Divergência confirmada no renderer10:** Natural passou8941 checks/388 casos/0 com três PNGs, mas Pointer produziu406 checks/141 falhas, ainda com fontes estáveis. No primeiro caso, o evento foi destinado a(816,25;688,75), enquanto a intenção capturada registrou(815;637), célula(25,19), HP3/energia100. O getter do cursor vivo não representou a posição do evento injetado no mesmo pipeline. Os três PNGs e o JSON falho são preservados; não aprovam a mira por terem sido capturados.

A correção lida na Main `1f5e8626…` usa `get_global_transform_with_canvas().affine_inverse() * event.position` tanto em MouseMotion quanto MouseLeft, como já em ScreenTouch. Leitura favorável: `Driver.world_to_screen` aplica o canvas ao ponto de mundo e entrega essa posição no evento; a inversão recupera a coordenada do próprio evento no espaço local da Main, onde herói e mundo são desenhados. Não depende do estado posterior/OS do cursor, não busca recursos e mantém os guards de GUI/emulação e a regra de alcance. Não se alterou driver nem expectativa para aceitar coordenadas divergentes.

PointerRenderer11 passou406 checks/313 eventos/0; o confronto headless12 passou400/313/0. Rede e toque integrados12 passaram792/265/0 e83/180/0 tanto em headless quanto no renderer nativo. A fonte Main desses retestes é a mesma da captura Pointer13, que repetiu406/313/0. Full14 passou na fonte final; não se extrapola para aparelhos ou ergonomia física.

### Inspeção dos três stills Pointer13

Abri os três PNGs originais com `view_image`, em960×540/escala lógica1×, e confrontei os casos60Hz do JSON:

- `hover_origin0.png`: a borda clara indica a célula ocupada pela pedra abaixo do herói; slot4 e nome **Picareta** concordam com a ferramenta. A primeira calibração aponta(816,25;688,75) e captura célula(25,21), HP2/custo4.
- `hover_origin1.png`: a outra aproximação lateral mantém a mesma célula/pedra marcada, à esquerda/abaixo do ator, com slot4/Picareta. O JSON conserva a mesma coordenada explícita e resultado, sem deslocar o ator para acertar.
- `soil_hover.png`: o contorno/pequeno ponto central marcam o canteiro abaixo do herói; slot1 e nome **Enxada** concordam. O caso seleciona(18,20), preserva o vizinho direcional(19,20) e registra91 de energia/uma semente após preparar/plantar/regar.

Aceite restrito de legibilidade funcional do indicador e estado da HUD. Os cenários são arenas declaradas, com elementos/NPCs/placa contextual remanescentes; não são mapa ou composição aprovados. As imagens são estados anteriores ao uso, não aprovação de impacto, pegada ou fluidez. O JSON registra as transações e invariantes ao longo do teste, não torna essas imagens uma filmagem delas.

O teste13 acrescenta somente `Main._process(0.0)` antes de queue_redraw/snapshot: Main tem processamento automático desligado no harness, e sem esse refresh a HUD podia conservar o nome Picareta após selecionar Enxada. O zero não avança o relógio; nesses pontos pré-uso não há gesto pendente e a arena não tem transição automática. Não se pintou/corrigiu texto de HUD nos PNGs nem se mudou runtime. Os stills11 permanecem históricos e não substituem a captura13 com HUD atualizada.

### Inspeção Natural14 e conferência conjunta

Abri também os três PNGs originais Natural14 com `view_image`, em960×540/1×. E e SE mostram claramente a pedra na célula contornada junto ao ponto onde os pés pararam, com slot4/Picareta e hint de mineração coerentes. Em N, mineral e hint continuam identificáveis, mas o contorno do tile passa sobre o sprite do herói; esse acabamento permanece em BL-011.04. Não bloqueia a identidade lógica da célula nesta prova, mas não foi aprovado como feedback artístico final. São stills antes de Space, não sequência de contato/animação.

O JSON final Natural14 confirma8941 checks/3028 eventos/388 primeiros contatos:316 primeiros acertos,72 gestos vazios nas tangentes e72 acertos posteriores por reorientação explícita; zero falhas. A captura não substitui esses registros temporais. Os três PNGs Natural14 são byte-idênticos aos Natural10 anteriores, verificado por leitura de bytes; não houve redesenho ou retoque da evidência.

Recalculei os hashes dos dez arquivos referenciados em `renderer14_gate.json`, incluindo os seis PNGs e os dois relatórios: zero divergências. `source_before_full14.json` e `source_after_renderer14.json` são byte-idênticos; recalculei também as353 fontes atuais listadas, todas iguais ao índice anterior. O índice posterior do Full14 também é byte-idêntico, conforme o fechamento abaixo. Não há outro bloqueador funcional identificado no escopo revisado.

| PNG original Pointer13 | SHA256 |
| --- | --- |
| hover_origin0.png |`498c48d65aeb17c43d254a31883b47592ddfbf40b0210f8b9c00fbf4f4437716`|
| hover_origin1.png |`58686ffc9f6586bbb9dc45c8a9c9f872ab7d93ae7a8c0f06f26f1a4b882c84a2`|
| soil_hover.png |`23b8a6ca4af86b8b71664f25e921f14d49d0e8c0b29c8a1d1193f322bf02e2e3`|

| PNG original Natural14 | SHA256 |
| --- | --- |
| central_stone_60_f0_d0.png |`1aba3f164dc037795a0f025147765edba8a038e56383d988039d44a688985348`|
| central_stone_60_f0_d1.png |`a49661478a828889466b65c61ecc01c27a75bc88623f2997f6fe74e3fc2170d8`|
| central_stone_60_f0_d6.png |`d38c0ea89320dd916861d3697061d5c3cbb0a5fb65173a1f09472ea39b5ebff2`|

## Aproximação revision02 e integridade da prova

O harness novo conserva fontes normais dos quatro materiais e192 spawns tangenciais do estudo anterior. Acrescenta192 caminhos centrais e quatro ações com delta0,5/depleção/liberação. A primeira colisão é determinada apenas pela diferença entre deslocamento físico esperado/real, sem consultar preview para escolher a parada. O guard0,001 é para arredondamento do deslocamento float32, não para alcance/seleção de alvo.

Uma tangência que aponta outra célula deve acertar vazio, sem custo, em vez de ganhar correção automática. A orientação corretiva é uma tecla cardinal real contra a borda sólida, sem mover os pés; ela é um segundo gesto registrado, não o sucesso do primeiro. O harness conhece a célula da fixture para escolher essa tecla: isso é prova automatizada funcional, não descoberta/entendimento de um jogador humano. As duas frações e offsets correlacionados são amostras declaradas, não prova de todas as posições contínuas.

`natural01_test_source.gd.txt` mantém SHA `b453f51f5d1f1e9dff15290c3481e0e1930579e1c36a59afabb585a8e0505954`. A mudança de expectativa foi justificada pela regra da célula, não por redução de HP/custo ou relaxamento de LOS. Uma falha na autenticidade do catálogo acrescenta failure antes de pular os casos; não é um caminho silencioso para PASS.

As tentativas04 são inválidas: `test_pointer_work_input_04.log` registra dois erros de inferência no harness; `test_mining_natural_approach_04.log` registra erro de inferência em Main e falha de acesso em cascata. Não houve ali uma matriz natural válida. Natural05 terminou7999 checks/388 casos e388 primeiros contatos, com193 falhas:192 comparações do heading canônico com facing bruto e a agregação dependente delas. Preservou-se essa tomada, incluindo zero reorientações contabilizadas; ela não prova que os casos corretivos já passaram.

A fonte natural seguinte acrescenta readback de facing bruto/heading canônico/capturado e compara a intenção com `Intent.heading(facing)`. Isso corresponde à quantização já declarada no contrato. As verificações independentes de pés/facing antes/depois continuam exatas; não se altera o ator nem se usa tolerância na seleção para satisfazer o teste. A suíte passou em `natural_partial06.json` com8935 checks,388 primeiros contatos,316 primeiros acertos e72 gestos vazios seguidos de72 reorientações explícitas bem-sucedidas. O mesmo resultado foi confirmado na fonte final pelo Full14 e pelo renderer14, com as verificações extras dos três PNGs.

## Fontes e fechamento

Hashes do ponto de leitura posterior às correções de integração, sem alegar um baseline global antes/depois:

| Fonte | SHA256 |
| --- | --- |
| scripts/main.gd, focados05/antes07 |`b3b9ff02677ed5f6b33ab2c6ea792c61de3ad9e91abcd1b7ab545156f989cf4c`|
| scripts/main.gd, depois08/Full08 |`5c977f29674c108dd73ed22a47d109fb410cb9343822009901a7e9f5c07a9f2d`|
| scripts/main.gd, orientação idle e hardening para Full10 |`6549ed37d598fbbcf2d98147af917466182f5d74f72d73d23ed3681a6e81f731`|
| scripts/main.gd, coordenada do evento para reteste11 |`1f5e86261debc78dcd89a15f2c38bf85b8e901180357cfd3a2fd9d5fa06a590f`|
| scripts/touch_controls.gd, focados05/antes07 |`40619807039a174ccec2beebe48d77e52ccd7b99b0241596e50a0d6017fa3849`|
| scripts/touch_controls.gd, depois08/Full08 |`fd781b80fcc9530b2db8a76fffce70ce5570c28c7978b77d4c6ace844bc31124`|
| scripts/work_intent.gd |`114fcb2661916b03e3110ea7f86eec6ab64c7815705b0961de6f07df59893cec`|
| tests/test_work_intent.gd |`02ee04d22cae744b1e0c08218d7ccff28ec8b835ec41605a97a35b9e8810d359`|
| tests/test_pointer_work_input.gd, focado05 |`78d91ccac61db26f1ec8283224b18be612fc3179141316a70d7a260f5f9da02b`|
| tests/test_pointer_work_input.gd, assertion dirigida antes07/depois08 |`c22b24fa1747da757f45d6f01f679f3ff6fa4d33f32f0f9525bd71b1e4bd04bf`|
| tests/test_pointer_work_input.gd, refresh HUD para Pointer13/Full14 |`bdafaba9b47a819fb334e1b36b8fd58759bacefb0c2fc67eaa09c2827fee5a38`|
| tests/test_mining_natural_approach.gd, tentativa05 retida |`dc330e33c5fabd4f8640a52d600607f6f5385fcd4da7ecb7ae1a13f630023ca8`|
| tests/test_mining_natural_approach.gd, readbacks/expectativa canônica para Full06 |`9867649e2b5a3dbfad3da7a89fba2e8c3361d16f84313a38ff00351a8a92efe0`|
| tests/test_world_feedback_lifecycle.gd |`a8b6140fc821fe3d0c8bec2855d16335eae69aec80842a7858a74b16345de504`|
| project.godot, alteração local preservada |`5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06`|
| feedback_after03.json |`081a5017233befe6ab2855662e9d9c18411036854e5a21011c7424df80a5b960`|
| test_world_feedback_lifecycle_03.log |`712c9f8962503004f28135808b50aeefd85da4bf8a982ab2808a4b9e46b6782b`|
| pointer_before07/headless.json |`4b043feed9e695aeeadca70be5c7b7c7dba40011e103bb6cef5a55f10cd75fb7`|
| test_pointer_work_input_08/headless.json |`d814a2237f9c0eb9a3bcab81bed88516ab5019fd97da46392e59b98f1f5843c8`|
| source_before_full08.json |`24d24af49c66cf4bbdfc357f96f22c798f8125c223ddeb3d817b0f7d1bbe903d`|
| source_before_full10.json |`425e329592e59d0c64d85c330672c3eb26d0a513c2d46cbc19b6e073c1458432`|
| pointer_renderer11/gpu.json |`2f1d39a2b323dffd01d0ce5c87e061473dfaac3746c051dd48600a9920d814de`|
| pointer_renderer13/gpu.json |`c2514ca365217fd9c68d1836ed3954366f766665d3d7ed9293862d611fb02ab5`|
| source_before_full14.json |`aecf35365db5221b1127cc678ba1d20a856d20aa915e5f1f02178e92caa423b3`|
| natural_renderer14/gpu.json |`841f47750632d99f82a83f94d3e3ee554b43763efb3b35601148fc5e7945cceb`|
| renderer14_gate.json |`b058380b7e5d297a33948d1fc67058b2b0aae1b25855b4f46b18b8ef0f2f9436`|
| source_after_renderer14.json |`aecf35365db5221b1127cc678ba1d20a856d20aa915e5f1f02178e92caa423b3`|
| full14_gate.json |`9e600bac051af94a096e5acabc32e170922400a9f28e0d984d428c40d1ddb2c7`|
| full14.log |`dd2b0b399b1ea9c8759fb9908c5b4becf97606889ec059f09e04885f0c114db0`|
| source_after_full14.json |`aecf35365db5221b1127cc678ba1d20a856d20aa915e5f1f02178e92caa423b3`|
| natural_full14.json |`1f726a10aba8872c4d3b7fc8dacd25baaa8125cbcab1701a80e3c5afceedd10f`|
| pointer_full14.json |`79e5461e67eff61537c05d7e59126e1544cdc18398786c92be7c81078a9194ee`|
| feedback_full14.json |`d6a06c829064f88032742b9b0d67bc379cadde34b70d0aadbe622352fe2738dd`|

`test_work_intent_03.log` e o reteste05 registram4267 checks; essa unidade pura não depende da Main e não sana os erros das tentativas04. O Full04/55 anterior continua sendo baseline do incremento da grade, não uma regressão já executada desta API3. **Full06 foi interrompido explicitamente após NativeKit28**, com31 linhas de sucesso, para investigar Motion. Não conta como integral passada. O índice registrado depois de encerrar o motor e acrescentar a assertion dirigida mostra diferença somente no teste pointer; não é um índice global antes/depois idêntico. O confronto dirigido antes07/depois08 resolveu o achado no escopo acima.

Full08 foi iniciado com58 suítes mais importação e353 fontes congeladas, mas terminou **falho** na rede, conforme o achado acima. Seu log/índice são preservados como tentativa, não como gate verde. Os focados09 passaram na fonte anterior ao pequeno hardening. **Full10 foi interrompido com52 linhas de sucesso e353 fontes antes/depois idênticas**, para corrigir a divergência Pointer no renderer. Também não é integral passada. Coordenadas de evento passaram nos retestes11/12/13 e a leitura dos três indicadores Pointer13 é favorável no escopo descrito.

Condição declarada pela coordenação para Renderer10: execução iniciada enquanto Full10 headless rodava, em processos independentes, sem editor/import concorrente, saves isolados por PID e saídas distintas. Ambos terminaram/interromperam com353 fontes idênticas, conforme `interrupted10.json`. Dentro do lote gráfico, Natural e Pointer foram sequenciais, três stills por teste. Essa sobreposição não transforma a execução gráfica em prova física de Android/iOS/Web, de latência/ergonomia ou desempenho isolado. Não executei nenhum processo de motor nesta revisão.

### Verificação independente do Full14 concluído

Conferi `full14_gate.json`, o agregado e todos os 59 logs indexados: importação mais 58 suítes únicas. Os hashes dos 59 logs e dos três relatórios de input correspondem integralmente ao gate. Há 58 inicializações do Godot no agregado e 57 linhas `PASS:`; ToolRules usa seu footer próprio, `5267 checks passed`, também conferido. O agregado termina com a mensagem de todas as suítes passadas. O exit0 foi informado no retorno da execução pela coordenação. Nenhum log contém SCRIPT ERROR, ERROR, WARNING ou FAIL. Os 59 arquivos copiados para `full14_suites` têm mtime posterior ao índice inicial e os resultados correspondem aos novos relatórios preservados, não aos arquivos das tentativas anteriores.

`source_before_full14.json` e `source_after_full14.json` têm os mesmos 353 registros e são byte-idênticos. Recalculei os hashes das 353 fontes atuais após o término: zero divergências. O índice do renderer é o mesmo. Main permanece `1f5e8626…`, teste pointer `bdafaba9…`, teste feedback `a8b6140f…` e project.godot local `5bb294f9…`; não houve edição de runtime, teste, asset ou projeto nesta revisão.

| Evidência final de input | Resultado verificado |
| --- | --- |
| `natural_full14.json` |8.935 checks, 3.028 eventos, 388 casos/contatos; 316 primeiros acertos, 72 tangentes vazias e 72 reorientações com acerto; zero falhas.|
| `pointer_full14.json` |400 checks, 313 eventos; hover/clique/toque/GUI, fontes estáveis, zero falhas.|
| `feedback_full14.json` |177 checks, 136 eventos, 561 updates; zero falhas.|
| Teardown dos três relatórios |`released=true`, sem retenção de cena/áudio.|
| NativeMaterial |2.294 checks/9.856 eventos, 24 minérios nos 12 pisos, zero falhas.|
| Campanha roteirizada |18/18, 1.035 ações, sem flags/recursos de progressão injetados.|
| NetContact |792 checks/265 eventos em 30/60/144Hz, zero falhas; expectativa154 preservada.|
| DungeonAccess |34 checks/6.970 eventos, zero falhas; não é descoberta humana.|

Verifiquei os 64 links relativos do README deste incremento e do contrato25, sem destinos ausentes. Também resolvi os links dos cartões BL-007.04/06/07 e BL-011.05 no backlog, sem ausências. A pesquisa de seleção em `e1_tile_reference_20261021/local_mechanics.md` continua delimitada à leitura estática autorizada; `e1_stardew_mining_motion_20261021/reference_motion.md` separa os cinco registros/475ms nominais encontrados dos dados atuais de Lunavale. Não se executou a referência nem se incorporaram extrações em assets/código neste incremento. Essa pesquisa habilita planejar o piloto E próprio; não aprova corpo, timing novo ou alteração silenciosa da ação atual0,42s.

**Aceite funcional final dos três cartões.** A condição que faltava foi cumprida pelo Full14 e pelos índices posteriores idênticos. A coordenação pode atualizar os estados de BL-007.04/06/07 e tornar BL-011.05 pronta conforme suas dependências. E1 permanece aberta. Contorno N/feedback artístico, pegadas, atuação/ciclo, cenário, distribuição grande2×2, descoberta humana e aparelhos continuam nos cartões próprios. Falhas e interrupções anteriores permanecem preservadas, sem lhes atribuir o resultado final.

