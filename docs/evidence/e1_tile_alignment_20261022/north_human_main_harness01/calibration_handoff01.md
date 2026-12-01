# Captura focal Main N/starter

`tests/capture_north_human_main.gd` deriva do launcher isolado. Foi escrito sem executar Godot por este agente. Requer os mesmos quatro argumentos reais do launcher, agora pinados à fixture `8cd00919…` e ao parecer independente `qa_N_Lunavale_cycle01_review.json`, SHA `7ba01253…`. Destino fixo novo: `test-results/north_lunavale_Main01`; recusa diretório já existente. Não altera Main, loader, arte, fixture, catálogo ou ponteiro.

O launcher recebeu somente `session_scope`, usado no recibo final para distinguir este ensaio automático do modo humano livre. SHA atual `6a90a172aaa080c9997857ca92a005abbf7d6fac90960fabee54bda39fc406a1`. O adaptador permanece `4e75dfa2…`, loader `f811a763…`.

O ensaio abre `Nova história` e `Abrir a porta` pelo driver de InputEvents. Cada uma das quatro amostras declara uma arena forest e o spawn inicial `Grid.center(Vector2i(25,21)+Vector2i.DOWN*2)+Vector2(0.47,0.47)`. Limpa os mesmos elementos transitórios da arena canônica e inicia HP20/energia100/starter. A aproximação usa W até a primeira diferença entre deslocamento esperado e colisão real; no vazio, um passo. Não ajusta ator, direção, alvo ou câmera após caminhar. A câmera assenta por600ms normais.

Casos: `normal_catalog_up_starter_60_empty`, `normal_catalog_up_starter_60_ore`, `registered_review_up_starter_60_empty`, `registered_review_up_starter_60_ore`. O primeiro modo usa kit normal aprovado. O segundo registra explicitamente `assets/art/tile_resources_v1/pilot_stone01/variant_pending01.json`, com fonte real e hash verificados, sem publicar a variante.

Dois ciclos em cada caso:12quadros idle anterior +29quadros ativos por ciclo +6idle intermediários +12idle finais =88originais960×540 por caso,352no total. O endpoint tick29 aparece na primeira captura idle seguinte. A simulação avança a60Hz somente pelo driver; o tempo de render/PNG não avança o relógio do Main. Cada PNG guarda hash dos bytes, dos pixels pré-encoder e dos pixels decodificados convertidos ao mesmo formato, sem crop/recenter/resize.

Cada golpe deve capturar475/140ms, starter força1, origem/célula/direção imutáveis e resolver `source_mode: isolated_north_starter_review` com corpos raw próprios e atlas Lunavale separado. Chaves independentes em100/140/180/400ms. O token lógico de140ms é visto no primeiro update de60Hz em150ms; o driver não alega capturar um quadro exatamente em140ms. No minério:HP20→19→18, custo4por ciclo, sem recompensa/quebra. No vazio:HPdummy20 e energia100. O fim limpa lock e retorna ao idle normal.

`timeline.json` contém cases, frames, contacts, checks/failures, fontes congeladas e escopo explícito; o recibo de teardown fica no slot exclusivo de `user://playtests/north_human_<pid>_<usec>/review_session.json`. Ambos mantêm aceite artístico/família/publicação falso. O progresso e preferências do usuário não são usados. O root ainda precisa parsear/executar e o QA avaliar os originais; código preparado não prova contato visual, duas mãos ocultas ou família8×4.

Driver inicial:SHA `865e93b197d55f27041f9789e031207b8231b68a6353077793958c26c025ab2c`. Se o root detectar erro de parse ou contrato, preservar a tentativa e registrar correção antes da nova execução.
