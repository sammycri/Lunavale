# BL-011.04 — Bancada de dois inimigos sobre o Main publicado

O sucessor 03 exige a base do commit `295ee4ec4f564edb5f67cb2bb8ef36f1ce315a14` e o SHA-256 de Main `514a4e2232c2d0bc92e024335f5ca946041a9351a65412033be43b7255e1befa`. A validação confere os bytes e os campos dos ponteiros aprovados da vara e da rede, o SHA dos perfis selecionados e 100 dependências únicas publicadas. No início e antes da desmontagem, também exige que o Main herdado tenha carregado os dois leitores. Os gestos observados aqui continuam restritos à espada.

O [freeze histórico do layout 02](../e1_combat_feedback_layout_20261111/source_freeze02.json) permanece byte a byte. O sucessor confere seu próprio hash e todos os seus 1.420 pins, usando a expectativa de Main da base publicada somente para a entrada de Main. A conferência estática confirmou que essa foi a única divergência em relação às fontes históricas. Os recibos ignorados necessários à bancada podem ser recuperados pelo [checkpoint do layout](../e1_combat_feedback_layout_20261111/checkpoint01/README.md).

| Versão | Diagnóstico |
| --- | --- |
| `pair01.gd.txt` | SHA `d4a32ac1a549f8de65b2939762d59f761cb5072aa83e3310ae64d04b9270f753`. Godot rejeitou a declaração de `namespace` na linha 336 em headless e GPU. [Logs headless](parse_headless01.txt) e [GPU](parse_gpu01.txt). |
| `pair02.gd.txt` | SHA `31f97ed21e1c2eea24014f4bd4fad2fd9315f086d59664415bcf9313c2793b5f`. Corrige o nome da variável e mantém a chave JSON. A validação nativa está pendente. Sua expectativa de Main continua histórica. [Recibo estático](successor02.json). |
| `pair03.gd.txt` | SHA `ee94226f086e82864a6c2b05a6e39b2fdd7774d8b266ae100e1d0c47a6959be7`. Mantém a correção sintática e as rotas, acrescenta o recibo da base a cada caso e exige o estado publicado. [Manifesto da base](release_base03.json). |

Copiar `tests/test_combat_feedback_layout02_pair03.gd.txt` para `tests/test_combat_feedback_layout02_pair03.gd` preservando os bytes e executar em pastas de saída novas a partir da raiz. O valor de `$godot` é o caminho do executável console usado pelo projeto.

```powershell
python tools/run_scoped_candidate.py --godot $godot --script res://tests/test_combat_feedback_layout02_pair03.gd --output res://test-results/e1_combat_feedback_pair03/headless01 --mode headless --timeout 120 -- --only-60
python tools/run_scoped_candidate.py --godot $godot --script res://tests/test_combat_feedback_layout02_pair03.gd --output res://test-results/e1_combat_feedback_pair03/gpu01 --mode gpu --timeout 120 -- --only-60
python tools/run_scoped_candidate.py --godot $godot --script res://tests/test_combat_feedback_layout02_pair03.gd --output res://test-results/e1_combat_feedback_pair03/letal_gpu01 --mode gpu --timeout 120 -- --only-60 --lethal
```

A rota de par espera dois casos e oito PNG gráficos. A rota letal opcional espera um caso e quatro PNG. A falha de colisão visual com o outro inimigo mantém as provas para revisão. O Main normal, seus ponteiros, as fontes históricas e o Git não foram modificados para preparar o sucessor.
