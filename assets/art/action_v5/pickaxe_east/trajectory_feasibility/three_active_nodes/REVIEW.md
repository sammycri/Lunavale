# Descida E com três nós ativos — viabilidade artística

21/10/2026. **Viável como hipótese para uma guia, condicionada a braços elevados atrás da cabeça e avanço corporal próprio no nó intermediário. Não aprova poses, pixels ou ciclo.** Não desenhei, gerei nem alterei runtime.

Mantive o PNG, grips `(14,32)/(14,24)`, ponta opaca `(24,9)`, pivô `(32,60)` e densidade47/56 da revisão02:

| Fase | Ponta lógica / rotação | Primário nativo | Secundário nativo |
|---|---|---|---|
|0,20|`(16,-27)` /90°|`(28,064;17,830)`|`(36,064;17,830)`|
|0,35|`(16,-13)` /150°|`(48,224;19,592)`|`(52,224;26,520)`|
|0,50|`(25,-12)` /100°|`(40,873;31,860)`|`(48,752;33,249)`|

No início, os ombros atuais `(34,31)/(35,32)` alcançam os punhos: distâncias14,45/14,21 para cadeias15,87/15,35; cotovelos internos131°/135°. Contudo, **os dois punhos ficam dentro da silhueta do cabelo/cabeça**. A hipótese praticável é elevar braços e mãos por trás dela; não desenhar palmas soltas sobre o cabelo nem atravessar o rosto com o cabo. A cabeça metálica continua visível à direita mesmo com a ferramenta atrás do corpo: seus centros de pixels ocupam aproximadamente `x49,06..57,06; y7,83..27,83` no canvas corporal. A segmentação frontal do contato M25 não pode ser aplicada cegamente à preparação.

O nó0,35 **não cabe com ombros imóveis**: exige18,23/18,07 contra15,87/15,35. Com os ombros autorados em `(37,5;30,5)/(38,5;31,5)`, já propostos na análise anterior, cabe com pequena folga0,57/0,75px nativos. As17amostras dos dois trechos admitem os mesmos comprimentos, usando avanço e retorno local dos ombros e bacia/pés fixos. Isso exige desenho de tronco/cotovelo e continuidade de oclusão; não é permissão para transladar o ator, alongar braços ou compensar registro.

A transição inicial é o risco principal: enquanto a ponta desce, P ainda sobe até≈y16 e percorre o cabelo antes de emergir à direita. Braço, punho e cabo devem sair progressivamente da oclusão, sem troca brusca de profundidade. Numa ação0,42s, cada trecho0,15 dura apenas63ms; revisar amostras intermediárias e leitura a30Hz antes de autorar corpos. O contato final M25 já aceito continua intacto.

Ativar a descida vertical oferece percurso de retirada ao contato próximo **se a primeira interseção ocorrer depois de0,20**. O groundQ inicial `(16,-15)` tem raio21,932<25, mas esse raio não prova folga da face. Se alguma aproximação legal já intersectar o primeiro nó, prefixo zero continua possível. A alternativa robusta é preservar uma preparação/saída de liberação autorada e realmente percorrida antes da janela ativa, permitindo retirada sem dano até essa pose mesmo no primeiro nó; ela precisa de prova de rig, não de deslocamento escolhido pelo alvo. Não prolongar a janela ofensiva para a recuperação.

Recomendo testar esta guia rígida com braços/segmentos sinalizados, mostrando também a preparação e o caso de contato no primeiro nó. Segurar a fase física atingida e retirar pelo percurso já percorrido continua um princípio adequado; impedir desaparecimento com prefixo zero é um gate separado. N/S/diagonais e os alcances16/8 não recebem aceite desta análise.
