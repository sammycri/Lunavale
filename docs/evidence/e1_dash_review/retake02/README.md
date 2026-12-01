# Dash E: segunda captura aceita no escopo do piloto

**Parecer independente: o piloto E corrigido está aceito na bancada do controlador.** A revisão das imagens reais a 1× confirma que o primeiro deslocamento já apresenta a pose inclinada de impulso, sem a abertura ereta que parecia deslizar na tomada anterior. Não houve piscada vermelha durante a evasão. A pausa, a retomada e o encontro com a base do poço mantêm posição, apoio e escala.

O remapeamento usa as poses originais 3/4/5 durante os 0,24 s físicos e 6/7/0 na recuperação de 0,06 s, preservando os mesmos pixels, pivô, escala, alcance e custo. As imagens de `native_dash_sequence.png` mostram a pose original e o deslocamento real. A inclinação inicial comunica o impulso imediatamente; as poses seguintes acompanham a translação, e a recuperação começa depois do fim do deslocamento livre. A pose 6 pode ser omitida por uma atualização a 30 Hz ou pela amostragem do vídeo, mas a desaceleração visual e o retorno ao apoio compacto continuam legíveis. A revisão não exige que todo quadro autoral dure uma atualização em todas as frequências.

## Evidência

O [filme](review.mp4) contém os 336 quadros entregues pelo coordenador, a 30 fps, sem interpolação: três tomadas com simulação a 30/60/144 Hz. Há um corte entre frequências; dentro de cada tomada são capturados os quatro impulsos, a pausa na segunda ação e a colisão na quarta. O cenário é uma calibração quadriculada com um poço físico, sem aprovação de mapa. O harness usa uma posição de spawn explícita por frequência; não ajusta a posição ao longo dos impulsos.

O relatório registra 2.150 verificações sem falhas, treze hashes de fontes idênticos antes/depois e nenhuma perda de foco nas imagens. A revisão independente conferiu também os dados de cada atualização: `damage_flash` permanece zero, a pausa conserva posição/fase/tempo restante, os três percursos livres cobrem aproximadamente 100,8 pixels e cada impulso custa nove de energia. O percurso obstruído cobre 16,8/17,5/19,13 pixels, conforme o tamanho do passo de simulação, e termina fora da base. A animação continua sua recuperação finita após a colisão, sem deslocamento para atravessar ou encaixar o personagem.

Foram inspecionados a sequência inicial, o menu durante a pausa, a retomada e as poses junto ao poço. O menu encobre o personagem durante a pausa; a imobilidade nesse intervalo é comprovada pelos dados de atualização, não por uma inferência visual através do menu.

## Limites e rastreabilidade

O candidato `hero_dash_v5_east_controller_03` foi instalado somente na memória do teste. Este aceite permite continuar a autoria das demais direções; não publica o conjunto completo, não aprova os outros eixos e não fecha BL-011/E1. Também não certifica desempenho, dispositivos móveis ou mapas finais. O save pessoal não foi acessado.

A primeira tomada rejeitada permanece intacta em `../` e em `assets/art/motion_v5/evidence/dash_controller/attempt01_late_impulse/`. O novo resultado não apaga os dois problemas encontrados nem atribui aprovação à tomada anterior. `index.json` identifica os relatórios, fontes candidatas, filme, prancha e todos os quadros desta segunda captura. `result_snapshot.json`, `harness_snapshot.gd` e `candidate_snapshot.json` preservam os bytes analisados mesmo depois de novas alterações. `extract_sequence.py` gera somente recortes analíticos a 1× e o mapa `extraction.json`; não modifica arte de jogo.
