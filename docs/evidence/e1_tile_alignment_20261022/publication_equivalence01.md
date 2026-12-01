# Equivalência da promoção de metadados

22/10/2026. Harness de autoria da integração; execução nativa feita pelo root. **PASS: 11.947 verificações, zero falhas**, com fontes antes/depois estáveis. Esta nota registra equivalência de dados/resolver e não constitui QA artístico independente.

| Artefato | SHA-256 |
| --- | --- |
| `publication_equivalence01.gd` | `b748e18f319bc7be9fa08181e08815a7457359d03da6cd8c4fdb921060032571` |
| `publication_metadata_plan01.md`, ordem corrigida | `0854045e97acf2102fd4f16cb7e19f93728c492ee7c259b8bb6d26ca2abda786` |
| `test-results/tile-resource-20261022/ew01_publication_equivalence/report.json` | `cadbe29b955f847f991b20984597920cbb47365e726d2553a5f67fced0e26cb6` |
| `.local-checkpoints/ew_publication_equivalence01.txt` | `b845330129190ab18ddc1d0a4d309eb85e26f047596644f4265af38fbc3bff73` |

Comparados o pendente `integration01/profile_pending01.json` (`7eecb56ff9c8f144efa5d3dcb03e05b0a3a23ba80b19035dd2e9a9c75b3cfb60`) e o aprovado `integration01/profile_approved01.json` (`ee1f568d33f54f604706c5166a4db2dd8d72247128293ba2239be197ef598867`). A identidade experimental recebe a identidade canônica `BL01105_mining_family01`; a linhagem preserva path, SHA e ID anteriores em `provenance.publication_metadata01`.

O JSON completo foi comparado normalizando somente identidade, os caminhos explícitos de `review_status` e esse novo bloco de linhagem. A montagem registra oito caminhos efetivamente alterados: identidade, status superior, cinco clips que ainda estavam pendentes e o bloco de promoção. Os outros três clips e as 64 definições de equipamento já eram aprovados; não foram contados como mudanças. Os índices de 48 fontes SHA/RGBA e todo o equipamento permanecem literalmente iguais.

O resolver real carregou `Texture2D` importadas: 32 combinações direção/tier, três origens fracionárias fixas, 15 tempos por combinação/origem. Foram 96 pares de capturas imutáveis, 1.440 pares de resultados a 47 px e 2.880 pares de preparações do `SemanticRenderer` a 47/56 px. O oráculo inteiro em microssegundos verifica as cinco chaves e 1 µs antes/exato/depois dos limites, com duração 475 ms e contato 140/190 ms. O resultado inteiro de `resolve` só admite mudança de `family_id` e `sample.review_status`; o snapshot só admite identidade e `clip.review_status`. Comandos preparados, rig, ferramenta, pegas e relógio permanecem iguais.

O caminho de gameplay `Family.resolve` continua restrito a 47 px. Os 56 px são composição de referência pelo renderer, não suporte novo do Main. A captura ainda retorna a última pose em fase 1; este ensaio não executa a liberação da captura pelo Main nem prova idle, input, HP, custo, fluidez, pixels GPU, dispositivos ou desempenho. A amostragem de origens é finita. A comparação estrutural estrita não transforma este ensaio em nova captura artística nem aprova a arte/alinhamento de minerais, gerador V2 ou saves.

O harness não altera pointer, perfis ou PNGs. Montagem, equivalência, preflight e troca do pointer precedem Full05; todos os assets permanecem imóveis durante essa regressão. O root decide e registra publicação/recuperação separadamente.

Para uma nova execução pelo root, usando pasta de saída inédita:

```powershell
<GodotConsole> --headless --path . --script res://docs/evidence/e1_tile_alignment_20261022/publication_equivalence01.gd -- --evidence-root=res://test-results/<nova_pasta>
```
