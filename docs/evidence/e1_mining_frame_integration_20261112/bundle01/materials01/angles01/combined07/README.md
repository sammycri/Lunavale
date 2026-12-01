# Sétima rodada conjunta da mineração

A candidata integrou a pose norte do cristal 1×1, a extensão dos antebraços noroeste 1×1 e os alcances diagonais do cobre 2×2. Os atlas noroeste passam pelo resolvedor de textura da cena de ensaio, com verificação de arquivo, pixels e dimensões. As novas poses entram quando a célula já está selecionada e o aço da pose anterior deixa um vão.

| Frequência | Posições admitidas | Contatos | Vãos |
| --- | ---: | ---: | ---: |
| 30 Hz | 2.092 | 2.092 | 0 |
| 60 Hz | 4.132 | 4.132 | 0 |
| 144 Hz | 9.496 | 9.496 | 0 |

Os 44 contatos novos a 144 Hz são 12 norte e 32 noroeste. A caminhada, a célula e os pontos dos contatos anteriores coincidiram com a sexta rodada. No noroeste, dois golpes em janela acionaram a variante com antebraços redesenhados. O cobre perdeu 1 HP. A pedra quebrou e entregou duas unidades e 8 XP. Ambos custaram 4 de energia e deixaram uma marca na célula. [Quadros em janela](native01/noroeste_2x.png)

Nas sementes 82424 e 84418, a rodada recuperou 100 contatos 1×1 em 13.116 posições. Restam 216 vãos nessa amostra. No cobre 2×2, 32 marcas novas ficaram na célula escolhida, 24 no sudoeste e oito no sudeste. Restam 608 posições sem marca nas duas sementes. A comparação preservou os 64 controles leste, os 16 W03 e as cinco tentativas no piso misto após Continuar, em 680 verificações. As rotas fracionárias do cobre 2×2 foram canceladas após a leitura da pose. [Recibo conjunto](native01/receipt01.json) · [Originais e código materializado](native01/native01.zip)

Os próximos pilotos já têm provas separadas. Três novas poses norte fecharam 24 vãos do cristal 1×1 nas duas sementes, com 24 golpes pagos. A manga curta sudeste fechou 24 vãos de cobre 2×2 com 24 golpes pagos. Os novos antebraços noroeste 2×2 fecharam 104 vãos e preservaram 416 marcas e os 16 controles W03. Esses três lotes aguardam integração e revisão conjunta. [Cristal norte](../../../../north01/crystal_deep01/README.md) · [Cobre sudeste](../../../../southeast01/corridors01/holdout_large01/short_cuff01/README.md) · [Cobre noroeste](../../../../northwest01/large_corridor01/README.md)

A campanha da sexta rodada foi repetida com prazo maior e parou no capítulo 17 ao atingir esse limite. A [campanha da sétima rodada](campaign01/receipt01.json) terminou os 18 capítulos. Os 12 pisos, 69 golpes, três melhorias e registros de Salvar e Continuar coincidiram com a quinta rodada. A família permanece em bancada.

Para repetir, use a pasta principal com a sexta rodada materializada, o executável de console do Godot e diretórios novos sob test-results. Execute run_combined_mining07.py com --baseline e --output, a varredura de sementes com --profile combined07, o controle 2×2 com --round 07 e run_northwest_capture07.py em janela livre. O arquivador aceita saídas recuperadas nas subpastas retry e retry2.
