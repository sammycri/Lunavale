# Aviso de quebra do minério

O Main V4 desenhava o texto `+1 Minério de cobre` como partícula genérica.
Em cinco vistas do cobre 2×2, o retângulo dos glifos passava pela silhueta
do herói. As interseções medidas foram 443 a 692 px². Todos os oito efeitos
chegaram corretamente à célula.

O [patch](mineral_notice_overlay01.patch) reaproveita o módulo validado
de aviso mineral. O retângulo é posicionado com os limites opacos dos
comandos atuais, marca de impacto, barras, números e áreas seguras da HUD.
O aviso dispõe de uma faixa no mundo e do cartão compacto já ensaiado.
O mesmo fluxo continua a emitir uma recompensa, uma marca e um texto.

Os 16 casos de teclado na mina gerada passaram. A câmera de 960×540 manteve
os oito avisos na faixa do mundo; a de 640×360 usou quatro no mundo e
quatro no cartão. No primeiro quadro de cada aviso, os 16 ficaram fora da
silhueta e apareceram uma vez. Cada golpe lunar marcou a célula congelada,
esgotou 2 HP e cobrou 4 pontos de energia.
[Recibo](receipt01.json) · [Comparação nativa](native_notice_diff01.json.gz)

Para repetir, use os [apoios](joint_notice_approaches01.json), o [oráculo inicial](test_joint_notice_probe01.gd.txt)
e o [ensaio com o aviso](test_joint_notice_layout01.gd.txt). Os JSONs de configuração
declaram o viewport. Os casos usam a picareta V4 pelo carregador padrão e um
slot temporário. O Main do jogo normal continua reservado à integração.
