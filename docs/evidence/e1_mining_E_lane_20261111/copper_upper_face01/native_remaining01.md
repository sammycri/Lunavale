# Holdouts leste da faceta 02

A faceta 02 melhora o contato na fileira superior do cobre 2×2, mas ainda há desencontro entre aço e seleção. Foram **22 percursos medidos de 27** a 60 Hz: 465 posições, 23 divergências e nenhuma falha técnica nos nove relatórios. Cinco percursos ficaram sem amostras porque o início era fisicamente bloqueado, inclusive ao ignorar o minério alvo. São lacunas de cobertura.

| Acesso | Medidos / previstos | Admissão com vão | Toque sem admissão |
|---|---:|---:|---:|
| 1×1, arte original | 6 / 9 | 6 | 5 |
| 2×2, superior | 7 / 9 | 1 | 4 |
| 2×2, inferior | 9 / 9 | 2 | 5 |

**Faceta.** Nos mesmos pés, pose e seleção, trocar só o raster 2×2 antigo pela faceta elimina 28 divergências no alto e introduz quatro toques sem admissão na fase solicitada −10,25. A −9,75, a primeira admissão no passo 17 passa de um vão de 10,63 px para 1 px; o toque chega no passo 18. Na fileira inferior, os 191 vãos são idênticos com as duas artes, inclusive as sete divergências. As fileiras usam minérios gerados distintos: superior `ore:1:1:false:1`, inferior `ore:1:1:false:7`.

**Mira e pose.** No passo 18 superior, −10,25 e −9,75 usam a pose alta, têm o mesmo X dos pés (913,886) e tocam a faceta (vão original 9,22 px). Com Y 357,790, o ponto do aço fica em Y 351,727 e alcança a célula vazia `(29,10)`; com Y 358,257, fica em Y 352,194 e alcança o minério `(29,11)`. Abaixo do limiar, o toque sem admissão persiste até a colisão. O 1×1 sem faceta reproduz a troca `(13,5)`→`(13,6)` na pose alta. Assim, a faceta explica o toque novo no 2×2, e a altura do ponto projetado explica a mudança de célula. As transições de faixa também mudam esse ponto: o deslocamento Y relativo aos pés passa de −6,063 (alta) para −12,798 (central) e −18,167 (baixa). Os passos nas transições não isolam o efeito da pose do deslocamento dos pés; não validam uma curva intermediária ou mudança de alcance.

**Emendas.** No 1×1, os três inícios de emenda foram bloqueados; no 2×2 superior, +13,25/+15,75 também. O superior −15,75 chega à colisão sem admissão e sem toque (vão final 2 px). No inferior, os três percursos foram possíveis; +15,75 admite no passo 14 com vão 2,24 px em ambas as artes e toca no 16. São aproximações separadas, sem travessia contínua da mesma emenda.

Na colisão, 19 dos 22 percursos tiveram admissão e toque. Dois continuaram com toque sem admissão (−10,25 no 1×1 e no alto 2×2), e o superior −15,75 ficou sem ambos. Na próxima revisão, priorizar o par de −10 px e a primeira admissão inferior +15,75. Aumentar a faceta não resolveria a troca de célula nem explicaria os vãos preservados embaixo.

Os [nove relatórios originais](native_remaining01.zip) acompanham o [JSON consolidado](native_remaining01.json), que contém os caminhos e SHA256 dos nove originais, as 27 linhas e os passos decisivos. Os 461 hashes de fontes coincidem antes/depois e entre rodadas; a PNG pequena também foi conferida contra o SHA registrado na leitura de superfície. Esta consolidação não reexecutou o motor. A bancada privada mede aproximação e raster, sem golpe, dano, aprovação de cena completa ou publicação.

Uma [recomposição dos mesmos 465 passos](east_render_quantization01.json) comparou o ponto atual com a posição do metal após o arredondamento visual da origem. A segunda seleção mudou de célula em 68 passos e reduziu os vãos de nove para cinco, mas aumentou de 14 para 21 os toques sem seleção. O ponto arredondado sozinho não fecha a divergência e permanece fora do jogo.
