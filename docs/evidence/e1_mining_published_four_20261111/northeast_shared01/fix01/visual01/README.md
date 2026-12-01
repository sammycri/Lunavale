# Captura consecutiva do nordeste

Executor preparado para a picareta inicial e a lunar, com o cobre comum 1×1 e 2×2. Cada combinação registra um balanço livre no último passo antes da admissão, o primeiro golpe aceito e o primeiro golpe na colisão. São 32 quadros consecutivos a 60 Hz por gesto, desde o repouso anterior até o seguinte, em 960×540. A captura usa o controlador de mineração assinado, os sprites publicados de cada material e os mesmos percursos de entrada da matriz. O 2×2 sul é o caso principal. A opção oeste acrescenta o golpe em que a cabeça cruza o plano da pedra.

A varredura offline projetou K0 e K1 sobre 80 pares de posição e material, em 720 quadros. O cálculo usa a alfa dos atlas, a posição dos pés, o recorte corporal e a ordem de desenho da pedra. Contou apenas cores de preenchimento metálico, excluindo o contorno compartilhado. Nos balanços livres de entrada, a projeção encontrou risco de a picareta aparecer sobre o minério antes de K2, mesmo com o balanço final separado e sem efeito.

| Ponto livre | Pés | Célula | Preenchimento previsto em K0 | Preenchimento previsto em K1 |
| --- | --- | --- | ---: | ---: |
| Entrada 1×1 | (980.6024, 205.5968) | (31, 6) | 7 px | 10 px |
| Entrada sul 2×2 | (949.2681, 428.6827) | (30, 13) | 25 px | 18 px |

Os picos foram os mesmos para a picareta inicial e lunar. Nenhuma sobreposição de preenchimento foi prevista nos controles de balanço de centro e na saída 1×1. A projeção não substitui a inspeção da janela. O auditor das capturas compara pixels que mudaram em relação ao repouso com cores do mesmo material medidas no próprio quadro.

## Resultado da captura focada

A captura nativa do 2×2 sul com a picareta inicial registrou 96 PNGs consecutivos e passou 1.281 verificações. No balanço livre junto à entrada, o aço cobriu até 25 pixels da pedra em K0 e 18 em K1. O K2 permaneceu separado, sem dano, custo ou marca. Os dois golpes admitidos mantiveram o contato e uma marca. A análise calibrou a cor pelo mesmo material no K2 separado, pois nenhum pixel de preenchimento ficou disponível fora da pedra nas duas poses de preparação daquele balanço. [Prancha e amostras assinadas](capture_south01/sample01.json) · [Auditoria GPU](capture_south01/windup_gpu01.json)

## Busca de uma nova preparação

A busca reaproveitou as cinco vistas originais por material, manteve o pivô dos pés e a palma principal, e mediu 51.435 combinações por pose sobre 140 posições livres. O intervalo de rotação cobriu uma volta em passos de 0,05 rad, com deslocamentos de até 4 px por eixo do conjunto superior. Os quatro atlas conservam as mesmas 134 coordenadas de preenchimento metálico nessas vistas. A busca verificou se o metal fica visível depois da oclusão pelo ator e sem sobrepor o cobre. O K2, o recolhimento e a seleção ficaram fora da alteração.

Nenhuma combinação preservou as duas palmas dentro de 2 px e eliminou a sobreposição. A melhor combinação com as duas palmas ainda deixa 12 pixels na união de sobreposições de K0 e 19 em K1. As combinações sem sobreposição mais próximas pedem mudar a palma secundária cerca de 9 px no mundo. As suas pontas ficam em torno de (+14,63; −14,61) px em K0 e (+17,18; −12,19) px em K1 em relação aos pés. O K2 livre existente leva a ponta para aproximadamente (+19; −22) px. Assim, a ferramenta precisaria subir em tela para chegar ao golpe, contrariando a trajetória procurada. Nenhuma alternativa dentro desse recorte manteve aço visível, posição elevada à esquerda e ausência de sobreposição. Os pinos, ângulos e máscaras estão no [recibo da busca](windup_pose_search01.json).

A retomada deve preparar duas poses livres próprias, com o antebraço e a palma secundária desenhados para levar a cabeça da picareta para trás do ombro em K0 e avançar em K1, com perfil compatível com os sprites de cada material. A captura nativa de controle fixa os pés, a célula e as cores para comparação. A preparação admitida não foi redesenhada. Nenhuma candidata foi integrada.

## Execução

A preparação verifica os hashes, gera a bancada e imprime as quatro combinações sem iniciar Godot.

~~~powershell
$work = 'docs/evidence/e1_mining_published_four_20261111/northeast_shared01/fix01/visual01'
python -B "$work/run_ne_visual01.py" --prepare-only
python -B "$work/audit_ne_windup01.py" "$work/windup_projection01.json"
~~~

Com a janela liberada, a execução captura as quatro combinações em sequência. Use `--include-west` para acrescentar os dois controles de oclusão, ou `--material starter --size 2x2` para repetir só o caso focado. Repita os mesmos filtros na etapa de arquivamento.

~~~powershell
python -B "$work/run_ne_visual01.py" --capture --godot $godot --output test-results/e1_ne_visual01
python -B "$work/run_ne_visual01.py" --archive-only --output test-results/e1_ne_visual01 --archive test-results/e1_ne_visual01_review
python -B "$work/audit_ne_windup_gpu01.py" test-results/e1_ne_visual01 test-results/e1_ne_visual01_review/windup_gpu01.json
~~~

O arquivo de revisão verifica o foco, a posição dos pés, a sequência de quadros e as assinaturas. Os GIFs incluem todos os quadros, com a duração ampliada para inspeção. O ZIP guarda laudos e quadros selecionados. `--keep-originals` preserva os PNGs completos de todos os quadros no ZIP. Main, projeto, fonte de produção e ponteiros permanecem inalterados. A abertura da janela requer o modo de captura explícito.
