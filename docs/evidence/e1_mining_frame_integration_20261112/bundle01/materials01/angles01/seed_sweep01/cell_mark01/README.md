# Marca de mineração dentro da célula 2×2

O ajuste entra no cálculo da marca da picareta, imediatamente antes de avaliar os pixels do aço. O código obtém a célula do contato já congelado e limita a avaliação ao retângulo dessa célula. Quando a pose também delimita o contato, a avaliação usa a interseção dos dois limites. Sem testemunho dentro da célula, o impacto devolve o mesmo valor ausente já usado pela rotina de efeitos. O dano ainda é resolvido pela ocupação da célula e pela regra de energia existente.

A prova repetiu com teclado os 3.480 impactos de cobre 2×2 das sementes 82424 e 84418 sobre a candidata combinada05. Cada posição manteve os pés, a seleção, o primeiro bloqueio e o contato visual antes do novo recorte. A bancada chamou o cálculo central e comparou o ponto com a leitura independente do aço na célula.

| Semente | Marca preservada | Marca reposicionada | Só a célula vizinha tocava | Vão anterior |
| --- | ---: | ---: | ---: | ---: |
| 82424 | 1.280 | 144 | 8 | 308 |
| 84418 | 1.272 | 144 | 12 | 312 |
| Total | 2.552 | 288 | 20 | 620 |

As 308 posições antes marcadas na célula vizinha também completaram o golpe real. Cada transação aplicou o dano uma vez, debitou quatro pontos de energia e preservou a recompensa e a experiência quando a pedra quebrou. As 288 com contato interno emitiram uma marca nesse ponto. As 20 restantes mantiveram dano e custo e terminaram sem marca. A prova restaurou o estado descartável após cada transação para percorrer as próximas posições da mesma reserva.

Os 16 controles W03 assinados repetiram os quatro níveis e alcances 0, 1, 3 e 4. Os pontos antigos, a pose e a seleção coincidiram. O limite central atua sobre a marca 2×2. A preparação, as poses da família, a textura e o seletor continuam os da candidata usada no ensaio.

## Reprodução

O trecho em `frame_contact_cell_bounds01.gd.txt` entra antes de `_mining_frame_contact.evaluate` dentro de `_frame_contact_point`. O executor materializa a mudança em uma cópia privada do controlador combinado05 e verifica os relatórios da dupla leitura. [Trecho de integração](frame_contact_cell_bounds01.gd.txt)

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/seed_sweep01/cell_mark01'
python -B "$work/run_cell_mark01.py" --godot $godot --archive-project test-results/seeds04_novo --output test-results/cell_mark_novo
python -B "$work/archive_cell_mark01.py" test-results/cell_mark_novo test-results/seeds_2x2_novo test-results/cell_mark_laudo
~~~

[Recibo](receipt01.json) · [Provas nativas e transações](native_cell_mark01.zip)

