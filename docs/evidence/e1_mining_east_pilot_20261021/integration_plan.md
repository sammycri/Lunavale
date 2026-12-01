# Piloto leste: contrato de integração e prova

21/10/2026. BL-011.05, proposta após leitura do código; **não é implementação, execução ou aceite**. A fonte normal continua com475ms apenas como meta do piloto e420ms/contato210ms como ação publicada. A [pesquisa primária](../e1_stardew_mining_motion_20261021/reference_motion.md) fornece a ordem e os tempos nominais; sprites, código, escala e célula são próprios de Lunavale. Estado/prioridade permanecem no [backlog único](../../21_backlog_producao.md).

## Restrição encontrada no consumidor atual

`Main.begin_tool_action`, `_process` e `motion_snapshot` consultam `ActionDefinitions.duration/contact_time`. O início também copia a duração para `attack_timer`, que participa do bloqueio de outra ação. `Actions.body_phase` reescala o tempo para colocar qualquer contato em fase0,5. Instalar cinco frames no manifesto, sozinho, conserva o contato210ms e deforma os intervalos.

O hook histórico `mining_stroke_review_profile` exige duração idêntica à definição e resolve o efeito pela varredura/face física. `MiningVisual` captura fontes vinculadas a essa trajetória. **Não utilizar esse caminho para o piloto:** a regra atual de efeito é a célula API3, inclusive no vazio, com revalidação única em `resolve_tool_contact`.

O compositor já serve ao piloto: `SemanticMotion.decode_sample` aceita inícios explícitos de frames, `decode_equipment` mantém equipamento separado e `SemanticRenderer` compõe camadas/pega/depth. Um clip com `rigid_trajectory=""` não precisa ser ligado ao antigo `MiningPose`.

## Dados do piloto e relógio capturado

| Chave | Início, ms | Duração, ms | Intervalo |
| --- | --- | --- | --- |
|1 carga |0|100|[0,100)|
|2 avanço |100|40|[100,140)|
|3 contato |140|40|[140,180)|
|4 assentamento |180|220|[180,400)|
|5 recuperação |400|75|[400,475]|

O efeito único ocorre no início da terceira chave,140ms. O callback não depende de a imagem da terceira chave ter sido exibida por uma atualização; delta grande pode cruzar o instante e ainda consumir a intenção uma vez. Aos475ms termina a ação e retorna o idle normal. Não repetir a quinta chave por wrap.

Perfil de revisão proposto: `schema_version`, `pilot_id`, `actor="hero"`, `family="pickaxe"`, `direction="right"`, `duration_seconds=0.475`, `contact_seconds=0.14`, cinco registros com início/duração e um clip semântico/tool views. Metadados de autoria incluem caminhos e hashes de cada PNG. Dados são copiados por valor no início, junto à `WorkIntent` já capturada; não ler um arquivo/perfil mutável no meio da ação.

A seleção de chave usa tempo bruto dividido por475ms, com inícios0;100/475;140/475;180/475;400/475. `contact_phase=140/475` e `contact_frame=2` são descritivos do clip. Não passar o tempo pelo `Actions.body_phase`. Começar com holds discretos: interpolar somente a ferramenta entre chaves sem redesenhar mãos pode soltá-la das palmas. A revisão contínua decide se faltam desenhos intermediários; não criar tweens que escondam erros anatômicos.

## Mudança mínima proposta na cena

