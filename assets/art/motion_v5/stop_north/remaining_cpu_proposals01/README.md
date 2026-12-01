# Seis paradas N restantes — propostas CPU para revisão

Foram preparados **seis candidatos mínimos**, um para cada entrada0/1/2/4/5/6, com os sprites e metadados literais resolvidos em `stop_north/diagnostic01`. As entradas3/7 aceitas pela coordenação não foram reescritas nem usadas como aceite automático das demais. Nenhum candidato novo está publicado ou aceito no controlador.

| Entrada | Rota proposta | Holds autorais | Total |
| --- | --- | --- | --- |
| N0 | R0 → W0 → idle | 40 / 60 / 70 ms | 170 ms |
| N1 | R1 → W1 → W0 → idle | 35 / 35 / 55 / 75 ms | 200 ms |
| N2 | R2 → W0 → idle | 35 / 65 / 70 ms | 170 ms |
| N4 | R4 → W5 → idle | 40 / 65 / 75 ms | 180 ms |
| N5 | R5 → W5 → idle | 35 / 70 / 75 ms | 180 ms |
| N6 | R6 → W7 → idle | 45 / 70 / 75 ms | 190 ms |

R é o estado **run/up** efetivo, embora seus PNGs estejam na pasta legada `hero/dash/up`; W é **walk/up**. Os tempos são hipóteses deste estudo, não foram copiados dos pilotos de220 ms. Não são cadência adotada ou física de desaceleração. Cada `sourceN_proposal01/candidate.json` contém somente a entrada própria e seus quadros literais, com `transition_from` restrito àquele N.

## Escolha por apoio e adjacentes

Os pares numéricos abaixo localizam o limite inferior do alpha registrado nas metades esquerda/direita **da imagem**. São pistas para ler as botas nos desenhos, não landmarks de sola física ou ossos. As comparações incluem sempre anterior/entrada/seguinte e alternativas de caminhada antes da seleção.

- **N0:** a bota à direita já está mais baixa. R0[54,59] → W0[56,59] → idle[59,59] baixa progressivamente a perna livre sem retirar o apoio predominante. O seguinte R1 mantém a mesma elevação e ergue mais o contrabraço; não é assentamento útil. Não inseri W4 só porque foi usado pelos pilotos.
- **N1:** a silhueta do contrabraço está mais aberta que em R0. R1[54,59] → W1[55,59] → W0[56,59] → idle[59,59] cria um degrau menor para recolher braço e bota. **W1→W0 inverte deliberadamente esse trecho de caminhada** para baixar a perna livre; não é reprodução do walk normal. A sequência vizinha R2 elevaria o apoio direito para57 e conduziria à troca de passada, motivo para não a incluir por mera adjacência.
- **N2:** os dois limites estão acima da dupla plantada[55,57]. W0[56,59] permite a bota direita terminar de descer sem R3, que elevaria a direita para53 ao transferir o apoio. A esquerda ainda desce3 px no último passo até idle; essa ligação é gate explícito, não suavização assumida.
- **N4:** R4[59,54] → W5[59,56] → idle[59,59] mantém o lado esquerdo baixo e recolhe a direita. O seguinte R5 elevaria ambos os limites registrados1 px; inseri-lo prolongaria o impulso. A alternativa W4 foi comparada, mas sua dupla plantada direta eliminaria este estágio parcial de aterrissagem.
- **N5:** R5[58,53] → W5[59,56] → idle[59,59] baixa o apoio esquerdo1 px e a perna livre3+3 px. R6 elevaria mais o apoio esquerdo; R4 seria uma volta à corrida anterior. Nenhum dos dois é necessário nesta hipótese de parada.
- **N6:** R6[57,53] → W7[59,56] → idle[59,59] evita a troca de apoio de R7[53,58]. W7 foi comparado com W5 pela silhueta dos braços e botas; ambos têm os mesmos limites inferiores, o que não os torna a mesma pose. Esta é a entrada com assentamento inicial mais concentrado: desce2/3 px de uma vez e precisa atenção especial ao peso e ao recolhimento do contrabraço.

As escolhas mantêm bolsa, alça diagonal, paleta e rosto de costas das fontes. O primeiro estágio tem o bitmap exato da entrada correspondente e o último é o próprio idle normal, sem um neutro novo ou registro inventado. Isso fecha a identidade dos extremos; **não prova que os estágios intermediários sejam fluidos**.

## Leitura e lacunas

As pranchas de chaves e cronologias foram inspecionadas em3×. Nas seis propostas, a dupla plantada é alcançada no idle final; não acrescentei uma pose W4 como regra universal. A passagem de caminhada para idle ainda traz a compressão/recuperação própria das fontes e uma descida final de3 px na perna livre. As sequências curtas podem ler como recolha rápida ou como salto, dependendo da reprodução. N1 também precisa confirmar que W1→W0 não vira recuo visual; N2/N6 precisam peso convincente ao pousar os dois lados.

Se a revisão da sequência rejeitar esses encaixes, a lacuna mínima é uma pose de assentamento **do apoio/entrada correspondente**, preservando identidade, roupa e apoio mundial. Não proponho gerar já, espelhar uma pose pelo corpo assimétrico ou corrigir offsets. Acrescentar duração a um salto de desenho também não o torna correto. Não há necessidade de nova arte comprovada por este estudo, nem promessa de que nenhuma será necessária.

## Cronologias e resolução literal

`sourceN_neighbors_1x/3x.png` mostra cada entrada com adjacentes e opções comparadas. `sourceN_keys_1x/3x.png` mostra a seleção mínima. `sourceN_timeline30hz_1x/3x.png` amostra os holds em30 Hz; `timeline_samples.json` enumera as escolhas. Alguns estágios de35–65 ms aparecem só uma vez na amostra; a prancha de chaves conserva todos. Quadros após o fim ficam explicitamente rotulados `end`: repetem o idle para leitura e não alongam a duração do candidato.

`resolved_reference.json` é cópia byte a byte da resolução existente, sem executar de novo o catálogo normal. R mantém rect(0,0,64,64), pivô(32,60), registro(0,2); W0/W1 usam registro(0,3), W5/W7(0,4); idle(0,2). Nenhum alinhamento por bbox, sola ou cabeça foi aplicado. Os boards são colocações nativas em CPU com ampliação nearest3×, **não Main47**, tween, movimentação do ator ou câmera.

`inspection.json`/`audit.json` registram hashes, metadados e preservação dos57 arquivos anteriores de `diagnostic01` e `controller_adapters01`; os23 registros de PNG resolvidos foram conferidos contra os hashes históricos. `index.json` identifica somente este pacote CPU, sem congelar runtime. A `.gdignore` evita importar as pranchas como assets de jogo.

Zero pixels novos de jogo, geração, custo, Godot, GPU, catálogo, registro ou launcher alterados. O hold L permanece preparado e não foi executado. Próximo gate: revisão artística independente das seis cronologias; qualquer prova de controle exigirá liberação separada da coordenação.
