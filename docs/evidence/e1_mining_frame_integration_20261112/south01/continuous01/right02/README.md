# Alcance sul na célula direita do cobre 2×2

O deslocamento (−3, +7) px fechou os oito vãos da célula (18, 20) nos quatro níveis. A borda de trabalho e a testemunha de aço visível ficaram na célula capturada em 32/32 casos. O teste conservou a rotação, a escala e o atlas da picareta em cada nível. Esse é o menor deslocamento comum na busca de até 6 px à esquerda e 8 px para baixo. O recorte anterior (−3, +4) deixou os oito vãos.

A preparação usa o mesmo corpo e as mesmas palmas da ponte de 164 ms. A translação cresce até (−3, +7) no contato de 190 ms. A recuperação continua com o mesmo atlas e a translação (−1, +1) a partir de 230 ms, com a rampa terminando aos 290 ms. O ensaio da ponte percorreu cada milissegundo entre 164 e 189 ms, sem novos pré-toques em 832 comparações.

| Composição aos 190 ms | Sobreposição mínima palma/corpo | Sobreposição mínima com pele |
| --- | ---: | ---: |
| Manga atual, (−3, +4) | 8 / 6 px | 3 / 0 px |
| Manga atual, (−3, +7) | 2 / 0 px | 0 / 0 px |
| Manga nova, (−3, +7) | 10 / 5 px | 7 / 2 px |

A extensão de 3 px para baixo precisa de um recorte próprio no contato. O [PNG candidato](body_k2_right02.png) acrescenta e ajusta 27 pixels na ligação dos dois antebraços. Os 27 pontos eram transparentes no atlas corporal original. As áreas originais do corpo e os pés permanecem intactos. Na ponte, a sobreposição mínima das palmas ficou em 22 / 26 px. Na recuperação, em 12 / 5 px. [Comparação ampliada](sul_direita_3x.png) · [Recibo e hashes](receipt01.json)

## Condições da proposta

Considerar o alcance apenas na coluna direita de uma reserva assinada de cobre 2×2 já admitida, se as poses original e de (−3, +4) deixarem vão. Fixar a escolha ao capturar o golpe. O observador deve confirmar contato do aço visível com a pedra e a borda e a testemunha devem pertencer à célula capturada. A proposta preserva os gestos livres e a outra coluna.

As provas usam os comandos de desenho e as texturas assinadas em CPU. A integração foi preparada para importar o recorte e repetir por teclado as posições do [laudo de aproximação](../receipt01.json), com o relógio, dano, energia e marca reais. Nenhuma janela foi usada nesta rodada.

O [ensaio por teclado](native01/receipt01.json) passou com as quatro picaretas nas duas posições extremas. Dezesseis gestos, oito retomadas por Continuar e 124 quadros em janela confirmaram o recorte, a marca e a transação. A [prancha da mina](native01/sul_direita_mina_2x.png) mostra o ciclo com a inicial e a lunar. A [varredura integrada](../live02/native02/receipt01.json) confirmou os 32 casos da célula direita no controlador. O recorte usado na candidata foi importado com os hashes do recibo.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/south01/continuous01/right02'
python -B "$work/build_right_cuff02.py"
python -B "$work/probe_right02.py" > test-results/e1_south_right02_contacts_final.json
python -B "$work/probe_right_motion02.py" > test-results/e1_south_right02_motion_final.json
python -B "$work/preview_right02.py"
~~~
