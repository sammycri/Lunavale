# QA visual — segundo lote de cinco corpos

21/10/2026. **Os cinco corpos podem seguir para medição das palmas e montagem experimental.** É liberação da fonte corporal para tentar a composição, não aceite de pegas, ferramenta montada, fluidez, ciclo ou publicação. Examinei cada original64×64 separadamente por `view_image` em1× e por `pixelart_workbench inspect` em4× nearest, somente leitura; também reconferi visualmente o idle próprio. Não alterei arte, não gerei imagem/job e não executei motor.

| Fonte preservada em `assets/art/action_v6/mining_east_pilot01/raw02/` | SHA256 |
| --- | --- |
| `00.png` / E0 | `184d188cd9e513a83c5ee6bb9394b7046269788e4592bd08e3c721c712d63073` |
| `01.png` / E1 | `3f38582791639e2aa91c1d51f75a8b66fc312860d3fbca5b7a5f1ad205779dc0` |
| `02.png` / E2 | `de201a2e56672bb0cc20cf4f145a6c24bba98b5a96dd3ea13a6916c96e0daa74` |
| `03.png` / E3 | `0b2a9c1440522b2c13ebc4f103d4bf42129f0c1390bdfb39d2a35fb38a78fc5c` |
| `04.png` / E4 | `dd9e98dd601108600ff4790014be02fd182f8c33ae1d7df90b9369ffd6525654` |

Os hashes foram recalculados e correspondem a `raw02/downloads.json`. A fonte própria de idle segue `assets/art/motion_v3/hero/idle/right/00.png`, SHA256 `be16708b3e2651f8417653013f6437106308036ee3a0a73b6fb11bfe48c01528`. O job informado no recibo é `55787b89-03f4-435d-9363-53fd490fbdf5`,3 incluídas/US$0; este QA não enviou nem acompanhou geração. O teto da coordenação está consumido; esta liberação não autoriza nova tentativa.

## O que os pixels resolvem

| Corpo | Observação visual | Decisão neste gate |
| --- | --- | --- |
| E0 | As duas mãos sobem acima/à frente da cabeça; silhueta de braços erguidos comunica carga. Cabeça recolhe sob o braço, com mão próxima e mão alta distinguíveis. Não há cabo/cabeça de ferramenta desenhados. | Pode medir as palmas e tentar composição. A face parcialmente oculta é compatível com a carga, sem exigir que seja redesenhada por cima do braço. |
| E1 | Mantém carga alta e avança os punhos para a direita, com duas mãos vazias legíveis. Não repete o volume de mãos sobre o nariz do primeiro lote nem o objeto atrás do cabelo. | Pode seguir. A continuidade exata dos braços parcialmente ocultos e a oclusão com o shaft ainda serão julgadas após montagem. |
| E2 | Cabeça e braços descem; há duas mãos separadas na frente do tronco, com mangas/cuffs coerentes e sem ferramenta pintada. | Pode seguir para medir pegas reais. O vazio entre mãos não prova que a distância do rig aprovado caberá. |
| E3 | Cabeça/tronco ficam mais baixos, quadril acompanha e a coxa/bota distante sobem; a perna próxima permanece abaixo sustentando a figura. Os punhos continuam vazios. | A atuação já é suficiente para tentar a montagem; não se limita a deslocar a bota. O peso e a duração longa do assentamento ainda dependem do ciclo contínuo. |
| E4 | Recompõe a postura próxima do idle, com braços mais baixos e mãos vazias, sem empunhadura de objeto longo. | Pode seguir como recuperação. A emenda efetiva com idle ainda não foi vista em sequência temporal. |

O jovem permanece reconhecível pelo cabelo castanho, silhueta, roupa teal/verde, cuffs claros, calça/botas e assimetria. A perspectiva e a densidade são compatíveis com a fonte própria para este piloto. Não vejo fonte corporal que precise ficar retida antes de uma tentativa de composição. Isso não estabelece perfeição anatômica nem prova de registro pelo alpha: não localizei juntas escondidas como se o bitmap as revelasse.

## Condições da montagem e próximo aceite

Os pontos do skeleton são **guias substituídos pela medição dos pixels reais**, não sockets já aprovados. Os punhos retornados não repetem exatamente suas coordenadas; E0/E1 exigem atenção à localização de pegada dentro de cada mão. Uma caixa de skin/cuff ou centro alpha também não basta: identificar contato possível da palma/dedos com o cabo, continuidade da manga e plano da mão quando parcialmente oclusa.

Conservar ferramenta própria curta, transformação rígida, intervalo8px entre anchors, densidade e tolerância2px existente. Não mover corpo/pivô/registro, esticar cabo, redimensionar uma chave, pintar ferramenta na camada corporal ou declarar junta oculta certificada para fazê-la passar. Se a peça rígida não encaixar em palmas visualmente válidas, essa montagem ficará reprovada, mesmo com os corpos liberados aqui.

Primeiro revisar as cinco composições estáticas em1× no contexto47/56, com margem para toda a ferramenta e oclusões reais de corpo/mão/cabo. Depois revisar idle→E0→E1→E2→E3→E4→idle em sequência contínua, inclusive repetição e contextos de minério, junto ao relógio475/140 e input real. Sem essas provas, não aprovar animação completa, expandir direções ou encerrar BL-011.05/E1. O resultado sintético do harness permanece evidência distinta.

Previews auxiliares4× somente leitura: `b275d9c1-ca3e-49ed-bc12-be5aed08ec9c`, `074b6629-3a23-4d8e-b82a-9a5c74daf628`, `5bfc72d5-8843-4080-bb13-75b311feddcf`, `d3f3e0c0-9367-40f2-af0f-39078a28bf30`, `aa70e102-7880-4f97-95aa-99b7bf4d9090`, na ordemE0–E4. São inspeções, não fontes novas/editadas.
