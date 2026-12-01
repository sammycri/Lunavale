# Enxada SW×4 — revisão independente no Main

**Favorável aos quatro candidatos SW. A coordenação pode completar 32/32 candidatos; composição conjunta, leitor normal com preview desativado e regressões continuam pendentes. Este parecer não autoriza publicação por si só.**

O corpo, rig e as onze poses 420/210 ms são literais ao ciclo SW01 aceito, que conserva os stills 02. Cada variante altera somente 113 pixels de metal pelo mapa canônico. Alpha, cabo, contorno, lâmina/tang, sockets e pegas continuam iguais. O executável do harness é literal ao SE após normalizar direção/vetor, caminhos, vista, legendas e diagonal ausente nos testes negativos. Não reabri a autoria anterior sem mudança.

Li as doze sequências de limites 30/60/144, incluindo primeiros/últimos quadros das chaves no primeiro ciclo e K8→K9→K10/idle na repetição: 352 PNGs distintos decodificados. Abri o overview de 52 recortes 1×, materiais em 4× e oito originais completos (sete gameplay e um endpoint separado). Usei recorte fixo (416,248,528,360), sem rastrear ator ou reconstruir cena. Conferi hashes dos 1.204 PNGs de gameplay e quatro endpoints; não afirmo leitura óptica individual de todos.

Identidade SW, roupa, alça/bolsa e apoio permanecem coerentes. As mãos acompanham o cabo sem palma extra; a lâmina sobe, desce ao canto nordeste da célula SW e puxa brevemente para os pés. O feedback central do solo é separado da aresta. K8 recolhe, K9 oculta a ferramenta/libera a mão secundária e K10/idle normal não deixam resíduo nem reiniciam a ação. Cobre mantém aresta/contorno legíveis contra a terra; ferro/lunar se distinguem sem deformação.

A marcha real de input sai do spawn 22,19 até a origem de trabalho 21,20 e define SW. Depois não há ajuste de posição/facing para alinhar o golpe. Os três passos simulados produzem origens fracionárias próprias e a célula 20,21 é mantida nos dois ciclos.

Os JSONs nativos registram **37.743 checks headless e 16.438 GPU**, sem falhas: 36/12 casos, sete guardas por execução, 1.350 linhas GPU e 1.204 PNGs. O resumo de console pode incluir um check final adicional; não o confundi com o JSON. Fontes, manifesto de produção em memória, save privado e teardown ficaram estáveis/restaurados. Auditoria independente: 1360 checks/0, 1255 pins. Números apoiam integridade, não substituem o aceite óptico.

Limites: Main/InputEvents em passos simulados, sem garantia de FPS ao vivo; três origens, não todas as frações; 47 px gráfico, não 56 px. Endpoint fase1 é cartão separado. Somente candidato em memória: falta montagem conjunta, rota normal/previewfalse e regressões antes da publicação. Não executei Godot/janela nem editei arte, fontes, normais ou backlog. Sem declaração de E1 concluída. Evidência/pins: `selection01.json`, `technical01.json` e `review01.json`.
