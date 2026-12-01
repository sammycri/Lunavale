# Norte: representação equivalente ainda pode trocar um pixel

**Pivô60/registro2, sozinho, não garante a mesma origem arredondada do leitor normal.** O problema continua sendo a ordemF32: normal calcula `round((F−60f)+2f)`; Semantic com essa representação calcula `round((F+2f)−60f)`. Não foi alterada arte, metadado, Main ou renderer; não foi executado Godot. [Modelo completo](scan01.json), [varredura reproduzível](scan01.py).

| PéY F32 | Normal/Main | Semantic60/2 | Pixel normal /60/2 |
|---|---:|---:|---:|
|561.1785278320312|512.4999389648438|512.5|512 /513|
|1023.1785278320312|974.5|974.4999389648438|975 /974|

Os pontos115.17856598,449.17855835,688.4375 e290.375 do primeiro probe não mostram essa falha específica do clone60/2. Acrescentar561.1785278320312 e seus vizinhosULP;1023.1785278320312 oferece uma segunda contraprova com o deslocamento invertido. Isso prevê um pixel lógico no modelo, sem antecipar resultado GPU.

## Cobertura do modelo

Não foi usada uma grade1/16. Foram percorridas8192fronteiras de arredondamento `n+0.5`,4096no intervalo positivo de pés[0,4096] e4096em[−4096,0], enumerando todos os valoresF32 representáveis nas janelas de risco:557064candidatos no total. Surgiram169discordâncias60/2 no domínio positivo e324no negativo, sempre de1pixel. São contagens condicionadas às janelas numéricas, **não frequência prevista de ocorrência ao jogar**.

A cobertura dessas janelas possui um limite explícito. Todos os intermediários têm módulo menor que8192; cada operaçãoF32 pode errar até2⁻¹² e duas operações até2⁻¹¹. A janela usada de cada lado da fronteira foi2⁻¹⁰, maior que esse limite e que o erro adicional das duas convenções do produto58f. Se o valor ideal estiver fora de todas essas janelas, os resultados não podem cruzar uma fronteira para arredondar a pixels diferentes **sob as hipóteses do modelo**. Assim a busca cobre os candidatos capazes de produzir a divergência, sem pretender enumerar cada float do intervalo inteiro.

Hipóteses: Vector2 e resultados intermediáriosF32, operações sem reassociação/FMA, armazenamento aritmético em nearest/ties-even e `.round()` final com metades afastadas de zero. Foram avaliadas duas convenções de produto escalar, porque o probe deve confirmar a conversão real da build:

| Produto | Escalar convertido paraF32 antes | Produto emdouble, depoisF32 |
|---|---:|---:|
|2f|1.6785714626312256|1.6785714626312256|
|60f|50.35714340209961|50.35714340209961|
|58f|48.67857360839844|48.67856979370117|

Como60f e2f são iguais nos dois modelos, a falha do clone60/2 não depende dessa ambiguidade. O valor58f muda1ULP e precisa ser registrado pelo probe, juntamente com as origens antes/depois de `.round()`. Negativos são controles da hipótese de empate/round; as contraprovas de561e1023 têm pés e origens positivos.

## Convenção comum candidata, ainda sem implementação

Uma regra corporal pura possível é obter uma vez a âncora efetiva `pivot−registration` e usar `round(F−effective_pivot*f)` nos leitores que devam coincidir. Para os dados atuais,60−2=58 é exato, tornando essa expressão a mesma sequência da enxadaN original58/0. O corpo normal poderia então concordar sem trocar o metadadoN e sem alterar a transformação da ferramenta, contato, alvos ou relógios. Isso é uma possibilidade para decisão da coordenação **após GPU**, não uma correção implementada ou aprovada.

Se escolhida, é necessário revisar o impacto em outros frames com registro não zero e executar regressões de movimento/poses; não criar offsets por frame ou retarget para maquiar a origem. O modelo não comprova sampling de textura/atlas, câmera, interpolação, build nativa ou aceitação de toda a animação. A publicação continua retida pelos gates correspondentes.
