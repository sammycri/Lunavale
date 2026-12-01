# Verdelume na prévia da E3

Primeiro lote de BL-023, integrado em 23/11/2026. Abra `./tools/play.ps1 -E3Preview` e escolha **Nova história**. Saia da praça pelo sul, entre no Bosque dos Sussurros e siga a trilha oeste. Os progressos de revisão da E2 e de expansão da E3 têm slots próprios.

O antigo conjunto de casas na árvore e fonte deu lugar ao viveiro, canteiros e recinto do Santuário das Folhas. O viveiro tem estrutura de cedro, vidraças em tom de sálvia e um embasamento alinhado à perspectiva da vila. O terreno usa encaixes de grama e terra em células de 32 px. As bases sólidas e o vão do arco usam a geometria do mundo. Atrás do viveiro, a cobertura fica translúcida quando encobre o herói. [Arte e prompt do viveiro](../../../assets/art/e3_verdelume/conservatory.geometry.json) · [Composição da região](../../../scripts/world_expansion.gd)

| Captura | Verificação |
| --- | --- |
| [Trilha oeste do Bosque](01_trilha_oeste.png) | Sinal de Verdelume antes do corredor de saída. |
| [Viveiro](02_viveiro.png) | Proporção entre herói, soleira, fachada e canteiros. |
| [Atrás do viveiro](03_atras_do_viveiro.png) | Herói visível sobre a projeção do telhado. |
| [Santuário](04_santuario.png) | Travessia do arco e interação do santuário no mesmo terreno. |
| [Mapa](05_mapa.png) | Símbolo do viveiro, direção ao santuário, posição em Verdelume e retorno ao Bosque pelo leste. |

O ensaio usou entradas de teclado desde o título. Atravessou o Bosque a oeste, passou atrás do viveiro, cruzou o vão do arco, abriu o Santuário das Folhas e consultou o mapa. Depois salvou, retomou a posição em Verdelume e voltou a Lunavale a pé. A captura rodou no Godot Compatibility com dados temporários e completou 4.241 quadros simulados e 5.270 eventos de entrada. As 74 verificações da rota da E2 também passaram no modo anterior. [Teste da rota E3](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt)

O lote cobre o exterior do viveiro e sua ligação com a trilha. A revisão conjunta fechou os sete exteriores. O terceiro lote do BL-024 abriu o interior de Verdelume para o trabalho e o atendimento de Flora. [Revisão dos exteriores](../e3_bl023_praca01/README.md) · [Estufa e rotina](../e3_bl024_flora01/README.md)
