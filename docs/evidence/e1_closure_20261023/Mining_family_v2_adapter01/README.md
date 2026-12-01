# Adapter v2 parcial — coleção starter de revisão

Entrega de fonte, **aguardando QA independente antes de parse/testes pela coordenação**. Nenhum motor ou desktop foi executado nesta autoria. Não representa suporte 8×4 concluído.

`scripts/review/mining_family_v2.gd` herda o reader v1 congelado. A entrada positiva é `configure_starter_collection(raw, resolver)`; `load_starter_collection(path, sha, resolver)` valida a entrada JSON por pin explícito, sem configurar implicitamente outra instância. A coleção nova é `assets/art/action_v6/mining_lunavale_family01/starter_sources01.json` (oito starters, 40 IDs explícitos, 41 fontes usadas). Os PNGs e os clips pendentes permanecem literais; nenhuma flag do fixture foi promovida. O gate master visual, inventário02, manifesto03 e oito pares fixture/Main estão pinados.

**Perfil completo indisponível:** `validate_profile_v2`, `configure_family` e `publication_gate_v2` recusam a coleção por `incomplete_tiers`. Mesmo quatro mapas artificiais de aliases não passam: `complete_family_review_contract_unavailable`. Não há recibos/contratos de upgrades, perfil pending completo, assembler de tiers ou dispatch. Os métodos estáticos herdados sem sufixo são métodos históricos v1; não são entradas v2. Nenhum catálogo os chama para este material.

## Contratos e composição

O mapa explícito liga cada `view_id` a direção, chave e dataset corporal; não interpreta prefixos. O adapter confere a assinatura contra fixtures aprovados e inventário, mantendo N48×64/P23,58 e ausência de `segments`, crops variáveis das diagonais, arestas por chave, corpo, registro, giro, profundidades e flags secundárias. As fontes byte/SHA e RGBA8 canônico são verificadas pela função v1 existente. O índice de pixels também tem pin próprio da coleção montada a partir dos PNGs: um chamador não pode trocar simultaneamente textura e hash esperado. A decisão de template usa apenas `OS.has_feature("template")`; esta entrega não a certifica em plataforma alguma.

Todos os valores precisam ser dados JSON, com números finitos. Igualdade numérica compara escalares exatamente antes de percorrer arrays/objetos; `3.0` e `3` representam o mesmo valor JSON. Geometria que exige inteiros passa adicionalmente por integralidade exata antes do decode. Não se arredonda um crop/anchor fracionário, nem se aceita `false` como `0`. A tolerância de fase herdada só valida o clock existente; os dados do clip não são reescritos. O clock continua no v1, inclusive o snap de 1 ns já existente.

O acoplamento interno ao v1 é deliberado: configuração preenche `_family_ready`, `_family_id`, `_profile`, `_clips`, `_equipment`, `_textures`, `_hashes`, `_pixel_hashes`. A captura herdada cria o subtipo por `get_script().new()` e usa `_captured`, `_intent`, `_direction`, `_clip`, `_views`. `capture` do v2 apenas recusa outra ferramenta/tier e delega a `super.capture`; `snapshot`, relógio, `resolve`, textura e partição permanecem herdados/compartilhados. Nenhum código de desenho foi copiado. A equivalência ao decode/prepare direto dos fixtures precisa ser demonstrada pelo teste proposto, ainda não executado.

`invalidate_review()` limpa todos esses campos. Uma tentativa de reconfigurar token já configurado o invalida e recusa; uma chamada à API de perfil completo também o limpa antes da recusa. Capturas privadas previamente entregues continuam independentes do catálogo, como no contrato v1. Para revogar uma captura, a própria instância é invalidada; ela então não resolve mais. Não existe retorno silencioso à coleção anterior ou ao starter de outro tier.

## Testes propostos para a coordenação

Novo `tests/test_mining_family_v2_starters.gd`: entrada CLI explícita, diretório de saída novo e limitado a `res://test-results/`. Usa ImageTexture dos bytes PNG nativos em memória, sem Main/save ou alteração de arte. Isso evita depender de importações locais para este teste CPU; não substitui teste de textura importada real/PCK, GPU ou plataforma.

Positivos: JSON real; oito capturas do subtipo; 40 comparações com decode/prepare/partição diretos dos fixtures pinados; N48×64/segmentos ausentes/flags literais; resolução total das fontes; imutabilidade e clocks30/60/144/1µs. Negativos: versões/tiers/40IDs/pins, corpo/origem/giro/flags, crops/pegas/arestas/segmentos, NaN/INF/Callable, índices de fontes e pixels, textura adulterada (inclusive com hash esperado também trocado), textura ausente e invalidação após configuração válida. Os upgrades artificiais aparecem somente como um dicionário negativo em memória, nunca como arquivos/arte aprovada.

Após QA da fonte, a coordenação pode executar:

```powershell
<godot> --headless --path . --check-only --script res://tests/test_mining_family_v2_starters.gd
<godot> --headless --path . --script res://tests/test_mining_family_v2_starters.gd -- --collection=res://assets/art/action_v6/mining_lunavale_family01/starter_sources01.json --collection-sha=74bd47b08422bb42d710c789fe703b4be419827e98297cffc6fe63fdedda554a --evidence-root=res://test-results/mining_family_v2_starters01
```

Parse limpo e resultado CPU continuam pendentes até a coordenação executar. O diretório de evidência deve ser novo em uma repetição. O relatório não aprova arte, tier novo, contato, rig, família completa ou publicação.

Permanecem intocados: reader v1, SemanticMotion/Renderer, Main, catálogos, ponteiro/perfil normais, helpers/harnesses e todos os PNGs/fixtures/gates anteriores. O assembler próprio só criou a coleção metadata; seu recibo fixa os inputs antes/depois. A etapa seguinte do adapter completo depende dos upgrades reais, seus gates e do contrato 8×4; não deve ser inferida deste corte.
