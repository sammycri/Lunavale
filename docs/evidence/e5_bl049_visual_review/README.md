# BL-049 · Revisão da câmera de jogo

Em 24/11/2026, a prévia da expansão abriu a partir do título em um perfil temporário. O Godot Compatibility renderizou 33 capturas na câmera normal, com viewport lógico 977×540. A bancada visita pontos representativos em um progresso de teste. [Roteiro de captura](../../../tests/test_e5_art_walkthrough.gd)

| Cobertura | O que foi conferido |
| --- | --- |
| [Sete regiões e chuva](exteriores.jpg) | Fachadas e soleiras na escala do personagem, caminhos da fazenda e praça, arco do Bosque, passarela do Brejo, píer, casas de Verdelume e fachadas das duas minas em Pedra Clara. |
| [Oito interiores e três santuários](interiores.jpg) | Composição da casa inicial, cozinha de Célia, ferraria, Casa das Marés, Casa de Iara e Nara, arquivo, pensão e apiário. Os santuários têm materiais e dispositivos diferentes. |
| [Aurora e Abismo](minas.jpg) | Oito andares com escadas ao norte, piso e paredes, baús, minérios e silhuetas dos inimigos. As três famílias de terreno do Abismo aparecem nas capturas. |
| [Estações na fazenda](estacoes.jpg) | As primeiras capturas tinham a mesma cor de terreno nas quatro estações. A nova paleta mantém os pixels e caminhos do atlas original e usa tons secos no verão, folhagem acobreada no outono e vegetação fria no inverno. As casas, a água e os caminhos preservam as cores de origem. |

O reteste do terreno passou 24.778 verificações. A variação foi verificada em todos os sete exteriores sobre as mesmas geometrias, com pavimento e solo cultivável idênticos. No teste gráfico, chuva e anoitecer permaneceram legíveis no brejo e na praça. As bancadas anteriores da campanha preservam o registro de [interiores e mobiliário](../../21_backlog_producao.md#bl-024-construir-interiores-habitados-e-com-função-de-jogo), [guardiões](../e4_bl038_guardioes01/README.md) e [Abismo](../e4_bl034_abismo01/README.md).

O passeio registra a composição da cena e a variação sazonal. O aceite de gestos vem da régua de contato, dos clipes e dos testes próprios de cada ferramenta.

## Mixagem

O barramento de áudio passou 30 verificações com a mesma classe de som da campanha. O ensaio mediu ambiente aberto, chuva, interior com diálogo, mina com música e quatro efeitos simultâneos, e os dois canais no mudo. A conversa reduziu a música a 45% do ganho normal. Na caverna, a captura de quatro efeitos sobre o ambiente teve pico digital de 0,164 em escala de 0 a 1, sem saturação. O mudo ficou abaixo de 0,0001 RMS. O teste cobre a saída do motor e os níveis da mistura. [Ensaio de áudio](../../../tests/test_e5_soundscape.gd)
