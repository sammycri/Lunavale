# BL-049 · Picareta sul em SE e SO

O quadro de impacto de 190 ms tem uma adaptação geométrica viável nas rochas 1×1 centrais, com os quatro materiais. Os casos centrais do cobre 2×2 exigem reposicionar a composição do tronco e dos ombros para alcançar a face da rocha com os punhos apoiados.

## Medição

A bancada parte de comandos de mira na Pedreira de Pedra Clara. Usa a célula registrada pelo jogo, resolve o quadro sul de 190 ms e mede contato com os pixels assinados do aço e da rocha. O ensaio preserva a origem dos pés, os recortes da ferramenta, suas escalas e as cores originais de cada material.

A transformação gira e desloca a ferramenta inteira. As duas palmas são recortadas da camada original e acompanham a mesma transformação. A verificação exige que o centro de cada palma continue apoiado em pixel opaco da ferramenta. O ponto de trabalho e o testemunho de contato precisam ficar dentro da célula, com contato por aresta ou sobreposição.

| Caso central | Translação e giro em relação à pose sul | Maior distância estimada do ombro à mão | Resultado nos quatro materiais |
| --- | --- | --- | --- |
| SE 1×1 | (+16, +10) px e 0° | 22,52 px | Contato por aresta dentro da faixa |
| SO 1×1 | (−7, +5) px e +48° | 23,13 px | Contato por aresta dentro da faixa |
| SE 2×2 | (+19, +19) px e 0° | 31,80 px | Contato encontrado na busca ampliada |
| SO 2×2 | (−12, +13) px e +48° | 31,82 px | Contato encontrado na busca ampliada |

A faixa inicial limitou a translação ao raio de 25 px e o giro a ±48° em passos de 8°. Aferiu até 24 px entre ombro e mão e até 23 px de deslocamento das palmas. A estimativa moveu os ombros em 3 px para o lado do golpe e 2 px para baixo. A busca diagnóstica ampliou o raio para 40 px e o giro para ±72°. Ordenada pelo menor alcance dos braços, encontrou mínimos de 29,17 px em SE 2×2 e 29,97 px em SO 2×2. Os limites de braço e palma são critérios deste estudo de composição.

Em SE, a rotação em torno do pivô original da ferramenta chega a x = +13,05 px em relação aos pés. A célula começa em x = +16 px. Essa diferença explica por que o ponto de trabalho precisa de translação além da rotação.

## Próxima composição

O [módulo da bancada](picareta_sul_rig.gd.txt) fornece a transformação rígida e os recortes de palma. A [prancha diagnóstica](picareta_sul_matriz.png) mantém o corpo original para mostrar onde os punhos se deslocam. A união dos braços com as palmas ainda exige desenho. A revisão jogável deve incluir preparação, retorno, aproximações livres, rochas retangulares e a matriz completa dos materiais.

[Matriz do Godot](picareta_sul_matriz.txt) · [Roteiro da bancada](picareta_sul_bancada.gd.txt)

Para reproduzir, copie o módulo e o roteiro para `test-results/e5_pickaxe_south_rig.gd` e `test-results/e5_pickaxe_south_probe.gd`. Configure `APPDATA` e `LUNAVALE_E5_PICKAXE_SOUTH_APPDATA` com o mesmo diretório temporário. Inicie o Godot com `--headless --path . --script res://test-results/e5_pickaxe_south_probe.gd -- --e3-preview`. Para a prancha, execute num desktop privado a 960 × 540 e indique um PNG temporário em `LUNAVALE_E5_PICKAXE_SOUTH_PHOTO`.

## Piloto de tronco para cobre 2×2 em SO

Num quadro de 190 ms com a picareta inicial, os ombros passaram para (−16, −5) e (−2, −5) px em relação aos pés. A composição manteve o recorte inferior do quadro original no mesmo lugar, inclinou a cabeça e reaproveitou o tecido frontal de Lunavale com mangas articuladas. O giro de 48° e a translação de (−12, +13) px mantiveram os recortes e a escala da picareta.

