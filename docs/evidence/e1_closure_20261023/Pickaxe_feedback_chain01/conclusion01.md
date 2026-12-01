# Causa técnica das poses apontadas pelo jogador

**E K2/K3: projeção do cabeçote combinada ao rig literal produz uma leitura lateral/diagonal rasa. S K0: a composição esconde a ponta principal atrás do cabelo e deixa a contraponta exposta.** Não identifiquei crop errado, rotação acrescentada pelo loader, segmento cortando o cabeçote ou defeito do renderer nestes três casos. Isso não aprova a óptica: a imagem entregue é justamente a que o jogador rejeitou.

Nenhum motor/desktop/código do jogo/PNG de origem foi alterado. Foram lidos os dois prints humanos, as fixtures, receitas, fontes, snapshots e PNGs GPU já existentes. `trace01.json` SHA `56b85f9619f37916394c4e6b7fbb3bdd7f20e34026e40bbace6acaf0cd827433` e `points02.json` registram os valores. Os recortes `*_GPUcrop.png` são apenas cópias de regiões de capturas existentes, não alternativas de arte.

## Cadeia comum conferida

1. As fixtures escolhem corpo/pose e equipamento por `tool.view_id`; o loader mantém o equipamento literal e troca somente path/id por tier. O controle03 conserva os quatro tiers mostrados no print; o teste root224/0 comparou os60equipamentos/preparações ao manifesto anterior. As seis novas fontes02 também mantêm essa geometria; suas golas/cor não corrigem estes ângulos.
2. `SemanticMotion` converte arrays para Vector2/Rect2 e copia `tool.rotation` como float. Não escolhe um ângulo novo a partir da direção, do minério ou da arte.
3. `SemanticRenderer.prepare` usa `factor=47/56`, corpo64×64/pivot[32,60]/registro[0,0], origem arredondada uma vez e a **mesma rotação literal** em todos os segmentos. `draw_commands` aplica `draw_set_transform(origin,rotation,Vector2.ONE*factor)`; o Actor2× amplia ambos os eixos igualmente. Não existe cisalhamento, espelhamento ou escala por quadro.
4. Esta bancada chama Renderer.draw diretamente. Não há minério, partição de mundo ou hitbox encobrindo a ferramenta. A oclusão relevante é a ordem corporal interna. Os PNGs de ferramenta são200×56, cinco crops40×56; os crops selecionados têm margem transparente e os cabeçotes ficam integralmente no primeiro segmento. A fronteira de segmentos é y33, muito abaixo do cabeçote.

Renderer pin `81ebbe9e27b5d791f7bff5e3cde6bea33c9947bd45156ba8b2753fe9db61d687`; Semantic pin `7bc4a9fa1fae937e0b3b5f637e81a7aeda571fbd6449c7ebdf56cb801e356ac4`. A preservação desses bytes comprova a cadeia, não qualidade artística.

## E K2 — contato, print150ms

- Fixture: `assets/art/action_v6/mining_east_projection01/fixture_pending01.json`, SHA `21dd2049d8c1a1544783e72283d7df16042859de33c97a6cb3a1ba95a51c5cfd`; sourcePNG `tool01/source01.png`, SHA `2747b36c27e895ccdd0572be11bcd7b3d68d3708981dd45e916195a6faa25820`.
- `frames[2].tool`: view`e_contact`, origin[36,40], rotation`1.5707963267948966` (**+90°**), depth10. Mãos[36,40]/[44,40], ambas ativas. Layers corpo0/mãos20.
- Equipamento: rect[80,0,40,56], P[14,32], S[14,24], working_edge[20,6], scale_height56; segmentos[0,0,40,33]offset0 e[0,33,40,23]offset−20, logo cabeçote10/cauda−10.
- S−P=(0,−8) vira(+8,0), exatamente o eixo horizontal das duas mãos. P→ponta=(6,−26) vira(+26,+6). **Esse último vetor localiza a ponta; não é a tangente do bico.**
- A receita`scene.views.east-lunavale.poses.contact.tool.draw` desenha o ramo principal de[15,13] até[20,6]. Após+90°, o eixo é(+7,+5), aproximadamente35,5° abaixo da direita; a última aresta[18,8]→[20,6] vira(+2,+2),45°. A projeção já pede um bico relativamente lateral/diagonal, em vez do mergulho visual claro solicitado.
- GPU controle03 frame010/150ms: centro do pixel da ponta projeta em(212,8036;182,9107) no ator2×. O pixel real(212,182) tem RGBA[36,42,42,255], igual à ponta original e sem camada corporal cobrindo. O bico está desenhado e visível; não foi removido ou truncado na composição.

