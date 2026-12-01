# Noroeste com a pedra em primeiro plano

Nos 14 vãos da célula (30, 11), a pose original tem 50 pixels de metal visíveis, zero pixels cobertos pelo corpo e zero sobre o contorno autoral do cobre. A falta é de alcance entre a cabeça da ferramenta e a silhueta. A arte anterior, mais larga nessa borda, ainda produz uma marca. Elevar o metal à frente da pedra manteve os 14 vãos autorais. [Diagnóstico de profundidade e alcance](diagnosis01.json)

A proposta prepara a picareta acima e à esquerda, gira a ferramenta em direção à borda superior direita do cobre e recolhe a lâmina antes do quadro de recuperação. O giro no impacto varia de 4° a 27° no sentido anti-horário. O cabo continua na mão primária. Um recorte local da manga e da segunda palma acompanha a rotação em até 2 px para a esquerda e 1 px para baixo. A cabeça, o tronco fora da emenda e os pés conservam o desenho original. A pedra continua em primeiro plano, encobrindo a parte da lâmina que passa atrás dela. [Ciclo em 1×](frontal_1x.png) · [Ciclo em 2×](frontal_2x.png) · [Comparação no impacto](comparacao_impacto_2x.png)

As 56 combinações de postura e picareta passaram na composição offline. Todas produziram ao menos duas arestas de contato na célula (30, 11), com pelo menos 45 pixels de metal ainda visíveis no impacto. A maior distância entre o encaixe da ferramenta e a pegada foi 1,377 px. A análise cobriu 1.977 idades por caso. A preparação não acrescentou contato e a pose já retornou à rotação original ao entrar em K3. O círculo amarelo da prancha indica a aresta medida. [Medições por postura e material](retake01.json)

## Aplicação em uma bancada nativa

O atlas tem 216×54 px e quatro recortes de 54×54 para o quadro K2. A origem de cada recorte é a origem arredondada do comando original de corpo. O mapa de ângulos usa o encaixe primário arredondado em relação à origem de desenho do minério. Os nove valores de Y correspondem às 14 posturas reais arquivadas. [Atlas K2](upper_palm_140ms.png) · [Plano e pinos](front_plan01.json)

Restrinja a escolha ao cobre 2×2 autoral assinado, célula superior direita do footprint, pedra em primeiro plano e plano noroeste original zero. Avalie primeiro a pose original com limite da célula. Se ela já tem marca, preserve o gesto. Se falta marca, aplique a rotação no pivô primário aos dois comandos de ferramenta e use o recorte da segunda palma. Atualize a rotação da definição de metal apenas na cópia do quadro. A marca deve vir de pelo menos duas arestas visíveis na mesma célula. Preserve os comandos de profundidade.

O [ensaio por teclado](native_trial01/matrix02_report01.json) repetiu as 14 posturas nos quatro níveis a 30, 60 e 144 Hz. Os 1.128 golpes incluem 168 correções, 396 vizinhos autorais e 564 controles com o desenho anterior. Todos os vizinhos conservaram a pose, a profundidade e a marca. A [captura focada](native_gpu01/README.md) verificou a preparação, o impacto e o recolhimento dos extremos com a inicial e a lunar. O quadro diagnóstico da lunar mostra o minério vivo. O quadro seguinte registra a quebra real. A apresentação W03 inferior esquerda continua em prova própria.

O [controlador conjunto](joint01/native01/receipt01.json) repetiu os 1.128 golpes com o atlas importado e a correção oeste carregada. Os registros de cada golpe, melhorias, pausa e retomada coincidiram com a bancada independente. A [regressão das oito direções](../../../bundle01/follow02/northwest_front01/receipt01.json) manteve os 256 gestos e as 128 marcas nas duas artes. A seleção continua restrita ao ensaio.

```powershell
$dir = 'docs/evidence/e1_mining_frame_integration_20261112/northwest01/w03_reach01/front01'
python -B "$dir/probe_front01.py"
python -B "$dir/probe_rotation01.py"
python -B "$dir/probe_candidates01.py"
python -B "$dir/build_front01.py"
python -B "$dir/summarize_front01.py"
```

Para repetir a prova conjunta, use `python -B "$dir/run_front_joint01.py" --godot $godot --output test-results/frontal_novo --evidence "$dir/joint01/native_novo"` com os atlas importados no projeto.

