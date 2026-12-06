# Como medimos o desempenho

As medições principais usam o projeto na cena normal, Godot 4.7.2 em modo Compatibility, Windows, Intel Core i5-13400F, NVIDIA GeForce RTX 3060 Ti e driver 616.92. A janela lógica tem 960 × 540. O áudio usa a saída de teste e a sincronização vertical foi desligada. A execução acontece em uma área de trabalho privada criada só para o processo de teste. A área de trabalho do usuário permanece a mesma. No levantamento inicial de imagens também usamos um servidor X virtual com renderização por software no Linux.

O [ensaio](paisagem.gd) percorre sete regiões. Ele prepara o dia 1 e, em cada região, fixa o relógio às 10h e depois às 21h. O protagonista permanece no ponto registrado no relatório. Os demais elementos, inclusive os moradores, continuam a se atualizar. A campanha recebe um passo de 1/60 s. Em seguida aguardamos o desenho do quadro. O intervalo registrado em `frame_ms` cobre a atualização, a passagem pelo laço da engine e o desenho. `update_ms` cobre apenas a atualização da campanha. O tempo de CPU de renderização, o tempo de GPU, os desenhos e a memória de texturas vêm dos monitores do Godot. Os tempos incluem custos diferentes e podem se sobrepor. Os números não devem ser somados.

## Antes das mudanças

Cada vista teve 120 quadros de aquecimento e 600 de medição. Repetimos o percurso três vezes, sempre com processo e progresso novos. A tabela apresenta a mediana entre as três rodadas para cada percentil, exceto a coluna “maior quadro”, que conserva o pico absoluto das três. As medições estão em milissegundos, salvo indicação da coluna. [Resumo e condições](gpu_antes.json) · [Rodada 1](gpu_antes_1.json) · [Rodada 2](gpu_antes_2.json) · [Rodada 3](gpu_antes_3.json)

| Região | p50 | p95 | p99 | maior quadro | CPU atualização p95 | GPU p95 | desenhos p50 | texturas MiB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| farm-dia | 5,03 | 7,52 | 8,42 | 10,66 | 2,48 | 0,66 | 420 | 349,76 |
| farm-noite | 7,18 | 11,30 | 33,05 | 343,67 | 5,90 | 0,69 | 419 | 349,76 |
| town-dia | 8,83 | 12,37 | 36,95 | 101,16 | 6,59 | 0,75 | 323 | 377,45 |
| town-noite | 7,41 | 11,88 | 45,02 | 372,24 | 6,13 | 0,79 | 319 | 386,18 |
| lake-dia | 11,52 | 20,18 | 42,33 | 98,56 | 14,16 | 0,91 | 505 | 369,35 |
| lake-noite | 11,17 | 19,53 | 42,35 | 379,99 | 13,40 | 0,97 | 529 | 369,35 |
| forest-dia | 6,82 | 10,82 | 30,61 | 101,76 | 3,63 | 0,77 | 540 | 371,20 |
| forest-noite | 6,89 | 11,25 | 24,03 | 366,97 | 4,62 | 0,80 | 540 | 371,20 |
| stone-dia | 9,39 | 14,91 | 29,61 | 122,23 | 8,44 | 0,71 | 314 | 391,69 |
| stone-noite | 9,99 | 15,32 | 41,27 | 337,90 | 9,54 | 0,76 | 313 | 393,93 |
| grove-dia | 7,81 | 12,15 | 28,74 | 86,77 | 5,18 | 0,76 | 347 | 381,90 |
| grove-noite | 7,61 | 12,41 | 37,63 | 326,66 | 5,45 | 0,81 | 345 | 393,23 |
| marsh-dia | 10,82 | 19,18 | 47,23 | 87,76 | 11,37 | 1,22 | 981 | 392,06 |
| marsh-noite | 10,45 | 17,81 | 32,85 | 300,25 | 10,38 | 1,27 | 987 | 373,95 |

São 25.200 quadros medidos, mais 5.040 de aquecimento. Há variabilidade de uma rodada para outra e processos de pesquisa em execução no computador. O orçamento inicial da E5 é de 16,67 ms por quadro para alcançar 60 fps. Na mediana das rodadas, o percentil 95 supera esse valor no lago e no brejo. Os picos nas outras regiões também importam. A troca súbita do horário provoca movimento simultâneo de moradores. Isso motiva um ensaio adicional de atribuição de custos. O tempo gasto na primeira entrada em uma região fica fora desta tabela e precisará de uma medida própria. O teste usa um computador de mesa. Não estabelece o desempenho em outros aparelhos.

## Reproduzir

Na raiz do projeto, defina `$godot` com o caminho para a versão 4.7.2 do editor padrão. A [execução gráfica isolada](capturar_windows.py) requer Python 3.9 ou superior com `pywin32`. A API [CreateDesktopW](https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-createdesktopw) cria a área privada. A propriedade [lpDesktop](https://learn.microsoft.com/en-us/windows/win32/api/processthreadsapi/ns-processthreadsapi-startupinfow) a associa apenas ao processo filho. O teste cria um perfil descartável e fecha a área ao terminar. A saída de medição fica na pasta temporária especificada.

```powershell
$base = 'docs/evidence/e8_festivais/base'
$saida = Join-Path $env:TEMP ('lunavale-perfil-' + [Guid]::NewGuid().ToString('N'))
$medidas = @()
foreach ($rodada in 1..3) {
    $pasta = Join-Path $saida "rodada-$rodada"
    python -X utf8 "$base/capturar_windows.py" $godot "res://$base/paisagem.gd" $pasta --longo --medir
    if ($LASTEXITCODE) { throw 'Falha durante medição' }
    $medidas += Join-Path $pasta 'medicoes.json'
}
python -X utf8 "$base/resumir_medicoes.py" @medidas --out "$saida/resumo.json"
```

Sem `--medir`, o ensaio captura duas imagens por horário, uma na câmera do jogador e outra na dimensão do mapa. Sem `--longo`, o ciclo usa 35 quadros de aquecimento e 120 amostras. Com `--detalhe`, uma [cena instrumentada](tempos.gd) separa componentes da atualização. Os números dessa variante servem para explicar os picos, pois os contadores adicionais têm custo próprio.

## Critérios técnicos

- A [orientação de otimização do Godot](https://docs.godotengine.org/en/stable/tutorials/performance/general_optimization.html) recomenda localizar o trecho que restringe o desempenho e medir novamente depois da alteração. Nesta campanha acompanhamos a duração total, a duração de atualização, o tempo de GPU e o maior quadro.
- O Godot [conserva os comandos de desenho](https://docs.godotengine.org/en/stable/tutorials/2d/custom_drawing_in_2d.html) até que o objeto solicite nova renderização. Usar essa separação para partes estáticas e animar apenas o que se move.
- A [documentação de GPU](https://docs.godotengine.org/en/stable/tutorials/performance/gpu_optimization.html) explica o custo de preencher várias camadas transparentes. Nos testes de vegetação e luz, medir a cena mais cheia e as bordas em que as copas se sobrepõem.
- A [orientação de luz e sombra 2D](https://docs.godotengine.org/en/stable/tutorials/2d/2d_lights_and_shadows.html) distingue o custo dos filtros de sombra e as alternativas emissivas. O protótipo de luz precisa preservar contorno, cor do material e direção da fonte. A escolha entre recursos de luz da engine e texturas preparadas dependerá das capturas e do custo real.
