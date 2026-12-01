# Revisão independente: rega norte, ciclo de fonte

Parecer favorável restrito ao ciclo fonte de 16 poses do regador inicial. Libera o próximo experimento no Main; não aprova materiais restantes, família completa ou publicação.

514 verificações passaram. A coorte de 56 fontes permanece literal; as execuções nativas registram 1072 verificações sem janela e 1085 com captura, ambas sem falhas. Recalculei as 96 combinações de pose/altura/pés e conferi os 15 limites entre quadros nas duas execuções. Os maiores desvios das pegas ficaram em aproximadamente 0,894 e 0,833 pixel, abaixo da tolerância existente de 2.

Abri o painel original com as 16 poses, os recortes nativos ampliados por vizinho mais próximo e o painel de repouso/retorno. Cabeça, cabelo, roupa, faixa e apoio permanecem coerentes. A preparação, sustentação, inclinação e guarda do regador têm sequência legível e usam projeções próprias norte, sem girar o bitmap leste. A mão principal tem 12 pixels visíveis nas poses ativas; o apoio secundário conserva 3 pixels na preparação/intermediários e 1 na inclinação, com oclusão coerente. As camadas das poses já aceitas continuam literais.

Os recortes nativos do repouso normal, K0 e K15 são idênticos em todos os pixels RGBA, sem salto de tamanho ou origem do corpo.

**Limite de apresentação que permanece para o Main:** a água é corretamente desenhada antes do corpo/cabeça, mas fica inteiramente ocluída nestas capturas. A comparação de K6 sem água com K7/K8 com água e K9 sem água encontrou zero pixels diferentes. O contador de dois quadros com água não demonstra um jato visível. A integração deve verificar se a atuação e o retorno visual do solo tornam a rega compreensível no cenário real, preservando a oclusão correta; esse aspecto não está aprovado por esta revisão de poses.

Não executei Godot, não alterei as fontes e não fui autor desta família de rega. A assinatura numérica e os oito PNGs lidos estão em `review01.json`; `audit01.py` reproduz as verificações somente de leitura.
