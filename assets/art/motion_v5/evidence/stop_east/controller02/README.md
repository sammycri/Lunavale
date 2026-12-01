# Parada E: cobertura autoral exata e controlador

O primeiro ciclo foi retido pela revisão independente: após assentar, voltava a iniciar uma passada, e a entrada perdia o registro vertical do quadro 6 da corrida. A reseleção usa corrida original 6, fontes geradas 1/2/3/7 e idle original, sem alterar pixels. O primeiro quadro herda exatamente o registro (0,1) da corrida, incluindo em posições fracionárias; os intermediários mantêm o recorte comum transparente. Fontes descartadas permanecem preservadas.

O controlador só escolhe essa transição ao soltar a corrida E na pose 6. Outras poses e direções não emprestam esse gesto. A recuperação dura 0,18 s, não desloca o ator, congela na pausa, termina no idle e é interrompida por movimento, dash, título ou mudança de mapa. Não acrescenta atraso ao próximo comando. Ausência de cobertura não finge uma animação autoral já existente.

O piloto gráfico passou 461 verificações e capturou 305 quadros em 30/60/144 atualizações, com spawn fracionário (550,25;350,25). Esse resultado e seus 18 arquivos de origem estão congelados em `source_snapshot/`. A versão lógica seguinte acrescentou aceitação de índices inteiros vindos do JSON como `6.0`, mantendo rejeição de frações, NaN, duplicações e índices inválidos; ela passou 157 verificações. Não se atribui a alteração posterior à captura antiga. Os logs finais e a regressão integral corrente têm seu próprio índice.

A revisão independente da reseleção e do controlador continua pendente por indisponibilidade dos agentes. O catálogo normal não instala essa transição. A sessão separada `./tools/play.ps1 -AnimationReview` permite experimentá-la com essa cobertura explícita. Este é um piloto E/pose 6, sem alegação de resolver todas as solturas de corrida.
