# BL-013 — espaço visual no controlador real

Captura controlada de `tests/render_visual_space.gd`, em 20/10/2026. **Pacote pronto para revisão independente**, com 2.819 quadros selecionados,14 PNGs de cena e3 PNGs lógicos de apresentação. [manifest.json](manifest.json) é o índice final, com origem de cada tomada e hashes; os relatórios brutos e suas falhas foram preservados. Não é um único lote contínuo declarado como PASS.

| Tomada selecionada | Atualizações simuladas/s | Quadros a 30 fps | Duração codificada | Relatório de origem |
|---|---:|---:|---:|---|
| [Movimento30](movement_30.mp4) |30|877|29,233s|attempt_02/manifest.json|
| [Movimento60](movement_60.mp4) |60|868|28,933s|retry_60.json|
| [Movimento144](movement_144.mp4) |144|866|28,867s|attempt_02/manifest.json|
| [Pesca](fishing_60.mp4) |60|208|6,933s|attempt_02/manifest.json|

Cada percurso selecionado completou26 waypoints, quatro pressões de parede, a travessia do arco nos dois sentidos e 2 s de pressão contra a margem. Nenhum quadro selecionado teve corpo fora do chão caminhável ou origem fracionária de câmera. O foco de corpo e lançamento permaneceu dentro da banda central registrada. Casa e copa chegaram à opacidade 0,28; o herói continuou visível. Os 8 PNGs de movimento 60 estão sem modal e têm seu SHA conferido, incluindo a margem. As duas imagens extras do vão são cópias byte a byte de quadros originais da ida e da volta.

Na pesca, o toque real em **Usar** iniciou o lançamento, a soltura armou a recolha e um novo toque após a mordida capturou o peixe. Energia 100→97 foi medida imediatamente antes de avançar o relógio; depois voltou a 100 pela regeneração normal. Nenhum método de sucesso ou timer da sessão foi chamado diretamente.

## Seleção e interrupções

O lote02 manteve fontes estáveis, mas seu percurso60 entrou no menu de pausa após `APPLICATION_FOCUS_OUT` real. Esse percurso foi substituído explicitamente pelo [retry 60](retry_60.json), com **62 checagens aprovadas**. Não se deve apresentar o lote02 como 149 PASS: suas duas falhas continuam em [attempt_02](attempt_02/manifest.json).

No retry final, o quadro 275 registra outra perda de foco. A própria janela recuperou foco nativo e o Driver ativou **Continuar** pelo teclado. A posição antes/depois foi exatamente a mesma; o harness sincronizou as teclas soltas. A recuperação durou 244 ms de relógio real, durante os quais a simulação não avançou. O vídeo conserva o quadro de pausa, mas não codifica essa espera como filmagem em tempo real. Nenhuma regra de lifecycle foi desativada.

30 Hz foi capturado em primeiro plano.144 Hz e pesca são fixtures independentes reabertas depois da interrupção do lote 02: receberam `InputEvent` sintético no viewport enquanto a janela estava em segundo plano. O foco lógico de toque foi configurado na preparação da fixture; **isso não é prova de foco do sistema operacional, entrada humana física ou ergonomia**. Esses trechos verificam render, controlador, callbacks e enquadramento. O estado de foco consta em cada quadro. A retomada 60 e as suítes próprias de toque/lifecycle são evidências separadas.

As fontes de runtime e arte são idênticas entre as tomadas selecionadas e não mudaram durante nenhuma delas. Só o harness mudou entre os relatórios, para selecionar a repetição e registrar a recuperação. `touch_controls.gd`: `65d1c43887955bb053c0ca48e44a5c0d23bc9f7017945eac20e943ccb500caa7`. Os demais hashes estão no índice; [hashes.json](hashes.json) cobre os artefatos. [assemble_evidence.py](assemble_evidence.py) recompõe o índice e verifica contagens do vídeo, hashes e seleção, sem desenhar ou editar imagens.

