# Tomada GPU01 inválida — foco

Godot encerrou com exit1. Resultado:582checks,251quadros,55falhas `Capture focus stays active`, todas no trecho30Hz entre frames34 e88. O primeiro ponto é pausa, o último mapa. O relatório antes/depois de35fontes do harness é igual; a candidata/runtime não foram alterados para tentar obter aprovação.

Essa captura e todos os PNGs/eventos/logs ficam preservados. A verificação posterior de sucesso em `freeze_sources.py --after` recusou o resultado por essas falhas e não produziu PASS. Não é uma prova de atuação ou controlador aprovada; não será usada para preencher lacunas da retake limpa.

A coordenação autorizou somente uma retake em `gpu02/`, com reserva exclusiva, novo baseline e o mesmo guard. Se a perda de foco se repetir, parar e reportar, sem laço/redução de garantias. A causa observada é perda real de foco; não atribuímos a um app/usuário específico sem evidência.
