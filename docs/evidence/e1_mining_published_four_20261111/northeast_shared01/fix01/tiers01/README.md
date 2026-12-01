# Nordeste com cobre, ferro e lunar

Piloto privado das três picaretas melhoradas no cobre comum 2×2. A seleção usa o mesmo ponto metálico e a mesma célula do piloto da picareta inicial. O perfil de produção fornece o corpo, as cinco poses e a arte original de cada material. A bancada verifica o PNG assinado de cada tier, as posições das mãos, os segmentos e a região de contato. Os quatro materiais têm a mesma alfa e os mesmos 52 pixels de contato K2 na imagem de origem, com máscaras de cor próprias.

A prova a 60 Hz executou 36 ações e 11.733 verificações, incluindo 522 amostras pareadas de aproximação, 24 acertos com uma marca e 12 balanços livres sem custo ou efeito. Cobriu as rotas padrão, oeste e sul, mais dois pontos de limite sul por material. O balanço livre imediatamente antes da primeira admissão conservou 2 px de separação, sem custo nem marca. O golpe depois de nove passos de deslizamento encontrou a mesma célula (30, 12), encostou e produziu uma marca. Na colisão oeste, a cabeça da picareta conservou o plano frontal do piloto, com corpo e parte inferior da ferramenta nas camadas originais.

As melhorias foram obtidas pelo método real de compra, com recursos de uma história privada. Cobre, ferro e lunar capturaram forças 2, 3 e 4. Cada acerto custou 4 de energia, esgotou o minério de HP 2, liberou só a reserva atingida e concedeu um cobre e oito XP. Balanços livres preservaram HP, energia e inventário. Os pontos de efeito e a classificação óptica correspondem aos mesmos pés e células da picareta inicial.

A primeira coleta mostrou os golpes reais, mas o observador passivo herdado ainda pedia tier 0 ao projetar K2 durante a caminhada. A segunda coleta corrigiu a resolução e exigiu uma máscara válida em toda posição amostrada. O [arquivo parcial](prior_passive_diagnostic01.zip) preserva a primeira coleta e as assinaturas originais.

O piloto continua restrito ao nordeste 2×2. A prova dos upgrades no 1×1, outras taxas, a avaliação visual em janela e a publicação seguem pendentes. Main, projeto, artes e ponteiros de produção preservaram as assinaturas de entrada e saída.

## Reprodução

Na raiz original, execute `audit_ne_tier_geometry01.py` e materialize a bancada com `build_ne_tiers01.py --materialize` na pasta pai. O controlador pai de cobre comum é preparado por `build_ne_lean01.py --materialize`. Execute `run_ne_tiers01.py --godot <executável de console> --output test-results/<pasta nova>` e repita com `--south-boundaries` em uma segunda pasta. `archive_ne_tiers01.py` recebe as duas saídas, a matriz free04 original, o ensaio free04 tardio e o caminho de saída sem extensão.

O [recibo nativo](native_ne_tiers01.json), o [arquivo nativo](native_ne_tiers01.zip) e a [auditoria dos materiais](ne_tier_geometry01.json) preservam os resultados, as assinaturas e as máscaras.
