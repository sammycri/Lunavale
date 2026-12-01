# Praça de Lunavale e revisão dos exteriores

Sétimo lote do BL-023, integrado em 23/11/2026. Na prévia `./tools/play.ps1 -E3Preview`, a estrada leste da fazenda chega ao poço pavimentado da praça, à mesa comunitária e ao mural de pedidos. Os postes indicam as quatro estradas e o mapa mostra as mesmas direções, além da ferraria de Bento e da casa de Célia.

A mesa ganhou um sprite próprio com o pão, os nabos e o jarro da partilha. A área sólida acompanha a base da mesa. O ponto de interação fica na frente, com passagem livre por trás. Os postes apoiam-se em bases estreitas e as árvores usam o kit de Lunavale. A pavimentação do poço mantém a malha de células de 32 unidades. [Arte, geometria e prompt da mesa](../../../assets/art/e3_lunavale/community_table.geometry.json) · [Composição da praça](../../../scripts/e3_town_square.gd)

| Captura | Verificação |
| --- | --- |
| [Praça e mesa](01_praca_e_mesa.png) | Mesa, poço, pavimento e acesso pela frente. |
| [Partilha](02_partilha.png) | Interação no balcão para compartilhar ensopados. |
| [Ferraria](03_bento_workshop.png) · [Casa de Célia](03_celia_house.png) | Salas alcançadas a pé pelas soleiras das fachadas. |
| [Oeste](04_oeste_fazenda.png) · [Norte](05_norte_pedra_clara.png) · [Leste](06_leste_lago_sereno.png) · [Sul](07_sul_bosque.png) | Placas no percurso antes de atravessar cada limite. |
| [Mapa](08_mapa.png) | Posição na praça, marcos e quatro destinos. |
| [Lago ao anoitecer](09_lago_ao_anoitecer.png) | Lanterna no píer e margem visível além da área jogável. |
| [Passarela do Brejo](10_passarela_do_brejo.png) | Tábuas e terreno contínuos até o limite do enquadramento. |

O ensaio da praça começou no título, entrou pela estrada da fazenda, contornou a mesa, abriu a partilha e consultou o mural. Atravessou a ferraria e a casa de Célia e voltou pelas duas portas. Cruzou a pé as quatro fronteiras nos dois sentidos, abriu o mapa e recarregou na praça junto à mesa. Foram 5.415 quadros simulados e 6.244 eventos de entrada no Godot Compatibility, em progresso isolado. [Rota com `--town`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt)

Na revisão conjunta, a imagem do chão passou a continuar nos quatro lados e cantos em todos os exteriores da E3. A passarela oeste do Brejo ganhou tábuas além do limite visível e o Lago ganhou lanternas junto às redes e ao píer. Os limites de colisão, interação e transição usam os mapas jogáveis. O ensaio do Lago ajustou o relógio para as 20 h depois de salvar e recarregar. [Terreno](../../../scripts/vertical_slice_terrain.gd) · [Resultado gráfico do Lago](validacao_lago.txt) · [Resultado gráfico do Brejo](validacao_brejo.txt)

| Região | Marco revisto | Uso em jogo |
| --- | --- | --- |
| [Fazenda](../e3_bl023_fazenda01/README.md) | Pomar e caixa de vendas | Enxada, canteiro, venda e volta da praça. |
| Lunavale | Mesa comunitária, poço e fachadas | Mural, partilha, soleiras e quatro estradas. |
| [Bosque](../e3_bl023_bosque01/README.md) | Figueira, arco e encruzilhada | Rede, passagem atrás da copa e conexões para praça, brejo e viveiro. |
| [Lago](../e3_bl023_lago_sereno01/README.md) | Banca, redes e píer | Vara obtida com Iara, fisgada e acesso ao Santuário das Águas. |
| [Brejo](../e3_bl023_brejo01/README.md) | Remanso, passarela e Casa das Marés | Patrulha de Rony, pesca e travessia da soleira após adoção. |
| [Pedra Clara](../e3_bl023_pedra01/README.md) | Guincho, trilhos e boca da Aurora | Santuário, desbloqueio com Rony, entrada e retorno da mina. |
| [Verdelume](../e3_bl023_verdelume01/README.md) | Viveiro e Santuário das Folhas | Passagem atrás do telhado e pelo arco, interação e retorno pelo Bosque. |

Os sete ensaios passaram na revisão final, com 34.017 quadros simulados e 34.883 eventos de entrada. A versão da E3 também passou no percurso da abertura até o retorno da Aurora. A fatia da E2 passou nas 120 verificações de fazenda e praça e nas 24.778 verificações de terreno. [Resultados sem janela](validacao_sem_janela.txt)