1. Acrescentar ponto opt-in de revisão, nulo/vazio por padrão, sem alteração de `ActionDefinitions.DEFINITIONS` nem do manifesto normal. A configuração deve validar o perfil inteiro antes de habilitar a vistaE.
2. No começo de uma picaretaE de revisão, capturar seu clip, views/tier, duração e evento junto à intenção. As demais ações/vistas e a sessão normal continuam retornando os valores atuais. A ausência do perfil é o caminho normal; perfil explicitamente selecionado e inválido falha com motivo, sem recuperar arte legada silenciosamente.
3. Encapsular as consultas do relógio da ferramenta ativa em métodos/estado capturado. Usá-los no início, `previous_tool_elapsed`, avanço/contato, `motion_snapshot` e preview do gesto ativo. O bloqueio de `attack_timer` deve durar475ms no piloto, para não liberar movimento/outra ação antes da recuperação. Cancelamento limpa também a captura do piloto.
4. O contato ainda chama `resolve_tool_contact` sobre o mesmo token pendente, que o consome antes de callbacks. Não preencher `pending.stroke`. Preservar `mining_preview(intent)` e consulta pelo ocupante atual da célula; tool tip, sprite ou callback da animação não autorizam dano.
5. Priorizar a amostra capturada do piloto em `semantic_action_pose` e reconhecer a seleção explícita em `draw_character`, conservando o compositor e a partição de mundo existentes. Não modificar o alvo para ajustar pose, não virar/reposicionar o herói e não mudar colisão/alcance.
6. Configurar esse perfil somente num consumidor de revisão do Main real/slot isolado. A primeira prova pode ser cenário de teste; um launcher de revisão será consumidor posterior, após aceite das cinco estáticas. Não promover dados pendentes ao catálogo normal.

Nomes dos hooks podem ser escolhidos na implementação, mas a autoridade deve ser uma única captura por ação. Evitar modificar dicionário estático global, duplicar `_process` inteiro numa subclasse ou substituir temporariamente `ActionDefinitions` no disco: esses caminhos ocultam qual relógio o jogo usa e arriscam a baseline.

## Contrato de arte e compositor

Canvas64×64, pivô(32,60), registro(0,0), `scale_height=56`, apresentação47/56, salvo decisão artística comprovada em gate próprio. Corpo sem picareta pintada; palmas reais devem existir nos pixels e corresponder aos sockets de cada chave. A picaretaE curta é uma view40×56 com P(14,32),S(14,24),aresta(24,9); conservar bytes/escala/âncoras da fonte aprovada e dataset coerente no clip e no equipamento. Origem/rotação/depth da ferramenta pertencem à pose, não ao minério.

O campo `contact_native` continua exigido pelo compositor como convenção de apresentação canônica Q25. Ele não precisa se transformar em um segundo teste de alcance; `prepare` calcula `contact_error` sem usá-lo para autorizar efeito. O evento permanece por célula inteira. O compositor mede pegas contra retângulos realmente arredondados, com a tolerância atual2px; não relaxá-la para aceitar uma chave.

Partições de ferramenta/shaft e mãos frontais devem preservar cada pixel uma vez e manter uma transformação rígida. Manter profundidades inequívocas e revisar também diante/atrás do minério, inclusive quando não houver partição de mundo. Um socket matemático ou um desenho estáticoG0 não prova anatomia/peso ou um ciclo.

## Prova proposta, depois das cinco estáticas aceitas

- Teste de dados/tempo: limites exatos100/140/180/400/475ms, intervalo semiaberto, fim sem wrap, NaN/Inf/perfil inválido, fontes faltantes, captures independentes de edição/reload posterior e `duration/contact` normais420/210 quando não habilitado.
- Main real, InputEvent normal, saves porPID: início vazio, depois caminhada leste desde um spawn declarado até o primeiro passo limitado pelo footprint de uma pedra1×1. Nunca calcular origem que favoreça o golpe. Amostrar30/60/144 atualizações e um delta0,5.
- Antes140ms: HP3/energia100. Ao cruzar140ms: HP2/energia96 exatamente uma vez. A recuperação até475ms não repete dano/custo/itens. No vazio: gesto completo com zero efeito/custo. O callback deve preservar a célula capturada mesmo se o ocupante mudar/remover.
- Guardas relevantes: pausa congela o tempo; cancelamento/mapa/título limpa captura; input de direção/slot/tier não troca corpo ou ferramenta ativa; repetição de Espaço não reinicia; energia/capacidade recusadas mantêm transação. Reusar provas API3 existentes para os casos gerais, sem apresentar sua antiga janela210ms como prova deste relógio.
- Compositor: cinco fontes e ferramenta curta literais, mãos/corpo coerentes em1×, idle→carga→contato→sustentação→recuperação→idle, vazio e pedra. Registrar o contato lógico em timeline e o quadro exibido separadamente; não confundir atualização30Hz com a duração nominal exata de um vídeo.
- Captura curta contínua no renderer, incluindo pelo menos dois ciclos e sua emenda ao idle, mais amostras das três taxas. Stills são apoio, não aceite de fluidez. Registrar código/assets antes/depois, taxas de simulação, eventos, erros de pega e limitações. Nenhuma exportação.

