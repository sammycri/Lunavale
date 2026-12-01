# Semear S Main03 — revisão independente retida

**Mecânica e raster favoráveis no piloto sul; apresentação retida por grão com estoque zero e ordem de revelação da muda.** Não libera família, outras vistas ou publicação normal.

O headless passou6598verificações e o GPU6935. Ambos executaram24casos, sete guardas e795observações. A auditoria independente fez918conferências técnicas sem divergência, fixando235evidências, incluindo os168viewports originais dos oito casos60Hz. As49fontes do gate foram verificadas exatas antes de qualquer sucessor central. `Main_c1bf94619336548f_literal.gd.txt` preserva os bytes literais do Main antigo, com seu SHA originalc1bf946…; o JSON conserva todos os pins desse estado histórico.

As duas espécies respeitam a captura e o consumo único. Somente solo válido com estoque e energia recebe plantio e custo3 no contato160ms. Solo vazio, incompatível e estoque zero mantêm gesto livre, sem efeito ou cobrança. A troca real de espécie e slot não redireciona a ação capturada; a pausa conserva o relógio. Repetição, energia zero, limites exatos, cancelamento, save privado e load foram conferidos pelos registros e pelo código fixado dos oráculos. As verificações completas de inventário/crop/save foram executadas nativamente, mas esses dicionários não são serializados integralmente em cada observação; a revisão registra essa limitação e não inventa um segundo trace de estoque.

Os oito filmes de recortes mostram corpo coeso na fazenda e bosque. K0, K10 e idle normal final têm recortes54×54 idênticos byte a byte após considerar a mesma translação de câmera de1px presente no chão; os pés mundiais não se movem. Não há correção de ator ou deslocamento por quadro. O grão próprio sai da palma, atravessa o arco até Q25 e desaparece no recolhimento. Essa constatação não repete nem amplia a aprovação estática anterior e944.

## Defeitos observados

**SEED-S-MAIN03-GHOST-GRAIN01.** Nabo e cenoura com HUD×0 ainda exibem grão segurado emK3/K4 e voo apósK5. Pixels das cores próprias do grão foram localizados nos viewports originais, além da confirmação por metadados. O jogo não concede plantio nem perde energia: o defeito é de apresentação. O sucessor deve manter o gesto livre e suprimir somente os overlays de grão quando a disponibilidade capturada for zero. Essa disponibilidade precisa ser capturada antes do contato; um teste com a última semente evita apagar o grão quando o consumo real reduz o estoque de1para0 aos160ms.

**SEED-S-MAIN03-PLANT-REVEAL-ORDER02.** Nos casos válidos, a muda aparece no primeiro contato observado166,667ms enquanto o grão ainda está junto à mão; o voo termina apenas aos250ms. O evento nativo160ms continua correto. Uma correção de revelação deve afetar somente a apresentação da nova muda da célula capturada, preservar `Game.plots`, custo e consumo, e revelar o estado persistido ao cancelar/mudar de mapa/título. Qualquer extração de função virtual/fábrica de desenho exige seu próprio gate para provar o comportamento padrão literal.

Os recortes `valid_vs_stock0_K4_release_flight_landing_idle_nearest3x.png` e os oito painéis `*_all21_nearest3x.png` são ampliações nearest literais, sem pintura ou reencenação. As referências originais e critérios de correção estão em `review01.json`; o detalhamento dos918checks está em `technical01.json`.

Não executei Godot nem alterei Core, Main/Game normais, scripts de teste ou assets. Somente este dossiê, os recortes de diagnóstico e o snapshot textual do Main antigo foram criados. A coordenação pode usar o estado fixado para construir e validar o sucessor sul antes de ampliar a família.