**Causa:** autoria da projeção do cabeçote sob esse rig, não um erro operacional de aplicar rotação duas vezes. Girar só o sprite inteiro para forçar o bico ao chão romperia o vínculo da segunda mão; pode ser necessária nova projeção local do cabeçote e, se o gesto exigir, revisão conjunta de corpo/rig/âncoras. Não impor a priori que os atuais valores tornem possível a óptica pedida.

## E K3 — sustentação, print250ms

- `frames[3].tool`: view`e_settle`, origin[36,42], mesma rotação+90° e depth10; mãos[36,42]/[44,42]. Corpo próprio`mining_ew_contact01/body/right/settle03/partitions01`, profundidades0/20.
- Rect[120,0,40,56]; mesmos P/S/working_edge/segmentos deK2. K2/K3 têm o **mesmo cropRGBA da ferramenta**. A mudança de corpo baixa as mãos2px nativos, não muda a projeção.
- GPU frame016/250ms: ponta(212,8036;186,9107), pixel(212,186) ink original, novamente sem corpo cobrindo. A pose passa aK3 em180ms e segura até400ms; por isso a mesma leitura problemática persiste no quadro250ms.

**Causa:** a mesma projeção lateral/diagonal deK2 é sustentada; não há troca acidental por outro sprite nem bug novo de recuperação. Timing maior torna o problema mais visível, mas não o corrige.

## S K0 — preparação, print rotulado150ms

- Fixture: `assets/art/action_v6/mining_south_projection01/fixture_pending01.json`, SHA `f18c4dfdbd7d302f9507e5b08367f5b71565f57bada4d54b4e85400eacfa8734`; sourcePNG `tool01/source01.png`, SHA `42a7a93e8987ba4b470f628074a759001ebc2ad5308aa275b1270991f1cdeeae`.
- `frames[0].tool`: view`south_load`, origin[25,13], rotation`1.3258176636680326` (**75,9637565°**), depth−10. Mãos[25,13]/[33,11]; corpo0/mãos20. Rect[0,0,40,56], P[14,32], S[14,24], aresta principal[21,16]; mesmos segmentos por y33, logo **cabeçote−10/cauda−30**, ambos atrás do corpo.
- A ponta principal[21,16] é opaca ink na fonte. Após composição, seu centro cai em(180,2944;378,9031) no ator2×. Nesse ponto, `body_base` local[41,16] cobre a ferramenta com RGBA[108,54,32,255]. O pixelGPU real(180,378) é exatamente essa cor do cabelo, não a ponta ink.
- A contraponta curta da receita[8,5] projeta em(192,9149;353,2550), fora do corpo. O pixelGPU(192,353) é ink[36,42,42,255], igual à fonte. A preparação deixa ver sobretudo essa contraponta e um fragmento do cabeçote; a ponta principal fica atrás do cabelo. A silhueta resultante já não comunica uma picareta completa.
- Usei o frame009/133,333ms para rastrear K0. No recorder determinístico, frame010/exatamente150ms já éK1. O print humano mostra explicitamenteK0 e rótulo150ms; o rótulo usa `roundi(elapsed*1000)` e não revela submilissegundos. Isso permite um instante<150ms aparecer como150 sem mudança errada de pose. Não há telemetria do instante manual para afirmar a fração exata; o diagnóstico segue a pose visívelK0.

**Causa:** oclusão corporal prevista pelo rig, somada à projeção do cabeçote, desfaz a leitura da ferramenta na preparação. Não é head cortado no crop/segmento. É preciso autorar preparação/projeção/ordem local que preserve uma silhueta convincente com o corpo; colocar a ferramenta inteira à frente faria atravessar cabeça/braços e não é uma correção aceitável por si só.

## Consequência e limites

Os quatro tiers repetem o defeito porque compartilham rig, crops, âncoras e ordem corporal. Cores ou golas não resolvem um plano óptico incorreto. Manter nova coorte/captura/publicação bloqueadas; reabrir especificamente E contact/settle e S load no backlog, começando pela leitura do starter com corpo e sem transporte do aceite antigo.

A amostragem CPU geral em`trace01` não reproduziu todos os pixelsGPU: há21–212diferenças em pixels ocupados conforme pose/zoom. Portanto suas contagens de visibilidade são **analíticas aproximadas**, não prova de rasterização ou porcentagem exata de cabeça oculta. Não as usei para concluir aceite. A prova localizada em`points02` registra quatro pontos de fonte/transform/camada e seus pixelsGPU reais, coincidentes, além da leitura visual dos originais. A tentativa analítica inicial com recorte fora do viewport foi preservada em`attempt01_retained.md`; não foi engine nem mudança de fonte.
