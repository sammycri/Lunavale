# Pilotos E/S/N — cobre, ferro e lunar

24/10/2026, America/Sao_Paulo. Autoria de receitas, aguardando três execuções nativas gratuitas coordenadas pela root. Nove fontes candidatas, cinco chaves por fonte; nenhum aceite visual ou publicação.

Base atual: E physical02, S physical03 e N Lunavale01, derivados dos starters aprovados em conjunto pelo GPU_QA01 de starter_family_review02. As fontes E/S antigas dos materiais01/02 não foram usadas. Pins completos, contratos literais e três IDs de material por direção estão em `source_bindings01.json`.

- Cobre: plano quente claro de forja, uma divisão diagonal contínua no bico. A madeira conserva a rampa castanha; o cobre usa laranja/dourado de maior luminosidade. O encaixe existente continua pequeno.
- Ferro: prata concentrada na lâmina, uma linha estreita de bisel frio e encaixe central escuro fechado. As faces claras antigas do encaixe foram escurecidas, sem aumentar sua geometria ou criar colar.
- Lunar: face violeta-prata, um crescente turquesa contínuo inscrito no bico, orientado por pose. O centro conserva volume discreto, sem halo ou detalhe fora do metal.

As primitivas existentes conservam todas as coordenadas, outlines e espessuras. Madeira, pegas, cauda, crop, aresta factual, giros, segmentos, depth, corpo e relógio permanecem os do fixture. A autoria modifica cores de metal, distribui o claro/escuro do encaixe e acrescenta uma única linha de face por pose/material. As36 linhas novas foram conferidas sobre os PNGs originais apenas por leitura: suporte totalmente opaco, sem madeira nem ink. N mantém48×64; E/S40×56. Nenhuma normalização por bbox, esticamento ou alteração de corpo.

`E/service_call01.json`, `S/service_call01.json` e `N/service_call01.json` são os três argumentos completos para `pixelart_workbench`. Cada chamada desenha três vistas nativas (copper/iron/lunar), todas com cinco quadros. `recipe_authored01.json` é a mesma receita expandida legível. A root deve baixar os originais verbatim para o caminho declarado de cada `native_view_id` e registrar recibo/ID/hash real. Nenhum serviço foi chamado por este autor.

Após a saída real: comparar alpha, wood, ink, aresta e densidade por quadro; ler materiais em1× e na composição E/S/N, principalmente o encurtamentoN. O preflight de receita não substitui esse julgamento. Se houver retenção, revisar novo candidato coordenado; não executar retries nem expandir as outras cinco vistas automaticamente. A root montará os contratos03 no formato real de `mining_lunavale_tier_revision02/east01/contract01.json`, depois do witness e gate de bytes.
