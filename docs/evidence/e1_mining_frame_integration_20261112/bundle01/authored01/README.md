# Superfícies autorais de cobre no ensaio da picareta

A montagem usa o cobre 1×1 de `small_family02/copper/take01` e o cobre 2×2 de `large_family01/copper_2x2/take02`. As cópias das definições mantêm o ID, o caminho do PNG, os polígonos e todas as âncoras. O único campo alterado é `fixture: true`, exigido pelo leitor de ensaio para uma variante pendente. A [origem e os hashes](source_receipt01.json) incluem os PNGs originais, as cópias JSON e os pixels canônicos.

| Reserva | Canvas nativo | Raster no jogo | Chão nativo | Ordenação nativa | Impacto nativo |
| --- | --- | --- | --- | --- | --- |
| 1×1 | 40×40 | 34×34 | (20, 26) | (20, 30) | (20, 15) |
| 2×2 | 80×80 | 67×67 | (40, 45) | (40, 67) | (40, 32) |

O formato das [superfícies](fixture_surfaces01.json) é o mesmo da bancada anterior. O [manifesto de ensaio](fixture_bundle01.json) mantém as referências históricas de perfil, cabeças e extensões. Sua única troca é a referência às superfícies. O novo despacho privado pode reaproveitar só essa referência com sua família atual.

## Retorno do gate

As 21 verificações nativas passaram. Ambos os PNGs importados e as variantes compilaram com os pixels esperados. A pequena autoral também passou no leitor de superfícies ao lado da 2×2 histórica. Com a 2×2 autoral, o leitor atual chegou à verificação de identidade do oeste e devolveu `west_follow_surface_identity`, porque o ajuste de contato continua restrito ao ID e ao caminho da bancada leste. O leitor de produção devolveu `manifest_review_state` para o manifesto pendente. O compilador de publicação também recusou os dois fixtures. [Relatório nativo](native01/report01.json) · [Registro de execução](native01/run_record01.json)

O despacho privado precisa validar explicitamente o novo vínculo do oeste e provar o impacto nos percursos com arte autoral. A prova acima cobre a montagem e as recusas esperadas. Os PNGs originais, o Main e o leitor compartilhado permaneceram intactos.

## Reprodução

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/authored01'
python -B "$work/prepare_authored_surfaces01.py"
python -B tools/run_scoped_candidate.py --godot $godot --script "res://$work/test_authored_surface_gate01.gd" --mode headless --timeout 100 --output res://test-results/e1_authored_surface_gate_replay01
~~~

O teste registra o comportamento do leitor histórico identificado em `pins_before` e `pins_after`. Precisa das texturas já importadas.
