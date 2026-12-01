# Amostra de desempenho da revisão 3

Medição final em 27/09/2026, depois de importar todos os clipes aprovados,
equipamentos e cenários finais. Uma execução de `tests/benchmark_motion.gd`
com renderização real, sem outros ensaios concorrentes. Não houve exportação.

Hardware: Intel i5-13400F, NVIDIA GeForce RTX 3060 Ti. Godot 4.7.2,
`gl_compatibility`, janela 1440 × 810 e resolução lógica 960 × 540.

## Cidade: 120 quadros depois do aquecimento

O protagonista andou nos 120 quadros, percorreu 224 unidades e havia sete
moradores. A medição não faz capturas nem leitura de imagens da GPU.

| Trecho medido | Mediana | Percentil 95 |
|---|---:|---:|
| `main._process` | 0,155 ms | 0,162 ms |
| Renderização CPU do viewport | 0,379 ms | 0,423 ms |
| Renderização GPU do viewport | 0,157 ms | 0,205 ms |

Esses são tempos de trechos específicos em uma amostra e um computador;
não representam garantia de FPS em todos os aparelhos ou todos os combates.

## Cache ao percorrer os sete mapas

| Região | Texturas informadas pela Godot, bytes | PNGs nativos de atores no cache |
|---|---:|---:|
| Fazenda inicial | 179.370.357 | 208 |
| Vila | 238.090.585 | 208 |
| Floresta | 196.147.565 | 208 |
| Lago | 212.924.773 | 208 |
| Pântano | 206.108.937 | 280 |
| Pedra | 206.067.417 | 268 |
| Bosque | 204.536.169 | 208 |
| Fazenda, retorno | 179.370.357 | 208 |

O retorno à fazenda recuperou exatamente a memória inicial: **diferença de
0 bytes**, mesmos 208 PNGs nativos e nenhum atlas de NPC legado retido. Os
valores são texturas contabilizadas pela engine, não VRAM total do dispositivo.

O catálogo observado já continha hero idle/walk/dash/swing/pour em oito
direções, Rony idle/walk em oito e Clóvis idle/walk em oito, com as correções
V3 aprovadas. O ensaio usou uma pasta de save isolada e a removeu ao terminar.
Resultado: sem falhas. Relatório bruto: `test-results/benchmark_motion.json`.
