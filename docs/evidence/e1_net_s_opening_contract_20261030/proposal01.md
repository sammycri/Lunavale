# Boca S/inicial — proposta lógica própria01

A forma é o interior convexo do aro S autorado em160ms, sem consultar PNG/alfa no evento. O aro original possui limites x19..49/y76..94 na própria ferramenta. Propõe-se um polígono interno com12vértices (coordenadas nativas):

`(28,78), (35,78), (42,80), (46,83), (46,87), (42,90), (37,92), (30,92), (24,90), (21,87), (21,83), (24,80)`.

O centro autoral continua `(34,85)`, dentro da forma. Todos os giros são estritamente convexos e orientados da mesma forma. Pontos, centro e escala são coeficientes lógicos fixos do perfil `net.S.starter.opening01`, revisão1; não se ajustam por inseto/tier/posição/ocupante. A geometria veio das instruções vetoriais próprias do aro, não da extração da cobertura de pixels.

A transformação lógica replica o contrato de registro (sem arredondamento do raster): cada ponto mundial é `hero + (ponto - (32,60)) * (47/56)`, levado por Vector2/F32. A mão e a pega S aceitas são ambas28,43, portanto se cancelam nessa fórmula. Centro relativo aos pés: aproximadamente `(1.678571,20.982143)`. AABB do polígono relativo: `[-9.232143,15.107143]..[11.75,26.857143]`.

Inseto lógico: disco de raio3, como E. Há interseção se seu centro está dentro/no polígono, ou se a menor distância escalar64 a qualquer segmento fechado é<=3. Borda fechada, sem epsilon de admissão; a distância utiliza os componentes F32 efetivamente recebidos como escalares64. Nos cantos isso equivale a uma expansão arredondada, sem aceitar o quadrado da AABB expandida. AABB expandida apenas para documentação: `[-12.232143,12.107143]..[14.75,29.857143]`; ela nunca decide um acerto.

A aproximação S é diferente: a boca achatada alcança aproximadamente12..30px abaixo dos pés (mais a dependência lateral/cantos), enquanto E possui outro comprimento/projeção e seu círculo continua literal. Um inseto em frente S24 pode estar na boca; em frente S60 será MISS. Insetos nos pés, atrás6 ou de lado6 continuam fora. Não se preservam sucessos68/proximidade12 do contrato antigo e não se gira o círculo E para fingir equivalência de perspectiva.

Entre elegíveis atuais (interseção, LOS verdadeiro, não removido), a seleção mantém a menor distância ao **centro autoral da boca**, com empate seguindo a ordem atual do array. Não usar a distância à borda para ranquear todos os insetos dentro com zero, nem a distância aos pés. Snapshot inteiro validado antes da escolha, sem mutação/referências retidas. Região, facing/tier do gesto, posição/espécie atuais após elapsed/Game.tick, evento160 e custo3 somente em sucesso permanecem responsabilidades da integração futura, sem alterações neste helper.

Domínio declarado para esta proposta privada: componentes mundiais do ator e do inseto em[-4096,4096], finitos, cobrindo os mapas atuais. Fora disso a avaliação recusa por escopo, sem alegação universal nem geometria degenerada em coordenadas astronômicas. Perfis de outra direção/tier ou malformados recusam sem fallback. E permanece byte-exato.

Prova focada: centro/interior; quatro faces retas com distância3 e±1/64; cantos e arestas oblíquas com brackets afastados da incerteza F32; fronteiras e origens negativas/fracionárias dentro do domínio; miss em canto da AABB expandida; whitelist/LOS/removidos/nearest/empate/mutação/RefCounted; quatro contraprovas de proximidade. Isso aceita apenas dados do contrato proposto. Anatomia/rig/source já possuem gate separado e a fluência/contacto no Main S ainda será examinada.
