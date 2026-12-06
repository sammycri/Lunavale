# A travessia das portas

[Vídeo de oito visitas na campanha](registro/passagens.mp4) · [Ordens dos planos e duração](registro/filme.json) · [Percursos no sol](registro/dia.json) · [Percursos à noite](registro/noite.json)

Da rua, a porta começa a abrir no último trecho da aproximação. Ao cruzar a soleira, o personagem encontra o piso que já viu pela fresta. Ao sair, deixa a porta aberta por um breve instante e ela fecha atrás dele. A animação acompanha as passadas sem segurar o controle ou alterar o instante da troca de cenário. Os acessos fechados pela história permanecem fechados. Os moradores também abrem a porta ao se aproximarem para cruzá-la.

## A projeção no jogo

Cada folha parte da pintura da sua própria fachada. A dobradiça mantém a mesma posição, enquanto a extremidade livre gira para dentro da casa. A largura aparente diminui com o cosseno da abertura. A profundidade se projeta para cima na imagem conforme a elevação de 47° adotada para a câmera. A verga cobre o topo da madeira. O assoalho vem da pintura da sala de destino. Há perfis de porta simples, de duas folhas e de correr.

[Casa da fazenda durante o dia](registro/house-dia.webp) · [Forja ao anoitecer](registro/forge-noite.webp) · [Casa de Célia](registro/celia-dia.webp) · [Estufa](registro/glass-dia.webp)

Os [31 perfis](portas.json) produzem 248 posições de abertura, além das fechadas já presentes nas fachadas. A prancha compartilhada ocupa menos de 3 MiB em RGBA. A animação é instantânea com a redução de movimento. [Criação das projeções](projetar.py) · [Controle de passagem](../../../../../../scripts/landscape/settlement/threshold/controller.gd)

## Verificação no jogo

A [rotina de caminhada](passos.gd) parte de um progresso isolado. Em cada uma das 31 entradas, incluindo as ampliações da Casa do Recomeço, ela caminha e corre, entra, sai, salva o progresso e confere o fechamento. A prova adicional observa a trava narrativa, aproximação lateral, movimento reduzido e pedidos dos moradores. Cada horário passou 442 verificações em 124 travessias, com 8.587 passos de simulação. O [filme](registro/passagens.mp4) contém 579 quadros a 30 Hz extraídos dos trechos de caminhada, em câmera normal, com o HUD oculto. Os dados de medições conservam o grau de abertura e a posição dos pés a cada passo.
