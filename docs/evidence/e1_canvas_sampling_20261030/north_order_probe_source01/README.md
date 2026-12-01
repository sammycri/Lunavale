# Probe norte — ordem F32 no desenho (fonte 02)

**Pronto para a coordenação importar/validar e executar. O autor não executou Godot, parser, headless ou GPU. Não é correção, playtest ou publicação.**

Use `handoff02.json` e `source_freeze02.json`. A preparação preliminar 01, seus pins e as cópias textuais continuam intactos; os arquivos ativos dos dois scripts agora correspondem à fonte 02. As cópias atuais têm sufixo `.source02.txt`.

## O que é desenhado

O nó isolado herda Main, mas substitui `_ready` e `_draw`, não chama `Main._ready` e desliga processamento/input. Ele não cria mundo, câmera jogável, interface, música, transações ou save. A ArtLibrary normal fornece o sample `hero/idle/up/phase0` real.

Em cada caso, três passagens usam exatamente o mesmo `Vector2` de pés e a mesma translação inteira do nó:

1. **normal**: `super.draw_character` do Main corrente, idle norte, fase 0, altura 47, ferramenta vazia.
2. **original_semantic**: `SemanticRenderer.draw` corrente, sample Up fase 1 do preparado original `4e8ddc…`, com equipamento starter real e ferramenta oculta.
3. **equivalent_metadata_candidate**: o mesmo sample clonado em memória, alterando somente pivot para `(32,60)` e registration para `(0,2)`. Layers, canvas, sockets, origem da ferramenta, contato, dataset, fase e equipamento permanecem iguais. A preparação do Renderer deve aceitar o clone; isso não presume equivalência raster nem aceita um fix.

O normal conserva P `(32,60)` / R `(0,2)`; o semântico original conserva P `(32,58)` / R `(0,0)`. Uma reprodução da expressão de retângulo do Main é registrada **somente como diagnóstico**; ela não desenha o normal. A autoridade do desenho normal é a própria função Main, e a do desenho semântico é o próprio Renderer.

A câmera é uma translação inteira aplicada ao nó **depois** da matemática world das funções de produção. Os pés não são arredondados nem convertidos para tela antes do desenho. Fonte, plano de fundo e textos são idênticos entre passagens de cada caso; o modo aparece apenas no nome do PNG e no JSON. Não há crop, reconstrução, relocalização do herói ou ferramenta de gameplay.

## Casos e saída

Quatro Y centrais: `115.1785659790039`, `449.1785583496094`, `688.4375`, `290.375`; cada um com o anterior e o seguinte representáveis em F32. X é `225.25`. Total: 12 casos, 36 PNGs originais 480×320 na execução GPU.

O relatório registra os metadados efetivos da ArtLibrary, sample original e clone, comandos/retângulos preparados, pés F32, translação/canvas, hashes de PNG e RGBA8 anterior à codificação. Registra três diferenças observadas por caso com quantidade de pixels e bbox. Não exige que qualquer par seja igual ou diferente. Headless é apenas preparação/metadados; só GPU pode confirmar o efeito raster.

O freeze contém os 52 PNGs do perfil, preparado 01, idle norte e catálogos normais, dependências centrais e os dois scripts: 72 pins medidos antes/depois. O manifesto semântico não é instalado, nem em memória. Não há acesso a save pessoal ou chamada ao Game. Não se promete fechamento recursivo de todos os imports do Main.

`source_identity_readonly01.json` confirma alpha e RGBA **visível** iguais nas fontes de repouso/fim. RGBA bruto difere apenas em pixels totalmente transparentes; isso não é evidência de salto raster nem justifica editar as fontes.

## Executar pela coordenação

Os arrays exatos estão em `handoff02.json`. Diretórios precisam ser novos.

```text
--headless --path <pasta original> --script res://tests/probe_north_order_gpu01.gd -- --evidence-root=res://test-results/e1_north_order_probe_20261030/headless02/native
```

```text
--path <pasta original> --script res://tests/probe_north_order_gpu01.gd -- --capture --evidence-root=res://test-results/e1_north_order_probe_20261030/gpu02/native
```

Não houve alteração de Core, pivô normal, fonte N, PNG, catálogo, backlog ou perfil publicado. `static_preflight02.json` verifica somente texto/dados e os vizinhos F32 (13 checks sem falhas); não é um parse GDScript nem execução nativa. A próxima decisão depende da observação dos PNGs/relatório GPU.
