# Prévia jogável do contato da picareta

Na pasta principal do Lunavale, execute `./tools/play.ps1 -MiningContactPreview`. A prévia abre no primeiro piso ao lado de um cobre 2×2, com a picareta equipada. Use Espaço para golpear e as setas ou WASD para experimentar outros ângulos. O jogo abre uma sessão nova com progresso e preferências próprios da prévia.

A cena usa as oito direções, os quatro níveis da picareta e as superfícies assinadas da décima rodada. A prévia começa em uma posição conhecida para comparar o impacto e a marca no chão. O [teste de abertura](../../../../../../../tests/playtest_mining_contact.gd) confirmou perda de 1 HP do cobre, consumo de 4 de energia e uma marca na célula selecionada.

A rodada preservou 15.720 contatos na matriz original, recuperou 28 contatos de depósitos 1×1 e 88 de cobre 2×2 nas sementes 82424 e 84418 e passou em 758 verificações no piso misto após Continuar. É a versão estável da prévia enquanto o pacote completo de mineração passa pela integração. [Relatório](native01/receipt01.json) · [Resultados originais](native01/native01.zip)
