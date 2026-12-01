# Parecer independente — enxada W×4 no Main

**Favorável ao candidato W nos quatro materiais, no escopo executado.** A sequência de cavar, puxar e recolher permanece legível no tamanho real de jogo; os materiais preservam empunhadura, silhueta e atuação. O retorno K8→K9→K10→idle não apresentou ferramenta residual, reinício de golpe, salto de posição ou abertura adicional de pernas nos quadros examinados. Este aceite permite avançar a autoria seguinte após seus próprios insumos estáticos aprovados. Não publica W isoladamente e não encerra BL-011.02/E1.

Revisor: `/root/hoe_w_cycle_qa`, distinto do autor das fontes W e materiais. Este agente revisou antes o corpo W, sem criá-lo. A autoria dos testes sucessores de paradas, entregue separadamente, não altera nem participa desta família de enxada. Data:30/10/2026. Nenhum Godot ou janela foi executado pelo revisor nesta tarefa.

## Evidência admitida

| Execução | Cobertura e resultado nativo | Limite |
|---|---|---|
| `headless02/native/logic_result.json` |36 casos:4tiers×30/60/144×solo válido/vazio/incompatível;37.739 verificações,0 falhas;7 guardas | Não é captura gráfica. |
| `gpu02_valid12/native/capture_result.json` |12 casos válidos:4tiers×30/60/144;16.434 verificações,0 falhas;7 guardas;1.350 snapshots |1.204 PNGs de gameplay e4 cartões estáticos de endpoint. Vazio/incompatível foram cobertos somente no headless. |

`gpu01` foi interrompido por timeout e não tem resultado final: seus3.179 PNGs de gameplay e4 endpoints **não participam de aprovação**. Não substituímos esse recibo ausente por uma contagem de imagens ou pelo resultado headless.

O harness conferido é `tests/test_hoe_west_current.gd`, SHA256 `f91a4bdfbf25b8c994d4ab12e2901a38fda63bb87a426e9ee748da4d8d230460`. O perfil candidato tem SHA256 `73a6e22d42b61965e323560e11e2c024e2cd71877a89ecbd4fbebc82b8c54f51`. Os27 pins registrados antes/depois de cada rodada correspondem às fontes atuais. O Game permanece no SHA256 `c7d448cbe94f4b2584a48855a56c6df679cf7ba248256e6d29ba1823cef99014`; não houve patch de produção para acomodar a fixture.

## O que foi realmente visto

Abri as36 pranchas temporais listadas em `technical01.json`:612 viewports distintos, nos quatro materiais e três ritmos. Para30/60, incluem todos os ticks capturados do primeiro ciclo, com entrada e idle, mais as emendas de entrada, contato e recolhimento do segundo. Para144, incluem antes/depois de cada mudança de key nos dois ciclos e suas emendas terminais. Não afirmo ter aberto visualmente todos os1.204 PNGs ou os3.758 snapshots headless.

Cada painel vem do **mesmo retângulo de viewport `(416,236,528,332)`**, ampliado2× por vizinho mais próximo. Não há tracking do ator, reenquadramento por key, mudança de escala do sprite ou correção de pixels. As transformações de câmera originais continuam no JSON; a pequena acomodação inicial da câmera em144 não foi compensada nas imagens auxiliares.

Também abri `complete_W4_native1x_overview01.png`, com52 recortes literais sem ampliação: entrada, onze keys e primeiro idle normal, nas quatro linhas de materiais. A receita aponta cada PNG original. Abri oito viewports inteiros960×540: entrada starter60/00003; contato60/00019 dos quatro tiers; recolhimento starter60/00027; K10 starter60/00030; e endpoint normal lunar144/00153. O cartão estático `endpoints/left_lunar_phase1.png` foi aberto separadamente, sem ser apresentado como frame extra do gameplay.

As quatro ferramentas fontes foram vistas juntas na prancha literal4× `materials_source4x.png`. Todos os1.204 PNGs de gameplay e os quatro endpoints foram decodificados e conferidos por hash, além dos recortes opticamente examinados. Integridade de arquivo não foi usada como parecer de arte.

## Julgamento visual

