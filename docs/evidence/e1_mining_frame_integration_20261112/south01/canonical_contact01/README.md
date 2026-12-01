# Impacto sul no cobre da campanha

A picareta perdia 3 px de alcance visual quando o herói estava em (1072,464) e mirava ao sul. O aço terminava na linha 478 e a rocha começava na linha 482, com a célula (33,15) selecionada. O dano ocorria sem marca de impacto.

O ajuste de 3 px para baixo move a picareta e as duas palmas juntas no quadro de contato. As poses e o alcance que já funcionavam têm precedência. O apoio e a preparação mantêm o registro original. As duas palmas permanecem ligadas às mangas no impacto e na volta, que começa com metade da extensão. [Medição dos quatro níveis](raster_receipt01.json)

A cena canônica com o leitor da candidata carregado em memória acertou o mesmo cobre por teclado e mouse nos quatro níveis, a 30, 60 e 144 Hz. Cada um dos 24 golpes produziu uma marca em (1073,5;482) na célula selecionada, custo 4, dano esperado e retorno ao repouso. O teste verificou a mesma célula por teclado e mouse nas oito direções, a captura do alvo antes do clique mudar de posição e o retorno à composição original. [Recibo nativo](native_receipt01.json)

Use update_south de run_canonical_south01.py na receita sul. O executor recebe o Godot e o espelho de teste isolado, com base na cena canônica da rodada 12. Ele carrega o ponteiro de ensaio em memória e grava os relatórios no espelho.
