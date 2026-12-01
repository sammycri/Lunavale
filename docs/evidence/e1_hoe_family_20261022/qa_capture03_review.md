# QA independente — enxada, captura03

Favorável ao lote parcial **E/S/N × quatro tiers**, nas sequências reais de solo válido a 60 Hz. O bloqueio QA-HOE-CLOCK-01 está resolvido nesta evidência. Isto não publica a família nem cobre as outras cinco direções.

Li novamente as 12 pranchas completas, com 380 recortes únicos que mapeiam os 936 PNGs originais, incluindo dois ciclos e idle. Carga, golpe, recuperação, apoio e pegas continuam legíveis; nenhum novo cabeçote atravessa o rosto, e o artefato cinza de N2 não reaparece. Os 12 cards separados de endpoint são byteidênticos aos já examinados na captura02.

Exatamente 48 PNGs mudaram da captura02: somente nas fronteiras nominais de 150/300 ms, agora com K5/K10. As imagens alteradas e vizinhas estão nas pranchas novas. Não houve reaproveitamento silencioso da reprovação anterior.

A auditoria de captura passou 12.767 checks com zero erros, conferindo os 948 PNGs salvos, 380 células RGBA, 400 pares adjacentes e 70 fontes estáveis. O oráculo independente aplicado à execução lógica completa passou 29.919 checks em 108 casos, três taxas, três condições e seis guardas. Os limites de 210 ms e 420 ms, inclusive os checkpoints literais 1 µs anteriores, permanecem preservados.

Não existe digest de pixels anterior ao encoder neste harness; a auditoria verifica o SHA do PNG salvo. O recorte analítico é fixo por caso e inclui ator, ferramenta e célula inteira, sem alegar limites de comandos registrados. Não assisti reprodução em tempo real. A precisão em todas as frações e a regressão normal são gates separados; este parecer não os antecipa. Artefatos e hashes estão em `qa_capture03_review.json`; captura02 e seus relatórios permanecem preservados.

Nenhum Godot executado por este revisor, nenhuma arte/runtime alterados.
