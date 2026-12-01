# Dash E: revisão independente da primeira captura em Main

**Parecer: retenção do piloto para ajuste temporal e de sinal visual.** As poses centrais de impulso são legíveis, o personagem volta ao idle compacto e a pausa e a base do poço funcionam. A primeira captura não libera a publicação nem a multiplicação deste timing para outras direções.

## Dois ajustes necessários

1. O movimento começa com a pose 0, muito próxima do idle. A pose 1 continua quase ereta; a pose 2 já dá uma passada, mas o impulso inclinado aparece na pose 3. Na simulação a 30 Hz, a pose 0 é exibida após 14 pixels de movimento; a pose 2 ainda é exibida aos 42 pixels. A primeira amostra da pose 3 ocorre após 56 dos 100,8 pixels do dash. Em 60 Hz ela aparece após 49 pixels e em 144 Hz após 43,75 pixels. Assim, uma parte grande do deslocamento é lida como deslizamento ou caminhada acelerada antes do impulso. A prancha `native_dash_sequence.png` mostra a sequência real, com rótulos `pose/deslocamento`. Recomendação: iniciar o deslocamento numa pose de impulso, ou antecipar as poses de preparação antes dele. Um remapeamento temporal pode resolver sem alterar alcance, custo, colisão ou exigir novas gerações.
2. O personagem pisca em vermelho sem receber golpe. Isso aparece em várias poses, inclusive na primeira corrida sem inimigos. O código usa `hurt_timer` para invulnerabilidade do dash e também para a cor de dano em `hero_tint`. A sinalização confunde evasão com dano. Separar a condição visual de dano da janela de invulnerabilidade e recapturar; não reduzir a proteção física para corrigir apenas a cor.

## O que já foi verificado

A captura entregue pelo coordenador passou 1.278 verificações, com 336 imagens a 30 fps, em 30/60/144 Hz de simulação. Cada frequência usa quatro comandos Ctrl reais; a segunda ação é pausada e retomada pelo menu e a quarta encontra a base física do poço. As três ações livres cobrem 100,8 pixels e cada uma custa nove de energia. A ação obstruída cobre respectivamente 16,8/17,5/19,13 pixels, preservando o corpo fora da base. A pausa conserva posição, fase e tempo restante em todas as amostras modais. Nenhuma imagem relata perda de foco e os treze hashes monitorados são iguais antes e depois da captura.

A revisão visual inspecionou as poses originais e a sequência a 1× dentro do cenário de calibração, incluindo aproximação do poço e pausa. As poses 3–6 têm uma inclinação e passada mais claras do que a abertura. O fim retorna a um apoio compacto; não foi necessário corrigir a posição por atribuição ao longo dos impulsos. Existe uma única posição de spawn de bancada por frequência, explicitamente registrada pelo harness. Esse cenário quadriculado é uma calibração física, sem aprovação de mapa ou composição artística.

## Evidência e limites

`review.mp4` codifica os 336 quadros entregues, a 30 fps, sem interpolação. A troca entre frequências é um corte entre três tomadas; o filme não representa tempo de execução real nem certifica desempenho. `extraction.json` mapeia cada recorte da prancha ao quadro original, pose e deslocamento físico. `result_snapshot.json` e `harness_snapshot.gd` preservam a rodada analisada, mesmo quando o coordenador recapturar a pasta de origem. `index.json` contém os hashes das evidências locais e de todos os quadros originais.

O candidato `hero_dash_v5_east_02` foi instalado somente na memória do teste e o catálogo de produção foi recarregado ao final. Esta revisão cobre somente E, na bancada do controlador. Não aprova as outras direções, dash em todos os mapas, dispositivos móveis, custo de renderização, descoberta humana da dungeon ou BL-011/E1 completas. O save pessoal não foi acessado. É necessária nova captura e revisão depois dos dois ajustes acima; o resultado lógico atual não substitui essa pendência visual.
