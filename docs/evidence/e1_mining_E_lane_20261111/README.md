# Mineração leste no contato K2

O piloto preserva o tronco, a cabeça e o apoio do personagem leste publicado. Recria as mangas, os punhos e as duas palmas no Workbench PixelLab. O cabo e a cabeça da picareta inicial são os mesmos do atlas publicado. O eixo usa o ponto `[94.5, 11.5]` do aço.

| Posição dos pés no eixo Y do tile | Rotação K2 | Origem nativa | Palma próxima | Palma distante |
| --- | ---: | --- | --- | --- |
| Alta, fase abaixo de −3 px | 123° | `(36, 41.191489)` | `(36, 41)` | `(43, 46)` |
| Central, fase entre −3 e +3 px | 102° | `(36, 40)` | `(36, 40)` | `(44, 42)` |
| Baixa, fase acima de +3 px | 84° | `(36, 40)` | `(36, 40)` | `(44, 39)` |

A fase é `Y % 32 − 16`, calculada com o Y do personagem no início da ação. As três poses foram desenhadas com o mesmo pivô, o mesmo plano de ferramenta e as mesmas duas pegas, independente de haver minério. A altura da faixa alta inclui 1 px no mundo.

O ensaio offline revisitou 127 posições arquivadas com cobre 1×1 e 2×2. Depois de compor a oclusão das mãos, as 127 mantiveram concordância entre seleção do tile e toque do aço. Nenhuma das novas mãos ocultou pixels de aço do recorte de impacto. A diferença máxima entre o ponto rasterizado da palma e o soquete rígido foi 1,326 px no mundo. O recibo `source_masks01.json` também comprova a cópia dos pixels opacos do corpo, a fixação da cabeça e dos pés e a conexão de cada ombro à sua palma.

As pranchas mostram K1 publicado a 100 ms, K2 a 140 ms e K3 publicado a 180 ms. A faixa alta mostra um recuo mais pronunciado do cabo na passagem de 123° para 90°. A animação contínua nesse recuo e nas fronteiras das três faixas, o teste de colisão no motor e a cobertura dos demais materiais seguem pendentes. As fontes e a configuração servem à bancada privada.