O gate do piloto libera expansão de autoria para as outras vistas; não encerra BL-011.05, que exige oito vistas/revisão/publicação atômica, nem BL-011.02/E1. O contorno de tile que passa sobre o corpo ao norte já pertence a BL-011.04 e não muda esta autorização de efeito.

## Fontes lidas

`scripts/main.gd`: `motion_snapshot`, `_process`, `begin_tool_action`, `cancel_tool_action`, `resolve_tool_contact`, `semantic_action_pose`, `semantic_mining_layers` e `draw_character`; `scripts/action_definitions.gd`; `scripts/semantic_motion.gd`; `scripts/semantic_renderer.gd`; `scripts/mining_visual.gd`; fixtures de revisão; teste natural e driver real. A ferramenta curta/proveniência e o holdG0 foram lidos para conferir interface, sem aprovar reaproveitamento do corpo.

## Implementação opt-in e freeze inicial

O plano foi implementado em `scripts/main.gd` e no helper novo `scripts/review/mining_east_pilot.gd`. Os hooks públicos são `configure_mining_east_pilot(profile)`, `clear_mining_east_pilot_review()`, `mining_east_pilot_review_snapshot()` e `tool_timeline_duration/contact/elapsed()`. A captura ativa chama `resolve` e retém as texturas/fontes pelo gesto. O caminho normal continua420/210ms; não há publicação no manifesto, retime global ou preenchimento de `pending.stroke`.

O teste lógico novo `tests/test_mining_east_pilot.gd` usa `tests/mining_east_pilot_fixture.gd`: o raster idle repetido cinco vezes é apenas fixture de relógio/esquema/transformação numérica e não representa animação ou palmas aprovadas. A coordenação executou import01 e lógica01 em Godot4.7.2 e comunicou PASS291/0. Este agente não executou motor/import.

`tests/test_mining_east_pilot_flow.gd` é consumidor focado do Main real, por input normal e save isolado. Por padrão usa a mesma fixture lógica; `--pilot-profile=res://assets/art/action_v6/mining_east_pilot01/profile.json` seleciona um perfil real sem alterar catálogos. O arquivo do perfil ainda deve ser produzido e aprovado no gate de arte. A flag `--capture` é recusada neste harness: captura contínua e aceite de palmas/peso pertencem ao consumidor visual separado da coordenação.

A primeira execução `flow01` parou antes de iniciar os casos: o parser não podia inferir o tipo de `expected` na linha106 a partir de `driver.dt` dinâmico. O log foi preservado em `test-results/mining-east-pilot-20261021/flow01.log`. A correção foi declarar `expected: Vector2` e converter `driver.dt` explicitamente para `float`, sem mudar gameplay ou tolerâncias. A coordenação executou `flow02` no código corrigido e comunicou **PASS2839 verificações/13 casos/0 falhas**, com o raster sintético e sem captura. Isso valida somente o caminho lógico/input descrito; não certifica fontes novas, palmas reais, peso, desenho ou fluidez.

O harness cobre vazio e primeiro contato físico leste em30/60/144Hz, frações iniciais.25/.75, delta.5, relógio bruto/cinco chaves via renderer, evento140ms único, recuperação475ms→idle, pausa, snapshot de tier/slot/fontes, retorno ao relógio normal e cancelamento de região. Não escreve posição/facing após o spawn inicial declarado, não calcula origem de golpe e não usa preview para parar a caminhada. O cancelamento de região é uma chamada explícita de contexto e não é apresentado como prova de viagem. O teste de abertura do mapa sozinho é pausa do modal, não cancelamento do gesto.

