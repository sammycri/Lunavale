# Revisão de movimento e equipamento

Esta revisão responde aos problemas visíveis no herói e em Rony: repouso congelado em uma passada, ciclos laterais sem alternância convincente, diagonais desenhadas como direções cardinais e ausência de uma animação de dash. Verificar apenas se seis retângulos de atlas existem não valida a qualidade de uma animação.

## Defeitos reproduzidos na versão anterior

- `actor_direction` escolhia somente quatro direções e mudava de orientação perto das diagonais.
- O herói reutilizava o primeiro quadro da caminhada como repouso. Rony usava o sexto, que também é uma passada; as folhas não continham repouso válido para todas as direções.
- NPCs percorriam 26 pixels por segundo com o mesmo ciclo de seis quadros a 12 fps usado por um protagonista que corre a 157 pixels por segundo. A cadência não correspondia à distância percorrida.
- O dash só alterava a velocidade de caminhada. Parado, consumia energia sem deslocar o personagem. Soltar a direção interrompia o movimento, mudar o direcional curvava o dash e uma ferramenta podia absorver o movimento enquanto a energia era gasta.
- A distância do dash dependia de quando o temporizador era decrementado dentro de um quadro.
- Espada e ferramentas estavam pintadas dentro das folhas do corpo, impedindo trocar somente o equipamento.

O primeiro ensaio de `tests/test_motion.gd`, antes das correções, reproduziu 11 falhas em 50 verificações. A evidência é comportamental, não uma comparação de nomes de métodos ou de hashes de imagem.

## Critérios de aceitação

O controlador deve seguir oito direções, manter velocidade igual nas diagonais e voltar ao repouso quando não houver deslocamento. O dash tem direção comprometida, funciona a partir do repouso, conserva o movimento após soltar o botão, respeita paredes finas e não pode ser iniciado durante ações incompatíveis. Pausa congela movimento, relógio e tempo da ação. Transferências de mapa encerram estados transitórios.

O corpo precisa de poses próprias para repouso, caminhada, dash e ação. A rega utiliza uma pose de alcance e inclinação, sem levantar o regador como uma espada. O ciclo de caminhada deve conter apoios alternados e passagem das pernas, sem redimensionar o personagem a cada quadro. A âncora no chão e a escala devem ser estáveis. O equipamento é uma camada presa ao encaixe da mão, com o mesmo movimento do corpo, contato e duração para todos os níveis.

## Evidência reproduzível

`tests/test_motion.gd` instancia a cena real, envia ações ao controlador e avança o jogo em passos conhecidos. Usa um slot de salvamento temporário e remove somente os arquivos desse slot. As distâncias, orientações e falhas ficam em `test-results/motion_report.json`. O cenário vazio de algumas verificações é uma fixture explícita, para separar deslocamento de colisões; uma parede fina é acrescentada no ensaio de bloqueio.

`tests/render_motion_review.gd` herda o renderizador de `main.gd` e reproduz as mesmas chamadas `draw_character` utilizadas pelo jogo. Exibe as oito orientações, o herói e Rony, o tamanho de jogo e uma ampliação em 2×, uma marca na âncora do chão, transições entre estados e quatro níveis de espada sincronizados. Não carrega nem escreve o progresso do jogador. A gravação complementa o teste do controlador; ela não é apresentada como uma sessão manual de jogo.

```powershell
Godot_v4.7.2-stable_win64_console.exe --headless --path . --script tests/test_motion.gd
Godot_v4.7.2-stable_win64_console.exe --path . --script tests/render_motion_review.gd -- --frames
ffmpeg -y -framerate 30 -i test-results/motion_frames/frame_%04d.png -c:v libx264 -crf 18 -pix_fmt yuv420p test-results/motion_review.mp4
Godot_v4.7.2-stable_win64_console.exe --path . --script tests/render_motion_review.gd -- --controller
ffmpeg -y -framerate 30 -i test-results/controller_motion_frames/frame_%04d.png -c:v libx264 -crf 18 -pix_fmt yuv420p test-results/controller_motion.mp4
Godot_v4.7.2-stable_win64_console.exe --path . --script tests/render_motion_review.gd -- --equipment --frames
ffmpeg -y -framerate 30 -i test-results/equipment_motion_frames/frame_%04d.png -c:v libx264 -crf 18 -pix_fmt yuv420p test-results/equipment_motion.mp4
```

O ensaio gráfico exige uma GPU real e recusa `--headless`. Ele produz 180 quadros em seis segundos, além de capturas de repouso, caminhada, dash, ação e retorno ao repouso. `motion_render.json` identifica resolução, driver, taxa e escopo. Nenhuma exportação do jogo é necessária.

O modo `--controller` grava a cena de jogo real: oito caminhadas seguidas de soltura, dois dashes e quatro golpes com equipamentos diferentes. Procura um ponto livre, mantém as colisões ativas e registra `motion_snapshot` em cada quadro. Cada trecho identificado recomeça no mesmo lugar; trata-se de uma demonstração de QA com cortes, não de uma sessão ininterrupta. Os dados ficam em `controller_motion.json`, e o salvamento temporário é removido ao terminar. O modo `--strips` gera `motion_contact.png`, com oito poses sequenciais por ciclo para comparar apoio e passagem.

