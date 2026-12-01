# Revisão visual do golpe sul

A comparação usa os comandos de desenho registrados pelo Godot no mesmo golpe por teclado, nas mesmas posições e no relógio real da cena canônica. A pedra e as camadas do herói foram recompostas fora da janela com os PNG assinados e filtragem por vizinho mais próximo. O fundo e o contorno da célula servem de referência visual. [Quadros comparados](sul_quadros_comparados.png) · [Ciclo a 60 Hz](sul_antes_depois_60hz.gif) · [Ciclo em câmera lenta](sul_antes_depois_lento.gif)

A chegada conserva a pose intermediária. O salto do ponto de trabalho até o impacto aumenta de 22,27 px para 25,12 px. A batida fica mais acentuada e chega à borda da pedra. As duas palmas continuam sobre as mangas no impacto, com 3 e 6 px de interseção no raster.

A meia extensão é adequada para a recolha. A mudança no ponto de trabalho do impacto para a primeira pose de volta cai de 1,68 px para 0,36 px. As palmas mantêm 10 e 7 px de interseção com o corpo nessa pose. O último pixel da correção sai antes de 265 ms e a composição original reaparece. A leitura nativa confirmou a mesma trajetória a 60 e 144 Hz. [Medições](motion_receipt01.json)

Parecer favorável ao contato e à continuidade da volta neste golpe. A descida ainda tem o corte marcado entre as poses desenhadas do ciclo original. A revisão cobre a picareta inicial, no cobre conhecido, com o mesmo apoio e a mesma direção.