## Protocolo e isolamento

A cena é `scenes/main.tscn`: controlador, câmera, desenho, HUD, toque, colisão, pesca e sinais reais. A navegação do título usa Tab/Enter. Cada percurso recebe uma única posição inicial declarada; os deslocamentos seguintes vêm de eventos de teclado pelo `real_input_driver.gd`, sem reposicionar o herói entre etapas. A pesca usa eventos de toque no botão **Usar**, solta o primeiro toque, aguarda a mordida real e envia um novo toque.

O cenário desta instância usa os cinco PNGs selecionados no piloto 010, mas recebe **os contatos de produção de `space_v1`**, pelo `ValeVisualPropCatalog` e `world.add_visual_prop`. A projeção de chão das construções tem 48 px nativos de profundidade: uma definição autoral, não uma medição 3D. O terreno 010 entra por `world.set_visual_terrain`. Recursos, marcadores, portais e saídas desta instância são removidos para isolar contato e enquadramento. A posição dos NPCs disponíveis na fixture de lago fica fora de quadro; isso não testa rotinas. Os mapas de produção e o estudo 010 não são alterados.

Cada ensaio começa em um jogo novo isolado às 08:00. O harness usa um diretório de save exclusivo e o remove ao terminar; nenhuma leitura ou escrita do save pessoal é necessária. A área segura 40/24/28/20 é uma fixture lógica, não a medição de um aparelho. O teardown acompanha a liberação da cena e do áudio.

## Apresentação física medida

| Janela física efetiva | Render target lógico | Transformação final | Faixas por lado |
|---|---|---|---|
|960×540|960×540|1×, origem0/0|0/0|
|1440×810|960×540|1×, origem240/135|240px horizontal /135px vertical|
|1920×1080|960×540|2×, origem0/0|0/0|

O getter de produção `local_to_display_transform()` acompanha essa apresentação. `CanvasItem.get_screen_transform()` sozinho retornava 1× e não era a medida correta. Os três PNGs são idênticos no render target lógico: a transformação final altera sua apresentação física, não o desenho lógico. A prova mede janela/transformações reais; não é uma captura fotográfica do desktop nem validação de notch de um aparelho.

## Medições registradas

- Pressões nas paredes norte/sul da casa e oficina, contorno lateral e percurso contínuo atrás delas e da copa; arco nos dois sentidos; pressão durante 2 s na margem.
- Atualizações fixas de simulação a30,60 e144 Hz, gravadas a 30 fps. Esses valores não são um benchmark; a144 Hz a captura alterna 4/5 atualizações por quadro.
- Origem inteira do canvas, corpo caminhável, corpo e envelope de lançamento dentro da banda central; opacidade do objeto que encobre o herói.
- Janela solicitada960×540,1440×810 e1920×1080: tamanho físico efetivamente recebido e transformações reais de apresentação. PNGs são o render target lógico original; faixas são calculadas pelas transformações, não uma fotografia do desktop.
- Hashes das fontes de runtime, harness e fontes selecionadas antes e depois. Mudança no intervalo invalida o lote como evidência da versão final.

## Limites

O estudo não demonstra descoberta por uma pessoa, progressão da campanha, rotina de NPCs, desempenho em dispositivos móveis, exportação ou substituição do acervo de todos os mapas. Usa escala global 47/56 com raster quantizado; não preserva cada pixel nativo como 1:1. MP4 usa compressão H.264/yuv420p; os PNGs originais são a referência de raster, e o filme serve à revisão temporal. O poço é um prop físico nesta fixture, sem serviço novo na campanha. A árvore continua ornamental. A borda escura fora do mapa é um limite de apresentação de desenvolvimento; a composição regional permanece trabalho posterior. O estudo não aprova os ciclos antigos do herói/NPCs ou o kit completo de produção. A imagem do piloto010 e suas evidências anteriores permanecem intactas.
