# BL-096 · Placas e leitura das margens

A visita de Iara no dia 11 mostrou nomes de edifícios e rotas atravessando o objetivo do HUD no Lago Sereno. A praça já limitava os nomes à aproximação, mas deixava réguas longas com pequenos símbolos na ponta quando lidas de longe. A revisão usa placas fixas de 36 × 22 px, com cantos, travessas, rebites e símbolos centralizados. Uma cartela próxima acompanha a placa ao entrar no seu alcance de leitura. A madeira não muda de tamanho. Na margem, a cor acompanha a madeira e a ferragem do cais.

## Comparativos

| Situação | Antes | Depois |
| --- | --- | --- |
| Praça durante a Feira do Retorno do dia 7 | [Centro](../e7_placas_da_praca/depois-dia-centro.png) | [Centro](01-praca-centro.png) |
| Margem durante a conversa com Iara do dia 11 | [Sobreposição ao objetivo](../e7_comparativo_20_dias/lunavale/vida-livre/11-iara-na-margem.png) | [Entorno da conversa](02-atendimento-na-margem.png) |
| Caminhar e ler de perto no lago | [Retirada na visita inicial](../e7_comparativo_20_dias/lunavale/vida-livre/11-recolhimento.png) | [Banca](03-banca-placa.png) · [Píer](04-pier-placa.png) · [Santuário](05-aguas-placa.png) · [Praça pelo oeste](06-lunavale-placa.png) |
| Remanso ao anoitecer | [Antes](00-brejo-antes.png) | [Convés e lanterna](11-remanso-anoitecer.png) · [Placa de aproximação](10-marsh_pier_sign.png) |

A posição inicial no Lago usa as coordenadas da visita anterior de Iara. O roteiro abre uma conversa com ela naquele ponto e continua a pé. O progresso do ensaio tem um objetivo e um assunto de conversa diferentes da visita de referência. Na praça, o circuito conserva a posição do centro no D7 e os mesmos trajetos das saídas. O Remanso foi revisitado após as 18h, a partir da rota pelo Bosque.

## Orientação e travessia

- As setas continuam visíveis na própria placa e em pedras no caminho. No Lago há indicações para a praça a oeste, a Banca de Iara, o píer e o Santuário das Águas. Os outros quatro serviços usam seus próprios pictogramas. Na praça, a placa norte conserva Pedra Clara e a indicação da Mina da Aurora. [Placa norte à noite](07-praca-pedra-clara.png)
- A mesma projeção protege o HUD, a área segura, os botões de toque e o aviso da partida. A cartela passa para o lado se a posição acima cobrir o personagem. As placas de ramal que ainda repetiam o formato longo na Fazenda, Bosque, Verdelume e Pedra Clara usam o mesmo suporte compacto. No poste com vários destinos, as setas aparecem juntas no suporte e a cartela próxima lista os nomes. Os marcos da entrada da Aurora continuam com apresentação própria. [Entroncamento no Bosque](09-bosque-entroncamento.png) · [Pista em Pedra Clara](07-pedra-clara-pista.png) · [Entrada da Aurora](08-aurora-entrada.png)
- A prova cruza a soleira da banca nos dois sentidos, caminha até a ponta do píer e confere que a água ao lado ainda bloqueia. A carta abre na margem e fecha no mesmo lugar. A interação do arco conserva a pista e a trava narrativa. As placas novas do Lago não são obstáculos. As placas anteriores conservam seus apoios e bases. [Fim do convés](04b-pier-na-ponta.png)
- O Brejo mantém as placas da Patrulha de Rony, Casa das Marés e Remanso no mesmo ponto. A indicação do oeste se liga ao caminho do Bosque. O trajeto passa pelas quatro placas, chega à ponta da passarela e regressa pelo mesmo acesso. [Patrulha](10-marsh_patrol_sign.png) · [Casa das Marés](10-marsh_cottage_sign.png) · [Volta ao Bosque](10-marsh_west_post.png)

## Reprodução

`tests/test_e7_regional_signs.gd` usa a cena de distribuição, um perfil descartável e a fila de eventos do Godot. Percorre Lago Sereno, Lunavale, Pedra Clara, Bosque e Brejo Manso. Verifica o nome da mina na aproximação, cruza a entrada no primeiro piso e volta à superfície. O circuito passou 29 verificações no Windows headless e 44 no Xvfb privado, incluindo 15 capturas. A regressão da praça passou 72 com renderização privada, incluindo mapa, feira, quatro rotas de dia e à noite e as inscrições de perto. A passagem de ida e volta ao Remanso e a rota do Abrigo de Rony também passaram em ensaios separados.

Os comandos e o caminho são conhecidos pela bancada. A decisão de rumo sem roteiro continua como observação humana.

[Lago e Aurora](../../../tests/test_e7_regional_signs.gd) · [Praça](../../../tests/test_e7_plaza_signs.gd) · [Desenho compartilhado](../../../scripts/world_waymark.gd)
