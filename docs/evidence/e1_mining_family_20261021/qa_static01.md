# QA independente — família estática 01

21/10/2026. **O composto 01 ainda não passa integralmente.** Retive a legibilidade de NO nas chaves 2/3 e o posicionamento da lâmina de SO na recuperação 4. Os corpos e suas partições continuam aprovados para ensaios; os problemas observados podem ser investigados primeiro por metadata de projeção/rotação, sem nova geração. Não há autorização de publicação.

| Evidência congelada | SHA256 |
| --- | --- |
| `assets/art/action_v6/mining_family01/profile_pending01.json` | `2634faf9244fccc9af9d117fd8035b75e8acf25021fbed854e31fcf9a6374696` |
| `static01/report.json` | `b703715691c271d4fcd939aad8405afc52e660fec48e70f5d8ea213caac90963` |

## Cobertura visual real

Inspecionei os 32 compostos de direção/tier, cinco chaves em 56 e 47 px: 320 amostras estáticas. Para sete direções usei o utilitário analítico [qa_static_crop.ps1](qa_static_crop.ps1), que lê as imagens GPU originais, recorta cada célula em uma janela fixa de 128×130 e amplia por vizinho mais próximo somente em memória. Antes de exibir, verifica que a janela inclui todos os bounds de comandos declarados no relatório; não cria PNG, altera arte, ajusta alvo ou muda registro. As quatro qualidades ficam na ordem starter/copper/iron/lunar e cada par de linhas mostra 56/47 px. A interface redimensionou essas pranchas de 1280×2080 para 1240×2016; os arquivos originais continuam preservados.

As quatro imagens sul deste lote são **byte a byte idênticas** às quatro já vistas em `south_static01`; comparei seus SHA antes de aproveitar a leitura registrada em [qa_south_static01.md](qa_south_static01.md). Não alego ter assistido 32 vídeos ou validado cadência por essas galerias. Os dados são poses estáticas ordenadas.

| Vista | Parecer do composto estático 01 |
| --- | --- |
| E | As quatro qualidades mantêm a composição corporal aprovada no piloto. Carga alta, palmas cobrindo cabo, contato/seguimento e recuperação têm cabeçote distinguível e face livre. Os novos materiais passam neste fundo estático; contraste no minério ainda aberto. |
| SE | Duas mãos altas, contato/seguimento lateral à frente, apoio corporal e ferramenta curta legíveis. Não há lâmina sobre a face. O PASS estático não exclui a falha numérica de raster identificada depois no fluxo real. |
| S | Favorável ao ensaio Main, como no parecer específico. Chave 4 deixa o cabeçote atrás da cintura; a emenda 3→4→idle e o alcance visual na pedra seguem abertos. |
| SO | Carga, contato e seguimento legíveis. **Chave 4 retida:** a fonte `north_middle` a −90°, profundidade 10, P(42,44), secundária inativa, põe metal/contorno na frente da bochecha/boca esquerda e do peito. Isolando o raw 04 em 6× e o composto em 4× confirmei que é lâmina, não manga/pele. |
| O | Carga/avanço acima da cabeça, contato e seguimento à esquerda, mãos/cuffs coerentes, recuperação visível sem rosto coberto. O pixel solto de O03 não aparece no derivado. |
| NO | **Chaves 2/3 retidas:** com `north_short` atrás do corpo sobra só um traço junto ao cabelo, quase ilegível em 47 px. O cabeçote reaparece bem mais na chave 4; isso perde a leitura do golpe e cria risco de emenda. A marca `tool.visible=true` não prova que a imagem é legível. |
| N | Carga/avanço verticais com uma mão real distinguível. Chaves 2/3/4 declaram `authored_occluded`, e não certificam pegas escondidas. A oclusão estática é coerente com braço/ferramenta à frente do corpo visto de costas; sua leitura como golpe, contra o minério e ao repetir, permanece dependente do ciclo. |
| NE | Carga alta, contato/seguimento com cabeçote lateral direito visível e palma próxima legível. Segunda palma sobreposta/inativa não é considerada certificada. Recuperação conserva ferramenta e assimetria corporal. |

Os quatro materiais mantêm a mesma silhueta. Em iron/lunar a borda é clara; em copper há maior proximidade da cor do cabo, ainda distinguível neste fundo. Nenhuma cor precisa de geração adicional por este parecer.

## Partições e palmas

Executei [qa_verify_partition.ps1](qa_verify_partition.ps1) nas oito fontes, somente lendo pixels. Os resultados `qa_partition_<direção>.json` confirmam zero perda, pixel extra, sobreposição, recolor ou alpha parcial nas 40 chaves, com a exceção **explicitamente declarada** do pixel O03 (58,35), #8e6f49ff, removido em derivado. São 35.320 pixels efetivos das sete vistas novas, mais 4.466 do E congelado. Os PNGs conservaram seus hashes durante cada auditoria.

Vi também as sete máscaras `hands_front` em tamanho nativo. Elas selecionam mãos/cuffs, não rosto inteiro ou um torso inteiro para cobrir a ferramenta. N 2/3/4 não usa uma mão inventada no overlay; NE/NO mantêm secundárias inativas onde os pixels não distinguem outra palma. Em SE a faixa vertical clara da camisa não foi promovida a pega. Complementaridade matemática não dispensa o julgamento dos planos no composto acima.

## Correções propostas, ainda sem aceite visual

O designer propôs NO 2/3 com `north_middle` e rotações −45°/−50°, preservando mãos, corpo e registro. É um ensaio razoável para tornar o cabeçote distinguível. Para SO4 propôs a mesma `north_middle` a −125°, mesma P(42,44), secundária inativa e profundidade 10; o AABB do metal informado vai de y≈35 a 56, fora da face. **Esses números não são aprovação das variantes.** Precisam de nova composição GPU e leitura do ciclo; não houve edição por este QA.

A rodada de fluxo real 01 informada pela coordenação contém falhas de pose em SE/SO, 60 Hz, vazio. Não converti os 320 PASS estáticos em aceite desses casos. A investigação numérica deve preservar tolerância existente, corpo, câmera, herói, alvo e tamanho da ferramenta; o resultado será registrado separadamente após a revisão do freeze corrigido.

A família permanece pendente. Próximos gates são compostos corrigidos, fluxo lógico real completo, captura ordenada dos casos/limites e interrupções e revisão dos golpes contra minério. Nada neste parecer certifica sensação humana em tempo real, PCK/exportações, conclusão de E1 ou publicação normal.