O modo `--equipment` mostra espada, enxada, picareta e regador nas oito orientações, passando pelos quatro níveis do equipamento. Usa `motion_snapshot` para o tempo do contato e o renderizador real para o encaixe e a oclusão. Esta matriz permite ver falhas de mão, escala e profundidade que seriam escondidas por uma única vista frontal.

`--equipment-contact` captura o contato real da espada aos 0,12 s e das ferramentas aos 0,21 s. `--rony-strips` compara repouso e oito instantes de caminhada frontal/lateral de Rony. `--clovis-strips` acrescenta a marcha de Clóvis em todas as oito orientações; `--clovis-film --frames` grava também sua transição entre repouso e caminhada. `--villager-idles` exibe o repouso efetivo dos 24 moradores, identificando explicitamente quais ainda usam quatro direções com fallback nas diagonais.

`--field-tools --frames` grava a vara e a rede nas oito orientações, usando os métodos reais `draw_fishing`, `draw_net` e `held_hand_pose`. A vara passa por lançamento, espera e recolhimento; a rede exibe golpe e recuperação, com a mesma ordem de oclusão usada no cenário. Os quadros ficam em `field_tool_frames/` e o vídeo montado em `field_tools.mp4`.

Durante a produção da arte, `test_motion.gd -- --controller-only` permite testar só o controlador. O modo padrão também exige os clipes autorais de oito direções e registra qualquer fallback como falha de cobertura; a opção limitada não substitui a validação final.

## Medidas do controlador após o ajuste de cadência

A rodada com 177 verificações de comportamento passou. A caminhada percorre 56 px em 0,5 s nas oito orientações; o ciclo avança a cada 48 px percorridos. O dash percorreu 100,79999 px a 30/60 FPS e 100,80072 px a 144 FPS. Os golpes dos quatro níveis causaram 14, 22, 30 e 38 pontos de dano com a mesma fase corporal e o mesmo instante de contato. Mudar o nível de equipamento durante o golpe não alterou a arma nem o dano já comprometidos.

Com as ações autorais completas e a verificação de vara/rede, o modo padrão passou 722 verificações: 281 de comportamento mais cobertura e estabilidade de canvas/escala de herói, Rony e Clóvis. Foram gravados 180 quadros de galeria, 180 dos quatro tipos de equipamento em oito direções, 180 de vara/rede e 302 do controlador real. Os arquivos `motion_review.mp4`, `equipment_motion.mp4`, `field_tools.mp4` e `controller_motion.mp4` ficam em `test-results/`. A cobertura de Clóvis não equivale à aprovação de sua silhueta; a ressalva abaixo foi detectada justamente pela inspeção gráfica complementar.

O teste de rega cobre as oito orientações, o centro do canteiro como alvo, nenhum efeito antes do contato, pausa durante a ação, retorno ao repouso e cancelamento por transferência de mapa. Rony usa sua patrulha real para verificar que só avança a animação quando se desloca, pausa com o mundo e escolhe repouso ao ser abordado.

Vara e rede acrescentam 104 verificações comportamentais: captura imediata dos insetos pelo cone real, corpo plantado, pausa da ação, exclusão mútua com pesca/dash, lançamento em oito direções com margem e água como fixture, pose sustentada na espera e retorno ao repouso após cancelar. A captura de insetos continua direta, sem minigame.

Uma primeira caminhada de Clóvis foi reprovada na inspeção gráfica apesar da cobertura direcional completa: na faixa do torso Y18–40, o repouso frontal ocupava 825 pixels opacos e largura de 41 px, contra média de 477 pixels e 23,2 px andando. Herói e Rony conservaram, respectivamente, 96% e 98% da área na mesma comparação. O registro documenta uma falha de continuidade da arte, não de escala no renderizador; o problema foi tratado na arte de origem, sem esticar os quadros.

A prova frontal substituta de Clóvis conservou o volume, os dois apoios alternados e a carcaça rígida na transição para o repouso. O canvas maior contém apenas padding, com a escala corporal preservada. Essa prova foi aprovada antes de produzir as demais orientações que tinham o mesmo problema. As seis orientações substituídas usam seis quadros por ciclo, removendo somente a duplicata final do repouso para evitar uma pausa dupla na emenda. Os perfis leste/oeste já mantinham o volume e conservaram seus oito quadros.

A primeira substituição noroeste ainda estreitava o torso de 30 para 21 px e de 609 para 432 pixels opacos na passagem. Uma segunda prova corrigiu esse caso: largura mínima de 24 px e área mínima de 511, com alternância dos membros e volume reconhecível nos quadros da transição. A revisão final aprovou as oito orientações de Clóvis para esta rodada, sem equiparar essa aprovação a perfeição artística. `clovis_motion.mp4` e `motion_clovis_contact.png` mostram a versão final selecionada no catálogo; as fontes rejeitadas permanecem preservadas fora dessa seleção.

## Limite das verificações

A aprovação automática comprova entrada, trajetória, estados, colisões e invariância temporal. Cadência agradável, silhueta legível, alternância visual das pernas, alinhamento da mão e coerência entre quadros precisam de inspeção da filmagem e dos quadros, inclusive no tamanho de jogo. Estes aspectos não devem ser descritos como perfeitos só porque os testes passaram.
