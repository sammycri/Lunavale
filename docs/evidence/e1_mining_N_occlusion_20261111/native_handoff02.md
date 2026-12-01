# Ensaio norte no controlador privado

A bancada deriva do [teste dos quatro rumos](../../../tests/test_mining_head_cell_published01.gd). Ela abre uma história privada e usa o piso V2 intacto. A partir de uma chegada declarada na mina, aproxima o personagem com comandos reais. Em cada execução, procura o primeiro minério de cobre que tenha acesso caminhável na coluna escolhida. Exercita gesto no vazio, primeira admissão e aproximação até a colisão. O controlador mantém a decisão pelo tile inteiro e o contato único aos 140 ms. O teste observa K1, K2 e K3 pelo relógio real, exige pegas a até 2 px e verifica a ferramenta abaixo do corpo. Se faltar contato visual, a bancada termina as três posições e registra a falha ao final.

O seletor usa um único pixel exposto do contorno inferior do aço em `[123,5; 56,5]` no atlas. A [projeção de fronteira](boundary_north01.json) usou o cobre 2×2 arquivado. Com a antiga ponta superior, os primeiros 2 px admitidos ainda apresentam vão de 8–10 px pela esquerda e 12,21–13,89 px pela direita. Com o novo marco, a esquerda fecha e a direita ainda fica entre 4,12 e 5 px. O teste nativo preserva essa possibilidade de falha. As cinco sobreposições arquivadas do piloto K2 mediram outras posições, e não aprovam a primeira admissão. Nenhum recorte de imagem dá autoridade de acerto ou impede cobrança quando a célula está válida.

A tentativa 01 compilou e registrou K1/K2/K3 nos dois tamanhos. O primeiro gesto no vazio preservou o recurso e terminou sem efeito. A medição da máscara recusou a nova camada corporal porque o observador de pixels possui seu próprio registro de fontes. A [proposta 02](review_main_head_cell_north02.gd.txt) compartilha com esse observador os PNGs já autenticados pela fonte e conserva o controlador, os corpos, o atlas e a âncora da tentativa anterior. O rótulo identifica separadamente vista norte e coluna. O freeze aceita somente o Main `03559686` sem rede/vara ou o Main `514a4e22` com os dois ponteiros completos assinados. [Recibos da tentativa 01](native01_failure_readback.json)

## Execução após a transação de integração

Copie os rascunhos da pasta de evidência para `tests/`, retirando somente `.txt`. Mantenha `review_main_head_cell_north01.gd` como base literal. O script da rodada 02 é `res://tests/test_mining_head_cell_north02.gd`.

```powershell
$env:LUNAVALE_MINING_REVIEW_NORTH_COLUMN = 'left'
$env:LUNAVALE_MINING_REVIEW_FOOTPRINT = '2x2'
python -B tools/run_scoped_candidate.py --godot $GodotConsole --script res://tests/test_mining_head_cell_north02.gd --output res://test-results/e1_mining_north_shoulder02/left_2x2_cpu01 --mode headless --timeout 180 -- --only-60
```

Repita com `right` no cobre 2×2 e uma única coluna no cobre 1×1, pois nele a coluna converge para a mesma célula. Sem `--only-60`, a rodada lógica usa 30/60/144 Hz. Use `--mode gpu` com `--only-60` para as nove imagens da coluna.

## Resultado a 60 Hz

O lado esquerdo do cobre 2×2 passou nas três posições. No cobre 1×1, a primeira admissão fecha e a primeira colisão deixa vão de 4,47 px. No lado direito do cobre 2×2, a colisão fecha e a primeira admissão deixa o mesmo vão. Nas duas falhas, o metal está 5 px à direita da amostra mais próxima da rocha e 3 px separado na vertical. Uma falha pede correção para cima e a outra para baixo. O gesto vazio permaneceu sem débito, e os acertos admitidos mantiveram HP e custo corretos. [Leitura das posições reais](native_trajectory_readback02.json)

Uma leitura independente reproduziu os vãos em 50 registros de posição, 24 deles com admissão. No modelo geométrico, deslocar a máscara visível e seu marco de 9 a 13 px para a esquerda manteve as mesmas células e fechou o contato nas 24 amostras. Com 8 px ainda resta um vão. O teste da hipótese usa uma máscara ideal. Para conseguir esse deslocamento sem perder o aço atrás do cabelo, a próxima pose precisaria inclinar ombros e nuca à esquerda com pés e pivô fixos. O cobre, a duração, o atlas e a autoridade da célula continuam iguais. O piloto atual permanece retido para contato em toda a trajetória.