Comandos focados para a coordenação, depois do freeze/import:

```powershell
& $godot --headless --path . --script tests/test_mining_east_pilot.gd -- --evidence-root=res://test-results/mining_east_pilot_logic
& $godot --headless --path . --script tests/test_mining_east_pilot_flow.gd -- --evidence-root=res://test-results/mining_east_pilot_flow
# Depois do gate estático e da autoria do perfil real:
& $godot --headless --path . --script tests/test_mining_east_pilot_flow.gd -- --pilot-profile=res://assets/art/action_v6/mining_east_pilot01/profile.json --evidence-root=res://test-results/mining_east_pilot_flow_real
```

`$godot` representa o executável já configurado pela coordenação. Os testes novos não foram adicionados ao runner normal e nenhum catálogo, ActionDefinitions ou pixel de produção foi alterado por esta integração. O `project.godot` do usuário permanece com SHA256 `5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06`. Após o reparo do parser, o flow congelado tem SHA256 `3bf49f758a9632a04e733db71adb62613eabf34765a822b39e975c2431f4d94d`; Main `b6af8ea19124fd5112bb0d6b27baa90099de0ad3a3b078edaccbc24673773dec`; helper `d746084ca184c410abfafdda78e004fa831529b17ecb1817f92897707d961e3d`. A lease exclusiva de Main foi devolvida à coordenação depois de `flow02`. Aprovação de fluidez continua pendente de cinco fontes reais, gate estático e captura contínua.

## Consumidores visuais preparados sem execução

A coordenação informou que `raw01` foi reprovado antes da integração por ferramenta pintada no corpo e carga fraca. Nenhum frame desse lote foi instalado ou executado por esta frente. Enquanto design/QA preparam a retake, foram escritos somente consumidores genéricos em arquivos novos:

- `tests/mining_east_review_source.gd`: exige JSON existente/explicitamente selecionado, recusa nome/escopo/dataset sintético, raster idle e cinco chaves com o mesmo corpo/hash. Exige cinco fontes de corpo distintas. Essa higiene não aprova anatomia, desenho ou fluidez; o Main ainda valida todos os dados/fontes pelo helper original.
- `tests/capture_mining_east_pilot.gd`: estende o flow validado e reusa `_arena`, inclusive caminhada até o primeiro toque físico observada só pelo movimento. Captura seis casos: vazio e minério em30/60/144Hz, frações iniciais.25/.47/.75, dois ciclos completos em cada caso. Há idle0.2s antes/depois e0.1s entre ciclos; o intervalo curto mantém inequívoco o custo em relação à regeneração normal de energia. Cada PNG é o viewport real960×540 do Main; não há colagem ou translação do herói para favorecer o golpe.
- `tests/playtest_mining_east_pilot.gd`: consumidor interativo, slot porPID separado, mesma arena/primeira aproximação por input e depois processamento normal do Main sob controle humano. Ao fechar a janela limpa o slot e registra fontes/gestos iniciados. Contagem não certifica conclusão ou qualidade.
- `tools/review-mining-east.ps1`: launcher independente, `-PilotProfile res://.../profile.json` obrigatório e `-Capture` opcional. Não muda `tools/play.ps1`, runner, Main, helper, ActionDefinitions ou catálogo normal. O parser do PowerShell não encontrou erros; nenhum motor foi executado por este agente.

O capturador grava `timeline.json` com PNG por quadro, taxa de simulação, instante monotônico de captura, estado/fase bruta/chave exibida, posição real/ponto de câmera, fontes de corpo/ferramenta, erros numéricos de pega, HP/energia/token e contato nominal140ms versus atualização observada. Os intervalos100/40/40/220/75ms e duração475ms permanecem declarados separadamente da amostragem. O endpoint é capturado uma vez pelo idle seguinte, sem duplicar um timestamp e esticar uma sequência de PNGs montada na taxa do caso. Escrita de PNG pode reduzir a velocidade real de execução; a sequência deve ser vista na taxa de simulação registrada, e não pelo intervalo de gravação no disco. Aceite artístico exige inspeção contínua humana e de palmas reais.

