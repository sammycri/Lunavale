# Preparação E com uma mão — hipótese para guia

21/10/2026. **Favorável ao princípio: primária conduz a preparação e a distante aproxima-se livre, agarrando no primeiro nó ativo.** Isso evita forçar a segunda palma ao ombro. Não aprova corpo, oclusão, perfil ou cadência; não desenhei/ gerei arte nem alterei runtime.

A primária conserva exatamente a preparação proposta: fase0 ponta`(12,-33)`/0° até0,20`(16,-27)`/90°. Com ombro`(34,31)`,129amostras cabem na cadeia atual15,87px nativos; o cotovelo interno mínimo é≈67,8°. Não requer alongamento ou novo waypoint da ferramenta. O raio máximo do groundQ no preparo é24,19<25.

**Não recomendo manter a distante presa nessa preparação linear.** O grip cruza perto do ombro`(35,32)`; o cotovelo interno chega a≈16°, embora a distância satisfaça IK. A manga/antebraço ficariam excessivamente comprimidos. Uma tentativa de waypoint apenas na ponta também não elimina necessariamente essa passagem.

## Aproximação da mão distante

Começar o gesto livre desde o início, porque0,20de uma ação0,42s são apenas84ms. Proponho esta curva ilustrativa de guia, com o ombro distante atual e a ferramenta inalterada:

|Fase|Punho distante nativo|Condição|
|---|---|---|
|0|`(43;38)`|Livre, próximo ao torso|
|0,08|`(41;28)`|Sobe junto à lateral da mandíbula|
|0,16|`(34,755;23,525)`|Aproximação;2px nativos por eixo do grip corrente|
|0,18|`(35,208;19,585)`|Palma fechando;1px nativo do grip corrente|
|0,20|`(36,064;17,830)`|Pegada exata;`secondary_active=true`|

Os dois últimos offsets pertencem somente à **mão livre desenhada**, nunca à ferramenta, Q, pivô ou grips. Essa curva admite as duas cadeias em129amostras e mantém o cotovelo distante acima de≈51,2°. São coordenadas para avaliar um guia, não sockets que possam substituir palmas reais. A ligação deve ser desenhada desde manga/cotovelo, com aproximação e fechamento próprios antes da ativação; mudar a flag não pode produzir salto. A mão livre continua existindo no corpo quando `secondary_active=false`.

## Oclusão e retirada

A primária passa pelo lado esquerdo do torso e depois por trás da cabeça; a distante sobe do lado direito e também entra atrás do cabelo antes da pegada elevada. O ponto0,08fica logo abaixo da mandíbula e exige contorno/cuff cuidadosos. Não mostrar palmas ou cabo sobre o rosto para fingir leitura. A cabeça metálica começa em grande parte atrás da silhueta e emerge à direita durante o giro; a mão primária e a madeira abaixo dela precisam continuar legíveis junto ao torso. A divisão de profundidade do contato M25 não prova essa preparação: uma partição autorada da mesma vista, sem mudança de pixels/transform, pode ser necessária. Validar na guia antes de desenhar os corpos.

Na retirada, manter a segunda mão vinculada enquanto a trajetória retorna pelo ataque e pelo nó0,20; abaixo dele, a mão solta e percorre as mesmas aproximações em reverso. Toda recuperação continua sem dano. Reverter o caminho **realmente percorrido, incluindo preparo**, oferece retirada não nula mesmo se o primeiro contato ocorrer no primeiro nó ativo, sem escolher posição pelo minério. Não basta reverter apenas o trecho ativo.

Próximo gate recomendado: guia rígida com punho livre explícito, aproximações0,16/0,18 e continuidade de oclusão; revisar em1× e30Hz. A leitura em84ms e a emergência da mão/cabo ainda precisam de prova visual. Não há autorização implícita de geração, novo corpo ou outras direções.
