# Ponte privada de espada, vara, rede e feedback 03

A candidata parte do Main privado `8df40020` e preserva a base normal `514a4e22`. O [recibo da ponte](feedback_bridge03.json) fixa a candidata, o helper, a bancada e os patches reversíveis. A revisão estática verificou o retorno byte a byte aos dois pontos de partida. O nome do membro de layout mudou no sucessor 03 para evitar conflito com as subclasses privadas mantidas no repositório.

O Main prepara uma pose da espada por quadro visível e usa os mesmos comandos para desenhar e reservar espaço. Os inimigos usam o mesmo recorte e registro para a silhueta e para o desenho. A barra é posicionada na ordem dos atores e desenhada após os objetos do cenário. A cifra usa a posição e a elevação da partícula já criada pelo resolvedor. O marcador de contato antes do recuo, dano, recompensa, captura da rede, texto do caderno e ramos da vara e da rega passam pelos caminhos existentes.

O [ensaio letal](../e1_combat_feedback_pair_20261111/lethal_foreground_review06.json) passou com 3.303 verificações e quatro capturas. A barra do morcego mantém 144 pixels de preenchimento nas quatro capturas, mesmo no ponto em que a pedra cobria a barra no desenho anterior. O número do slime abatido aparece após o contato e no repouso, com 25 pixels de preenchimento em ambos. O recibo de recompensa e a transação conferem com os da primeira tentativa. [Prancha da mina](../e1_combat_feedback_pair_20261111/native_lethal_depth_compare01.png).

## Ensaio da ponte sem trocar o Main normal

1. Copiar `combat_feedback_layout_runtime01.gd.txt` para `scripts/combat_feedback_layout.gd` e `test_sword_rod_net_layout_smoke03.gd.txt` para `tests/test_sword_rod_net_layout_smoke03.gd`, preservando os hashes do recibo.
2. Usar `tools/run_scoped_candidate.py` com `--script res://tests/test_sword_rod_net_layout_smoke03.gd`, diretório de saída novo e `--mode headless` ou `--mode gpu`. O smoke compila o Main candidato em memória e usa progresso isolado. Ele espera sete casos e dez capturas na janela, incluindo a captura real da rede e a posição da barra/cifra na espada.
3. Registrar separadamente os percursos de pares, o letal, a borda e o toque na candidata antes de repetir a bateria conjunta. A borda do ensaio privado passou, inclusive a ausência de barra para o alvo totalmente fora. O toque simultâneo ainda precisa de validação. O diagnóstico está em `tests/test_combat_feedback_layout02_edge_touch03.gd.txt`.

O Main e os dois ponteiros ativos permanecem no estado normal. A espada e o layout desta ponte continuam privados.

A bancada 03 parou na leitura de uma expressão de múltiplas linhas. A [bancada 04](test_sword_rod_net_layout_smoke04.gd.txt) agrupa a expressão e usa a mesma candidata. Passou nos sete casos a 267 verificações sem janela e 309 com janela, com dez PNGs. [Recibo da execução](layout_smoke04_review01.json).