Comandos disponíveis somente depois do gate estático real e da criação de `profile.json`:

```powershell
./tools/review-mining-east.ps1 -GodotPath $godot -PilotProfile res://assets/art/action_v6/mining_east_pilot01/profile.json
./tools/review-mining-east.ps1 -GodotPath $godot -PilotProfile res://assets/art/action_v6/mining_east_pilot01/profile.json -Capture -EvidenceRoot res://test-results/mining_east_pilot_capture
```

Freeze inicial dos consumidores, ainda sem motor/captura: source guard `46a7725f0e9934a24cab8d0de04875d98caff103412329a6a0936e4405c97770`; captura `3b6d6ef70757192da152900a579db1195c22db0470aa8acbec83d7ab1697ecdc`; interativo `e90d81c9e05ae33848627b55bed82586416f291178ec25bf374669ec65af8a3b`; launcher `36bc60d5df17ab54e7de6acb565ca4798c671b17ba29f9d3885012de8b9aaae5`. Gates lógicos já aprovados continuam independentes desta futura prova com arte real.

A coordenação executou check-only dos consumidores de captura e interativo sem erros; QA encerrou leitura dos quatro arquivos sem bloqueador concreto. Esses resultados não executaram as artes reprovadas. Por solicitação posterior da coordenação, somente o interativo recebeu faixa persistente: “Revisão da mineração • leste → • progresso separado”, controles na própria tela, indicação de que as outras direções usam o gesto atual e título da janela de revisão. Caminhos, hashes e IDs internos ficam no console/relatório, não no texto ao jogador. A arena declarada em Pedra Clara foi mantida para testar este piloto; não houve ampliação para uma dungeon inteira. Novo freeze interativo `da74f316e60e6a4f73acb6fc34c9066d92dbd6c20ee8710fbf68528cf323ec1c`; captura permanece inalterada.

Também foram preparados `tests/mining_east_static_gallery.gd` e `tests/render_mining_east_static.gd`, em arquivos separados. A galeria usa o SemanticRenderer de produção, com as mesmas cinco fontes e ferramenta rígida separada. A primeira linha usa altura de referência56px/fonte64×64 sem redimensionar; a segunda usa altura47px/redução47/56. O fundo1100×600 tem margem para ferramenta alta; os pés de apresentação são fixos por coluna/linha e o report inclui bounds/erros de pega e hashes. A galeria recusa fixture sintética e perfil ausente, não toca o Main nem o save pessoal e não demonstra gameplay ou fluidez. Nenhuma arte/motor foi executada por esta frente. Freeze: galeria `c249aa5455457e51083427c590e737feff9a36a37ae53386969f8ec0076f6ea0`; driver `4d9531dbf42a1cd1e0954d0f0e9df0fa3dd20017ffc30276fb20a3c72d0a1f96`.

```powershell
# Somente após o gate das fontes reais e criação do perfil:
& $godot --path . --script tests/render_mining_east_static.gd -- --pilot-profile=res://assets/art/action_v6/mining_east_pilot01/profile.json --evidence-root=res://test-results/mining_east_pilot_static
```

## Cobertura explícita de profundidade na captura

QA identificou que o plano inicial de seis casos ainda não demonstrava os dois contextos reais de ordenação. A inspeção do catálogo normal confirmou `stone_01.json`, que referencia `stone_authored_03.png` e define `sort_offset_native=[0,-2]`. `ResourceGeometry.sort_position(resource)` usa esse deslocamento vezes47/56. Na pedra da arena, `pos.y=688`, portanto `target_sort_y=686.3214286`. Os offsets iniciais positivos.25/.47/.75 deixam `hero.y=688+offset`, todos com `target_sort_y<=hero.y`. O offset.98 também não cruzaria essa linha; a hipótese inicial de usá-lo para completar a prova foi descartada antes de executar arte.

