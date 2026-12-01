# QA por leitura — harness do piloto leste

21/10/2026. Revisão independente do código, sem execução de Godot, geração ou alteração de runtime/testes/catálogos. O autor comunicou freeze dos quatro arquivos abaixo. **Não encontrei defeito concreto bloqueador neste recorte por leitura.** Isso não confirma execução, arte ou fluidez; o teste de fluxo real ainda estava em autoria nesta primeira passagem.

| Arquivo examinado | SHA256 do freeze |
| --- | --- |
| `scripts/main.gd` | `b6af8ea19124fd5112bb0d6b27baa90099de0ad3a3b078edaccbc24673773dec` |
| `scripts/review/mining_east_pilot.gd` | `d746084ca184c410abfafdda78e004fa831529b17ecb1817f92897707d961e3d` |
| `tests/mining_east_pilot_fixture.gd` | `a6ed28ec94e463b3fc2206089737f45d55a9bc801d822bea5191559b1d2bb0ac` |
| `tests/test_mining_east_pilot.gd` | `103440117103d26e3ec28619c381176a44c2b0a55dc368b6591287b7bcac7fc3` |

Também li os contratos consumidores `ActionDefinitions`, `WorkIntent`, `SemanticMotion.decode_sample` e `SemanticRenderer.prepare`, além do plano de integração. Comparei o diff de Main com a base Git; não modifiquei esses arquivos.

## Constatações verificáveis no código

- **Isolamento normal:** o perfil nasce vazio e a captura nasce nula. `begin_tool_action` só cria piloto para `kind=work`, família picareta e leste, com perfil de revisão explícito. Sem captura, os três wrappers de tempo delegam a `ActionDefinitions`; a definição publicada continua420/210ms. Não há escrita de manifesto, alteração estática de relógio ou persistência de perfil no diff examinado.
- **Falhas sem arte substituta:** validação rejeita perfil incompleto/inválido antes de configurar. Uma nova configuração inválida não substitui um perfil previamente válido. Falha ao capturar um perfil selecionado ou conflito com o antigo stroke faz o início retornar `false` com motivo, sem executar o golpe legado. Quando uma captura ativa não resolve visualmente, `draw_character` exibe erro e retorna, sem recuperar outro rig. A ausência de qualquer perfil aceito continua sendo a sessão normal; isso não equivale a aceitar um perfil inválido.
- **Captura e snapshots:** clip, intenção, views e hashes são copiados; snapshot devolve cópias profundas. As referências de textura são retidas na captura, em vez de consultar de novo o cache substituível do resolver durante o gesto. O código não promete proteger um `Texture2D` de mutação explícita no próprio objeto por terceiros.
- **Relógio475/140:** o timer da ferramenta e `attack_timer` começam em475ms no piloto. A fase visual usa tempo bruto/475, sem `Actions.body_phase`; os inícios0/100/140/180/400ms são reconstituídos apenas para remover ruído de serialização JSON. O evento verifica o limiar140ms sobre o timer, antes da limpeza no término. Um delta que ultrapasse475ms ainda passa pelo evento antes de limpar a ação; o token já consumido impede um segundo efeito.
- **Contato API3:** o piloto não preenche `pending.stroke`. `resolve_tool_contact` consome `pending_tool_action` antes de callbacks, revalida região/origem/família/slot e procura o ocupante atual da célula capturada por `mining_preview(contact.intent)`. LOS e transação existente continuam nesse caminho. A ponta desenhada, o campo `contact_native` e `Renderer.contact_error` não autorizam dano; terreno vazio termina sem redirecionar o golpe.
- **Cancelamento e pausa:** `_process` congela timers sob modal; `cancel_tool_action` zera a captura e é chamado por título/mapa. A captura ativa conserva intenção e tier, mesmo que o perfil para ações futuras seja limpo. Os testes de fluxo precisam verificar esses caminhos pelo Main real, pois esta leitura não simula entrada ou callbacks.
- **Validação de fontes/compositor:** o helper valida64×64, pivô32/60, registro0/0, densidade56, cinco chaves, hashes dos caminhos exatos, bounds das texturas e views da picareta curta40×56. Cada chave passa por `Renderer.prepare` no contexto capturado. A tolerância de pega permanece2px; isso valida geometria, sem localizar palmas ocultas ou aprovar anatomia.

## Limite concreto da prova lógica

`tests/test_mining_east_pilot.gd::_clock` calcula cruzamentos de140ms em um laço próprio; não chama `Main._process` ou `resolve_tool_contact`. Seu resultado só prova funções de chave/fase e a aritmética desse laço. A fixture usa o mesmo idle repetido cinco vezes, com sockets sintéticos. Nenhum desses acertos prova esforço, mineração, mãos reais, contato do Main, input, fluidez ou aceite das fontes retornadas pelo job.

O teste separado `tests/test_mining_east_pilot_flow.gd` deve cobrir o fluxo de Main com InputEvent normal, taxas30/60/144, delta que cruza evento e término, vazio/pedra, token único, pausa/cancelamento e imutabilidade de ação ativa. Não há recomendação de publicar o piloto ou encerrar BL-011.05/E1 com esta revisão por leitura.

## Segunda passagem — fluxo Main congelado

