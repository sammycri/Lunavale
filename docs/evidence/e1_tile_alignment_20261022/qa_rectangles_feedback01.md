# Retângulos e feedback por célula — parecer técnico01

22/10/2026. **Níveis de revisão distintos:** a leitura do fluxo retangular abaixo é uma revisão técnica de autoria, pois este agente escreveu o teste. Não substitui o QA externo do fluxo. A leitura de `resource_cell_feedback.gd`, escrito pela coordenação, é independente da autoria desse helper. Nenhuma engine foi executada por este parecer, nenhuma fonte sob revisão foi alterada e não houve produção de PNG.

## Fluxo Main: favorável no escopo lógico sintético

A coordenação executou a fonte `test_tile_resource_footprints_main.gd` SHA256 `a7687588fb03d53ee949c206c91bc832a35a72ad3c3c4e520b44883755119072`:586 checks,2casos,252 eventos de input,457 updates,0falhas. O relatório original tem SHA256 `3b0a5f2a8d5e883cfd6fbb1907ec5d9b0c8cfb6f95a5534cebf4035bec57c5fa`; seus17 hashes antes/depois coincidem com os arquivos atuais. A reconciliação local de relatório/fontes fez39 verificações, sem chamar Godot.

| Entidade/células | HP observado | Força/custos | Resultado |
|---|---|---|---|
|2×1 starter, (25,21) e (26,21)|2→1→0|1 por efeito;4+4; terceiro gesto vazio0|Mesmo ID, um reservatório; vizinho permaneceHP7; pedra+2 eXP+8 uma vez|
|1×2 iron, (25,21) e (25,22)|6→3→0|3 por efeito;4+4; terceiro gesto vazio0|Mesmo ID, um reservatório; vizinho permaneceHP7; pedra+2 eXP+8 uma vez|

Todos os seis gestos consomem um token; o vazio mantémHP0 e não redireciona ao vizinho. Asserções por update verificam tempo de contato, retorno sem segundo efeito, origem/direção estáveis e custo com regeneração antes do contato. A regeneração registrada varia entre os gestos; não foi confundida com custo nem anulada por uma escrita de energia durante a ação. Após remover, `World.walkable` e `Driver.walk_to` verificam a passagem pelas duas células de cada reserva. O teardown liberou a cena/áudio, sem referência retida.

Título/prólogo, caminhada, aproximação por colisão e ferramenta usam o pipeline real de InputEvents. `set_region` só define o spawn inicial declarado; o teste não atribui `hero/facing/camera` durante aproximação/gesto. O relatório não contém uma trilha de todos os movimentos por frame: a verificação de passagem depende das asserções executadas da fonte congelada e do Driver, não de vídeo/capturas.

Limites expressos: floresta esvaziada e geometria legada reutilizada como **fixture sintética de desenho**; nenhum recurso grande é arte aprovada ou registrado no catálogo. A prova cobre colisão contínua do World e planejamento do Driver, não o AStarGrid da mina. Não testa distribuição, reconstrução retangular por gerador, save/load, migração, dispositivos ou visual. Os1×1/2×2 e demais recusas possuem testes anteriores; este incremento curto acrescenta o uso de duas células dos retângulos com HP compartilhado. A revisão externa do fluxo ainda cabe ao QA.

## Helper de apresentação: favorável para integração posterior

`scripts/resource_cell_feedback.gd` SHA256 `e99fe197cf04836607a3c62696255c092fc3f1b16e4649649375bde6561fe2ee` recebe somente pose já resolvida e célula congelada. Para1×1 devolve o ponto autorado sem mudança. Nos maiores calcula centro lógico da célula + offset raster − altura da face; se estiver fora da face, escolhe o ponto mais próximo dos segmentos. Empates conservam a primeira aresta autorada. O algoritmo não consulta ator, arma, alvo do mundo, RNG, custo ou HP e não retorna autorização de gameplay.

A aritmética dos oráculos foi conferida por leitura, independentemente do seletor do helper:

| Caso do teste puro | Projeção e resultado esperado |
|---|---|
|2×1, offset(0,5;0,1)|Centrosx816/848 tornam-se816,5/848,5; y688−12+0,1=676,1, dentro da face|
|1×2, sem offset|Primeira célulay676 limita a677; segunda y708 permanece dentro|
|2×2, offset(0,5;0,5)|Quatro pontos distintos: x816,5/848,5; topo676,5 limita a677, base708,5 limita a707|
|Translação(−1600,−1344)|Célula(−25,−21) e face traduzidas mantêm resultado(−783,5;−667), sem outra política|

O teste puro `test_resource_cell_feedback.gd` SHA256 `8df45c389344a0a4a7755204afd63a0b880ba9db8a87a1024a18ec8acefb2cdf` passou40 checks/0 no log fornecido pela coordenação. Cobre ponto1×1, imutabilidade, quatro tamanhos, offset, clamp, translação negativa, célula externa e formas/valores inválidos selecionados. A leitura não encontrou erro bloqueador na matemática sob a pré-condição de receber `TileResourceGeometry.resolve` válido. Não é um validador substituto de polígonos/catálogo; essas garantias pertencem ao produtor da pose.

As faces exercitadas no teste nativo são retangulares. Contornos inclinados/côncavos reais, sua amostragem na GPU e a escolha visual de uma região da face continuam fora desse conjunto. Isso é limite de evidência, não defeito novo demonstrado. Não se exige nova autoria para validar a função pura, nem se aprova a arte por esses números.

## Defeito real ainda aberto e próxima fronteira

O fluxo Main confirma o problema de apresentação já localizado: as duas células de2×1 geram o mesmo impacto(828,625;665,75); as duas de1×2 também repetem(812,625;681,75). A lógica acerta a célula/entidade correta, mas o feedback permanece no ponto fixo da face legada. O ramo de variantes registradas também usa atualmente `registered.impact_point` fixo em `Main.mining_preview`. A busca de referências mostra o novo helper somente no teste puro; **ainda não há consumidor em Main**.

Portanto: aceitação técnica restrita do fluxo lógico e do helper puro, sem fechamento do feedback por célula, BL-012.03/E1, arte ou publicação. Integrar o helper posteriormente como apresentação da geometria/célula já capturadas; não usar seu `valid` como autorização para outro alvo nem alterar trajetória, alcance, força, energia ou relógio. A prova registrada correspondente deve então usar uma variante resolvida de tamanho real, manter1×1 literal e verificar os pontos no Main/GPU. O plano de compatibilidade de gerador/save permanece documental, aguardando checkpoint de implementação da coordenação.

Hashes dos logs: fluxo `5a87846ce52f62a0dfc5277a4c36ad655ca4b8d34ab52116a6d60e04f538ccf6`; helper `c87256f35de0d0215ca3612d2f34c14ae30eedcd89ec9db805b77b49ef51b90a`. O JSON irmão congela os artefatos e estes limites; não rebatiza a revisão de autoria como QA independente.