Por autorização da coordenação, a captura passou a **nove casos/18 gestos e tokens**: mantém vazio e pedra em30/60/144Hz com offsets positivos originais e acrescenta, em cada taxa, uma pedra com offset inicial literal `[-4,-4]` pixels somado ao centro do spawn declarado. Mantém as mesmas células de origem/minério e a mesma caminhada real até o primeiro toque; não há deslocamento do herói depois da aproximação, cálculo de origem que favoreça o golpe ou edição de geometria/arte. O offset literal deixa `hero.y=684`, do outro lado da linha de ordenação, mas a cobertura só é aceita se medida no runtime.

O capturador agora chama o branch real `main.semantic_mining_layers(snapshot)` em cada quadro. Registra `world_partition_split`, presença e contagens das listas reais, `target_sort_y`, relação com os pés, retângulos de destino dos corpos do compositor, `canvas_transform` e pés projetados na tela. Conta `split`/`nosplit` somente durante gestos de minério e falha se faltar um dos dois. Também exige as duas relações reais `target_y>hero.y`/`target_y<=hero.y`, impedindo que uma pose com ferramenta inteiramente atrás do corpo finja cobrir sozinha o outro lado da pedra. Nenhuma cobertura é inferida pelo nome do caso. O código/manifesto/metadados/PNG da pedra entram no índice de hashes junto às fontes do piloto.

Os novos registros usam `initial_offset_pixels:[x,y]`. Os nomes antigos “fraction”/“fração” do flow histórico significavam componentes fracionárias **de um pixel** (.25/.47/.75) somadas ao centro do spawn, nunca frações de um tile32px. Essa nomenclatura não altera resultados ou execução histórica de `flow02`, que permanece congelado com seu hash e PASS2839/13/0.

Freeze atualizado somente do capturador: `47b212460e004275bed768464f324f4c9e7b7da0228f5ab6edea917d8d6487a1`. Main, helper, fontes, flow02 e `project.godot` permanecem intactos. Este ajuste é código/documentação ainda sem motor ou artes executadas por esta frente.

## Regiões de atlas e mão secundária opcional

Após a liberação do designer para montagem, a coordenação informou dois patches exatos sobre o sheet320×64: atlas de corpo e atlas de mãos frontais, cinco regiões `[index*64,0,64,64]`. A higiene inicial que exigia cinco caminhos/hashes de arquivos distintos recusaria essa forma legítima de fonte. Somente `tests/mining_east_review_source.gd` foi corrigido: identifica cada corpo por `path+rect`, exige cinco regiões distintas e calcula SHA256 sobre os16384bytesRGBA8 de cada recorte64×64, exigindo cinco hashes de pixels distintos. Uma única imagem320×64 é aceita; repetir os mesmos pixels em regiões diferentes continua recusado.

Antes de ler uma região, valida array4, tipos numéricos inteiros/finitos/não negativos, canvas64×64, faixa segura de inteiros e bounds reais do PNG. O decode do arquivo é cacheado por caminho, convertido para RGBA8 e só então recortado/hasheado. `body_regions` no resultado expõe caminho, retângulo e hash de pixels para diagnóstico. Isso não substitui as validações completas de shape/fontes/índice/SHAglobal pelo Main, nem relaxa as recusas de fixture sintética e idle. Este agente não executou motor ou artes para fazer a alteração.

Os reportes de captura e galeria receberam `secondary_hand_active` da amostra real. O erro secundário bruto é preservado como diagnóstico, mas não é uma restrição de pega quando essa flag é falsa; E4 usa uma mão. O renderer de produção já respeita essa condição e não foi alterado.

Freeze: loader `76c1b33a2ec26cdc6868da7546b108d13c351dd8421967c5acc1bca6fbc69756`; captura `fabaf341b26919cdac973fb9f3957bc8a18d74f6a2361504d412ff714054cd01`; galeria `893541bd6b72769978418f91cf9f25aab232bc3252247f20c4504402abebe411`. Main/helper/flow02/PNG/fontes e configuração do usuário continuam intactos por esta frente; os hashes anteriores dos consumidores são registros históricos de seus freezes.

## Reparo de fronteiras nominais antes do gate final

