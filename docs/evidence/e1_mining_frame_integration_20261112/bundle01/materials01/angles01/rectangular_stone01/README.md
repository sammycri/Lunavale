# Impacto por célula nas pedras retangulares

A bancada usa as artes autorais pendentes e a mesma ocupação de 32 px por célula do jogo. A pedra 2×1 tem seu apoio no centro de uma reserva de 64×32 px. A 1×2 apoia-se no centro de 32×64 px. A compilação valida cada PNG, a fonte de pixels e a geometria dentro da reserva. A marca de impacto fica recortada à célula selecionada em qualquer reserva com mais de uma célula.

O registro privado das duas superfícies, com sombreamento pintado na própria rocha e sem camada de sombra externa, resolveu os oito golpes a leste da pedra 1×2. No sul da pedra 2×1, a ponta ainda ficava entre 4 e 6 px da arte. [Ensaio com as superfícies registradas](rectangular_stone_receipt01.json)

O segundo ensaio reaproveitou o clipe sul de alcance profundo, incluindo o antebraço e as duas poses de recolha já desenhadas. A seleção requer uma borda ou sobreposição real na própria célula. Aos 60 Hz, as duas células de cada pedra passaram nos quatro níveis. Foram 16 batidas, cada uma com dano, 4 de energia e uma marca na célula. O recorte preservou os oito resultados a leste. [Recibo do clipe com contato](rectangular_stone_south_receipt01.json)

A prova usa uma arena de floresta com recursos autorais isolados. A cobertura se limita ao sul da 2×1 e ao leste da 1×2, por teclado. Os perfis continuam pendentes para o catálogo de produção. O script `run_rectangular_stone01.py` usa `--godot <executável>` e `--south-reach` para reproduzir a versão completa.
