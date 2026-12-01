# Enxada NW×4 — revisão independente no Main

**Parecer favorável aos quatro candidatos NW no Main. Cobertura20→24/32, sujeita ao aceite da coordenação; sem publicação parcial.**

O corpo, as11poses420ms/contatoK6aos210ms e o rig são literais ao NW01 já aceito, com mudança apenas de metadados. Cada material novo troca exatamente66pixels pelo mapa canônico; alpha, cabo, contorno, plano da lâmina, pescoço e pegas permanecem iguais. Conferi o executável do harness: literal ao NE aprovado após substituições de direção, vetor, caminhos, ID e legendas; os oráculos e guardas ficaram iguais.

Abri as12sequências de limites30/60/144, com primeiros/últimos quadros de cada chave no primeiro ciclo e as emendasK8→K9→K10→idle também no segundo;352PNGs distintos foram decodificados nos painéis. Li o overview de52recortes1× e oito originais completos: sete gameplay e o endpoint estático separado. O recorte fixo(416,224,528,336) inclui personagem e célula; não acompanha o ator nem reconstrói cena. Todos1204PNGs de gameplay e quatro endpoints tiveram hashes conferidos; isso não significa leitura óptica individual de todos.

As quatro enxadas preservam o plano fino, aresta e pescoço do design próprio. Cobre tem contraste menor contra terra, mas mantém contorno e aresta legíveis; ferro e lunar se distinguem sem perder volume. O gesto levanta à frente do cabelo, desce para o canto da célula NW e puxa em direção aos pés. As mãos permanecem ligadas ao cabo; não vi terceira palma, arrasto dos pés ou estiramento da ferramenta. EmK8→9o instrumento é guardado e a mão secundária solta; K10e o idle ordinário não deixam sobra de ferramenta nem reiniciam a fase.

A aproximação usa movimento real de um spawn declarado até o trabalho: destino lógico20,21, três origens fracionárias conforme o passo simulado. Após caminhar, não há ajuste de posição/facing; ambas as ações mantêm a origem. A aresta emK6fica próxima ao canto sudeste da célula selecionada e a puxada é curta, compatível com o corpo aceito. O efeito de solo ocupa a célula lógica; a marca central é feedback separado do ponto visual da ferramenta.

Resultados nativos: headless37.739checks,36casos; GPU16.434checks,12casos válidos×dois ciclos,1.350linhas/1.204PNGs; sete guardas por execução, sem falhas. Fontes, memória de produção, save privado e teardown estão registrados estáveis/restaurados. A auditoria independente tem1341checks/0,1249pins; os números apoiam integridade, não substituem o julgamento visual.

Limites: simulação em passos30/60/144com Main/InputEvents, sem garantia deFPS ao vivo; três origens reais, não todas as frações do mundo;47pxgráfico, sem56pxgráfico. O endpoint fase1 é cartão estático separado, não frame adicional de ação. Não executei Godot/janela nem editei código, arte, normais ou backlog. SE/SW, família completa8×4, publicação normal e conclusão deE1 continuam abertos. Pins e seleção exata estão em `review01.json`, `technical01.json` e `selection01.json`.