QA encontrou um defeito real na captura01: em30/60Hz, a amostra nominal100ms ainda podia exibirK0 e a de400ms aindaK3. `duration−timer` acumulava erro de subtração de poucos ulps abaixo da fronteira. A asserção anterior comparava o resultado com `Pilot.key_for_elapsed` sobre esse mesmo tempo e por isso não detectava o atraso de um quadro. A captura01 e sua timeline foram preservadas em `test-results/mining-east-pilot-20261021/capture01/`; não representam aceite final dessa fronteira. A coordenação interrompeu intencionalmente o Full01 próprio, preservou o log parcial e liberou o motor antes das edições seguintes.

O helper recebeu `snap_elapsed`: aproxima somente valores a uma distância **menor ou igual a1ns** das fronteiras literais0/100/140/180/400/475ms. Fase e índice de chave usam o mesmo tempo normalizado. Amostras comuns um microssegundo antes, como99.999ms/139.999ms, não são antecipadas; também se testa que2ns fora da fronteira não são alterados. Não muda pose, registro, origem, escala, duração nominal, alcance ou fontes.

No Main, a normalização é restrita ao piloto explicitamente ativo. Seu contato usa o tempo normalizado para cruzar140ms; ao alcançar475ms normalizado elimina apenas a sobra mínima do timer. O bloqueio de ataque só é zerado se for resíduo menor ou igual a1ns; qualquer valor maior é preservado. As ações sem piloto mantêm `Actions.body_phase`, relógio420/210 e a comparação de contato anterior. Nenhum retime global foi introduzido.

O novo `tests/test_mining_east_pilot_boundaries.gd` reusa as arenas/inputs do flow e obtém expectativas de tempos independentes: índice inteiro de atualização dividido por30/60/144, além de checkpoints literais um microssegundo antes/exatos100/140/180/400/475ms. Vazio e pedra naturalmente aproximada verificam chave exibida do Main, fase, evento140/HP/custo únicos, fim475→idle, ausência de deslocamento e preservação de um bloqueio maior injetado explicitamente(1.0→0.525). A seleção esperada não chama o seletor de produção nem usa o resultado `duration−timer`. O teste lógico anterior passou a usar índice/rate para seu oracle, evitando reproduzir o erro de acumulação na expectativa.

O capturador agora registra `action_step_index`, `nominal_sample_seconds` e `expected_key_from_independent_time`, compara cada chave com o timestamp independente índice/rate e exige que o token tenha sido consumido apenas ao cruzar140ms nessa mesma expectativa. A captura02 e os gates seguintes devem ser executados pela coordenação no novo freeze. Este agente não executou motor.

Freeze pós-reparo: Main `d889eb5885fc0565da5a14f9b071d803d029194e36321c95fc8049f674ac2364`; helper `796a7b67cb63835ae1be19b205e7230068416814452e9fd1778cc836aaa04ea9`; lógico `d2d54ae3976b3b5be82ef25327b62bdab8d40c0c7b37bdf84ecbbed63f1f4ee4`; novo teste de fronteiras `9752f24a0f7efeae09097dedfa75ee4159b2d4946e78c6692e8cbe78aaa2662d`; captura `c2d0b33d82dbd0a29a977626470f4f16daf8a175b890544f10beb17124311ae8`. O flow histórico permanece `3bf49f758a9632a04e733db71adb62613eabf34765a822b39e975c2431f4d94d`; ActionDefinitions, fontes, catálogos e `project.godot` do usuário não foram alterados.


## Fechamento pela coordenação

A coordenação executou o freeze final: lógica291/0; fronteiras independentes com perfil real1921checks/264amostras/0; Main real2839checks/13casos/0; Capture02 com4907checks/9casos/1032quadros/18eventos/0. A revisão independente encerrou o desvio100/400ms e aceitou o piloto no recorte documentado, sem alegar percepção humana por playback. Full02 passou61suítes+importação sem issues. Veja [evidências finais e instruções](README.md) e [gate integral](full02_gate.json). Este histórico conserva os freezes anteriores e não define um segundo backlog nem publica a família normal.
