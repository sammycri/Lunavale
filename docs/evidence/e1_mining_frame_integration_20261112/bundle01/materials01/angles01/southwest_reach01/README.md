# Alcance sudoeste em depósitos 1×1

A [matriz de caminhada](../corridors01/README.md) encontrou 64 vãos sudoeste no impacto. A maior parte apareceu no fim da faixa −7. A sonda testou deslocamentos inteiros da picareta e das palmas, conservando a ponta e a marca dentro da célula congelada. Em cada caso admitiu contato por área ou aresta e conferiu os vínculos das palmas com as mangas no impacto, na chegada e na recolha. A verificação rejeita sobreposição nova antes do contato. Os alcances existentes de cobre têm precedência.

O piloto selecionou sete alcances após o gesto original. A maior extensão medida foi (+3, −7) px. A tabela abaixo compara as mesmas posições, célula selecionada, níveis, rochas e limites de colisão. São 4.140 quadros de contato por teclado a 60 Hz, cancelados antes do custo. A trajetória dos 384 gestos livres também foi repetida.

| Superfície | Vãos sudoeste corrigidos |
|---|---:|
| Pedra | 16 |
| Cobre | 4 |
| Ferro | 20 |
| Cristal | 24 |

As outras 4.076 posições mantiveram o mesmo testemunho, incluindo os vãos das outras vistas. Os 64 deslocamentos escolhidos passam no [auditor de palmas e preparação](audit_motion01.py). A correção exige o hash de uma das quatro superfícies 1×1 da bancada. [Recibo comparativo](native01/receipt01.json) · [Relatórios e fonte do piloto](native01/native01.zip)

Duas caminhadas até o extremo da faixa −7 repetiram o golpe inteiro em janela com (+3, −7) px. A picareta inicial deixou o ferro com 2 HP, com marca em (497,5; 473). A lunar quebrou o cristal, marcou (781,5; 344) e entregou um cristal e 8 XP. Cada golpe debitou 4 pontos de energia e registrou um único contato. A prancha mostra a preparação, o toque no ferro e o recolhimento. O cristal some no evento porque o golpe esgota sua reserva. [Prancha 2×](paid01/sudoeste_2x.png) · [Recibo e quadros originais](paid01/receipt01.json)

A primeira montagem do piloto chamava de novo a função que consome a escolha do quadro, então não aplicava os alcances. A versão arquivada usa o quadro congelado e repetiu a matriz. A primeira chamada gráfica passou uma opção que já pertence ao executor e parou antes de abrir a janela. A repetição registrou 18 quadros com foco. O piloto continua no controlador de ensaio. As outras dimensões, taxas e a integração com os ajustes de visada, leste e nordeste ainda precisam da prova conjunta.

## Reprodução

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/southwest_reach01'
python -B "$work/run_southwest_reach01.py" --godot $godot --output test-results/sudoeste_sonda
python -B "$work/audit_motion01.py" test-results/sudoeste_sonda test-results/sudoeste_sonda/motion01.json
python -B "$work/run_southwest_reach01.py" --godot $godot --output test-results/sudoeste_piloto --candidate
python -B "$work/archive01.py" test-results/corredores_novo test-results/sudoeste_sonda test-results/sudoeste_piloto test-results/sudoeste_sonda/motion01.json test-results/sudoeste_laudo
python -B "$work/run_southwest_reach01.py" --godot $godot --output test-results/sudoeste_ferro --candidate --paid iron --gpu
python -B "$work/run_southwest_reach01.py" --godot $godot --output test-results/sudoeste_cristal --candidate --paid crystal --paid-tier 3 --gpu
python -B "$work/archive_paid01.py" test-results/sudoeste_ferro test-results/sudoeste_cristal test-results/sudoeste_laudo_pago
~~~
