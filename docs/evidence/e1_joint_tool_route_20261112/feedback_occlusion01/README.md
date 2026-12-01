# BL-011.04 — barra de inimigo junto à parede e dano recebido

Pré-checagem do candidato usado na campanha de BL-007.08, feita por leitura do código e dos registros de imagem. Os casos abaixo são pontos para um teste isolado. A integração fica depois das dependências de BL-011.04.

## Caminho executado

O ensaio `tests/test_campaign_mining_candidate01.gd:18–19,38–40,93–106` confirma a cena `tests/mining_campaign_candidate01.tscn`, o controlador `tests/main_mining_campaign_candidate01.gd` e o pino de `scripts/combat_feedback_layout.gd`. O controlador importa o módulo privado em `tests/main_mining_campaign_candidate01.gd:42`. O módulo cria o layout em `tests/mining_feedback_production01.gd:3,11` e admite a barra no contexto de mineração em `:38–39`. Na presença do feedback de espada, o controlador escolhe a instância de espada. Nos demais casos de mineração, usa a instância privada do mesmo layout (`tests/main_mining_campaign_candidate01.gd:3022–3030`).

O SHA-256 do módulo privado é `776e63ae1c5b314808c45c62b1e88d061585bb4479d45de43ccb9a89f30b419f`. O manifesto histórico `authored/fixtures/sources01.json`, dentro do ZIP da prova oeste/noroeste abaixo, fixa os mesmos bytes. O layout compartilhado selecionado pelo ensaio de campanha tem SHA-256 `9f2872fdbf3532952c190850d2419567de69b031e40bb33e6e0dd67aabc55e71` e coincide com `scripts/review/combat_feedback_layout02.gd`.

## Barra de vida

O slime recebe uma barra preferencial de 36 × 4 px com Y fixo em pés menos 45 px, independente do topo de sua silhueta (`tests/main_mining_campaign_candidate01.gd:3101–3107`). A lista de bloqueios considera herói, arma, marcas, outras silhuetas, HUD e toque (`:2845–2907`). O layout pode subir até 16 px antes da busca pela área segura e pode tentar sob os pés quando o inimigo estiver mais de 2 px abaixo do herói (`scripts/combat_feedback_layout.gd:122–149`). A parede e a ligação visual entre a barra e seu dono ficam fora dessa decisão. A barra é desenhada no primeiro plano (`tests/main_mining_campaign_candidate01.gd:3154–3159`). O preenchimento e o rebordo da parede são tratados no desenho do mundo (`scripts/world.gd:516–538`).

A prova gráfica está em `docs/evidence/e1_mining_frame_integration_20261112/bundle01/follow02/native03/native_follows03.zip`. A rota alternada lunar usa `visual/authored/lunar_alternate/native/report01.json` e `visual/authored/lunar_alternate/samples/` no ZIP. A sessão registra seed 82424, dia 1, piso 1, ramo história.

| Quadro original | Dono e posição em tela | Separação observada |
| --- | --- | --- |
| `01_left_hit_09.png` | `enemy:1:1:false:2`. Barra (498,59, 267,33), pé do slime (516,59, 312,33), topo opaco Y 290,33. O pé do herói está em Y 312,09. | Na coluna X 517 há 19 pixels contínuos de parede RGB (50, 64, 76) entre a barra e o slime. O layout manteve a posição preferencial. |
| `01_left_hit_15.png` | Mesmo dono. Y preferencial 266,55. Y escolhido 258,83. Topo opaco Y 290,33. | A barra sobe e o vão chega a 27,5 px. A mesma coluna contém 7 px de rebordo e 20 px de preenchimento da parede. |

A captura starter reproduz a geometria oeste. A barra comparável na vista noroeste starter do mesmo lote (inimigo 0 nos quadros 05, 09 e 15) tem cerca de 13–14 px de piso marrom entre a barra e o corpo. Ela serve como controle de barra em piso para a mudança focada no oeste.

## Número do dano recebido

O slime causa dano bruto 8 quando termina a preparação dentro do alcance e com linha de visão. O controlador desconta `maxf(2, amount - Game.equipment * 2)` de HP e envia o valor bruto para `float_text` (`tests/main_mining_campaign_candidate01.gd:1656–1671,1694–1710`). Com equipamento lunar (3), o dano efetivo por esse golpe isolado é 2 HP. O texto emitido é `−8`. A captura confirma o texto. O valor efetivo decorre da fórmula e precisa ser medido no ensaio focal.

O texto nasce centrado no herói, a 42 px dos pés, e sobe 22 px/s (`tests/main_mining_campaign_candidate01.gd:535–537,1709–1710`). O caminho de desenho distingue aviso de minério e texto de dano de espada com dono (`:3140–3153`). O dano recebido segue direto ao desenho sobre o herói e a arma.

A reprodução gráfica está em `docs/evidence/e1_mining_frame_integration_20261112/combined01/native01/native_combined01.zip`, em `lunar_all/samples/03_right_hit_05.png`, `_09.png` e `_15.png`. A captura original 960 × 540 mostra o glifo ausente em 05, presente em 09 (X 476–489 e Y 259–268) e em 15 (X 475–487 e Y 257–266). `lunar_all/native/report01.json` confirma equipamento 3 e a mesma seed 82424 no piso 1. O herói está minerando para leste nessa sequência.

## Próximo ensaio focal

1. Reabrir o piso 1 com seed 82424 e progresso privado. Repetir por input a aproximação oeste arquivada com o slime 2 e o controle noroeste em piso. Fazer uma comparação de posição original com uma barra ancorada na silhueta do próprio inimigo, em faixa próxima com corredor visual livre de parede. Reutilizar as reservas existentes de atores, arma, HUD e toque. Se a faixa ficar ocupada, testar uma alternativa próxima sob os pés ou ao lado do dono. Medir posição e ID do dono em preparação, contato e recolhimento, e preservar fração de HP, ordem e comportamento da barra em piso.
2. Repetir um golpe real de slime durante o uso da picareta, no starter e no lunar. Registrar HP antes e depois, texto apresentado, retângulo das letras e tempo de invencibilidade. Associar o dano recebido ao herói para posicioná-lo fora da silhueta, ferramenta, barras, avisos e controles. Cobrir um caso de linha de visão bloqueada e um de aviso de quebra simultâneo, sem alterar o resultado de mineração.
3. Validar o primeiro A/B em 960 × 540 e a situação de toque compacto em 640 × 360. Manter os hashes, frames e as transações no laudo privado.
