# L revision01 — separação legível; cuff aguarda parecer

Uma correção gratuita da **mesma pose L** foi autorada no Workbench, ID `d58c0df1-87d9-4109-af3a-b9f8ca79bb31`. A coordenação reviu 1× e recorte CPU47 ampliado: a separação entre a mão livre e o cabo está legível. O achado de um pixel de cuff ligado diagonalmente aguarda parecer visual independente. **Não há aceite de gesto, transição ou PASS de conectividade 4-adj.** Nenhuma outra pintura foi feita ou autorizada após esta revisão.

## Edição exata e fontes

`permission_before_submission.json` registrou a máscara antes do pedido: somente os quatro pixels escuros (44,33), (45,33), (44,34), (43,35) do contorno superior/medial da mão livre foram retirados. Não houve tradução da mão, mudança da palma(45,35), do cuff/antebraço ou do núcleo. `delta_audit.json` confirma exatamente essa alteração nos PNGs/camadas afetados, zero mudanças nos demais e preservação dos 47 arquivos da primeira tentativa e dos 17 arquivos anteriores observados. O núcleo C1 inteiro continua RGBA literal.

Sete PNGs/NPZ originais são vistas/camadas dessa pose única. A primária real permanece em(37,34); a secundária livre em(45,35), com `secondary_active=false`. O grip geométrico da ferramenta em(43,9282;30) é registrado separadamente e não foi certificado como palma livre. A E literal continua separada, a60°, sem corte no canvas corporal. `primary_front.png` e `free_palm.png` continuam subconjuntos RGBA exatos de seus braços próprios.

## Resultado e limitação do cuff

`source_audit.json` tem **45 verificações:44 passam,1 falha**. O intervalo entre os dedos **incluindo o contorno** e a haste tem um pixel vazio mínimo no diagnóstico nativo e CPU47. Isso corrige o achado da tentativa original, sem prometer raster ou ordenação do Main.

O pixel de cuff(43,34), RGBA(154,119,63,255), foi preservado exatamente, como exigido. Após retirar o contorno adjacente, ele forma um componente de1 px sob a regra4-adj e liga-se diagonalmente ao resto sob8-adj. A cadeia principal, cuff, antebraço e palma permanecem no componente principal de76 px; a fonte completa tem77 px opacos. A constatação **não foi reclassificada como PASS nem automaticamente como defeito anatômico**. A coordenação pediu parecer visual sobre a conexão diagonal, sem nova correção.

## Imagens para revisão

- `evidence/B_L_C1_CPU47_1x.png` e `4x`: B literal, L candidata e C1 aceita, escala comum47/56.
- `evidence/B_L_C1_native_1x.png` e `4x`: fontes nativas.
- `evidence/L_layers_1x.png` e `4x`: núcleo, braços completos, corpo e subconjuntos reais.
- `evidence/L_complete_arms_6x.png`: cadeias isoladas, inclusive o cuff diagonal.
- `evidence/L_hands_CPU47_8x.png`: separação dos dedos/cabo.

São composições estáticas CPU de fontes rígidas, não Main/GPU, física, binder ou animação. O torso/joelhos são o núcleo C1 existente. A emenda B→L→C1, o fechamento dos dedos e a troca de pega continuam abertos; nenhuma curva, fase, intervalo, frame de fechamento ou ciclo foi criado.

## Recibo e custo

O serviço retornou `needs_visual_review`, sem falhas de regiões protegidas. A primeira tentativa tinha nomes de camadas sem o prefixo `Body -`; a documentação (`cli_draw_documentation.json`) explica que protected_regions verifica o conjunto body-only identificado por esse prefixo. A revisão corrige somente esses nomes na metadata, sem efeito raster. Core/cabeça/corpo inferior são idênticos nos dois conjuntos de PNGs, e o recibo antigo `technical_failure` continua preservado na pasta superior.

O pedido, os recibos, URLs, fontes PNG/NPZ e a receita original estão arquivados. Custo0 incluídas/US$0; saldo841→841; zero jobs de geração. A autoria original e esta correção foram dois desenhos gratuitos da mesma pose. Python apenas empacotou comandos, recuperou bytes, auditou e compôs evidências; não pintou pixels de jogo. Não houve Godot, GPU, Main, API, runtime, catálogo, alteração de projeto ou fonte anterior.
