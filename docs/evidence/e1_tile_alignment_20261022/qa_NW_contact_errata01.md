# Errata independente — contato NW no primeiro efeito

O contato NW dos novos recursos fica **retido**. Nos quatro minérios 1×1 registrados, K2 ainda está no ar quando o primeiro efeito já ocorreu; K3 alcança a superfície depois. O mesmo gesto produz um vão maior no caso 2×1. As quatro fontes antigas do catálogo normal continuam tocando em K2 e K3 na contraprova pontual.

Esta é uma correção do meu aceite visual anterior. A leitura nativa de conjunto deixou passar a separação fina em NW; a inspeção ampliada da primeira pose de efeito a revela. Não basta o ciclo tocar em algum momento. Os pareceres anteriores ficam preservados e este apêndice restringe a sua afirmação de contato NW.

| Fonte, NW starter60 | Distância mínima entre centros de pixels observados K2 → K3, ambos os ciclos | Leitura visual |
| --- | --- | --- |
| Pedra, cobre e cristal registrados | √10 → 1 px | Faixa de chão em K2; toca em K3 |
| Ferro registrado | √5 → 1 px | Separação em K2; toca em K3 |
| Quatro minérios antigos normais | 1 → 1 px | Contato adjacente nos dois estados |
| Pedra 2×1, canto NW | 5 → 1 px | Quatro linhas de chão entre os pixels mais próximos em K2 |

Os números apoiam o diagnóstico visual; não criam uma tolerância universal. A máscara conservadora inclui metal e contorno real do cabeçote, com a posição UV e paleta da fonte, e não apenas o ponto ideal da lâmina. Vi oito painéis literais a 6×, com K2/K3 de cada material e modo; as imagens correspondentes do segundo ciclo são byte a byte iguais nos recortes. Foram verificadas as 32 PNGs contra o SHA dos bytes pré-encoder e os hashes de arquivos do manifesto: **284 verificações, zero falhas**. A composição NW e todos os equipamentos são literalmente iguais no perfil pending e no approved.

Nos controles 1×1, o primeiro K2 capturado é o quadro 21, a 150 ms, após o contato nominal de 140 ms; o segundo é 56. K3 aparece em 23/58. Na 2×1, o caso é `2x1_northwest_corner`, célula `[26,21]`. A integridade, os relógios, o custo, o HP e a emissão única continuam válidos; nenhum deles demonstra contato artístico.

A restrição direta atinge o trecho NW de `qa_ew_full_registered_review60.json` e aprovações de contato herdadas dele. `qa_family02_review60.json`, `qa_small02_review60.json` e `qa_no_tic_stone_review60.json` não devem ser usados para sobrepor esta contraprova atual. Seus dados e verificações funcionais continuam preservados. O parecer normal `qa_ew_full_normal_review60.json` permanece limitado à compatibilidade corporal com o catálogo antigo; não aprova a arte ou alinhamento desse catálogo. O Full05 continua sendo prova válida da sua configuração normal congelada; sua referência artística aos novos recursos deve ser lida com esta errata.

A correção deve atuar no gesto NW. Não mover ou elevar a pedra, reposicionar ator/câmera, alongar o cabo, mudar o alcance/grade, relaxar a tolerância de pegada ou adiar o evento para ocultar a falha. O K3 existente, com palma real, pode servir a uma pré-composição de K2; precisa primeiro passar no contato efetivo das quatro fontes novas, 2×1, controle 2×2 e catálogo normal. Isso não autoriza publicar duas poses duplicadas. Um novo assentamento K3 distinto precisa de revisão anatômica, partição complementar, precisão subpixel e nova captura Main de dois ciclos com relógio literal intacto.

A amostra reaberta é NW starter60, minério comum, dois ciclos. Não declaro os outros tiers ou taxas visualmente aprovados nem universalmente falhos por extrapolação. A pedra 2×2 não é declarada falha nesta errata. Nenhum motor, asset, perfil, ponteiro, catálogo ou parecer histórico foi alterado. Não houve reprodução humana em tempo real. O plano de dependências e a decisão de reabrir BL-011.05/retê-las cabem à coordenação.

O JSON irmão contém os caminhos e SHA256 de todas as provas e recibos históricos. O verificador documenta também sua própria correção: uma tentativa interativa não salva presumiu um campo PNG inexistente na linha nativa; o script definitivo usa explicitamente o SHA pré-encoder nativo e o `original_png_sha256` do manifesto.
