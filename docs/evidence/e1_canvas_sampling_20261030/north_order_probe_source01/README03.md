# Probe norte — sucessor fonte 03

**Pronto somente como fonte para a coordenação. Godot/parser/headless/GPU não foram executados pelo autor.** Use `handoff03.json` e `source_freeze03.json`.

Os scripts novos são `tests/probe_north_order_main03.gd` e `tests/probe_north_order_gpu03.gd`. Os scripts ativos anteriores 01 (que implementam a fonte 02), o freeze/handoff 02, snapshots, preflight e README anterior foram preservados byte a byte. Diffs e snapshots 03 estão neste dossiê.

Mudança delimitada: aos doze pontos anteriores acrescentam-se centros Y `561.1785278320312` e `1023.1785278320312`, cada um com ±1 ULP F32. Total de 18 posições, mesmas três passagens: normal real do Main, semântico N original preparado01 e clone diagnóstico equivalente (só P32,60/R0,2). São 54 PNGs originais separados, com câmera inteira após a matemática world e mesmo fundo/layout/textos entre modos.

Cada passagem agora registra `F32_calibration_diagnostic_only`: fator escalar 47/56, fator armazenado em Vector2 F32 e os produtos Y de Vector2 para 58f, 60f e 2f obtidos dos metadados reais. Esses valores não alimentam o desenho. O normal continua chamando `Main.draw_character`, e as duas passagens semânticas chamam o Renderer intacto. Não foi criado um novo modelo nem corrigido qualquer metadado publicado.

Os comandos exatos estão no handoff. Entradas para diretórios novos:

```text
--headless --path <original> --script res://tests/probe_north_order_gpu03.gd -- --evidence-root=res://test-results/e1_north_order_probe_20261030/headless03/native
```

```text
--path <original> --script res://tests/probe_north_order_gpu03.gd -- --capture --evidence-root=res://test-results/e1_north_order_probe_20261030/gpu03/native
```

O freeze mantém 72 fontes/artefatos de entrada, incluindo os 52 PNGs originais e o preparado01. O preflight03 de texto/dados confirma 13 condições, inclusive vizinhos F32 e preservação da fonte02; não é parse GDScript. A decisão prática depende do readback GPU, sem presumir igualdade/diferença ou aceitar o clone como fix. Sem Core, arte, normal, save, input, backlog ou publicação alterados.
