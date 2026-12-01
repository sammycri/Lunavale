# Piloto norte: proposta de composição com corpo completo

O atlas `atlas01/body_full.png` foi unido em uma única operação Workbench gratuita, ID `be807c73-ff15-40f4-bcd7-f3353c5fdd1a`. Cada recorte64×64 é RGBA idêntico ao original. Nenhuma pintura, filtro, partição artificial ou camada frontal vazia. O formato já contém cabelo, mangas e mãos que ocluem a haste atrás do corpo. Custo separado:1 operação gratuita/0AI/US$0; geração corporal anterior3 incluídas/US$0, sem retry.

| Chave | Primária nativa | Evidência | Projeção / giro | Intenção |
|---|---|---|---|---|
|0|41,14|pele real #f39050ff|Nlong/−12°|carga alta, cabeçote acima do cabelo|
|1|41,15|pele real #f39050ff|Nlong/+12°|avanço alto, antebraço acompanha sem cabo no rosto|
|2|36,34|projeção oculta; pixel é roupa|Nlong/0°|braços ao norte; cabeçote passa além da margem superior/direita do cabelo|
|3|36,35|projeção oculta; pixel é roupa|Nshort/−60°|assentamento com projeção encurtada pelo giro em profundidade, atrás de cabeça/torso|
|4|43,42|pele real #fdb77dff|Nshort/−90°|mão desce livre à lateral enquanto cabeçote recolhe por trás do tronco|

Todas as peças têm depth−10, cauda−30 nos descritores originais e **visible=true**. A fonte, não uma flag, deve esconder a ferramenta nas últimas fases. K4 não traz de repente uma lâmina junto ao rosto/mão caída: o giro a recolhe atrás das costas, podendo restar pequena ponta de cabo junto à palma. A mão esquerda real de K4 está registrada como livre/inativa; nas outras poses não é certificada.

Nlong é a vista de carga e passagem frontal em profundidade, com o mesmo cabo curto e âncoras originais. Nshort representa a retirada orientada para longe da câmera; não se está alongando, pintando ou trocando a ferramenta por causa do minério. Middle não é necessário nesta proposta. Os giros são autoria fixa por chave e usam apenas corpo/equipamento, sem qualquer alvo, posição do ator ou mapa nos cálculos. Nenhum socket2/3 é pele observada.

Uma leitura geométrica nativa por centros de pixels, **sem gerar PNG**, sugere cabeçote visível em K2 e ocultação maior nas3/4. Isso não reproduz o Renderer: o limite47/56 e os resíduos visuais precisam de pranchas reais. Nenhum contato ou continuidade foi aceito por essa conta. Se K3 produzir fragmento solto ou K4 parecer teleporte, a proposta fica retida; não haverá ajuste pelo alvo.

Os cinco frames completos em `clip_patch_handoff01.json` preservam starts, authored_key e todos campos não visuais do perfil6f953. O builder preparado pelo integrador só poderá materializar perfil após QA independente de atlas+rig. Dataset proposto `BL01105_north_body_pilot01`, oito descritores N existentes rebindados, índice50→49. As outras sete vistas, ferramentas, geometria,475/140, pivô32,60, registro0 e scale56 ficam literais. Sem motor, perfil ou publicação por esta frente.
