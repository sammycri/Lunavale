# Amostra SE com mira diagonal

As três poses testam o aro alto aos 65 ms, a descida aos 132 ms e o contato aos 160 ms. O centro cai na coluna x = 56 do rig de 64 pixels, com y = 48, 72 e 84. O contato candidato fica a (+20,14, +20,14) px dos pés, perto do eixo do input SE. A malha segue a construção flexível de E/S, com arco arredondado e compressão lateral.

A nova pega desce com o ombro e o cotovelo, com quadril baixando sobre as mesmas solas na pose de contato. A distância de mão ao centro nesse quadro é 26,34 px, perto dos 25,48 px de S, com a mesma escala de aro. As [pranchas em 1×](axis_compare_1x01.png) e [3× com guias](axis_compare_3x01.png) comparam a captura anterior do Godot e a composição da nova fonte Workbench em igual escala e pivô. A amostra usa a arte do SE atual como base de cabeça e roupa.

A [proposta geométrica](proposal_report01.json) cobre o eixo de 45° e tem intervalo aproximado de 30,2° a 63,4° a partir dos pés, incluindo o raio de inseto de 3 px. Isso sobrepõe a abertura S em cerca de 5,1° e deixa cerca de 21,1° entre E e SE. A comparação de ângulos é análise da arte, e a facilidade de mira ainda depende do ensaio com inseto real.

Dois desenhos manuais e oito arquivos brutos conferidos estão no [recibo](download_receipt01.json). Os PNGs e a regra da vista SE validada foram verificados pelos hashes originais. A amostra contém somente três poses e aguarda decisão antes do ciclo completo e do controlador.