Li o `tests/test_mining_east_pilot_flow.gd` completo no primeiro freeze `130456962f65c44cf9e552b87fad03e292d04c8d92d96e3390457052d7ca1d26`, junto ao driver de InputEvents e ao teardown. A coordenação detectou em execução um erro de inferência na variável `expected` da aproximação; o autor informou e aplicou somente o tipo explícito `Vector2`/conversão de `driver.dt`. Reconferi esse trecho no novo freeze **`3bf49f758a9632a04e733db71adb62613eabf34765a822b39e975c2431f4d94d`**. Eu não executei o teste e não uso esta leitura como confirmação de parsing ou sucesso do motor.

O fluxo acrescenta prova adequada ao que o laço lógico não cobre: constrói Main real, abre história por teclado, isola saves porPID e injeta apenas InputEvents de uso/movimento/menus. Cada arena declara seu spawn inicial; depois caminha leste até o primeiro bloqueio físico, sem calcular origem pela ponta ou preview. Os12 casos usam vazio/pedra×30/60/144×frações0,25/0,75, e há um caso com delta0,5. Os asserts consultam os timers de Main, o token pendente, HP/energia, a pose capturada de Main, a chave por tempo bruto e o retorno ao idle. Sem captura ativa, o primeiro assert falha; o teste não declara sucesso pulando silenciosamente a prova do piloto.

A passagem adicional também exercita pausa/resume pelo Escape, recusa de reconfiguração ocupada, limpeza do perfil para a próxima ação, troca explícita de tier/slot mantendo a ação ativa, volta posterior ao relógio420/210 e cancelamento de contexto por `set_region`. Mantém a consulta API3 e a transação atuais; os asserts de recuperação não confundem HP parcial com futura recompensa no chão. Não identifiquei outro defeito concreto por leitura nesses caminhos.

Permanecem limites de cobertura: não há vídeo/renderer contínuo, julgamento de palmas reais ou arte, título/morte, spam de uso, todos os tiers/direções, troca/remoção do ocupante em preparação, insuficiência de energia/capacidade nem casos novos de LOS neste arquivo. Alguns contratos gerais podem ser sustentados por evidências API3 anteriores, sem apresentá-las como execução do relógio475/140. `--capture` é recusado de modo explícito; o perfil real opcional só muda fontes e não aprova o resultado. Resultados e stderr dos runs da coordenação precisam ser lidos à parte antes de declarar esse fluxo validado.

## Resultado flow02 conferido

Li [flow02/report.json](flow02/report.json), SHA256 `155d7a73ccb4c4e61e7af5960241cf73c91bb2890efd6977263096894e8a13ea`: **2839 checks,13 casos,0 falhas**,104 InputEvents e997 passos de simulação. O perfil é `BL01105_synthetic_clock_geometry_only`, sem perfil real fornecido. Todos os14 hashes before/after coincidem; Main/helper/flow atuais também correspondem ao freeze informado. Teardown registra liberação, zero retidos e353ms após exclusão.

Nos12 casos de passo regular, `semantic_action_pose` seleciona as cinco chaves0–4; cada caso registra um cruzamento de contato. Pedra termina HP2/energia96, vazio HP3/energia100. A conclusão observada em passos é500ms a30Hz,483,33ms a60Hz e479,17ms a144Hz: a janela nominal é475ms e a observação se quantiza pela atualização, sem alegar precisão nominal de vídeo. O delta0,5 termina corretamente com um contato e sem chaves exibidas registradas (`displayed_frames=[]`); isso prova atravessar o evento mesmo sem observar as poses intermediárias, sem inventar renderização delas.

O relatório sustenta o fluxo lógico/input do perfil sintético nos casos declarados, incluindo os guardas adicionais do script. Não sustenta o piloto artístico ou ciclo real. A pasta `flow02` contém somente esse JSON; stdout/stderr persistidos não estavam disponíveis nesta leitura, por isso não certifico ausência de avisos/erros fora dos asserts a partir desse arquivo. A coordenação foi informada dessa limitação e pode anexar o log de execução separadamente.

Posteriormente, a coordenação forneceu `test-results/mining-east-pilot-20261021/flow02.log`, SHA256 `033b10d6bf1b71206e2e9629a9c218ac962db1e54ffe0dca12ce52299b13df78`. Li o arquivo: cabeçalhoGodot4.7.2 e `PASS: 2839 east-pilot Main checks; 13 cases; 0 failures; artistic approval excluded`; não há avisos/erros nesse log persistido. Isso resolve a disponibilidade do log desta execução, sem ampliar o escopo da prova sintética.

## Consumo do perfil real — flow_real01

Li também [flow_real01/report.json](flow_real01/report.json) e o log persistido `test-results/mining-east-pilot-20261021/flow_real01.log`, produzidos pela coordenação sem execução por este QA. O run usa `res://assets/art/action_v6/mining_east_pilot01/profile.json`, piloto `BL01105_E_reference_pilot01_raw02_rig01`:2839 checks/13 casos/0 falhas, hashes estáveis e teardown liberado. O log tem cabeçalhoGodot4.7.2 e PASS, sem avisos/erros no arquivo.

Os12 casos regulares registram chaves0–4, um contato e HP/energia esperados; delta0,5 tem um contato e nenhuma chave intermediária registrada. Assim, o relógio e o despacho por célula também foram exercitados consumindo fontes reais, sem depender da fixture de idle repetido. Isso sustenta esse fluxo nos cenários declarados, não a qualidade visual: o arquivo não captura renderer/PNG contínuo nem comprova pegas/anatomia por selecionar uma chave. O gate estático das fontes reais está em [qa_static02_composite.md](qa_static02_composite.md); ciclo e contexto no Main ainda exigem evidência própria.
