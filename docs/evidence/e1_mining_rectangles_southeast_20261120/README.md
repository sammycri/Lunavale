# BL-007.08 — alcance sudeste no cobre retangular

**Candidato focal, não publicado.** Revisão de2026-11-20; nenhum job de geração, crédito, USD ou captura de desktop/GPU. Esta entrega cobre apenas o gesto sudeste para a aproximação superior direita e suas guardas. A matriz integrada a30/60/144Hz é uma verificação independente da coordenação, não um resultado deste recibo.

## Resultado focal

O baseline repetiu a falta de contato em4/4tiers na célula(30,11). A revisão passou **12/12casos a60Hz**:4acertos recuperados nessa célula e8guardas nas células(29,11)/(29,12), também com direção sudeste. As8guardas preservaram exatamente os comandos nativos de todos os quadros e as marcas do baseline.

Fixture: seed82424; cobre procedural `ore:1:1:false:1`; reserva de origem(29,11), tamanho2×2; superfície assinada `copper_2x2_large01_take02`, retângulo(927,346,67,67). O bot caminha por eventos de teclado, orienta a direção e usa Espaço. As tiers0..3 e a opção de geração V2 são fixtures explícitas; não se alega aquisição natural dos equipamentos. O slot isolado e o estado anterior foram restaurados.

Na célula direita, nas quatro tiers:

- Contato real de borda do aço em(972.5,360), dentro da célula capturada;1marca e1callback.
- Quadro de contato190ms, transação aos200ms pela amostragem60Hz; custo4 e dano próprio da tier, limitado ao HP disponível.
- Duas palmas continuam sobre a ferramenta:12e6pixels no impacto. Ligação corpo/palmas:9e4pixels no impacto,6e8na primeira recolha,7e9na segunda.
- Nenhuma mudança nos comandos de preparo antes de190ms ou no retorno a partir de280ms. O preparo focal tem0pixels de penetração no minério.
- Os pixels, caminho de fonte, recorte, destino local, rotação e fator da ferramenta são iguais ao baseline. Origem do equipamento e destino das palmas recebem a mesma translação; não há alongamento, mudança de alvo, deslocamento de rocha ou FX compensatório.

## Autor e movimento

O novo alcance é(0,7), oferecido somente depois das variantes já existentes para a coluna direita da primeira linha da reserva2×2 assinada. A receita continua exigindo uma testemunha de contato na célula capturada para selecioná-lo. As opções que já fechavam contato permanecem prioritárias.

O atlas192×96 contém três poses64×96: impacto e duas recolhas. As mangas e antebraços foram articulados sobre o cuff sudeste aprovado, com sua própria paleta. Cabeça, tronco e apoios preservam os pixels fora da região dos braços. As duas recolhas usam deslocamentos(0,4) até255ms e(0,2) até280ms, quando volta a pose original. A arma e as palmas permanecem camadas independentes e rígidas.

A primeira tentativa mantinha a arte de corpo antiga durante a recolha; embora fechasse contato, deixava apenas1–2pixels de ligação corpo/palmas no primeiro retorno. Foi retida como tentativa diagnóstica e substituída pelas duas poses autorais de recuperação. Ela não é a fonte entregue.

A folha e o GIF foram compostos offline, com nearest-neighbor, dos comandos reais extraídos do Main no Godot headless. Foram inspecionados preparo, descida, contato, duas recolhas e retorno ao repouso. Esta é revisão focal de quadros e registro, **não aprovação de animação perfeita, playtest humano ou captura GPU**. A folha mantém o minério visível para comparar a pose entre tiers mesmo quando o golpe real o destrói; não simula a transação durante a composição.

## Evidência e integração

- `southeast_right_sheet.png`, `southeast_right_contact.png`: poses e comparação com o baseline.
- `upper_left_guard_sheet.png`, `lower_left_guard_sheet.png`: guardas anteriores.
- `southeast_right.gif`: único GIF,29samples a60Hz, com antes/depois.
- `native_summary01.json`, `motion_review01.json`, `regression_receipt01.json`: resultados, encaixes e equivalência das guardas.
- `native_motion01.json.gz` e `baseline_native01.json.gz`: comandos completos compactados. `native_run01.log` é somente a execução final aprovada; falhas de montagem de namespace não contam como PASS.

Aplique **`southeast_right_deep01.patch`**, que altera apenas `scripts/mining_frame_recipes/southeast.gd` e adiciona uma entrada de textura em `scripts/mining_frame_family.gd`. Não substitua o arquivo completo da família por esta fotografia, pois outras direções podem ter recebido trabalho paralelo.

Mapa em `mounts01.json`:

`res://assets/art/action_v6/mining_frame_family_candidate01/southeast_right_deep01/poses.png`

→ `source/candidate/assets/art/action_v6/mining_frame_family_candidate01/southeast_right_deep01/poses.png`.

O loader mantém verificação de SHA256 do PNG, hash dos pixels canônicos e dimensões. O prefixo `res://assets/art/` é necessário pela validação existente. No ensaio foi usado outro nome dentro desse mesmo namespace, carregado pelo cache ImageTexture do harness; o arquivo é idêntico ao de entrega. Não foi editado asset compartilhado.

`source/candidate/` e `source/base/` preservam os scripts como `.gd.txt` para impedir compilação incidental. `source/authoring/reproduce.py` reconstrói o atlas usando apenas as duas imagens arquivadas em `references/`, com Pillow; não depende do espelho nem de serviço externo. A fonte original do autor também está preservada. `source/harness/` traz o ensaio/driver/teardown como texto e os leitores da evidência. Os leitores usam as artes legadas do checkout canônico, com o novo PNG resolvido no próprio arquivo de evidências. O harness de Main pressupõe a base do candidato sul anterior e os módulos normais do projeto; não é um jogo independente.

`receipt01.json` registra hashes e fontes. SHA256 do PNG final: `d2dd2809c798b4ee6487bf98d27f37d3c826562d136d5ed6be8148a5721e4b23`.
