# Contato noroeste no canto inferior esquerdo do cobre 2×2

As sementes 82424 e 84418 repetiram o mesmo problema nas aproximações −3,25 e central. Na faixa −3,25 havia dez apoios com vão por semente, incluindo o deslizamento no primeiro bloqueio. Na central havia três. São 104 golpes considerando os quatro níveis e as duas sementes. O maior vão nesse recorte mede 4 px.

A nova pose atua sobre o contorno assinado do cobre 2×2, depois de o controlador admitir a célula inferior esquerda e as regras noroeste anteriores terminarem. O ajuste procura uma aresta do aço dentro da célula congelada. A escolha usa a posição relativa à reserva, com os pés entre 16 e 44 px no eixo horizontal e entre 69 e 91 px no vertical a partir do canto superior esquerdo. O seletor e a colisão do personagem continuam sendo os mesmos.

Em dez apoios distintos, a ferramenta rígida faz um ajuste de até 2 px ou 7° enquanto o corpo mantém o mesmo raster. Nos outros três, o cabo e as mãos deslocam-se juntos. Os dois apoios mais distantes usam até 3 px de extensão, com dois quadros de impacto e cinco quadros de recolhimento derivados do registro assinado. O apoio próximo usa a variante que já existe. Todos conservam a sola na mesma posição.

| Semente | Vãos reparados | Marcas anteriores preservadas | Ainda sem marca |
| --- | ---: | ---: | ---: |
| 82424 | 52 | 208 | 80 |
| 84418 | 52 | 208 | 80 |
| Total | 104 | 416 | 160 |

Os 104 golpes produzem contato de aresta dentro da célula, em profundidade −10. As posições dos pés, a seleção, a linha de visão e o primeiro bloqueio repetiram o laudo da varredura. Nos passos 26 a 31 de −3,25, a ponta de referência fica uma célula a oeste em 48 amostras. A aresta que gera a marca toca dentro da célula congelada. Os 16 casos W03 assinados preservam marcas e alcances. A bancada valida a marca central e cancela o golpe antes do dano nos casos reparados. [Contrato central de marca](../../bundle01/materials01/angles01/seed_sweep01/cell_mark01/README.md)

A preparação e o quadro final continuam iguais. A cabeça mantém o ponto de contato até 179 ms, começa o recolhimento na mesma posição em 180 ms e volta ao registro original até 246 ms. Na primeira versão, a lâmina voltou a tocar no passo 29 depois de se separar nas amostragens a 60 e 144 Hz. A versão final prefere um deslocamento de 1 px para cima e uma rotação de +4°. As amostragens de 30, 60 e 144 Hz confirmaram o retorno sem segundo toque. Cada palma manteve ao menos dois pixels de madeira sob a mão. [Prancha do movimento em 2×](noroeste_cobre_2x2_2x.png)

Os 160 casos restantes estão nas faixas −10,5, +3,25 e +10,5. A faixa −10,5 concentra 104 casos e chega a 8,06 px de separação. Os dados incluem a célula escolhida, o pé e o par de pixels dos vãos. A bancada permanece privada.

## Reprodução

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_corridor01'
python -B "$work/build_nw_large_arms01.py"
python -B "$work/audit_nw_large_corridor01.py" test-results/nw_2x2_cpu_novo.json --search
python -B "$work/run_nw_large_corridor01.py" --godot $godot --archive-project test-results/seeds04_novo --output test-results/nw_2x2_privado_novo
python -B "$work/archive_nw_large_corridor01.py" test-results/nw_2x2_privado_novo test-results/nw_2x2_cpu_novo.json test-results/nw_2x2_laudo_novo
~~~

A repetição refinada reutilizou a primeira cópia privada por falta de espaço para outra montagem. O executor preservou os pinos anteriores e gravou a nova prova sob um caminho próprio. O primeiro relatório W03 dessa repetição ficou incompleto por falta de espaço. A nova execução dos 16 controles passou com os mesmos pinos da versão refinada. [Módulo](northwest_large_corridor01.gd.txt) · [Pinos dos atlas](atlas01.json) · [Recibo](receipt01.json) · [Relatórios e código materializado](native_nw_large_corridor01.zip)

