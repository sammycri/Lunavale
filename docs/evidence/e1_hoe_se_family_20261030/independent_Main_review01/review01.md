# Enxada SE×4 — revisão independente no Main

**Favorável aos quatro candidatos SE no Main. A coordenação pode elevar24→28/32; ainda sem publicação parcial.**

Corpo, rig,11poses420ms/contatoK6aos210ms são literais ao SE02 aceito. Cada material novo muda exatamente102pixels de metal conforme mapa canônico; alpha, contorno, cabo, plano/espessura/tang e pegas permanecem iguais. O executável do harness é literal ao NW aprovado após normalizar direção/vetor, caminhos, ID, legendas e diagonal ausente nos testes negativos. Não reabri a autoria do corpo já aceito sem mudança.

Li12painéis de limites30/60/144com entradas, primeiros/últimos quadros das11chaves e emendasK8→9→10→idle também na repetição;352PNGs distintos foram decodificados. Abri o overview52recortes1×, materiais4× e oito originais completos (sete gameplay e um endpoint estático). O recorte fixo(440,248,552,360) preserva contexto do ator/célula e não acompanha o personagem. Conferi hashes dos1.204PNGs de gameplay e quatro endpoints; não afirmo leitura óptica individual de todos.

A lâmina sobe sem se confundir com cabelo/braços, desce até o canto noroeste da célula SE selecionada e puxa de volta em direção aos pés. As pegas seguem o cabo; não vi terceira mão, arrasto do apoio ou deformação do material. A cabeça/roupa mantém a identidade aceita durante entrada e retorno. K8recolhe, K9guarda a ferramenta/libera apoio, K10e o idle normal não deixam instrumento residual nem reiniciam fase. Cobre possui contorno/aresta suficientes contra o solo; ferro e lunar são legíveis e distintos.

A arena é declarada antes da marcha. O jogador vai por input do spawn18,19até o trabalho19,20e define facingSE; os três passos de simulação geram origens fracionárias próprias. Depois não há reposicionamento para ajustar o golpe. A lógica seleciona célula20,21; o feedback central do solo é separado do ponto visual da aresta.

Nativos:37.739checks/36casos headless;16.434checks/12casosGPU,dois ciclos,cada um sete guardas, sem falhas.1.350linhas e1.204PNGs. Fontes, memória de produção, save privado e teardown estão estáveis/restaurados. Auditoria independente1347checks/0,1253pins; contagens corroboram integridade, não substituem a leitura óptica.

Limites: Main/InputEvents em passos simulados30/60/144,não garantia deFPS ao vivo; três origens,não todas as frações do mundo;47pxgráfico,não56px. Endpoint fase1é cartão separado,não frame extra de gameplay. Sem motor/janela executado pelo revisor, sem edição de fontes/arte/normais/backlog. SW,família32,publicação normal e conclusãoE1continuam pendentes. Seleção/hashes em `selection01.json`, `technical01.json` e `review01.json`.