O verificador do jogo recebeu o raster final do tronco e das mangas no teste de oclusão. Confirmou as duas palmas apoiadas no cabo e um contato por aresta em (979,5; 589), dentro da célula (30, 18). O maior alcance estimado do braço caiu de 31,82 para 23,41 px, dentro da faixa de 24 px da bancada.

A postura permanece em estudo. Depois do ajuste de cintura, a ampliação ainda mostra um tronco comprimido e braços alongados. O quadro confirma a viabilidade geométrica desse contato. A continuidade, a silhueta e a matriz de aproximações e materiais ainda precisam de validação.

[Prancha a 1× e 2×](picareta_sul_so_torso.png) · [Registro de validação do raster](picareta_sul_so_torso.txt) · [Roteiro do piloto](picareta_sul_so_torso.gd.txt)

Para reproduzir o raster, restaure o módulo das palmas no mesmo caminho de teste e copie o novo roteiro para `test-results/e5_pickaxe_south_lean.gd`. Use o mesmo isolamento de dados e execute `--path . --script res://test-results/e5_pickaxe_south_lean.gd -- --e3-preview` com backend gráfico. A bancada grava a prancha no diretório temporário do teste.

## Candidata com passo de apoio

Nas aproximações mais longas, uma sola permanece plantada e a outra faz um passo curto dentro da área livre. O peito acompanha a transferência de peso, os cotovelos flexionam e as duas mãos deslizam juntas para perto da extremidade do cabo. Após o contato, a picareta sobe antes do retorno ao repouso. O ponto físico dos pés, a mira, a célula selecionada e o relógio do golpe ficam fixos. O alcance visual da ferramenta reaproveita a escala e os recortes nativos dos quatro materiais.

A bancada reproduziu 48 golpes transitáveis com S, SE e SO na pedreira, a partir do centro e de aproximações afastadas em 11 px, contra pedras de 1×1 e 2×2. Registrou 29 amostras por golpe e 1.152 verificações de apoio das palmas no cabo, sem falhas de contato. Outras 24 combinações da bancada foram recusadas pelo teste de posição transitável. As aproximações mais longas mediram até 26,9 px dos ombros aos punhos no contato. Entre as amostras intermediárias, a maior projeção foi de 32,1 px.

O vídeo captura seis aproximações afastadas pelo renderer da Godot, no material inicial. Os rótulos indicam o tempo real de cada pose. O vídeo reduz a velocidade a um terço para revisão. A validação dos retângulos e dos quatro materiais em conjunto está na matriz integrada. [Sequência em movimento](picareta_sul_passo.mp4) · [Quadro do impacto](picareta_sul_passo_contato.png) · [Registros da bancada](picareta_sul_passo_teste.txt) · [Roteiro da bancada](picareta_sul_passo_teste.gd.txt) · [Matriz integrada](../../../tests/test_e5_pickaxe_matrix.gd)

Para repetir a bancada, copie o roteiro para um arquivo temporário com extensão `.gd`. Configure `APPDATA` e `LUNAVALE_E5_PICKAXE_SOUTH_APPDATA` com o mesmo diretório temporário já criado. Na pasta do projeto, execute a Godot com `--headless --path . --script <roteiro> -- --e3-preview --e5-playtest=campanha-a`.

## Passo com contrapeso nos extremos

Em SE e SO, para alvos afastados, o pé de apoio se abre no lado oposto à linha da ferramenta. O avanço cabe em 14 px no raster e respeita a reserva da rocha. O primeiro movimento da perna já aparece durante o preparo com a picareta erguida. O peito e a gola acompanham a inclinação, com o joelho de apoio legível no contato. A vista sul direta do controle preservou a pose anterior. [Comparação em movimento na escala do jogo](contrapeso_1x.mp4) · [Comparação no quadro de 190 ms](contrapeso_190ms.png)

A revisão em Godot comparou 48 golpes e 1.392 quadros dos quatro materiais. Submeteram-se aproximações centrais e afastadas de 13 px. Os comandos da picareta, as posições das duas palmas e a assinatura do aço foram iguais em todos os quadros comparados. As 1.152 verificações de pega continuaram válidas. A fonte integrada tem SHA-256 `782d7e20d59722819284c988ac63b0e6296da78ceca0fb61237081d2c509a60b`. [Registro da comparação](contrapeso_validacao.txt)
