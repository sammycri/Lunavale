# Registro semântico — revisão independente e correção do roteamento

21/10/2026. **Favorável ao registro opcional e ao roteamento corrigido no escopo de código/composição.** O observador independente final passou64verificações, sem achados. A primeira execução preserva uma falha real de fallback corrigida pela coordenação. Não é aprovação da anatomia/ciclo N, da família de ferramentas, do jogo inteiro ou de E1; nenhuma GPU ou prova histórica foi reexecutada.

## Registro aplicado uma vez e Q mundial preservado

`SemanticMotion.sample` lê somente o registro nativo do clip e o converte a Vector2, sem alterar pivô, layers, sockets ou ferramenta. Campo ausente vira zero. O renderer usa `registered_feet = feet + registration ×47/56` para corpo e origem rígida da ferramenta; todos os layers corporais compartilham o mesmo retângulo rasterizado. Main passa os pés sem somar registro novamente e termina a rota semântica antes da composição legada. A ordenação mundial continua ligada aos pés físicos.

Na altura47 do herói, a referência nativa é `pivot − registration + (heading×25 − plano) ×56/47`. Quando o renderer a transforma, o registro cancela e o ponto mundial fica `feet + heading×25 − plano`; para mineração, plano12. Não há leitura desse campo por WorkIntent/Stroke para mudar alcance, origem ou alvo. A compensação é de metadata autoral, não ajuste por recurso. Um `contact_native` antigo sem compensação é recusado como `noncanonical_contact`.

O observador percorreu quatro origens, incluindo negativas e fracionárias, com a fixture N real: pivô32,60, registro0,2, canvas64×64, corpo54×54 após rasterização. Conferiu o retângulo esperado de cada layer, origem da ferramenta, Q25 mundial e imutabilidade da intenção/pose. A aresta da N/fase0,45 ficou0,276668..0,448242pixel da ponta dinâmica preservada. Isso é erro de arredondamento de desenho; nenhuma cabeça física foi ampliada.

## Compatibilidade e dados malformados

A fixture E existente foi amostrada com campo ausente e com `[0,0]`: saídas e comandos coincidem exatamente. O renderer também aceita uma amostra antiga sem o campo como zero. Não houve reescrita dos assets E para introduzir registro.

Os15negativos do campo no sampler incluem null, dicionário, bool/string, Vector2/PackedArray no lugar do Array de metadata, comprimentos errados, coordenadas não numéricas, NaN/Inf e valor que transborda Vector2. Todos recusam a amostra. O renderer recusa tipos inválidos/não finitos no campo já amostrado, sem publicar comandos. Um campo extra de frame não substitui o registro do clip; não se introduziu correção por pose/target. Isto revisa o novo campo e suas rotas, não é certificação de todo o schema preexistente do manifest.

## Falha encontrada e reteste separado

`attempt01/` conserva56verificações/1achado e17snapshots. Com clip declarado e flag `approved` sintética apenas em memória, registro `[0,"bad"]` produzia `has_clip=true` e amostra vazia; Main consultava o movimento legado uma vez e desenhava equipamento legado uma vez, sem entrar na rota semântica. O guard dependia da amostra não vazia, fazendo um dado recusado trocar silenciosamente de desenho. Com registro válido, a mesma instrumentação observava só a rota semântica.

A coordenação acrescentou `SemanticMotion.is_selected`, baseado na metadata approved/preview, e usou essa seleção no guard Main, com getters seguros para diagnosticar a amostra vazia. A seleção agora sobrevive à geometria inválida e até aos frames aprovados ausentes. Pending sem preview, direção ausente e rejected preservam a rota de compatibilidade; preview não promove rejected.

`retest02/` usa um observador novo e saída nova:64verificações/zero achados,18fontes exatas antes/depois/snapshots/disco. A instrumentação do roteador sobrepõe `draw_semantic_action` para contar chamadas e **retorna true de propósito**, evitando Canvas. Por isso o resultado correto do clip inválido selecionado é **1chamada semântica/0legadas**, não zero chamadas semânticas. A primeira asserção também pedia zero semânticas; essa parte da expectativa era excessiva e foi corrigida explicitamente no reteste. O defeito original continua provado pelos acessos legados realmente registrados, sem depender daquela contagem extra.

Para separar roteamento de recusa de geometria, o reteste também chama o método **real** `Main.draw_semantic_action` com as amostras vazias: ele retorna false antes de resolver textura ou chegar ao Canvas. Approved inválido, pending+preview e approved sem frames não caem no legado. Os casos absent/rejected/pending sem preview mantêm seu caminho ordinary. As flags sintéticas não foram escritas em manifest, nem aprovam/publicam o corpo N.

## Uso na pose N0,45 e fontes históricas

Li a captura estática existente em `assets/art/action_v5/pickaxe_north/evidence/contact_phase045/`:27fontes exatas antes/depois/snapshots. O body/source idle usa os mesmos pivô32,60/registro0,2 e retângulo raster; a fixture deriva sockets de `pivot − registration + posição_lógica/escala`. As chamadas Main recebem os pés originais. Não existe registro adicional por layer ou deslocamento do ator para encaixar a ferramenta.

O `contact_expected` capturado é `(365,25;313,25)`, o Q25 elevado12; a ponta **dinâmica da fase0,45** é `(365,25;327,4167)`, com aresta desenhada a0,276668pixel. A diferença14,363 de `contact_error` contra o Q25 é explicitamente intencional nesta pose intermediária, não uma medição de erro de registro ou prova de impacto. A composição estática também não mede o primeiro toque real da matriz N, anatomia, World/LOS/input ou ciclo.

Main e SemanticMotion mudaram depois dessas capturas e da primeira reprodução. `audit.json` registra esses dois arquivos atuais diferentes dos snapshots históricos; os bytes anteriores continuam preservados. O reteste64 acompanha as versões corrigidas. As rodadas unitárias160/130/16 foram executadas pela coordenação e não são uma execução independente minha. Não reexecutei nem sobrescrevi seus resultados, a captura N ou a regressão ampla50 em andamento. Nenhum runtime, teste compartilhado, manifest ou configuração local foi alterado por esta revisão.
