# Cristal 1×1 ao norte em aproximações profundas

Três poses de K2 fecham os vãos que restaram após o ajuste pequeno do cristal norte. Nas sementes 82424 e 84418, a caminhada por teclado reproduz as mesmas três posturas relativas e confirma a marca dentro da célula nos quatro níveis. As células são (7, 9) e (26, 5), respectivamente, no piso 8.

| Faixa e passo | Picareta em K2 | Aço visível | Maior distância da pega à mão |
| --- | --- | ---: | ---: |
| −3,25 no passo 30 | (0, +2) px e 8° | 39 px | 0,330 px |
| +10,5 no passo 29 | (0, +4) px e 16° | 48 px | 0,329 px |
| +10,5 no passo 30 | (+1, +5) px e 24° | 44 px | 0,559 px |

Os três recortes redesenham as duas mangas e palmas sobre a mesma pose norte. Preservam o cabelo e o apoio, com todos os pixels a partir da linha nativa 33 idênticos. A transformação da picareta é rígida e mantém fonte, escala e profundidade do nível equipado. O personagem ainda recolhe a ferramenta no K3 original. A prancha registra a preparação, o quadro antigo, o novo quadro e o começo do recolhimento, em 1× e 2×. [Prancha](north_crystal_deep_preview01.png) · [Pinos da arte](art_receipt01.json)

A escolha usa o cristal 1×1 assinado, a célula e o contorno já admitidos. O leitor tenta primeiro o ajuste menor já comprovado. As três poses novas só entram quando a preparação continua livre de sobreposição e uma pose deixa marca de borda ou área no interior da célula. A guarda mede o registro das duas mãos na pose rasterizada e exige 30 px de aço visível. A escolha fica congelada para o golpe.

Os 24 golpes pagos por teclado tiveram uma única aplicação de dano, 4 de energia, HP esperado, marca na célula e retorno ao repouso. As amostras prévias ao impacto não mostraram contato antecipado, marca ou dano. O limiar permanece 140 ms, cruzado a 150 ms na simulação a 60 Hz. Os quadros fora de K2 e os pés durante o golpe continuam idênticos.

Cada semente mantém as 308 outras amostras norte e 1.320 das demais vistas idênticas ao piloto anterior. O controle a 144 Hz preserva as 432 amostras norte e 1.924 das demais vistas. O controle 2×2 da semente 82424 mantém as 320 amostras norte e 1.420 das demais vistas. As 24 transações também somam 216 amostras de preparação em tempo real. [Recibo nativo](native_receipt01.json) · [Relatórios integrais](native_north_crystal_deep01.zip)

## Reprodução e integração

Use a base da prova [do ajuste pequeno](../crystal_small14401/README.md) para montar um projeto privado, depois execute `python -B <pasta>/stage_deep01.py <projeto>`. Para a base `combined05` de 144 Hz, acrescente `--rates`. O estágio assina o helper, atlas e script da bancada sem mudar a configuração pessoal. Execute `test_mining_seed_sweep01.gd` com `--sweep-crystal` ou `--sweep-large` e a variável `LUNAVALE_SWEEP_SEED`. A bancada de transações `test_north_crystal_deep_paid01.gd` é gerada a partir do script das sementes e de [north_deep_paid01.gd.txt](north_deep_paid01.gd.txt) e a opção `--north-deep-paid`.

Aplique [o trecho do leitor](rates_deep_patch01.diff) a uma candidata que já contenha o ajuste pequeno. [O helper gerado](generated_helper01.gd.txt) carrega os PNGs crus uma vez na montagem privada, sem importação. Na integração, associe os mesmos hashes às texturas do resolvedor do jogo e preserve a escolha no relógio. Esta prova é privada e foi feita sem janela.

A primeira montagem do controle 144 Hz ficou incompleta quando o disco encheu. O segundo projeto privado concluiu os pinos, a montagem e a matriz. O arquivo integral foi montado em D: e o ZIP íntegro de 319.229 bytes foi copiado para este diretório.
