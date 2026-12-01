# V3 fonte02 — correções antes da execução

Fonte01 preservada byte a byte em baseline_v01 e diferenças estruturadas neste dossier. Nenhuma fonte v1/v2/normal foi alterada.

O canvas do gate03 é o atlas inteiro (E/S200×56, N240×64), e não o tamanho local de um crop. O reader agora confere todos os rects contra o canvas declarado e esse canvas contra a textura real resolvida. P/S, rects, edge, segments, corpos e relógios permanecem literais.

O teste esperado não usa mais `token.phase_for_elapsed` nem `V3.timing`. Fase/chave/contato/duração vêm do JSON da fixture pinada; token é o objeto sob teste. Teste novo ClockMutant injeta quatro defeitos separados (fase/chave/contato/duração), que o oráculo precisa rejeitar. As mutações são exclusivamente de teste, sem arte/gate real novo.

Perfil17pares reais: `assets/art/action_v6/mining_lunavale_family02/pilots_partial01/profile_pending01.json` SHA `bcf2031f2698fefeae1d8b8b0e6acdd0cf2d429e713478dc14dd756ec3d1b1bf`. São8starters +9upgrades E/S/N,85bindings; completo/publicação continuam falsos. Usa o bytesgate638359… e os contratos nativos03 reais. O perfil8anterior continua imutável.

ROOT após source QA:

```
Godot --headless --path . --script res://tests/test_mining_family_v3.gd -- --profile=res://assets/art/action_v6/mining_lunavale_family02/pilots_partial01/profile_pending01.json --profile-sha=bcf2031f2698fefeae1d8b8b0e6acdd0cf2d429e713478dc14dd756ec3d1b1bf --evidence-root=res://test-results/mining_v3_pilots_CPU02
```

Nenhum Godot/GUI/serviço foi executado pelo autor. A montagem Python e as verificações de dimensões reais não são aceite do reader nem das artes.
