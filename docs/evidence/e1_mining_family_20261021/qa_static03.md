# QA independente — composição estática 03

21/10/2026. **Favorável à captura da família completa.** Os dois bloqueios visuais do composto 01 foram resolvidos: NO 2/3 têm cabeçote distinguível e SO 4 deixa a face livre. Este gate não aprova a sequência, o contato de todas as direções, a percepção humana em tempo real ou a publicação.

Perfil `profile_pending03.json`: SHA256 `79b98bfcae707c4211e68afaaeea52abbe9c9dd5e62e1b7aec8bf965af0724e9`. O perfil incorpora as revisões de metadata e o índice obrigatório de pixels; as fontes dos corpos, máscaras e ferramentas continuam literais.

## Imagens conferidas

Comparei os 32 pares de PNGs entre `static01` e `static03`; [qa_static03_comparison.json](qa_static03_comparison.json) preserva os dois SHA de cada par. Os 16 arquivos de E/S/N/NE × quatro tiers são byte-idênticos aos já vistos. Revi as 160 amostras dos 16 arquivos alterados de O/NO/SE/SO, novamente nas cinco chaves e em 56/47 px. Usei recortes fixos somente em memória pelo utilitário analítico, com bounds de comandos incluídos, sem reencaixe, tracking ou edição de PNG.

- NO 1 mantém a carga alta e pegas coerentes depois da medição interior da primária. Em 2/3, a projeção `north_middle` torna o cabeçote visível acima e à esquerda do cabelo; a ferramenta passa atrás do corpo sem desaparecer como no composto 01. A emenda em movimento ainda precisa ser lida.
- O 2 mantém as duas mãos sobre o cabo e o cabeçote à esquerda, sem afastar o corpo. A nova secundária real e a rotação/projeção preservam a leitura do golpe.
- SE 0 e SO 0 agora apoiam a secundária no interior da mão alta. Não vejo deslocamento do punho, cabo pintado no corpo ou face encoberta; a alteração é de ponto medido e orientação rígida.
- SO 4 a −125° mantém a primária, a ferramenta curta e a escala, mas põe o metal abaixo da face, junto da cintura/perna. O rosto não fica sob a lâmina e o cabeçote não desce além da sola na pose estática.

As quatro qualidades continuam distinguíveis, sem deformação ou troca de corpo. As condições mantidas de S 4 e N oculto continuam as do parecer anterior: julgar recuperação/oclusão na sequência contra minério, sem certificar mãos invisíveis.

## Precisão separada da arte

Meu utilitário analítico de estados de arredondamento encontrou no perfil 02 uma secundária de NO 1 com limite previsto de aproximadamente 2,186 px em 47 px, por exemplo perto de pés (800,36;800,85). O cálculo double foi comunicado como hipótese para o motor conferir, não como teste Godot. A coordenação já investigava uma grade mais ampla e encontrou também O 2 em 56 px. A revisão de metadata 03 manteve fontes, máscaras e tolerância.

Li `precision03/report.json`: 256.634 verificações, 256.632 preparações, zero falhas, hashes estáveis; cobre oito vistas × quatro tiers × cinco chaves em 47/56 px, grade de frações e fronteiras de arredondamento em duas faixas de origem. O relatório é da execução da coordenação, não deste QA. Meu cálculo independente de 47 px sobre o perfil 03 não encontrou pose visível acima de 2 px; sua autoridade é complementar e não substitui o motor nem prova percepção visual.

Também decodifiquei independentemente os 32 PNGs por System.Drawing e comparei RGBA8 canônico com o novo índice do perfil: [qa_source_pixels_profile_pending03.json](qa_source_pixels_profile_pending03.json), zero divergências, originais/perfil estáveis. Normalizei somente RGB em alpha zero. Isso comprova o índice contra os pixels próprios; os testes nativos do loader e os limites de exportação estão no parecer de carregamento.

A família pode seguir à matriz completa e à revisão ordenada de quadros. Este gate não transforma PASS numérico, campo `approved` ou cabeçote visível em autorização automática de publicação.
