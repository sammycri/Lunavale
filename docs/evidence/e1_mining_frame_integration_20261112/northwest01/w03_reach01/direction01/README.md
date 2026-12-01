# Preparação do W03 inferior esquerdo

O golpe assinado alcança a borda esquerda do minério, mas a preparação estende a picareta quase horizontalmente para a esquerda. A pedra ocupa a área acima e à direita do herói. Girar a picareta para dentro desse contorno com a mão na posição anterior criou pré-toque no raster.

O piloto levanta a lâmina quase na vertical, com o pivô da mão 4 px à esquerda e 4 px acima no primeiro quadro. No alcance intermediário, o gume da preparação passa de aproximadamente (909,4; 380,0) para (918,8; 360,5), aproximando a direção da lâmina da pedra. No fim da preparação, a mão desce até 11 px antes do impacto. O recorte da manga e o punho acompanham o cabo. Os dois encaixes de K2, a marca e a recolha de K3 continuam com os mesmos comandos assinados. [Comparação a 1×](comparacao_1x.png) · [Comparação a 2×](comparacao_2x.png)

A análise mediu 1.095 posições nos três intervalos autorizados, incluindo os limites de arredondamento. Nenhum pixel da ferramenta tocou a pedra durante a preparação, nos dois contornos e nos quatro níveis. O maior erro de registro da pega de preparação foi 1,045 px. [Faixas e medições](windows01.json)

Os 840 golpes por teclado reproduziram os mesmos registros da matriz assinada, com 288 cantos, 72 originais e 480 controles. Foram 71.724 verificações e 14.000 eventos. Os dois atlas de preparação foram importados pelo Godot em um projeto mínimo e carregados na cópia isolada. A captura GPU confirmou a preparação mais vertical e a descida junto à pedra nos alcances curto e extremo, com 22 quadros focados. [Captura e laudo](native_gpu01/README.md) [Recibo](matrix01_report01.json) · [Pacote](matrix01_archive01.zip)

O controlador conjunto importou os dois atlas e repetiu os 840 golpes a 30, 60 e 144 Hz. As transações, as marcas, as poses de impacto e os controles coincidiram com o piloto. No K2, parte da cabeça ainda aparece fora da massa, conforme o contato preservado na borda esquerda. [Recibo conjunto](direction_joint02_report01.json) · [Fontes e relatórios](direction_joint02_archive01.zip)

```powershell
python -B test-results/e1_nw_w03_direction01/build_direction01.py
python -B test-results/e1_nw_w03_direction01/audit_windows01.py
python -B test-results/e1_nw_w03_direction01/run_direction01.py --godot '<Godot console>' --label matrix02
python -B test-results/e1_nw_w03_direction01/archive_direction01.py matrix02
```

Para repetir a integração, execute `run_w03_joint01.py` no diretório acima com `--west-diagonal --directional-finish` e um novo `--label`. O pacote de comparação usa os 840 registros do piloto.


