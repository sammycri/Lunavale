# Errata da comparação de fontes sul

Os dois alertas de texto em `qa_south_rig_sources01.json` e `qa_south_rig_sources02.json` vieram do meu leitor implícito CP1252 no Windows. O perfil antigo contém a seta literal em UTF8 e o novo usa escape JSON. A leitura correta por `read_bytes().decode('utf-8')` confirma **sete dicionários completos de direção iguais**, inclusive U+2192 nas duas diagonais. Nenhuma fonte foi alterada para resolver o alerta.

Os relatos anteriores ficam preservados para rastreio; a contraprova correta está em `qa_south_rig_sources03_encoding_correction.json`. A conferência de partições, pixels de pele e SHA não dependia desse texto e continua válida.

Outra precisão de nomenclatura: existem quatro tiers, 32 combinações direção/tier e **64 definições de projeção de equipamento**, pois uma combinação pode usar mais de uma projeção. O campo anterior que chamou as definições de32 deve ser lido como combinações. A igualdade integral do equipamento foi conferida, independentemente dessa contagem.
