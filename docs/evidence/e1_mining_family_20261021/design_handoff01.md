# Corpos da família: entrega e ajustes de montagem

21/10/2026. Foram produzidos **35 quadros próprios**, cinco para cada vista N/S/W/NE/NW/SE/SW, com PixelLab skeleton v3 a partir dos sete idles literais. Nenhuma vista é um espelhamento dos pixels E. Fontes E, idles normais, equipamento e catálogo não foram alterados por esta frente.

Os sete pedidos/recibos/completions e os 35 PNGs originais estão em `assets/art/action_v6/mining_family01/body/<direção>/`. Os IDs, custos e saldos estão no ledger dessa pasta. Resultado de geração: **21 das 42 incluídas autorizadas, US$0, zero retakes**. Saldo final conferido: 814 restantes/1186 usadas, créditos US$0. As 21 restantes não são autorização para retries automáticos. O ledger E encerrado permaneceu intacto.

O [gate de corpos](qa_raw01.md) foi favorável à medição/montagem experimental. O único componente isolado confirmado foi W03, pixel(58,35), RGBA142,111,73,255. Um derivado Workbench removeu somente esse pixel; o original ficou intacto. A diferença foi comparada contra todos os pixels dos cinco quadros W. A montagem S/down foi cedida exclusivamente à coordenação. As outras seis vistas entregaram clips, testemunhas de palmas, RLE e camadas literais. `body/partition_verification01.json` comprova recomposição exata de 29.853 pixels efetivos nessas seis vistas: zero overlap, perda ou recolor. Isso comprova partição, não anatomia ou fluidez.

N0/N1 têm uma palma alta observada, com secundária inativa/oculta. N2/N3 têm pegas projetadas não observadas, ferramenta invisível com motivo fixo `authored_occluded`; N4 também oculta a ferramenta. NE/NW contato/assentamento usam somente a palma parcial claramente observada; a secundária não foi inventada. Camadas frontais foram escolhidas em regiões de mãos/cuffs e contornos originais, sem redesenhar membros. A faixa clara vertical do contato SE foi identificada como roupa e excluída das pegas.

## Revisão de metadata 02

A revisão das estáticas starter/lunar em oito vistas e nas escalas56/47 confirmou dois defeitos de composição; o Main também encontrou um caso real de arredondamento. As correções são **fixas na pose**, sem consultar posição do ator, câmera, minério ou quadro de execução:

- SE0 mantém P/origin(40,18), com S real(41,10), RGBA`#f39050ff`; SW0 mantém P/origin(25,18), com S real(24,10), também `#f39050ff`. A separação cai de9,4868 para√65≈8,0623px, usando pontos interiores da mesma área de mão. A ferramenta E continua com8px, sem esticar ou relaxar tolerância. A sondagem independente com os pés reais encontrou margem abaixo de2px; o Renderer real continua sendo a autoridade.
- NW2/NW3 passam de `north_short` para `north_middle`, com−45°/−50°. A cabeça anterior quase desaparecia sob o cabelo apesar de `visible=true`; não se aprovou essa ilegibilidade como oclusão explícita N.
- SW4 mantém P(42,44), secundária inativa, `north_middle` e depth10, mudando de−90° para−125°. A medição de todos os pixels de metal/contorno da fonte, não só do working edge, desloca seus bounds nativos de(18,24)–(47,48) para aproximadamente(16,03;35,07)–(47;56,05). A face ocupa y16–26 e o pescoço vai até30; a sola está em59. A nova montagem baixa a lâmina para fora da face sem escondê-la atrás do personagem. O composto GPU precisa confirmar essa leitura.

`body/metadata_revision01/<direção>/` preserva cópias literais anteriores dos três clips/palms alterados. `body/metadata_revision02/freeze.json` identifica os seis arquivos revisados e os ativos são byte-idênticos a essas cópias. Os 30 arquivos de layers associados aos três casos — PNGs, patches e recibos — ficaram byte-idênticos à revisão01. Não houve nova geração ou mudança de corpo/canvas/pivô/escala/cadência.

Os clips continuam pendentes: estáticas e fluxo/ciclo do Main pertencem à coordenação e à revisão independente. Este artista não executou nem alterou o motor. Não se declara família publicada ou reprodução contínua aprovada a partir de uma prancha.
