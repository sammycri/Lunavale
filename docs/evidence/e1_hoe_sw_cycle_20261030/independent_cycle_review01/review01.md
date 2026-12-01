# Enxada SW ciclo01 — revisão independente

**Favorável ao ciclo starter SW em 47 px. Libera os quatro materiais candidatos e o piloto no Main, que ainda precisam de validação própria. Sem aceite da família completa ou publicação.**

Li as onze poses na galeria GPU original em 1× e nos recortes nativos 2×. Abri o sheet fonte e decodifiquei todos os onze quadros GIF para leitura ordenada em nearest 4×. Cabeça, rosto, casaco, alça e bolsa mantêm identidade SW coerente durante a inclinação; não há troca de aparência entre repouso e ação. O apoio dos pés fica estável.

Reunir/elevar/baixar leva a mesma lâmina fina do alto ao plano do solo. As duas mãos acompanham o cabo rígido, sem braço desconectado ou terceira palma aparente. K6 firma a aresta, K7 puxa brevemente em direção aos pés e K8 recolhe. Em K9 a ferramenta fica guardada, o braço distante retorna e o apoio secundário solta; K10 conclui no idle próprio. Não vi instrumento residual, arrasto do apoio ou retorno de fase nas emendas K8→K9→K10.

K2/K6 preservam os cinco layers das duas poses aceitas. Conferi em todas as onze poses 480 pixels de cabeça, 138 de apoio, 24 da bolsa e 42 da alça nas posições declaradas; extremos têm alpha/RGBA visível exatos do idle. Sheet/atlases são recomposição literal e as sobreposições de layers são intencionais. A puxada é [2,474873734; −2,474873734], 3,5 px nativos. Auditoria independente: 175 checks, zero falhas, 33 pins estáveis. Contagens apoiam a integridade, não substituem o julgamento visual.

Nativos: 299 checks headless e 303 GPU, sem falhas; 66 composições numéricas cada (onze chaves × três origens × duas alturas). O GIF tem holds 30/40/40/40/30/30/40/40/50/40/40 ms = 420 ms; K6 começa aos 210 ms. A amostragem pura de fases em 30/60/144 e a galeria não são Main, input ou prova de reprodução ao vivo.

Limites: sem aprovação gráfica em 56 px, dos materiais, alcance, evento de solo/custo/save, família 32, publicação ou conclusão de E1. O revisor não executou Godot/janela nem editou fontes, arte, normais ou backlog. Pins e evidência aberta estão em `review01.json`; verificações em `technical01.json`.
