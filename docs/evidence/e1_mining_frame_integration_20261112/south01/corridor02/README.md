# Impacto sul nas reservas 1×1

A matriz combinada registrou 36 vãos no sul. O maior separava a cabeça de uma reserva de cobre em 3,61 px. Ocorriam na aproximação +7 de cobre, ferro, cristal e pedra, e na aproximação central de cristal. O recorte de sul já verificava o ferro e o cristal perto do depósito. A nova composição entra depois dele e somente quando o aço ainda está separado de uma reserva 1×1 já admitida.

A extensão usa a primeira posição curta que encosta a cabeça por uma aresta ou sobreposição dentro da célula congelada. Os dois recortes rígidos e a camada das palmas deslocam-se juntos. As mãos continuam sobrepostas ao corpo por pelo menos dois pixels de cada palma em K2 e em todas as posições intermediárias de K3 que o piloto usa. A colocação do corpo, dos pés e das fontes permanece fixa. O mesmo relógio mantém a extensão entre 190 e 229 ms e a reduz entre 230 e 265 ms. Nos 36 reparos, a preparação ficou sem sobreposição visível da ferramenta, e o impacto manteve o mesmo ponto de contato até a recolha.

| Superfície e aproximação | Vãos reparados | Deslocamentos usados em K2 |
| --- | ---: | --- |
| Cobre +7 | 12 | (1,1), (1,2), (3,3) |
| Ferro +7 | 8 | (1,2), (3,2) |
| Cristal 0 / +7 | 4 / 4 | (0,2), (2,2) |
| Pedra +7 | 8 | (0,1), (1,2) |

A cópia isolada da candidata conjunta percorreu as 384 rotas por teclado a 60 Hz. Confirmou 192 impactos sul, incluindo os 36 reparos, e manteve 156 testemunhos sul anteriores e 3.940 amostras das outras sete vistas idênticos ao laudo combinado original. O teste compara os mesmos pés, célula, linha de visão e limite de caminhada. A regressão de cobre 2×2 passou nos quatro níveis nas duas posições extremas, com (4,3) à esquerda e (−3,7) à direita. A marca permaneceu em (560,648) e (595,652), respectivamente. As leituras cancelaram o golpe antes do dano e verificaram HP, energia e inventário. Esta rodada não executou transações pagas, captura em janela ou publicação.

O ferro mais distante aceitou (2,3) e (3,2) na primeira busca. Em (2,3), a palma secundária fica apenas adjacente ao corpo no primeiro quadro do recolhimento. A extensão (3,2) tem o mesmo comprimento e conserva a sobreposição das duas palmas. A versão final restringe as extensões a no máximo três pixels por eixo e reutiliza a mesma regra de tempo do sul 1×1.

## Integração

A chamada entra em `choose_south_follow` após `South.choose_small` devolver zero. O novo módulo usa o observador de contato existente, os mesmos recortes e `South.apply_small`. O leitor aplica o valor no ramo sul 1×1 existente. A reserva 2×2 conserva seu próprio método, e a seleção continua a cargo da lógica de célula inteira. [Módulo](south_corridor02.gd.txt) · [Pontos de encaixe](run_south_corridor02.py)

- [Recibo com pinos, posição, célula e alcance](receipt02.json)
- [Relatórios nativos e fonte materializada](native_south_corridor02.zip)
- [Preparação, impacto e recolhimento compostos no raster de CPU](sul_contato_retorno02.png)

## Reprodução

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/south01/corridor02'
python -B "$work/audit_south_corridor02.py" --output test-results/sul_cpu_novo.json
python -B "$work/run_south_corridor02.py" --godot $godot --output test-results/sul_privado_novo
python -B "$work/archive_south_corridor02.py" test-results/sul_privado_novo test-results/sul_cpu_novo.json test-results/sul_laudo_novo
~~~

