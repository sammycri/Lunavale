# Enxada completa: metadados de canvas64, etapa02

Perfil02 preserva o conjunto completo32, normalizando somenteW/NE/NW/SE/SW por um recorte fixo de metadados[8,0,64,64]. ESN permanecem literalmente iguais ao prepared01, incluindo norte pivô58/registro0. Não houve execução Godot, alteração de arte/Core/normais, exportação ou publicação.

- [Perfil02](../../../assets/art/action_v6/hoe_family02/full_review02/profile_prepared02.json), [freeze02](../../../assets/art/action_v6/hoe_family02/full_review02/source_freeze02.json).
- [Builder](prepare_normalized_family02.py), [recibo com cinco provas completas](normalization_receipt02.json), [derivação do harness e invariantes](derivation02.json).
- [Harness02](../../../tests/test_hoe_family_integrated02.gd): cópia byte a byte dofec5… com apenas três substituições de caminho — perfil, freeze e self. Os29métodos restantes são literais; só `_hashes` contém a troca do próprio caminho. Nenhum oráculo de energia/phase/key/input/save/guard/captura mudou.

52PNGs e todas as entradas de equipamento ficam com os mesmos bytes/pins;32bindings de direção/material e todos os relógios/frames/status da fonte são preservados. Nas cinco vistas,55poses/165layers passam pelo normalizador548c… já revisado:170vetores relativosF32 conservados bit a bit, registro inalterado, alpha não zero totalmente retido. Nenhum bbox, retarget, re-encoding ou deslocamento por frame. A nova metadata explicita que os status aprovados vieram das fontes32 e não substituem a validação do novo raster.

O freeze possui75entradas verificadas, preservando todo o freeze anterior e acrescentando prepared01/freeze01, utilitário e parecer, novo builder, recibo, perfil e harness. O manifesto normal é medido por execução e excluído dos pins imutáveis, pois uma eventual ativação coordenada muda esse arquivo. Prepared01/freeze01/harness01 permanecem intactos; o histórico288casos/32GPU pertence ao raster antigo.

## Próxima execução, somente após revisão dos dados

Nenhum PNG novo precisa de importação. Compilar/validar script02 e começar pelo candidato em memória, com previewfalse:

```text
--headless --path <original> --script res://tests/test_hoe_family_integrated02.gd -- --mode=candidate --evidence-root=res://test-results/e1_hoe_full_normalized_20261030/headless01/native
```

Matriz padrão288casos lógicos, oito direções×quatro materiais×três rates×três condições, dois ciclos e sete guardas representativos. GPU integrado32valid60Hz usa saída nova e argumentos:

```text
--mode=candidate --capture --conditions=valid --rates=60 --capture-rates=60 --evidence-root=res://test-results/e1_hoe_full_normalized_20261030/gpu01_valid32/native
```

Produção não é executável ainda: esse modo exige manifesto normal idêntico ao perfil preparado e não injeta. Sem ativação nesta etapa. Este02 deixa norte no estado original para preservar a sequência da investigação; o próximo03 dependerá do gate de ordem de arredondamento/representaçãoN. A coordenação mantém bloqueada a publicação até resolverN, revisar laços GPU no mesmo pé/câmera e completar os gates e regressões exigidos.