- **Preparação e descida:** o cabo é contínuo e curto depois da pega, com duas mãos acompanhando o giro. Cotovelos, mangas e palmas continuam ligados; cabelo, roupa e botas preservam identidade. A lâmina não some, se dobra ou bate de lado por uma troca de material.
- **Contato e puxada:** K5 coloca a lâmina baixa dentro da célula indicada, sobre o solo que muda para preparado. O pequeno deslocamento K5→K6→K7 lê como puxada da enxada. A marca no centro da célula comunica o efeito na mesma terra; não há o hiato metal/pedra do piloto mineral. Isso é aceite do gesto de enxada nesses acessos, sem aprovar alcance contínuo de mineração ou colisão com outros objetos.
- **Recolhimento e repouso:** K8 retira a lâmina, K9 retoma a preparação e K10 volta ao idle com ferramenta oculta. Nos dois ciclos examinados não surge pose genérica de picareta, ferramenta órfã, recomeço de fase ou arrasto dos pés. O aparecimento/desaparecimento da ferramenta acompanha as poses de trabalho e repouso previstas.
- **Materiais:** starter cinza, cobre quente, ferro claro e lunar azul preservam volume e contorno no1×. O cobre tem contraste menor com a terra marrom, mas o contorno ainda permite distinguir a cabeça durante descida, contato e retirada; não encontrei bloqueio de leitura que justifique reter esse material. Ferro e lunar mantêm seus realces próprios sem mudar a geometria.
- **Cadência:** a ordem e os holds registrados mantêm preparo→descida→contato→puxada→retirada, em420ms/contato210ms. A amostragem30 perde repetições vistas em60/144, preservando os marcos e o endpoint. Este parecer avalia a continuidade da sequência capturada; não é uma medição de fluidez/FPS em uma sessão manual em tempo real.

## Fonte, protocolo e funcionamento

O corpo, as onze poses, sockets, fases e tempos são literais do ciclo02 anteriormente aceito. A comparação independente dos PNGs confirmou exatamente112 substituições metálicas por material, segundo as rampas canônicas próprias de Lunavale; alpha, madeira, contorno, cabo, pegas e aresta permanecem iguais. Os quatro tiers usam o mesmo corpo e rig. O erro de contato K5 registrado fica entre0,299 e0,430px lógicos; isso é conferência de composição, não a razão do aceite óptico.

Li o protocolo: Main real, título/prólogo por InputEvents, progresso privado e arenas declaradas. Cada arena fornece apenas o spawn inicial; o jogador aproxima-se por movimento e a ação captura direção/tier/célula. O candidato entra somente no manifest semântico em memória e `semantic_motion_preview`; o manifest normal é restaurado. Os dois ciclos produzem dois tokens, mas apenas o primeiro solo válido recebe efeito e custo3. Os guardas cobrem estado congelado, pausa, baixa energia, solo preparado, fronteiras temporais, save/load após efeito lunar e cancelamento para título. Os recibos registram restauração e liberação de cena/áudio.

O guarda de save compara todos os campos e valores recursivamente, sem tolerância ou descarte de chaves. Aceita equivalência numérica int/float porque JSON converte os tokens inteiros para float; os tipos não numéricos continuam exigidos. Essa mudança de armazenamento está registrada em `storage_types`, não foi escondida por um Game alterado ou comparação parcial.

`extract01.py` produziu uma auditoria de leitura com3.906 verificações sem falhas e1.240 pins de fontes/imagens. Os resultados técnicos apoiam a procedência e o funcionamento restrito acima; o parecer visual vem da observação descrita, não desse total.

## Decisão e pendências

Aceito W×4 como incremento candidato de BL-011.02: fontes, materiais, composição47 e comportamento capturado do Main passam neste escopo. As fontes permanecem pendentes de família completa no catálogo normal. A coordenação pode avançar ao ciclo NE **somente depois do aceite próprio das duas fontes estáticas dessa vista**, que este documento não fornece.

Continuam fora desta aprovação: publicação parcial, demais vistas não testadas aqui, conjunto8×4 completo, outras famílias de ferramentas, descoberta da dungeon, mineral2×2, plataformas/dispositivos finais, desempenho em tempo real e fechamento de E1. Nenhum arquivo normal, fonte de arte, teste congelado ou backlog foi alterado nesta revisão.
