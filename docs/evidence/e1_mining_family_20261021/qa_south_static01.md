# QA da composição sul — candidato estático 01

21/10/2026. **Favorável a capturar o candidato sul no Main, sem retake corporal ou ajuste de ferramenta neste momento.** Este parecer cobre a composição estática nas quatro qualidades de equipamento; o contato contra o minério e a emenda da recuperação continuam abertos. Não é publicação ou aceite da animação em tempo real.

Vi os quatro arquivos `south_static01/down_<tier>_candidate.png`, cada um com cinco chaves em 56 e 47 px, e ampliei analiticamente as dez composições de starter por recortes fixos da imagem original. Essa ampliação existiu somente em memória para inspeção, sem escrever ou editar PNG. Não assisti vídeo nem executei Godot.

## Fontes conferidas

| Fonte | SHA256 |
| --- | --- |
| `body/down/clip.json` | `4f036fd584e5a8153c4c71352854e81fb9868241e1519b6b2db03e11c6e7c0ea` |
| `body/down/palm_observations.json` | `7861d83a6b6e1846befc5706aef6bae70146606fe0dc4b33dc381c8013f3d6b9` |
| `body/down/layers01/body_base.png` | `485b40b2dd4a14024f7080c58c09737b1a0ae1d4db8a9600f0d36654e3bccf84` |
| `body/down/layers01/hands_front.png` | `5903306853277a11f427723b8e837208be6f98c4f763cb327675e2c5e3308528` |

O prefixo dos caminhos corporais é `assets/art/action_v6/mining_family01/`. Recalculei os hashes e executei somente a leitura de pixels de [qa_verify_partition.ps1](qa_verify_partition.ps1). O resultado independente em [qa_partition_down.json](qa_partition_down.json) confirma 5.467 pixels opacos = 4.730 base + 737 frente, sem perda, pixel extra, sobreposição, recolor ou alpha parcial. Os sete PNGs lidos mantiveram os hashes antes/depois. Isso comprova a partição literal; o julgamento de onde a ferramenta passa vem da composição.

## Leitura visual e decisão

Nas duas primeiras chaves, o cabo passa pelas mãos altas e o cabeçote fica acima e ao lado do cabelo. A face permanece livre. No contato e no seguimento, o conjunto desce com os braços, a cabeça baixa e a perna distante dobra: o corpo participa do esforço. Vejo as mãos cobrindo o cabo de maneira coerente, sem uma palma criada sobre a camisa para justificar o encaixe. A sobra do cabo continua curta e a ferramenta mantém a densidade e o tamanho do cabeçote da fonte aprovada. Não há motivo visual concreto para esticar cabo ou mover o corpo.

Os quatro materiais são distinguíveis e não alteram a geometria visível nas 40 amostras estáticas. A redução para 47 px conserva a leitura geral; os tons claros de iron/lunar ainda precisam ser julgados contra a pedra e partículas reais. O relatório do renderer declara zero falhas e erros máximos aproximados de 0,8501 px na primária e 1,2285 px na secundária ativa. Esses números apoiam o encaixe, mas não foram usados para dispensar a inspeção das mãos.

**Ponto de atenção concreto: chave 4.** Sua primária é a mão à esquerda da tela em (18,42), e a secundária está inativa. A ferramenta permanece marcada visível, porém com profundidade −10 atrás do corpo; por isso o cabeçote fica quase ou totalmente oculto pela cintura. A pose isolada é compatível com uma ferramenta recolhida atrás do corpo e não exibe uma pega quebrada. Entretanto a passagem do cabeçote baixo da chave 3 para essa oclusão em 400 ms pode parecer um sumiço. É necessário ler 3→4→idle→0 nos dois ciclos do Main antes de aceitar a recuperação; não mudar profundidade por antecipação só para garantir cabeçote sempre aparente.

**Contato sul ainda não aprovado.** A aresta da chave 2 termina perto/acima da linha das solas, enquanto a chave 3 desce mais. Distância ao centro ou ao ponto lógico da célula não decide o efeito visual. O próximo gate deve comparar o cabeçote inteiro, a face superior/silhueta do minério, o momento de HP/partículas e a aproximação natural. Não mover herói, alvo ou câmera e não alongar a ferramenta para fazer uma captura parecer correta. Se o golpe realmente atingir o ar, uma revisão corporal específica poderá ser necessária depois dessa evidência.

O candidato pode seguir para esse gate no Main. As outras sete vistas, a matriz temporal, a sensação humana em tempo real e a publicação atômica não são aprovadas por este documento.
