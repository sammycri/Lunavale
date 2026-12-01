# Mangas de impacto sudeste no cobre autoral 2×2

O mesmo recorte e o mesmo alcance atendem aos dois pontos residuais de cada coluna. Os 16 ensaios em CPU mantiveram o aço visível em contato, com a borda de trabalho e a testemunha na célula capturada. As mãos e a picareta receberam a mesma translação, preservando a escala, a rotação e a pegada. Os recortes têm 64×96 e acrescentam pixels apenas sobre regiões transparentes do corpo original. Cabeça, tronco, pernas e pés preservam os pixels originais.

| Coluna | Faixa e passos | Alcance K2 | Recolhimento inicial | Contatos | Pixels acrescentados | Sobreposição mínima das palmas com o corpo |
| --- | --- | --- | --- | ---: | ---: | ---: |
| Direita, (30, 11) | −7, 43 e 44 | (−5, +3) | (−5, +3) | 8 | 37 | 9 / 5 px |
| Esquerda, (29, 11) | +7, 14 e 15 | (+4, +5) | (+4, +1) | 8 | 18 | 5 / 3 px |

Na direita, as duas palmas passavam a flutuar com o alcance de (−5, +3). A nova manga recompõe os dois antebraços. Na esquerda, o alcance comum (+4, +5) mantém parte da palma menor dentro do recorte atual. Isso permite redesenhar a ligação com o mesmo canvas. O alcance alternativo (+6, +2) levava toda a palma menor para fora da largura desenhada do corpo.

Em K1, a rampa de 150 a 190 ms leva metade do alcance. K2 usa a translação integral e o recorte da coluna. Em K3, a translação inicial recolhe entre 230 e 310 ms. As palmas preservaram ligação durante os 120 estados avaliados na direita e os 104 na esquerda. As fases anteriores a K2 registraram zero novos pré-toques visíveis, incluindo arestas e vértices. A prova abrange as fases discretas de 30, 60 e 144 Hz e estados adicionais amostrados a cada 0,5 ms.

O piloto pode considerar as mangas após o golpe original e o alcance curto deixarem vão no cobre autoral 2×2 já admitido. Preserve a seleção congelada e exija contato do aço visível, com borda de trabalho e marca na mesma célula. O ensaio reconstruiu os quadros em CPU. A [integração posterior](../live01/native01/receipt01.json) importou ambos os recortes, verificou os 16 contatos e repetiu a captura em movimento. A leitura dos antebraços no impacto segue em refinamento. [Recibo e pinos](receipt01.json) · [Comparação em 2×](sudeste_mangas_2x.png) · [Manga direita](body_k2_right01.png) · [Manga esquerda](body_k2_left01.png)

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/southeast01/large02/cuffs01'
python -B "$work/build_se_cuff01.py"
python -B "$work/probe_se_cuff01.py" > test-results/e1_southeast_cuff01_both.json
python -B "$work/preview_se_cuff01.py"
~~~
