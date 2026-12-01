# Preparação noroeste no ferro e no cristal 1×1

Os 48 gestos por teclado reproduziram as posições arquivadas no ferro do piso 5 e no cristal do piso 8. Em cada minério, 12 gestos admitidos tocaram no K2 a −10 aos 140 ms. Os 12 gestos livres terminaram sem marca, custo, dano ou recompensa. A aproximação controlada usa os 1,5 px finais com eventos de teclado, conforme o ensaio original. As poses, células, coordenadas e testemunhos arquivados coincidiram. [Prancha de preparação e impacto](comparacao_nw_2x.png)

| Preparação K0/K1 | Ferro | Cristal |
|---|---:|---:|
| Amostras a 30, 60 e 144 Hz e junto à troca de quadro | 936 | 936 |
| Poses distintas de preparação | 132 | 132 |
| Menor vão visível entre a cabeça e a pedra | 1,41 px | 2,24 px |
| Cabeça tocando pela área, borda ou vértice | 0 | 0 |
| Maior sobreposição visível do cabo e contorno | 4 px | 4 px |

A medida inclui um envelope conservador nas primeiras 18 linhas do recorte da cabeça. O aço colorido ocupa as linhas 6 a 15 nas quatro picaretas. Os pixels de sobreposição vêm das linhas 25 a 27. São a madeira marrom e o contorno escuro do cabo a 5–7 px da mão. Em oito poses livres por minério, o corpo ou a pedra ocluem completamente o envelope da cabeça. A bancada verificou a ordem de desenho antes de contar pixels visíveis. [Detalhe do cabo em amarelo, gume em ciano e pixel de pedra em rosa](detalhe_cabo_nw_5x.png) · [Recibo](receipt01.json)

Na prancha, a madeira sobre a pedra fica junto à mão levantada e a ponta da cabeça aparece acima do herói. A cabeça só desce até a borda no K2. A sobreposição é uma projeção do cabo na preparação. As duas poses de preparação, o K2 e as pegas seguem os desenhos existentes. O W03 2×2 conserva seus atlas e seu leitor. A revisão usou a composição dos rasters e a execução sem janela. [Prova já assinada do W03 2×2](../../../../northwest01/w03_reach01/direction01/README.md) · [Fonte, poses e relatórios nativos](native_nw_shaft01.zip)

As primeiras cópias privadas exigiram dois ajustes de bancada. A seleção do noroeste passou a filtrar a repetição sem reduzir a tabela usada pelas outras funções. A segunda cópia usava a configuração Git de projeto e a campanha exigia a configuração assinada presente na pasta original. A terceira copiou essa configuração e passou. Os scripts compartilhados, o ponteiro e os atlas permaneceram fora das mudanças.

## Reprodução

Use o executável Godot console, as importações já disponíveis e uma saída nova.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northwest_shaft01'
python -B "$work/run_nw_shaft01.py" --godot $godot --output test-results/e1_nw_shaft_review01
python -B "$work/archive_nw_shaft01.py" test-results/e1_nw_shaft_review01
~~~
