# Revisão 0.2 — interação, animação e profundidade

Esta revisão continua o projeto Godot existente. Não gera executáveis, instaladores ou pacotes de distribuição. Para experimentar a implementação atual, abrir `project.godot` e executar com F5, ou usar `tools/play.ps1`.

## O que mudou

- A pesca acontece no mapa: lançamento, espera, beliscadas, boia totalmente submersa e fisgada com um novo pressionamento. Antecipar ou demorar perde a captura. Soltar o botão é detectado mesmo sobre a interface; segurar não repete fisgadas. O jogador fica parado durante a sessão e pode cancelar. É possível pescar da margem e do cais; a boia sempre cai na água.
- Insetos são capturados diretamente com a rede, em um cone à frente, até 68 unidades, respeitando obstáculos. A rede tem movimento próprio e os insetos batem asas. Não há janela nem prova de timing.
- Caminhar até as bordas das estradas troca o mapa. A chegada fica longe do gatilho de retorno; um intervalo breve evita transições repetidas. O diário e o mapa explicam esse comportamento.
- Casas colidem pela base, árvores pelo tronco e arcos por dois pilares independentes. O personagem pode passar atrás de telhados e copas. A ordem do desenho acompanha a base física, e elementos que escondem o protagonista ganham transparência gradual. O cais é piso: seu deck apoia os pés sobre a água e suas bordas limitam a passagem.
- Os 24 moradores têm identidades gráficas próprias, seis poses por direção em quatro direções e aparecem com sua própria arte nas conversas. Caminham, param, respeitam obstáculos e se voltam para quem se aproxima. O catálogo separa arte, quadros, direções e pivôs da simulação.
- O protagonista tem poses de caminhada, espada, enxada, picareta e regador em quatro direções. As ações de trabalho duram 0,42 s e aplicam o efeito aos 0,21 s, no quadro de contato. O contato da espada ocorre 0,12 segundo após começar o golpe. A troca de mapa cancela o golpe pendente. Os quatro inimigos têm ciclos de seis poses próprias.
- Recursos e minérios exigem linha de visão; não é possível coletar através de paredes. A distância é verificada antes do raio de colisão para evitar trabalho com recursos longe do jogador.
- Texturas e quadros são preparados por mapa; a mudança de região libera os atlases que deixaram de ser necessários, preservando o herói. Uma referência circular nas sessões de pesca foi removida e sua liberação é testada por referência fraca.

## Origem e arquivos de arte

As novas imagens foram produzidas com ImageGen integrado e salvas no projeto. A medição de alpha cria metadados de recorte e pivô; não modifica os PNGs originais.

- [Elenco, identidades, integração e limitações](08_elenco_visual.md); fontes, prompts exatos e manifests em [assets/art/npcs](../assets/art/npcs/).
- [Inimigos: prompt e proveniência](../assets/art/enemies/PROVENANCE.md).
- [Protagonista: ações, prompts e proveniência](../assets/art/hero/PROVENANCE.md).
- [Máquina de estados da pesca](09_pesca_captura.md).
- [Animações de ferramentas e momento do contato](11_animacoes_de_ferramentas.md).

## Verificação desta revisão

Execução na Godot 4.7.2, renderizador Compatibility, em 27/09/2026. As sete suítes de `tools/test.ps1` passaram. Depois da correção final de linha de visão, integração e campanha foram executadas novamente; a otimização equivalente da seleção de recursos também foi coberta pela integração.

| Suíte | Resultado final |
|---|---|
| Estado e persistência | 148 verificações aprovadas |
| Masmorras | 2.424 pisos; 2.400 repetições determinísticas; 200 layouts distintos |
| Geometria | 1.177 verificações: contatos, arcos, cais, conexões, caminhos e chegadas |
| Pescaria | 10.987 verificações: estados, sementes, diferentes passos de tempo, entradas e cancelamento |
| Arte e memória | 8.762 verificações: 24 NPCs exclusivos, quatro direções, quadros, alpha, pivôs, escala e liberação dos caches |
| Integração | 227 verificações da cena real, incluindo ferramentas, paredes, boia no cais, mouse/teclado/controle e saves |
| Campanha | 18/18 capítulos, 1.035 ações, 19,3 minutos simulados; final, continuidade e retomada |

A campanha é percorrida por um controlador de jogador que caminha, usa ferramentas e aciona a interface; não recebe flags de história ou recursos artificialmente. Seu tempo simulado não estima a duração de uma partida humana. Fixtures de integração são separadas desse percurso. Todos os saves de QA usam slots isolados.

O conjunto ativo possui 720 quadros de arte: 576 dos moradores, 24 de caminhada do herói, 24 de espada, 72 das ferramentas e 24 dos inimigos. A verificação de recortes e pixels não certifica perfeição de cadência ou consistência artística.

`tests/render_review.gd` captura o jogo com GPU e produz 11 imagens em `test-results`: boia antes/depois de afundar, profundidade de arco/casa, elenco, inimigos, espada e três ferramentas. As capturas foram inspecionadas. O encerramento espera o áudio liberar suas referências e termina sem avisos de vazamento. Os números de desempenho locais estão em `test-results/render_review.json`.

O relatório da versão 0.1 permanece separado em `08_validacao.md`; seus binários não representam esta revisão.



Amostra local: NVIDIA GeForce RTX 3060 Ti, 13th Gen Intel(R) Core(TM) i5-13400F, 1440×810, 120 frames na vila. Mediana de `_process`: 0.183 ms; p95: 0.222 ms. Mediana de renderização GPU: 0.768 ms; p95: 2.109 ms. Esses tempos não incluem leitura de screenshots e não garantem FPS em outros equipamentos.

O monitor de texturas do motor registrou 368.6 MiB ao carregar deliberadamente todos os NPCs e 208.6 MiB depois de conservar apenas o mapa atual, retornando ao consumo inicial. A diferença de 160 MiB mede o cache controlado neste experimento, não a VRAM total do computador nem uma comparação entre executáveis. A captura da casa confirma transparência de 0,58 depois da transição, mantendo o protagonista visível atrás do telhado.

## Estado de produção

A campanha permanece compacta, com prólogo, 18 capítulos, final e exploração após o final. Esta revisão não a transforma, por si só, em um jogo comercial finalizado. Ainda faltam interiores caminháveis, rotinas sociais entre locais, maior variedade de agricultura e fabricação, eventos e encenação mais elaborados, além de avaliação humana prolongada de animação, equilíbrio e diversão. Os inimigos usam ciclos frontais em três quartos, sem vistas dedicadas para cada direção.

A [matriz de conteúdo](07_conteudo_implementado.md) descreve o que existe no jogo e distingue o conteúdo planejado. Os testes automáticos verificam condições e regressões; não certificam perfeição artística nem funcionamento em todos os aparelhos.
