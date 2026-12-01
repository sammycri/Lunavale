# D — entrada canônica N: proposta, sem quarto corpo

**É nominalmente viável desenhar novos braços sobre o core B final literal.** Os endpoints não exigem alongar os comprimentos de referência ou deslocar cabeça, torso, pernas ou ator. As duas palmas ficariam ocultas pelo core; precisariam existir inteiras em camadas individuais. Isso não prova anatomia final nem resolve a passagem da vista média para a curta.

![Diagrama técnico, não fonte de jogo](anatomical_diagram.png)

`proposal.json` guarda a derivação, os dois ramos dos cotovelos, as máscaras por parte e os SHA256 das referências. O diagrama sobrepõe somente linhas/máscaras diagnósticas ao B core literal; nenhum quarto sprite ou pixels de corpo foram autorados.

## Transformação fixa do primeiro nó ativo atual

Fonte N03 preservada: `north_candidate03_small_descending_turn_fullprefix042`, primeiro nó ativo atual `tip=(0,−37)`, rotação5°. A curta é a PNG literal40×40, P=(14,22), S=(17,18), aresta=(13,11). Densidade `f=47/56`, pivô=(32,60), registro=(0,2) **uma vez**:

`P_native = pivot − registration + Q_world/f − R5(aresta − P_ferramenta)`

`S_native = P_native + R5(S_ferramenta − P_ferramenta)`

| Ponto | Nativo corporal | Mundo relativo aos pés |
|---|---|---|
| P primária/direita | (32,037482;24,960191) | (0,031458;−27,729840) |
| S secundária/esquerda | (35,374689;21,236879) | (2,832328;−30,854762) |
| Aresta Q | (32;13,914894) | (0;−37) |

A projeção no solo continua Q+(0,12)=(0,−25), sem novo alcance, collider, autoaim ou ajuste por mineral. A reconstrução numérica de Q difere por menos de10⁻¹². O registro não é aplicado de novo na PNG ou no pivô.

## Anatomia proposta com o mesmo B core

O core exato é `layered_keyposes01/B_bridge_inert/revision01/core_frame.png`, SHA256 `34063e55a3fa1b111f11b486053750342ebf5b3e711b6e55cf75ecc7882c2b81`. Todo o RGBA64×64, incluindo transparência, cabelo, pescoço, roupa, pelve, joelhos, botas e solas, fica protegido. Não se desenha em cima dele ou se abre uma janela para a ferramenta.

| Braço | Ombro inferido no B | Cotovelo proposto | Margem de extensão/dobra nativa |
|---|---|---|---|
| Direita/P | (41,30) | (38,802614;22,242971) | 5,070 / 9,511 px |
| Esquerda/S | (27,28) | (26,528351;20,998033) | 5,103 / 8,933 px |

São centros anatômicos **inferidos**, não ossos medidos na fonte. O ramo escolhido continua o mesmo lado geométrico usado no estudo B: direita+1, esquerda−1. Há folga nos endpoints, mas não foi provado um caminho de cotovelo, anatomia raster ou velocidade de repega.

As máscaras propostas no JSON são polígonos por membro, com exterior transparente: manga/encaixe no ombro, cotovelo, cuff, antebraço e palma/polegar completos. Novos braços são necessários; arrastar a PNG antiga pelo delta da mão também deslocaria o ombro e não serve. Os centros raster candidatos seriam (32,25) e (35,21); **não são palmas existentes ou sockets certificados**, e só poderiam ser medidos após eventual autoria autorizada.

Ordem prevista: curta literal inteira → braço esquerdo completo → braço direito completo → B core literal. As duas posições de palma caem em alpha opaco do core atual, portanto a oclusão é esperada. A fonte isolada de cada mão deve comprovar a palma mesmo quando a composição a esconde. Sem camada frontal artificial de pele sobre cabelo/costas. Se a anatomia não couber nas máscaras propostas, o bloqueio deve voltar à coordenação antes de ampliar a região.

Como D reutiliza B core, **este endpoint não acrescenta atuação do tronco**. Peso e leitura da preparação/descida ainda dependeriam das poses A/B/C e do percurso futuro; não se deve confundir mais uma pegada alinhada com gesto pesado resolvido.

## Gap que permanece da média para a curta

| Mudança B média → D curta | Diferença |
|---|---|
| Primária | (−5,962518;−2,039809) px nativos |
| Secundária | (−4,537846;+0,666671) px nativos |
| Aresta visual | (−1,585851;+3,749748) px de mundo |
| Rotação2D | −10° → +5° |
| P→aresta projetado | 18,028 → 11,045 px nativos |
| Espaçamento P/S projetado | 6,708 → 5 px nativos |

A mudança de projeção/pegada não pode ser escondida por escala livre, troca instantânea ativa ou textura sobreposta. Esta proposta acrescentaria apenas o endpoint canônico antes da janela ativa; não mostra a rotação3D/repega ou uma emenda temporal. A ordem A→B→D→C é só organização de keyposes, não uma curva adotada.

A fase0,20 e a duração0,42s são referências atuais da N03, não uma nova decisão de cadência. A coordenação ainda alinhará o windup mantendo a duração pretendida. Nenhuma captura visual/API em desenvolvimento foi alterada, e nenhum quarto corpo foi desenhado. **Zero PixelLab, jobs, custo, GPU ou engine nesta entrega.** Próximo gate: revisão da coordenação antes de qualquer autoria.
