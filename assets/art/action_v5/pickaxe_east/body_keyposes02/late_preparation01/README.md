# L — aproximação inerte E, candidata retida

Uma pose gratuita foi desenhada no PixelLab Workbench, ID `b00aab99-9418-42b9-bc41-e5b6daae8c57`. **Retida nesta entrega:** a pele dos dedos está separada do cabo, mas o contorno escuro da mão livre tem pixels adjacentes à madeira na composição CPU. Portanto, o requisito de intervalo visível incluindo toda a mão não está certificado. Não houve correção adicional nem segundo desenho.

## Fontes e escopo

O núcleo C1/body_base foi preservado inteiro em RGBA e está copiado byte a byte em `source_C1_core_literal.png`, SHA256 `ec3def4dc014795c59225772c013a1432dee60fea9a283f741a021b73633de2a`. Dois braços completos foram desenhados nas máscaras previamente autorizadas. Sete PNGs de 64 × 64 e seus NPZ originais representam camadas/vistas dessa **mesma pose**, não sete corpos: núcleo, próximo, distante, braços reunidos, corpo, subconjunto da palma/cuff primária e subconjunto da palma/cuff livre.

O `body.png` é a composição exata núcleo → braço distante → próximo. Cabeça até y29 e corpo inferior y43..63 são literais, sem janela ou pele nova sobre o rosto. A ferramenta não foi pintada no corpo: a E original separada permanece com P(14,32), S(14,24), edge(24,9), rotação60°, origem corporal P(37,34), pivô(32,60), registro(0,0), densidade47/56.

## Palmas e o achado de intervalo

A primária tem pele real em (37,34). A mão **livre** tem pele real em (45,35), com `secondary_active=false`. A posição geométrica do grip S é (43,9282;30), outro ponto; não foi usada como palma livre nem substituída pelo placeholder S=P. Os dois braços têm manga, cotovelo, cuff, antebraço e palma conectados em suas camadas isoladas. `actual_masks.json` registra a segmentação final sem expansão de permissões.

O primeiro observador de intervalo contava somente os cinco pixels de pele dos dedos livres e encontrou um pixel vazio mínimo até a haste, tanto nativo quanto CPU47. A revisão foi ampliada para incluir o contorno real da mão: encontrou distância Chebyshev1 e inclusive adjacência de borda, por exemplo dedo(62,46) / madeira(62,45) na bancada CPU47. Isso não deve ser escondido pela medição de pele ou pelos demais checks verdes. `source_audit.json` conserva ambas as métricas e os pares mais próximos: **45 verificações, 43 passam e 2 falham no intervalo do contorno**.

O estudo não afirma que a mão agarrou o cabo: a intenção e metadata continuam livres. Contudo, o contato do contorno deixa essa leitura estreita e justifica retenção até decisão visual da coordenação. A eventual correção local poderia recuar o contorno superior/medial, preservando a palma45,35, cuff e máscaras; não foi executada.

## Evidências e limites visuais

- `evidence/L_layers_1x.png` e `L_layers_4x.png`: fontes separadas.
- `evidence/L_complete_arms_6x.png`: cadeias completas isoladas.
- `evidence/B_L_C1_native_1x.png` e `4x`: comparação com B e C1 literais.
- `evidence/B_L_C1_CPU47_1x.png` e `4x`: densidade comum47/56.
- `evidence/L_hands_CPU47_8x.png`: intervalo e cuff em detalhe.

São composições CPU de fontes rígidas, com recorte da **mesma ferramenta** dividido em y0..32 à frente e y33..55 atrás, e a palma primária própria acima. Não são provas de Main, raster Godot ou ordenação mundial. O cabeçote usa sua textura completa e pode exceder o canvas corporal; não foi cortado para caber. A cabeça e o apoio conservam identidade; o cuff distante é compacto e a atuação do núcleo é a C1 existente. Nenhuma contagem de pixels aprova peso ou continuidade. B→L→C1, fechamento dos dedos, fases, intervalos, retirada e gesto completo permanecem abertos.

## Recibos, discrepâncias e custo

O recibo do serviço marcou `technical_failure` nas regiões protegidas do núcleo/cabeça/corpo inferior. O arquivo original permanece em `receipt.json`; não foi relabelado como PASS. Na auditoria local dos PNG/NPZ baixados pelo mesmo ID, o núcleo inteiro e aquelas regiões têm zero divergências RGBA em relação à fonte. A causa da discrepância do serviço não foi inferida nem contornada com reenvio.

Dois problemas do observador local também foram preservados: serialização de `numpy.uint8` e paleta esperada inicialmente limitada ao composite antigo, omitindo cores literais do núcleo cobertas por braços antigos. A comparação correta usa a união dos dois PNGs literais; não alterou arte. `local_audit_attempt01.txt`, `local_audit_attempt02.json` e suas notas registram isso.

Pedido/receita, recibo, URLs, PNGs e NPZ originais estão preservados. Custo0 incluídas/US$0; saldo841→841; um desenho, zero jobs de geração. Python empacotou comandos, recuperou bytes, auditou e montou evidências; não pintou raster de jogo. Nenhum Main, Godot, GPU, API, curva, frame de fechamento, catálogo, runtime ou pacote anterior foi modificado.
