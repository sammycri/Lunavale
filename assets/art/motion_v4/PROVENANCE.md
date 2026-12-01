# Caminhada frontal e corrida contínua — revisão 4

O overlay `catalog.json` acrescenta `hero/run` em oito direções e substitui
somente `hero/walk/down`. Os catálogos e PNGs da revisão 3 continuam preservados.
O carregador mescla este overlay depois das ações, sem retirar swing, pour,
idle ou dash. Caminhada e corrida recebem fase cíclica; dash continua finito.

## Correção frontal

A prancha do renderizador real mostrou que a caminhada frontal anterior movia
as botas pouco e não destacava os dois apoios. A correção usa uma geração
temporal específica, mantendo cabelo, roupa, bolsa, proporções e direção.

- PixelLab V3, personagem `51ec39a9-5a3a-4f37-b30e-6d8c43e55e34`.
- Grupo `2137045f-89f4-45a2-b460-015b31d03726`.
- Nove PNGs originais, oito quadros na reprodução. O último PNG é o alvo neutro
  de fechamento, já presente no início; excluí-lo da linha de tempo evita uma
  pausa dupla na emenda. Nenhum pixel foi pintado ou deformado no importador.
- Canvas 64 × 84, pivô fixo (32,70), referência corporal 56 px. A figura varia
  naturalmente de 55 a 57 px durante a marcha; não há escala por quadro.
- No render real há apoio de uma perna em 1–2, passagem em 3–4, apoio oposto
  em 5–6 e fechamento 7→0. A sola é registrada ao plano comum do chão.

O saldo consultado antes foi 1 geração inclusa, crédito US$ 0. O serviço
confirmou custo 1; depois da conclusão o saldo observado foi 0, crédito US$ 0.
Não houve compra, upgrade ou uso de crédito monetário.

## Corrida

As fontes são os oito ciclos nativos `running-8-frames`, já gerados na revisão
3. A corrida usa as poses de corrida, e não a caminhada acelerada. Os arquivos
podem ser compartilhados com dash, mas cada estado tem metadados próprios.

O registro de run é constante por direção e usa a posição mais baixa da sola
como contato. Isso conserva a fase aérea do ciclo e evita colocar os pés abaixo
do chão. O registro finito de dash foi preservado. Não houve gerações novas
para corrida, espelhamento para inventar direções ou pintura por script.

## Evidência e limites

`tests/render_stride_review.gd` usa o `draw_character` de produção, em GPU, sem
acessar saves do jogador. Produziu 135 quadros por filme a 30 fps: repouso,
vários ciclos e retorno ao repouso, com escala ampliada e tamanho de jogo.
Foram inspecionadas poses opostas e a transição de fim para início de ciclo.

- `test-results/stride_walk_south_before.png`: diagnóstico original.
- `test-results/stride_walk_south.png`: oito poses da correção frontal.
- `test-results/stride_walk_south.mp4`: sequência da caminhada após correção.
- `test-results/stride_run_all.png`: oito poses nas oito direções da corrida.
- `test-results/stride_run_all.mp4`: ciclos contínuos e retorno ao repouso.

A geometria foi verificada: canvas e pivô fixos, nenhuma borda cortada,
solas da caminhada no plano comum e fase aérea da corrida preservada. A bancada
de arte verifica poses e continuidade; velocidade, Shift, custo e transições
do controlador são verificados separadamente pela integração principal.
