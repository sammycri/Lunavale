# Comparação dos pixels importados

A primeira bancada GPU comparou RGBA bruto e importado inclusive onde o alfa é zero. O importador de Godot usa compressão sem perda e `process/fix_alpha_border=true` nas 88 fontes. A [análise dos dados importados](import_pixel_cause01.json) encontrou 239.860 pixels com RGB oculto diferente, zero deltas de alfa e zero deltas nos pixels visíveis.

A bancada 02 exige alfa idêntico em todos os pixels e RGB idêntico em todo pixel visível. O código de produção, o PNG original, o perfil e os parâmetros de importação continuam intactos. O resultado anterior e a classificação de cada textura permanecem preservados.

A bancada 02 fixa a versão do leitor em `6705beba`. Para o leitor com preparação por vista, use `tests/test_net_descent_profile01.gd` com o perfil e o SHA do [novo ensaio](../e1_net_descent_review/README.md).

```powershell
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_motion_family_candidate02.gd --output res://test-results/e1_net_normal_support_gpu02 --mode gpu --timeout 180
```
