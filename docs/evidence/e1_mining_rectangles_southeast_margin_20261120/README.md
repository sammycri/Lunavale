# BL-007.08 — margem curta do gesto sudeste

**Incremento focal não publicado,2026-11-20.** O patch anterior e seu atlas permanecem intactos. Este incremento foi desenvolvido em `test-results/e1_mining_southeast_margin01`; não altera backlog, publicação normal nem espelho conjunto.

## Resultado

A amostra anterior tinha36/52marcas válidas:13apoios ×4tiers. As falhas eram os offsets `(0,-1)`, `(1,-1)`, `(2,0)` e `(0,-2)` em relação ao apoio registrado. O baseline deste ensaio foi comparado às52linhas SE do gzip conjunto: marcas, posição, contagem e transações coincidem exatamente.

A correção passa **52/52casos a60Hz**:16contatos recuperados e36guardas preservadas. Para cada guarda, todos os comandos nativos dos29samples e a marca são idênticos ao baseline. Todos os apoios foram aceitos pela mesma verificação de célula, `walkable` e `move_actor` do harness conjunto; nenhum foi descartado. Estado/slot isolados foram restaurados.

| Offset recuperado | Marca no aço/minério, nas4tiers |
| --- | --- |
| `(0,-1)` | `(972.5,360.5)` |
| `(1,-1)` | `(973,360.5)` |
| `(2,0)` | `(974,361.5)` |
| `(0,-2)` | `(972.5,360)` |

O contato autoral permanece190ms, consumido aos200ms na amostragem60Hz, uma única vez. Custo4, dano limitado ao HP disponível conforme a tier. As posições são fixtures a partir do apoio obtido anteriormente por caminhada real, não uma alegação de13percursos humanos. A entrada de ferramenta e sua transação passam pelo Main e eventos de teclado.

## Alteração pequena e isolada

A receita adiciona alcance `(0,9)` **depois** do alcance `(0,7)` anterior. Quem já fecha contato continua escolhendo a pose anterior, inclusive seus comandos e marcas. O novo alcance só é candidato na coluna direita da linha superior do cobre2×2 assinado, e continua dependendo de contato físico observado dentro da célula capturada.

O atlas adicional192×96 contém impacto e duas recolhas autorais. É a mesma autoria de mangas/punhos da entrega anterior, ajustada em2pixels de alcance no jogo, sem alterar a ferramenta. O retorno é `(0,5)` → `(0,2)` → original a280ms. O preparo antes de190ms e a pose a partir de280ms são iguais ao baseline.

No impacto dos16casos recuperados, as duas palmas sobrepõem a ferramenta em12e6pixels e o corpo em6e4pixels. Na primeira recolha, corpo/palmas têm6e5pixels. Os quadros modificados preservam duas palmas ligadas tanto ao corpo quanto ao cabo. Caminho de fonte, pixels, recorte, destino local, rotação e escala da arma permanecem iguais; o deslocamento de origem é idêntico ao das mãos. Não há alongamento, alvo substituído, minério movido ou FX compensatório.

A folha de `(0,-2)` foi inspecionada em preparo, descida, impacto, duas recolhas e retorno. A composição offline usa comandos nativos do Godot headless e nearest-neighbor. Não é captura GPU nem aprovação humana de toda a animação. A folha mantém a superfície para comparação geométrica mesmo quando uma tier destrói o minério na transação real.

## Integração

1. Mantenha aplicado `e1_mining_rectangles_southeast_20261120/southeast_right_deep01.patch` e seu atlas.
2. Aplique **`southeast_margin_incremental01.patch`** desta pasta. É incremental, não substituto: acrescenta uma variante em `southeast.gd` e uma entrada de textura em `mining_frame_family.gd`.
3. Monte o PNG adicional conforme `mounts01.json`:

`res://assets/art/action_v6/mining_frame_family_candidate01/southeast_right_margin01/poses.png`

→ `source/candidate/assets/art/action_v6/mining_frame_family_candidate01/southeast_right_margin01/poses.png`.

SHA256 do PNG: `372bdf2534f700b8d4d98713cd0e6acd5bf1b235eb208bae404f727bff8f67ec`.

O loader continua validando bytes, pixels canônicos e canvas. Fontes completas/base estão preservadas como `.gd.txt`; use o patch, para não substituir alterações paralelas na família. O URI temporário do espelho foi normalizado na entrega, sem mudança de pixels. A matriz conjunta de outras direções/clocks é gate independente da coordenação.

## Arquivos

- `native_summary01.json`, `regression_receipt01.json`, `motion_review01.json`, `native_run01.log`: execução, equivalência das36guardas e encaixes.
- `native_motion01.json.gz`, `baseline_native01.json.gz`: dados completos compactados.
- `margin_0_-2_sheet.png`, `margin_2_0_sheet.png`, `margin_0_0_sheet.png`: duas margens recuperadas e guarda central.
- `margin_0_-2.gif`: único GIF,29samples a60Hz, antes/depois.
- `source/authoring/reproduce.py`: fonte reproduzível com as duas referências locais, sem espelho ou serviço externo; requer Pillow.
- `source/harness/`: fonte do ensaio e entradas como texto, mais leitores offline. O harness pressupõe os módulos normais do projeto e os candidatos sul/SE anteriores; os leitores usam também o acervo legado canônico.

Nenhuma geração, crédito, USD ou GPU foi usado. O recibo não amplia a conclusão para todas as posições contínuas ou outros depósitos/seeds.
