# E7 · Bordas, vegetação, clima e revelações

O jogo mantém a área útil para o personagem, a ferramenta e o HUD quando o jogador se aproxima das saídas. A câmera prefere enquadrar o terreno dentro do mapa quando há espaço para a ação. Na passagem, o terreno continua até os cantos da tela e as transições conservam as mesmas áreas de contato. Conferi a borda oeste da praça em 960 × 540 e em 1320 × 540. [960 × 540](borda-praca-2.png) · [1320 × 540](borda-larga-2.png) · [Câmera 2D da Godot](https://docs.godotengine.org/en/4.7/classes/class_camera2d.html)

Os sete exteriores receberam áreas de vegetação com perfis por região. As samambaias e o musgo aparecem no bosque e em Verdelume, o capim do brejo e do lago acompanha margens e os líquens ocupam as beiradas de Pedra Clara. A composição conserva a passagem nas trilhas, a linha da água e a colisão existente. [Bosque dos Sussurros](bosque-2.png)

Chuva, neve e vento usam posições no mundo. A chuva forma brilhos no chão e ondas na água. A neve acumula nas beiradas e na parte exposta dos telhados e das copas. As rajadas deslocam folhas, inclinam árvores e têm uma camada de som no exterior. A redução de efeitos mantém as marcas estáticas e retira partículas e balanço. Os dias de chuva anteriores continuam regando o cultivo. [Chuva A](chuva-lago-1.png) · [Chuva B](chuva-lago-2.png) · [Neve A](neve-fazenda-1.png) · [Neve B](neve-fazenda-2.png) · [Vento A](vento-brejo-1.png) · [Vento B](vento-brejo-2.png)

Os três arcos dos santuários oferecem pistas sobre o lugar antes de o jogador identificar Clóvis. Depois da apresentação, o texto nomeia Clóvis e orienta o reparo. Restaurá-lo mantém os acessos e objetivos existentes. A entrada e o caderno do Abismo mencionam o reencontro com Célia apenas depois da restauração do Núcleo. A migração de progresso continua reconhecendo a apresentação nas partidas antigas.

## Verificação

- 9.281 verificações de enquadramento e grade cobriram proporções, áreas seguras, os quatro cantos, estabilidade e a linha da pesca. [Roteiro de câmera](../../../tests/test_pixel_camera.gd)
- A bancada dos sete exteriores passou 309 verificações em execução sem janela e 321 na RTX 3060 Ti, com 12 capturas. Em pares de quadros separados por 0,27 s, mudaram 9.428 pixels no lago com chuva, 1.993 na fazenda com neve e 11.553 no brejo com vento. Essas contagens incluem todas as animações visíveis. [Roteiro da apresentação](../../../tests/test_e7_world_presentation.gd)
- As rotas do Santuário das Águas e do Santuário das Folhas passaram com entrada, interação, recompensa e retomada. O percurso inicial do Abismo passou por quatro pisos e três biomas, incluindo retorno e reinício explícito. [Roteiros de campanha](../../../tests/test_e3_exteriors.gd)
- A regressão partiu de Nova história, concluiu os 18 capítulos e entrou no Abismo após 63.285 quadros e 61.884 entradas simuladas. [Log da campanha](campanha.txt)
- O ensaio gráfico com deslocamento percorreu fazenda, praça e brejo na chuva, Aurora e Abismo. Nas 55 visitas, 6.600 intervalos medidos ficaram abaixo de 16,67 ms e o maior p95 de uma visita foi 8,363 ms. O resultado é da RTX 3060 Ti no Windows, com viewport de 977 × 540. [Medição em movimento](desempenho-movimento.json) · [Amostra por região](desempenho.json)
- A mixagem passou 49 verificações de campo, chuva, vento, neve, interior, mina, diálogo e mudo. A fatia passou o reteste de som com movimento e ações reais. [Mixagem](../../../tests/test_e5_soundscape.gd) · [Som da fatia](../../../tests/test_e2_slice_audio.gd)

As capturas e regressões foram feitas no projeto-fonte. O parecer artístico de Sammy continua em BL-022.04 e os ensaios nativos seguem nos cartões de plataforma da E7. [Backlog](../../21_backlog_producao.md#e7-revisão-final-e-escopo-condicionado)
