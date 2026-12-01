# Caminhada até depósitos 1×1

A bancada percorreu 384 aproximações por teclado a 60 Hz. São oito direções, três faixas laterais (−7, 0 e +7) e quatro níveis de picareta para pedra, cobre, ferro e cristal 1×1. Cada rota usa um depósito do mundo gerado na semente 81427. A pedra está no bosque, o cobre no piso 1, o ferro no piso 5 e o cristal nos pisos 8 e 9.

A bancada usa um ponto de chegada controlado por rota. O herói caminha com o movimento normal e sem alterar o mapa. A amostra começa com um gesto livre completo e termina no primeiro desvio do percurso causado pelo depósito escolhido. O teste confere cada eixo separadamente, na ordem do movimento do jogo. A posição alcançada ao deslizar entra como amostra separada. O plano escolhe a primeira configuração de piso válida e o corredor com mais passos de seleção, sem consultar o contato visual. A matriz cobre as rotas escolhidas em uma semente.

O registro contém 7.696 posições de caminhada. Em 4.140 delas, Espaço congelou a célula mostrada e o depósito correspondente. A bancada conferiu direção, nível e superfície assinada, avaliou o raster do quadro de impacto e cancelou a ação antes de alterar HP, energia, XP ou itens. As 384 ações livres chegaram ao repouso sem débito nem marca. Os quatro ensaios restauraram o progresso e preservaram as fontes.

| Superfície | Posições selecionadas | Contatos no impacto | Vãos visíveis |
|---|---:|---:|---:|
| Pedra | 1.036 | 948 | 88 |
| Cobre | 1.036 | 956 | 80 |
| Ferro | 1.036 | 904 | 132 |
| Cristal | 1.032 | 920 | 112 |
| Total | 4.140 | 3.728 | 412 |

A cabeça da ferramenta estava visível em todos os 412 vãos. A faixa leste +7 concentrou 64 deles, com máximo de 5,66 px no ferro. A maior separação de toda a matriz foi 7,28 px no cobre. O leste +7 é a primeira frente de correção comum aos quatro materiais. A preparação nordeste continua com sua própria revisão.

No cristal do piso 8, o passo 12 da aproximação nordeste −7 mantém a célula (15, 17) na mira, perde o depósito por uma consulta de visada e o recupera no passo seguinte. Isso ocorre nos quatro níveis. O primeiro ponto bloqueado (471,310; 571,524) está livre de terreno e é rejeitado pela colisão de outro recurso. Na faixa noroeste −7 de cada material, o fim da caminhada muda a mira para outra célula vazia. O recibo guarda os ticks das duas ocorrências. A [prova complementar de visada](../sight_corner01/README.md) mostrou que a amostragem atravessa a quina do ferro também nos passos vizinhos, mas só detecta o colisor no passo 12.

Os números indicam os problemas a corrigir. O ensaio ainda precisa de repetições com transação real, taxas diferentes, captura em janela e outras sementes e dimensões para sustentar a conclusão de BL-007.08.

[Recibo por material, direção e faixa](receipt01.json) · [Relatórios, registros brutos e fonte materializada](native01.zip) · [Sonda](../material_corridors01.gd.txt)

## Reprodução

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01'
python -B "$work/run_material_corridors01.py" --godot $godot --output test-results/corredores_novo
python -B "$work/archive_material_corridors01.py" test-results/corredores_novo test-results/corredores_laudo_novo
~~~
