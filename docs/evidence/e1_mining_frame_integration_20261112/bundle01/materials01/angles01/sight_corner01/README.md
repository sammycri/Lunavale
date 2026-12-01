# Visada na quina do ferro junto ao cristal

Na aproximação nordeste −7 do cristal do piso 8, a mira continua na célula (15, 17). O depósito de ferro em (15, 18) atravessa o caminho até o centro do cristal, considerando os 9 × 5 px de extensão dos pés que o jogo usa para consultar visada. O teste mediu a interseção contínua com o footprint do ferro, e o terreno estava livre no ponto de bloqueio registrado.

| Passo | Comprimento da travessia no colisor do ferro | Resultado da amostragem atual |
|---|---:|---|
| 11 | 2,58 px | Permite |
| 12 | 1,58 px | Bloqueia |
| 13 | 0,43 px | Permite |

A consulta atual verifica pontos separados por até 8 px. A posição de um ponto intermediário no passo 12 cai dentro do colisor. Nos passos vizinhos, todos os pontos ficam fora mesmo com o trajeto atravessando a quina. A interseção aparece nos mesmos três passos nos quatro níveis. Nas 96 rotas de cristal, a bancada comparou 1.036 posições cuja mira alcançou a célula escolhida e encontrou oito permissões sobre o colisor, quatro bloqueios coerentes e 1.024 posições livres do colisor.

O [contrato de grade](../../../../../../25_grade_e_interacao.md) conserva a extensão dos pés e os minerais vizinhos como obstáculos. A correção candidata deve manter a célula selecionada, consultar a extensão contínua do colisor vizinho e devolver o mesmo resultado antes do golpe e no evento de contato. A consulta de terreno permanece um teste separado. Esta rodada diagnosticou o ferro vizinho em execução sem janela, sem alterar o alcance ou publicar uma mudança de visada.

[Coordenadas e interseções](receipt01.json) · [Relatórios brutos e sonda executada](native01.zip)

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/sight_corner01'
python -B "$work/run_sight_corner01.py" --godot $godot --output test-results/canto_cristal_novo
~~~
