# BL-028 | Campanha E3 a partir do título

O teste de integração abre **Nova história** com progresso temporário vazio. Envia teclado e mouse pela entrada normal do jogo. O navegador do teste lê posições, colisões e estados para planejar os percursos. A jornada registrada preserva inimigos, recursos, combate, tempo e recompensas da partida.

## Primeiro trecho confirmado

1. O jogador lê o computador, conversa com Célia, obtém as ferramentas e colhe três nabos. A conversa de entrega abre o próximo capítulo e registra a recompensa.
2. Iara, Bento, Lia e Rony entregam equipamento ou pistas em conversa. O jogador entra na Aurora, minera, luta, retorna à superfície e usa **Continuar** no mesmo save.
3. As escadas dos três pisos levam ao Guardião das Vigas. A espada inicial derrota o guardião, o jogador recolhe o saque e volta à superfície.
4. O jogador coleta madeira, pesca no Lago Sereno e acolhe Lume na Casa das Marés. O vínculo entra no inventário.
5. O elevador já conquistado e as quatro escadas seguintes levam à Câmara Azul. O Vigia é derrotado, o berço é examinado e a alavanca envia Clóvis à oficina.

O trecho passou em **27.549 quadros e 28.089 eventos de entrada**. [Registro da execução](abertura_01_08_headless.txt)

A execução automatizada comprova a progressão e os controles percorridos. A descoberta humana continua nos cartões da E7.

## Retomada até o pós-jogo

Uma cópia do save gerado pela partida nova foi carregada em outra pasta temporária, já perto da ferraria no capítulo 9. O teste fabricou as duas engrenagens com Bento, reparou Clóvis, concluiu as Folhas, as Águas e os Ecos, aceitou o pacto com Amélia e serviu as três porções. O jogador venceu o último guardião, reativou a Raiz-Mãe, confirmou o reencontro, releu a carta após recarregar e entrou no Abismo. Foram conferidos os 18 recibos de capítulo. O teste percorreu **26.917 quadros e 24.963 eventos de entrada** a partir da recarga. [Registro da retomada](retomada_09_18_headless.txt)

## Fechamento funcional

A execução final começou em **Nova história** e percorreu os 18 capítulos até o primeiro piso do Abismo no mesmo progresso. Passaram **63.239 quadros e 61.716 eventos de entrada**. A inspeção do save confirmou os 18 recibos, os três selos, Clóvis restaurado e Lume adotado. Passaram também os retestes independentes dos três guardiões e do trecho entre o mutirão e o pós-jogo. [Percurso completo](campanha_completa_headless.txt) · [Retestes](regressoes_headless.txt)

Para repetir em Godot no desktop, abra um terminal na pasta do projeto, use um APPDATA temporário vazio e aponte LUNAVALE_E3_TEST_APPDATA para essa mesma pasta. Execute Godot com os argumentos abaixo.

```text
--headless --path . --script res://tests/test_e3_exteriors.gd -- --e3-preview --campaign-sequence
```
