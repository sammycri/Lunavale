# Marcas de passagem

[Neve caindo](registro/neve.mp4) · [Inverno com céu aberto](registro/sol-de-inverno.mp4) · [Poças na praça](registro/chuva.mp4)

Os vídeos acompanham a mesma passada durante a caminhada e a corrida. A câmera do jogo vê o pé por cima e um pouco de frente. A marca precisa ficar deitada na neve, com a planta comprimida, o salto e uma borda clara junto à depressão. Cada contato alterna o lado da sola. O intervalo entre pés aumenta com a corrida. Na chuva, duas gotas saltam e um arco curto se desfaz onde o chão acumula água.

[Sem e com as marcas no mesmo quadro](registro/neve.webp) · [As quatro formas vistas nos oito sentidos](registro/formas-neve.png) · [Respingos na chuva](registro/chuva.webp)

## Ritmo, duração e limites

O protagonista deixa a marca na mesma fase que dispara o som do passo. Os moradores e Lume usam a distância realmente percorrida. O desenho distingue a bota, o passo menor de Téo, o pé de Rony e a pata de Lume. Projetamos o comprimento e a largura no plano do terreno com o seno de 47°. As pegadas somem sob a neve que cai em dez segundos. Quando o inverno está seco, permanecem até 24 segundos. O pequeno arco na água dura 0,4 s.

A intensidade é calculada por pixel com os mesmos campos de neve e umidade da pintura. Ao atravessar uma borda, a marca acompanha a área coberta. A água aberta fica intacta. Durante o inverno a neve no chão prevalece, mesmo quando começa a chover. A opção de movimento reduzido conserva pegadas imóveis e elimina os respingos. Ao mudar de região ou data, as marcas desaparecem. A pausa interrompe o relógio da trilha.

Há uma prancha de 192 × 120 pixels e espaço reservado para até 96 marcas na região atual. A mais antiga cede lugar a uma nova. Renderizamos as marcas abaixo das plantas e construções. O cálculo de material é restrito aos pequenos recortes que as contêm. A partida nunca lê uma imagem de volta da placa gráfica para decidir se há neve.

## Provas

A [prova da campanha](passo.gd) percorreu as sete regiões, fez seis caminhadas com corrida e testou a alternância, a distância entre pés, o envelhecimento, a mudança de região, a pausa e a saturação do limite. As [214 verificações](registro/passos.json) passaram. A comparação alterna a visibilidade dos rastros no mesmo quadro. Os 7.355 pixels contados somam amostras de vários momentos do percurso. A [prova dos materiais](superficies.gd) fez mais [84 verificações](registro/superficies.json) na GPU, incluindo controle sobre piso seco, água aberta, faixa parcialmente nevada, poça e movimento reduzido. Os desenhos vêm da [projeção da sola e do arco](gravar.py). Os filmes mantêm o tempo de jogo e mostram um recorte em escala duplicada.
