# Revisão independente — hipótese de origem local

**RETIDA como correção de runtime.** Leitura de `probe.gd`, `run.py`, MiningPose/MiningStroke/Renderer e dos 438 registros: 423 casos coincidem nas duas alternativas, os dez defeitos anteriores permanecem e a alternativa introduz cinco novos, sem resolver nenhum. Não executei Godot nesta revisão, nem alterei código, arte ou guardas.

O cancelamento entre coordenadas mundiais contribui para a variação numérica, mas não explica toda a emenda. A reconstrução local reduz o maior desvio nativo de aproximadamente 3,052e−5 para 1,907e−6; esse resíduo ainda cruza o arredondamento. Na origem zero a autoria usa Y=24,96019172668457 e ambas as reconstruções usam 24,960193634033203. No caso 212 a autoria e o bind atual desenham em (200,172), enquanto a proposta desenha em (200,173). As novas divergências são 212/217/222/227/232; as dez antigas correspondem exatamente ao endpoint01 congelado.

Não houve diferença nos comandos do corpo, mutação das entradas ou diferença na working tip mundial retida. Isso sustenta a separação proposta entre cálculo de apresentação e amostra física nesta sonda; não constitui teste de colisão, alcance, LOS, atualização por cadência ou Main. O ramo local reutiliza as validações do bind atual e compara comandos; não implementa uma nova configuração completa de MiningVisual.

Se uma revisão futura separar coordenadas locais, deve preservar primeiro a validação do Stroke mundial original, posição do ator, heading, fase, revisão, tier e dimensões; a cópia com origem zero jamais deve substituir a captura física ou o evento pendente. Registro deve continuar aplicado uma vez, e ponta/clock/rotação devem continuar derivados da mesma captura. O próximo dado necessário é uma representação e ordem de operações que coincidam efetivamente com o endpoint autoral fixo também nos limiares já reproduzidos. Reduzir erro escalar, afrouxar o guard ou corrigir posição por origem não satisfaz esse requisito.

Escopo: D norte fixa na fase 0,2, mesma ferramenta e 438 origens. Não aprova outras poses, ciclo, Main/GPU ou uma alteração futura de MiningPose.

Conferência somente de leitura: 58 fontes iguais entre antes, snapshot, depois e disco atual; `project.godot` mantém SHA `5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06`. Evidência vinculada ao checkpoint `321d3ceebf2071bd9030fb110bd94d0e074449b3`.

| Artefato de attempt01 | SHA-256 |
| --- | --- |
| audit.json | f8b8bcfb938203a4a6c30ec3f23f3760d51fc2cd5f517ca98e586a2153c1296c |
| summary.json | 6602dd88b79249aad8533d2aad90329348658ba6e19fba219eabca792cc0463e |
| probe/result.json | 775391e4308528a8f63799a88daa69b648cda7f50e4bd567d5f6947b1cf73dae |
