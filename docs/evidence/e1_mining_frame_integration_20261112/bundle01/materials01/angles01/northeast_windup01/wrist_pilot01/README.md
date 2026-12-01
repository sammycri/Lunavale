# Piloto privado do punho NE

O controlador candidato alterou somente K0 e K1 do golpe NE admitido em depósitos 1×1. As peças da picareta giram juntas no pivô original em −8° no K0 e −12° no K1. O piloto desenha a mão principal com cinco pixels em K0 e oito em K1 a partir da paleta do atlas. O corpo mantém a origem, a sola e as camadas originais. A alteração é aplicada no congelamento do golpe, quando Espaço já confirmou o alvo. O atlas original é duplicado antes da alteração.

Os pontos de pega nesta prova usam a receita assinada de cada quadro. K0/K1 usam o vetor (0,−8), K2 usa (3,−6). A comparação converte a textura 64 × 64 para os 54 × 54 px usados no desenho antes de medir a proximidade da pele. Esses pontos corrigem a aproximação de pega do laudo anterior. A identificação do pré-toque, os tempos e a posição da ponta permanecem válidos.

| Medida nas aproximações naturais NE/+7 | Base | Piloto |
| --- | ---: | ---: |
| Ferro, sobreposição visível em K0 e K1 | 2 e 10 px | 0 e 0 px |
| Cristal, sobreposição visível em K0 e K1 | 0 e 1 px | 0 e 0 px |
| Cobre 1×1, sobreposição visível em K0 e K1 | 1 e 7 px | 0 e 0 px |
| Distância da ponta de K0 a K1 | 3,20 px | 2,33 px |
| Distância da ponta de K1 a K2 | 11,14 px | 13,70 px |
| Giro de K1 a K2 | 8,13° | 3,87° |

Nos quatro níveis, a pega principal do ferro passa de 1,09 a 0,17 px do pixel de pele mais próximo em K0 e de 2,50 a 0,17 px em K1. O ponto secundário fica a 0,22 px em K0 e 0,70 px em K1. O contorno novo da mão fica dentro da região de cinco ou oito pixels definida no recorte. A [prancha a 1x e 2x](wrist_native01.png) compõe o ferro com os comandos e as camadas registrados pelo Main em escala nativa.

Os 12 gestos admitidos 1×1 preservaram o impacto e a recuperação quadro a quadro. Os 12 gestos livres 1×1 e os quatro golpes no cobre 2×2 foram idênticos ao controle. Um golpe efetivo de ferro inicial no piso 5, célula (15,14), pés (472,875; 487,25), reduziu HP de 3 a 2 com um callback, um débito de 4 pontos e marca em (492,5; 463,5). O tempo de impacto é 140 ms e a marca foi observada no primeiro passo de 60 Hz depois dele, aos 150 ms.

O piloto ficou retido pelo trajeto de K1 a K2. O aumento de 2,56 px excedeu em 0,56 px o teto diagnóstico de 2 px acima da base. A busca fina encontrou 13,60 px com −11,5°, ainda acima de 13,14 px. Trocar a cabeça por uma vista assinada de K0 ou K2 no K1 também não produziu candidato de ferro dentro do limite. Os dois ajustes rígidos mais próximos que alcançaram 13,13 px deslocaram as pegas entre 3,6 e 5,2 px. A próxima pose intermediária precisará redesenhar a chegada dos dois braços. Nenhuma captura em janela ou publicação foi feita.

- [Recibo do piloto](receipt01.json)
- [Prova nativa e fonte privada](native01.zip), 486906 bytes, SHA-256 `9eb4da6ca0f0121a49101ae490a0f59408d81ac6468d447723ca08af16f96e41`

