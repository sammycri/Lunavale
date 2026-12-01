# Semear W/SE/SW: três pares de stills próprios

Fonte de seis poses,duas por direção(retirar na bolsa e liberar a mão). Nenhum ciclo,Main individual,engine executado pelo autor,publicação ou conclusão E1. As cinco vistas S/E/N/NE/NW aprovadas e Core966/Game/manifestos/projeto permanecem intocados.

Usados idleLeft,idleDownRight,idleDownLeft reais64×64/P32,60/REG0,0,densidade56 e apresentação47. Cabeça/face e pés são literais das fontes atuais. W alcança a bolsa lateral com o braço visível à direita e libera à esquerda;SE alcança a bolsa à direita/far com articulação própria que sai pela direita;SW alcança a bolsa à direita/near e libera diagonalmente à esquerda à frente da cintura. Mãos abertas,pontos de ombro/cotovelo/palma,recortes e couro oculto foram desenhados por direção,sem mirror automático de E/outra diagonal.

Estas vistas frontais têm três planos corporais úteis(base,braço,palma) e grão separado. `body_plane_order` declara IDs/depths e a galeria valida e percorre essa lista;nenhum pressuposto de três ou cinco planos é imposto pelo compositor. O grão S original8×8(seis pixels) aparece só conforme disponibilidade booleana. Na liberação,o plano é `front_body_below_head`/depth30:ele fica à frente da cintura,mantido abaixo da cabeça. Q25 cardinal/diagonal é um ponto no chão,independente da mão;para SE/SW pode ficar fora do canvas corporal(tem y81,06),o que não autoriza mudar a mão ou esticar a arte. Não existe voo ou plantio executável nesta etapa.

WorkBench manual gratuito:fontes ativas W03,SE01,SW02. Os primeiros W/SW foram retidos pelo próprio autor:copiar a bolsa trouxe pixels da mão/punho antigos para a base. Successores filtram esses pixels no recorte e desenham manualmente o couro que a mão ocultava;W03 também amplia o recorte para remover o contorno antigo. Rascunhos,receitas e motivos ficam preservados. Não houve pintura local de PNG;export apenas concatena frames NPZ literais em atlas.

132checagens de raster/topologia passaram,incluindo braço ligado de ombro a palma,cabeça/face/pés literais,grão original e ausência dos pixels da mão antiga no recorte corrigido. As galerias validam schema/tipos/pins antes do compositor,retêm seis PNGs fortes por vista(quantidade derivada dos planos),ordenam os comandos e cobrem12combinações de pés fracionários/altura por par.

Cada galeria GPU captura1280×720 com seis cartões em47:normal atual,duas poses disponíveis,duas estoque0,diagnóstico sem corpo/cabeça separado e rotulado. Crops2x/4x são ampliações nearest dos mesmos recortes96×96 desse viewport,nunca ator redesenhado em94/188. Diagnóstico serve para anatomia da fonte,não é aparência de jogo. Contar uma camada não prova sua visibilidade real;QA deve olhar os originais.

## Execução do coordenador

Usar somente `C:/Users/Sammy/Documents/ChatGPT/Lunavale Game`. Comandos completos e hashes no handoff. Scripts:

- W: `res://tests/review_seed_west_stills01.gd`.
- SE: `res://tests/review_seed_southeast_stills01.gd`.
- SW: `res://tests/review_seed_southwest_stills01.gd`.

Pastas fresh `test-results/e1_seed_{w,se,sw}_stills_20261030/{headless01,gpu01}/native`. Para GPU,janela em foco. A verificação de captura compartilhada é `test-results/e1_native_capture_status.json`;outros agentes devem consultá-la antes de abrir imagens/painéis. Diretório existente é recusado,preservar tentativas inválidas. Schema/pins inválidos produzem setup_abort01,sem gate de gameplay.

Gate:outro agente inspeciona normal/bolsa/palma/ombro/recolhimento futuro e perspectiva de cada vista em47,ausência de mão/contorno antigo,grão/stock0,head/feet literal,planos físicos sem grão sobre o cabelo e crops literais. Somente após os três pares serem aprovados iniciar os ciclos. Não fazer três Main individuais;integração virá como família única depois dos gates de todas as vistas.
