# QA pré-envio — retake revisão3

21/10/2026. **Favorável a uma única retake experimental da revisão3**, se o serviço confirmar custo no máximo3 incluídas/US$0 dentro do restante autorizado pela coordenação. Não recomendo outro ajuste de coordenadas antes desse envio. É gate estrutural de proposta, não aprovação de arte, anatomia, animação ou ciclo; [raw01 permanece reprovado](qa_raw01_visual.md).

| Fonte congelada lida | SHA256 |
| --- | --- |
| [skeleton_request_proposal_rev3.json](skeleton_request_proposal_rev3.json) | `c2ea5d9036d97a8d1190893befab02cf5f0830a908ecc731ec8335044882a94a` |
| [retake_pose_revision3.md](retake_pose_revision3.md) | `665856b9ce0c109dc783fc955c2afe1376d3c486216498f21a422b7cea3d2f9a` |

Conferi18 labels únicos em cada uma das cinco poses, primeiro quadro com18 guias, normalizados no domínio0…1, arrays do request idênticos aos arrays das poses e cada coordenada nativa/64. Recalculei os cinco hashes das fontes próprias/privadas: continuam iguais a before/after. Os originais/raw01 e a proposta anterior não foram modificados por esta revisão. Canvas64×64, pivô32/60, registro0/0 e escala47/56 continuam fixos. A cadência soma475ms e sóE2 declara efeito aos140ms.

## Avaliação das mudanças

E0 sobe a palma próxima para(43,16) e a distante para(40,929;8,273), enquanto a face recolhe/abaixa. E1 usa(45,17)/(47,071;9,273), com face(39,24). Essas propostas distinguem punhos altos da concentração diante do nariz vista emraw01. Ombros elevados são projeções parcialmente ocultas atrás do cabelo; as distâncias ombro–punho E0/E1 cabem nos segmentos-guia7,5+8px. Isso evita solicitar alongamento explícito, mas não permite certificar ombros/cotovelos ocultos como anatomicamente corretos antes de haver pixels.

E3 altera pescoço, cabeça, quadril e coxa/joelho distante, além do tornozelo elevado. É uma correção corporal da hipótese que gerou a atuação fraca, sem traduzir apenas a bota. A próxima perna continua de apoio e o pivô não muda. E2 eE4 permanecem; o último ainda pede mão distante livre próxima ao idle, condição que a fonte retornada terá de cumprir.

## Proximidade do cotovelo distante E1

O cotovelo distante(43,071;16,201) fica a≈2,09px da palma próxima(45,17). Isso cria risco concreto de cuff fundido ou aparência de braço saindo da mão oposta, **mas não é por si só bloqueador estrutural deste guia**. As palmas estão separadas por8px, e os planos propostos são braço distante `z_index=6` e antebraço/mão próximos `z_index=14`. É coerente que a mão próxima cubra parcialmente o cotovelo distante e o antebraço distante reapareça rumo à palma alta(47,071;9,273). Não é necessário tornar a junta oclusa visível nem deslocá-la só para separar todos os pontos na projeção.

O aceite dos PNGs deve verificar continuidade e oclusão reais. Se o resultado fundir cuffs, criar terceiro punho ou ligar a manga à palma errada, ficará retido mesmo que respeite os guides. Alpha, sockets e os valores de distância não provam essa anatomia. Não foi adotada tolerância anatômica universal para justificar o envio.

## Pedido e limites posteriores

`action=empty-handed overhead exercise`, descrição afirmativa de aparência/mãos vazias e seed2026102156 evitam citar equipamento/família como hipótese controlada para reduzir objeto embutido. Não há garantia de obedecer à ausência de ferramenta. Source idle, arrays, câmera, `no_background` e demais campos devem ser preservados no request efetivamente enviado, cujo recibo/hash precisa ser guardado pela coordenação.

A aresta da ferramenta própriaE0 chega a y≈−8,80 no guia. Isso não corta os corpos de mãos vazias agora; a composição posterior precisa margem acima do canvas, sem cortar cabeçote, mover ator ou mudar escala. O último lote não autoriza expansão/retry adicional nem integração automática. Os cinco corpos limpos devem passar primeiro pelo [gate visual](qa_plan.md), incluindo carga, esforço e palmas reais; ferramenta separada/oclusão e ciclo contínuo vêm depois. Nenhum job, motor ou alteração de código foi executado por este QA.
