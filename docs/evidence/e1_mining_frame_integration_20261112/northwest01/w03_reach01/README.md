# Prova da faixa W03 no controlador conjunto

A matriz usa 35 posturas no mesmo cobre 2×2 do piso procedural de semente 82424. Inclui os 12 cantos da faixa, os três golpes W03 já verificados e os 20 vizinhos cujo gesto precisa permanecer intacto. Cada postura roda com as quatro picaretas, os dois contornos e passos de simulação de 30, 60 e 144 Hz. [Matriz de posições](cases01.json)

Os pontos dos cantos foram deslocados 0,002 px para dentro dos limites para compensar o arredondamento de Vector2 e a tolerância da caminhada. A testemunha do raster é a mesma da posição de canto. Dois cantos do alcance de quatro pixels têm 49 pixels visíveis da cabeça da ferramenta. Os demais cantos e as três posições originais têm 50.

O teste anda por teclado, congela a célula (29, 12), executa a ação e verifica uma única cobrança, dano, recompensa e marca. A pose consultada pelo controlador deve corresponder à pose preparada pelo leitor, com as três camadas de arte resolvidas. Os vizinhos são comparados quadro a quadro com o gesto anterior. Nas correções, o teste confere ausência de contato visível na preparação e no recolhimento. Depois de cada golpe, a bancada recompõe o minério e o progresso privados para repetir a transação no mesmo piso.

O executor cria uma cópia com scripts, testes e documentos gerados localmente. Os recursos, as importações Godot já disponíveis e as evidências dos outros sistemas são lidos do projeto original. O ensaio roda sem janela, importação ou exportação. Os arquivos gerados pelo controlador conjunto e os recibos ficam na pasta da execução em `test-results/e1_nw_w03_joint01`.

## Executar

```powershell
python -B docs/evidence/e1_mining_frame_integration_20261112/northwest01/w03_reach01/run_w03_joint01.py --godot '<Godot console>' --label conjunto01
python -B docs/evidence/e1_mining_frame_integration_20261112/northwest01/w03_reach01/archive_w03_joint01.py conjunto01 --evidence
```

A opção `--pilot` roda apenas starter nos 12 cantos, nos três pontos originais e no vizinho imediatamente anterior ao primeiro vão. A opção `--stage-only` prepara o controlador e os pinos para revisão. O modo `--rehearse-private` verifica o executor com o precursor local e recebe recibo separado.

## Resultado integrado

O controlador conjunto passou os 840 golpes com os três atlas importados pelo Godot. Foram 288 golpes nos cantos, 72 nas posturas originais e 480 nos vizinhos, com 71.692 verificações e 14.000 eventos de teclado. Os relatórios dos oito processos coincidiram com os do precursor sob os novos pinos do leitor e do controlador. A execução usou o perfil candidato em uma cópia isolada. Os 14 vãos autorais da célula (30, 11) estão fora desta matriz. [Recibo integrado](joint01_report01.json) · [Pacote de fontes e recibos](joint01_archive01.zip)


## Faixa e inspeção na mina

O [laudo de raster](envelope01/guard01.json) delimitou três intervalos de posição relativos ao contorno da pedra. Em 1.095 posições verificadas, o aço manteve a marca e a pegada. O ensaio por teclado repetiu os [12 cantos](envelope01/native_probes01.json). O [pacote offline](envelope01/raster_and_probes01.zip) conserva a busca de posições e as recusas.

A [captura do controlador conjunto](../../northeast01/continuous02/reach01/joint01/native01/noroeste_borda_2x.png) verificou 31 quadros de uma ação na borda. O vértice de contato aparece na célula escolhida. O arco ainda se lê para a esquerda quando a massa está acima e à direita do herói, então a direção percebida continua em acabamento. O [laudo dos 14 vãos da célula (30, 11)](residual_30_11.json) permanece separado da borda que passou nos 840 golpes.
