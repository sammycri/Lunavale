# Parada E/pose2 — piloto de controlador de 21/10/2026

**Parecer favorável ao piloto restrito E/run.source2 em 30/60/144 Hz.** A soltura real seleciona a candidata correspondente, mantém a posição do ator, preserva a pose de entrada e retorna ao idle. Pausa e retomada mantêm a vida útil correta; movimento e dash interrompem imediatamente. O catálogo normal continua sem publicar a parada parcial.

Esta execução complementa o aceite de autoria em `docs/evidence/e1_stop_east_pose2_independent_20261021/`. Não transfere o gesto para outras poses ou direções, nem encerra a família de paradas ou a E1. Nenhuma geração, alteração de bitmap, runtime, teste normal, runner ou manifesto foi feita neste piloto.

## Execução e imagens

`controller.gd` foi derivado do harness existente `tests/test_motion_transition.gd`, antes usado para E/source6. A derivação instala `run_stop2/right` somente em memória e ativa `main.motion_transition_preview=true`. A bateria espelho de contratos puros foi retirada; ficaram quatro guards diretamente relevantes: produção não publica, candidato exige opt-in, origem2 seleciona e origem6 não empresta a candidata2.

`capture_attempt01.log` está limpo: **360 verificações, zero falhas**, 96 eventos de teclado, 563 atualizações. Esta primeira execução gráfica foi válida. Captura:220 quadros a30 fps, sendo77/73/70 em 30/60/144 Hz, mais33 PNGs de observações pontuais de emenda. [Filme](review.mp4),960×540. Os PNGs pontuais não foram inseridos no filme e não acrescentaram updates à simulação.

O jogador foi colocado uma única vez por taxa na calibração inicial fracionária `(550,25; 350,25)`. Depois, todos os deslocamentos até as solturas vieram de Shift+direita. O chão quadriculado32 px é uma bancada explícita, sem alegação de mapa artístico ou exploração contínua. Título/prólogo/pausa/retomada usam eventos reais da interface. A transferência final de mapa usa a API de ciclo de vida explicitamente; não é um teste de navegação pela interface do mapa.

Conferi imagens efetivamente renderizadas em 1×:

- Pares saída/entrada das cinco solturas: [30Hz](30_entry_pairs_1x.png), [60Hz](60_entry_pairs_1x.png), [144Hz](144_entry_pairs_1x.png).
- Sequências de assentamento: [30Hz](30_settle_sequence_1x.png), [60Hz](60_settle_sequence_1x.png), [144Hz](144_settle_sequence_1x.png).

O recolhimento das pernas e braços mantém a leitura observada na bancada autoral; os intermediários1/2/7 assentam sem reabrir a passada bruta3–6. A cabeça e o tronco voltam ao repouso sem troca de identidade ou volume visível. O primeiro estado conserva bitmap, recorte, pivô e registro `(0,1)` do run2; o final usa o idle original `(0,0)`. Não identifiquei bloqueador visual nessa cobertura.

## Emenda do corpo e câmera

Os 15 pares saída/entrada registram a **mesma posição mundial**, o mesmo bitmap e o mesmo registro. As posições reais são fracionárias; por exemplo, na primeira soltura: `(568,05; 350,25)` em 30/60 Hz e `(566,3191; 350,25)` em 144 Hz.

A câmera continua suavizando depois da soltura. Na primeira entrada, sua origem muda de−77 para−80px em 30 Hz,−77 para−78px em 60 Hz e−75 para−76px em 144 Hz; o ator permanece no lugar no mundo. Portanto os screenshots inteiros não são declarados idênticos. `seams/` preserva os33 screenshots completos, sem edição.

As pranchas 1× recortam os pixels nativos pela projeção de pés e câmera registrada em cada screenshot, sem interpolação, mudança de pivô, registro ou posição do ator. Nesses recortes explicitamente definidos, os 15 pares de entrada têm **zero pixels diferentes**. Esse procedimento distingue movimento de câmera de uma emenda do corpo; não disfarça movimento físico. As coordenadas de cada recorte e as duas origens da câmera estão em `audit.json`.

## Comportamento e limites

| Caso por taxa | Resultado |
| --- | --- |
| Soltura após run/source2 | Entrada na fase0, nenhuma distância adicional, término em idle |
| Pausa durante assentamento | Pose, relógio e posição congelados; retomada conclui |
| Novo movimento | Transição limpa e estado walk no primeiro update |
| Dash | Transição limpa e estado dash no primeiro update |
| Transferência de mapa pela API | Estado anterior apagado |
| Seleção sem opt-in ou cobertura6 | Candidata2 não é publicada/emprestada |

O movimento em 144 Hz é confirmado pelo estado no update real; esse único update de walk não cai na amostragem do filme30 fps. Não se atribui ao vídeo uma pose que ele não amostrou. As amostras do filme ficam separadas por 1 update em 30 Hz,2 em 60 Hz e4ou5 em 144 Hz. Os limites entre taxas e o tempo real usado para botões de menu são cortes declarados. Todos os220 quadros registraram foco ativo.

Este piloto não testa todas as poses de soltura, outras direções, dispositivos, performance, navegação livre ou uma colisão adicional com obstáculo. A interrupção por título e a matriz completa de contratos pertencem aos testes normais existentes; não foram reexecutadas aqui nem inferidas deste filme. Sem publicação de parada parcial.

## Rastreabilidade

Os **29 arquivos acompanhados** têm hashes iguais antes/depois e foram copiados integralmente em `source_snapshot/`, incluindo Main SHA `6044c3ee295e119725aa5fa4876489f2edf8a974765e27a83da21f8f19149def`, candidato, harness, fontes de corpo usadas, câmera, catálogos v3/v4/v5 e o `project.godot` local. O snapshot extra `tests/test_motion_transition_parent.gd` registra a origem da derivação; não é parte do conjunto de 29 medido.

A alteração externa do teste `test_visual_space_flow.gd` durante a regressão48 não integra esses 29 arquivos e não é carregada pelo piloto. Não se declara estabilidade da árvore inteira. `project.godot` continuou com SHA `5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06`, sem restauração/edição. Saves ficam isolados e são removidos; não houve acesso ao progresso pessoal.

`result.json` registra ações, amostras e hashes; `audit_evidence.py` confere os snapshots, PNGs, filme, cadência, foco, pausa e emendas. `audit.json` guarda as verificações e o SHA do filme; `index.json` é o índice desta conclusão. PNGs temporais brutos em `frames/` ficam disponíveis localmente e são ignorados pelo Git; os33 PNGs de emenda, filmes, pranchas e snapshots são artefatos preservados.
