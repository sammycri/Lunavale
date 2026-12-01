# QA independente — composição estática02

21/10/2026. **Favorável a seguir para a captura contínua no Main.** As cinco composições de `static02` passam o gate estático de pegas/oclusão nas posições fixas da galeria. Não é aceite final de animação, transições, contato, outros contextos mundiais ou publicação. Nenhum motor foi executado e nenhuma fonte/arte foi editada por este QA.

| Fonte examinada | SHA256 |
| --- | --- |
| [static02/static_native_and_47.png](static02/static_native_and_47.png) | `ee43f244f3c76c6442f6759271d69c9ba5a849ee082dbe2ad0d5e8d46d221bf3` |
| [static02/report.json](static02/report.json) | `866aef8c858c0f3c14c422176f4b92534f15650d45d58b4ceca3bbac1f52e518` |
| `assets/art/action_v6/mining_east_pilot01/profile.json` | `038a9b77fafbef092a4f8e62c73a0ca4d97efdf2f26141ff12ada9de4f075f96` |
| `layers01/body_base.png` | `a1ac2ec36ebb605e791bb7f9081da32e0ea50269284b497f4c74e5f88601b84a` |
| `layers01/hands_front.png` | `7fcd2c29d566b48551c3b688e89816ec256f7aab1301b5a43e9755bddc7e1edd` |

## Inspeção visual

Vi a galeria inteira por `view_image` em tamanho nativo1100×600, com as linhas56 e47px. Para inspecionar as pegas, também vi crops5× nearest da própria viewport na linha47, um por chave. Workbench recusou importar a galeria por exceder o limite lateral1024; os crops auxiliares foram lidos/recortados/ampliados somente em memória comSystem.Drawing, sem salvar PNG ou alterar a galeria/fontes. A decisão principal considera a leitura em1×; a ampliação auxilia a oclusão.

| Chave | Decisão visual estática |
| --- | --- |
| E0 | As duas mãos altas permanecem distintas, cobrindo o cabo de modo legível. Shaft emerge entre as pegas e segue para o cabeçote, sem objeto duplicado nem volume de ferramenta sobre a face. A cabeça recolhida sob o braço continua coerente com a carga. |
| E1 | A pega alta e a próxima são legíveis apesar da sobreposição projetada entre membros. A ferramenta passa atrás dos punhos/cuffs, sem produzir terceiro punho ou uma manga aparentemente ligada à palma errada neste composto. O risco do guia não virou bloqueador visível aqui. |
| E2 | As duas mãos se conectam ao cabo curto diante do corpo; a mão próxima o cobre e a distante dá continuidade à empunhadura. A picareta é única e rígida, com cabeçote lateral legível. Não vejo flutuação visível da pega ou ferramenta cortando o rosto. |
| E3 | A ferramenta desce com o assentamento e permanece nas mãos. Cabeça/tronco baixos e perna distante levantada continuam legíveis após compor; a perna próxima sustenta a figura. O cabo/cabeçote não apagam a atuação corporal. |
| E4 | Só a mão próxima participa; a faixa creme da roupa não é tratada como palma distante. A ferramenta sobe na recuperação, com cabeçote visivelmente acima das solas. O trecho após a mão fica curto e não repete o cabo longo criticado anteriormente. A emenda temporal ao idle ainda não foi julgada. |

Não identifiquei bloqueador estático de pega, identidade, densidade ou oclusão que exija reter a captura no Main. Os corpos ficam no mesmo canvas/pivô/registro; as palmas usadas vêm da observação das fontes retornadas, não da cópia dos skeletons. Os ângulos derivados são≈−14,036/20,556/75,964/104,036/75°. São hipóteses próprias de montagem já vistas nestas estáticas; não se afirma reprodução de um renderer alheio.

## Partição e relatório conferidos

Além de ler `layers01/downloads_and_partition.json`, recalculei em memória todos os pixels das cinco fontes raw02 e das duas camadas320×64. Resultado independente: **4466 opacos originais =3893 base +573 front;0 sobreposição,0 perda,0 pixels extras e0 recoloração RGBA de pixel visível**. A partição preserva os desenhos; esse cálculo não decide se uma seleção é uma mão, razão pela qual a montagem foi julgada visualmente.

O relatório tem10 amostras, `saved=true`, zero falhas e hashes before/after iguais. Os erros geométricos máximos na linha47 são≈1,0762px primário e≈1,0140px secundário **ativo**, dentro da tolerância existente2px. E4 secundária está inativa; o valor bruto≈6,60px não representa uma pega distante quebrada. Os valores numéricos corroboram a composição, mas não substituem as palmas e a continuidade observadas nos pixels. A ferramenta original curta conserva SHA256 `744523ff5662e4f86061f6d92c19c74649e1ea528d3c28f460d4c19de66db215`.

Li também `test-results/mining-east-pilot-20261021/static02.log`: cabeçalhoGodot4.7.2/OpenGL e PASS da galeria, sem WARNING/erro nesse arquivo. A coordenação informou que static01 teve aviso no loader corrigido por leituraPNG de buffer; static01 não foi usado para este gate e seus artefatos históricos ficam preservados.

## Próximo gate

Liberada somente a captura de revisão no Main com perfil opt-in pendente. Revisar a sequência real idle→carga→avanço→contato→assentamento→recuperação→idle e pelo menos dois ciclos, nas taxas/contextos declarados, com registros reais de split/nosplit e posição/câmera. Comprovar que o encaixe resiste ao arredondamento nas origens caminhadas e que cabeça, pernas, roupa e ferramenta não dão saltos nas emendas. Relatórios lógicos reais/sintéticos são evidências separadas. Nenhuma dessas estáticas encerra BL-011.05/E1 ou libera expansão de vistas/tiers automaticamente.
