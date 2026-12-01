# Viabilidade geométrica da janela curta E: retida

21/10/2026. Experimento da coordenação antes de produzir intervalos ou alterar o runtime. `screen.gd` deriva as quatro transformações A/B/C1/D2 do fixture estático aceito no Main; propõe fases0/.20/.40/.70, duração0,42s e janela ativa C1→D2. Não instala um perfil no jogo normal.

`result01.json`: a execução geométrica termina com99 contatos em144 posições históricas serializadas. Há9 desacordos com os108 acertos pretendidos: aproximações naturais na lane−2,5 dos quatro materiais, em duas ou três taxas. Os36 pontos externos continuam sem contato. A janela curta foi **retida por usabilidade**, apesar das poses estáticas aceitas. Não deslocar minério/ator, ampliar o cabeçote ou estreitar a exigência de aproximação para fazê-la passar.

`extract_positions.py` lê o resultado histórico identificado por SHA e preserva as posições em `historical_positions.json`. São strings Vector2 arredondadas do registro anterior: esta sonda não recupera as coordenadas completas, não é caminhada atual nem certifica limites subpixel. Usa o `ResourceGeometry` atual, perfis candidatos reais dos quatro materiais e intervalos de `MiningStroke`. Não exercita Main, LOS, custo, HP, animação, efeito ou retirada. Os hashes dos dez arquivos lidos ficaram estáveis.

Próximo estudo autorizado: acrescentar um nó explícito C2 tip(16,−12)/75° entre C1 e D2, com os mesmos alcance25, plano12, ferramenta e cabeçote2×3. Ainda não existe arte de C2. Seu resultado deve ficar em outro script/arquivo, preservando esta tentativa e sem confundir viabilidade geométrica com uma ação aprovada.
