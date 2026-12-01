# Acessibilidade dos 106 apoios nordeste

O ensaio usou o piso 1 gerado com a semente 82424, a reserva ore:1:1:false:7 de tamanho 2×2 e a silhueta autoral. As 106 coordenadas foram recuperadas da projeção anterior em passos de 1/8 px. Cada chegada confirmada terminou com uma passada diagonal nordeste real a 60 Hz, após navegação com teclas. A bancada leu a posição resultante e confirmou o piso e a instância do mundo antes de cada ensaio. [Pinos, IDs e coordenadas](native_attainability01.json)

| Resultado | Pontos |
|---|---:|
| Alcançados e admitidos em (17, 3), com borda possível e pega fora do recorte | 72 |
| Alcançados e admitidos em (17, 3), com melhor contato por vértice | 16 |
| Passada barrada pela colisão da própria reserva | 18 |

Nas 88 chegadas, Espaço congelou a mesma célula e a mesma reserva. O ensaio cancelou cada golpe antes da transação e verificou que HP, energia e pés ficaram iguais. No K2 a +10, todos mostraram 38 pixels de aço sem oclusão e sem marca. Os 18 pontos bloqueados são válidos para o chão e passam na consulta de colisão que ignora só a reserva. A passada de teclado mantém a colisão ativa. As posições (535,375; 113,5), (535,375; 113,625) e (535,375; 113,75) também ficaram bloqueadas na classificação válida. [Relatório, entrada projetada e fontes exatas](native_attainability01.zip)

A primeira tentativa ficou retida na verificação de sintaxe de uma variável do teste. A segunda comprovou 88 passadas, mas o navegador por rotas longas já havia saído da área do piso perto das três últimas amostras. Uma rodada intermediária corrigiu a cópia da telemetria de célula, porém ainda esbarrou na navegação longa. O ensaio válido preserva a mesma instância e o piso antes de cada leitura, usa pequenos ajustes por teclas quando já está perto e termina sempre com a passada diagonal normal.

A prova classifica as 106 coordenadas da projeção de origem com a picareta inicial. Ela não mede frequência de ocorrência no jogo nem atribui correção aos 88 casos. Os recortes de impacto e o reteste ficam em um piloto privado separado.

## Reprodução

Use o Godot console e um destino novo em test-results.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/northeast01/continuous02/reach01/attainability01'
python -B "$work/run_attainability01.py" --godot $godot --output test-results/e1_ne_106_review01
python -B "$work/archive_attainability01.py" test-results/e1_ne_106_review01
~~~
