# QA do reparo norte02 da enxada

22/10/2026. **Parecer favorável ao reparo de fonte**, resolvendo QA-HOE-01 somente no sibling02. Observei antes/depois em1× e10×: o fragmento cinza desapareceu; pele, cuff e contorno externo do antebraço continuam conectados e legíveis, sem aparência nova de mão amputada ou buraco. Isso libera os insumos corrigidos para prova no Main; não aprova animação integrada, uso livre/tile ou publicação.

A comparação independente de todo o atlas encontrou exatamente as12 remoções declaradas, de `#818080ff` para transparente, e nenhum outro RGBA diferente. O [JSON independente](qa_sources02_northrepair.json) registra todas as coordenadas. Metadados anatômicos, pegas, pivô, fases, rotações, profundidades e12 ferramentas permanecem exatos. As únicas diferenças do perfil são os15 caminhos do atlas norte, revisão/nota do reparo, nota de escopo e a substituição do hash/caminho da nova fonte.

Perfil02: SHA256 `608ff7d939d8d64c01a0204ad785d2349e6738e73a55fbd55f1804ed13a81377`. Atlas02: `8c4ffe22372cf1fbaa2e8969e8d94417a500aa1a4477482cc88f0d086973b5d1`. Os37 arquivos históricos, o perfil01 e o atlas01 conservam seus hashes; os17 PNGs do perfil02 conferem. O [parecer01](qa_sources01.md) permanece histórico e não foi reescrito como se a fonte anterior já estivesse corrigida.

A igualdade numérica dos demais pixels não é a razão do aceite anatômico: o contorno restante foi visto nas imagens reais. Palmos ocultos e encaixe da ferramenta em movimento ainda precisam do gate integrado. São apenas E/S/N, três de oito vistas. Não executei Godot nem alterei fontes, runtime ou evidências anteriores; escrevi somente este novo parecer e seu JSON.
