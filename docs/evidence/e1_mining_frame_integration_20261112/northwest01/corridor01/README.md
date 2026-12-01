# Impacto noroeste nas reservas 1×1

As 736 amostras noroeste da primeira candidata conjunta incluíam 64 vãos, todos nas aproximações −7 e central. Na entrada, o aço precisava ganhar até 2 px para cima, com ajustes à esquerda em algumas posições. No fim da aproximação −7, a ponta esquerda já tinha passado a reserva e uma rotação de 4° a 14° deslocou o outro gume até sua borda oeste.

O módulo só atua quando a célula inteira já admitiu uma reserva 1×1 e o observador do K2 ainda encontra um vão. Mantém os recortes assinados, a profundidade −10 e o corpo, incluindo as duas palmas. Testa apenas correções que conservem o eixo do cabo a até 2 px dos encaixes, com pelo menos 20 pixels de aço visível, e exige contato de aresta ou área dentro da célula. A seleção e a linha de visão permanecem no controlador de jogo. Os ajustes usados nesta rodada foram de até 1 px à esquerda, 2 px para cima e rotações de −4° a +14°.

| Superfície | Vãos reparados | Impactos noroeste com contato |
| --- | ---: | ---: |
| Cobre | 16 | 184/184 |
| Ferro | 20 | 184/184 |
| Cristal | 16 | 184/184 |
| Pedra | 12 | 184/184 |

A cópia privada do segundo controlador conjunto repetiu as 384 rotas por teclado a 60 Hz. Os 672 impactos noroeste que já tocavam conservaram as marcas. As 3.396 amostras de outras vistas coincidiram com a rodada anterior. Os 16 controles W03 de cobre 2×2 repetiram os alcances 0, 1, 3 e 4 e os pontos originais nos quatro níveis. Os gestos foram cancelados depois de ler a pose e antes do dano.

## Preparação e recolhimento

A preparação mantém os mesmos comandos K0 e K1, incluindo a projeção do cabo já analisada no ferro e no cristal. O quadro de impacto sustenta o mesmo ponto em 140, 150, 167 e 179 ms. O início de K3 em 180 ms compartilha a posição da ponta com o fim de K2 e a correção vai a zero até 246 ms. Nas 64 poses, o erro máximo de registro foi de 1,893 px e cada região da palma ainda cobriu de dois a quatro pixels de madeira, considerando o menor valor de cada gesto. O ensaio de arredondamento percorreu 6.422 estados de retorno por nível nos comandos assinados. [Análise da preparação](../../bundle01/materials01/angles01/northwest_shaft01/README.md)

O acompanhamento em quartos de milissegundo encontrou zero sobreposição de área entre aço e pedra no retorno. O último toque foi em 221,25 ms. Na pedra central, passo 8, houve um segundo contato de vértice curto junto a 200 ms, depois de a aresta se separar. Nenhuma das amostragens de 30, 60 ou 144 Hz viu um segundo toque depois de uma amostra sem contato. Esse detalhe ficou registrado para a revisão visual.

## Ponta registrada e ponto de contato

Todos os 64 reparos produzem uma aresta tocando dentro da célula congelada. A ponta esquerda usada como referência do efeito fica na célula vizinha a oeste em 20 amostras. São cinco posturas que se repetem nos quatro níveis, sempre na faixa −7.

| Material e passo | Célula | Ponta de referência | Testemunho da aresta |
| --- | --- | --- | --- |
| Cobre 27 | (9,8) | (280,138; 265,667) | (291; 270,5) |
| Ferro 26 | (15,14) | (471,951; 460,327) | (484; 460,5) |
| Ferro 27 | (15,14) | (473,999; 456,836) | (484; 460,5) |
| Cristal 27 | (15,3) | (472,138; 105,667) | (482; 109,5) |
| Pedra 27 | (35,26) | (1110,951; 842,327) | (1123; 842,5) |

Foram encontradas 41 alternativas com a ponta dentro da célula. Todas introduzem entre 7 e 36 pixels de aço sobre a área da pedra durante o impacto e o recolhimento. A única alternativa que mantém o corpo original, no ferro passo 26, requer girar +33°, mover (−1,−1) e deixa somente um pixel de madeira sob uma das palmas. O piloto conserva os reparos de aresta e a posição original do corpo. Os dados dos 20 casos e todas as alternativas estão no arquivo de evidência.

## Reprodução e integração

O Main chama `choose_northwest_small` após congelar um alvo 1×1. O leitor resolve a pose original e registra a correção para K2 e K3. O observador recebe a rotação efetiva da cabeça e o limite da célula. Os casos 2×2 continuam pelo leitor W03. A revisão em janela e a publicação ficam pendentes. [Módulo](northwest_corridor01.gd.txt) · [Preparo do teste](run_nw_corridor01.py)

- [Recibo e pinos](receipt01.json)
- [Relatórios, fontes e análise do recolhimento](native_nw_corridor01.zip)
- [Prancha de preparação, impacto e recolhimento](noroeste_impacto_retorno01.png)

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/northwest01/corridor01'
python -B "$work/audit_nw_corridor01.py" --output test-results/nw_cpu_novo.json --search-signed-only
python -B "$work/audit_nw_release01.py" test-results/nw_recolha_novo.json
python -B "$work/audit_nw_edge_alternatives01.py" test-results/nw_ponta_novo.json
python -B "$work/run_nw_corridor01.py" --godot $godot --output test-results/nw_privado_novo
python -B "$work/archive_nw_corridor01.py" test-results/nw_privado_novo test-results/nw_cpu_novo.json test-results/nw_laudo_novo --release test-results/nw_recolha_novo.json --alternatives test-results/nw_ponta_novo.json
~~~

