# Contrato do piloto temporal N03

Uma família/vista inicial, sem publicação normal. Perfil `rig_candidate03` e ponte de animação partem do mesmo `MiningStroke` capturado. Não criar outro relógio ou solver de desenho para certificar Main.

O sampler semântico receberá `rigid_trajectory` no nível do clip, igual a `north_candidate03_small_descending_turn_fullprefix042`. O campo ausente mantém o comportamento antigo. `MiningPose.bind(sample, equipment, stroke, visual_phase, feet)` retorna uma cópia da pose, alterando **somente** origem e rotação da ferramenta para o caminho capturado; não move corpo, sockets, pontas, recursos ou ator. Família, direção, revisão, canvas e anchors precisam coincidir. O campo não permite emprestar outro corpo ou alterar o alcance.

Main mapeará o relógio opt-in por `MiningStroke.visual_time`: avanço até toque real, sustentação até o fim da janela ativa, retirada pelo prefixo já percorrido incluindo preparo. A fase visual é esse tempo dividido por0,42; portanto vai de0 até no máximo0,50 e retorna a0. Sem contato, percorre até0,50. Os quatro tempos de toque real da matriz e o caso vazio precisam de revisão temporal.

Cada PNG corporal conserva seu canvas64×64, pivô32,60 e registro0,2. Sockets são os pontos **reais da palma desenhada daquele quadro**, sem interpolá-los para falsificar contato. O compositor continua recusando desencaixe maior que2px; use chaves corporais suficientes e início dos intervalos preferencialmente entre as fases autoradas, medindo também o erro de raster. O PNG rígido da ferramenta, anchors e escala não variam. IDs de vista podem selecionar partições de profundidade distintas da mesma PNG, preservando todos os pixels e uma transformação comum.

A pose N03/0,45 é um insumo, não o corpo de todas as fases. Cabeça, torso, ombros e braços precisam transmitir preparação/esforço/retirada; pernas mantêm apoio convincente. Não fazer o ciclo inteiro com idle parado e mãos matemáticas. Avaliar a leitura do cabeçote na sequência, inclusive se a ocultação próxima é breve e compreensível. Fonte/planejamento de21/10: N03 estática restrita aceita pela coordenação, matriz física794/29fontes aprovada; isso ainda não é ação aprovada.

Adaptador em implementação pela coordenação. Antes da captura, congelar suas fontes reais e validar a integração. Custos autorizados para este próximo piloto: Workbench gratuito,0incluídas/US$0; nenhuma geração em lote de outras vistas ou tiers.
