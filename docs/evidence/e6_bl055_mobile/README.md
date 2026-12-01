# BL-055 · Validação móvel da 0.8.0-beta.1

## Ambiente

O host Windows tem OpenJDK 17, Android SDK Platform 36, Build-Tools 36.1.0, ADB 37.0.1 e templates Android da Godot 4.7.2. O template de depuração contém as bibliotecas `arm64-v8a` e `x86_64`. O ADB inicial não enumerou aparelhos conectados. [Exportação Android na Godot](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html)

O arquivo oficial de templates também contém `ios.zip`. A exportação iOS exige macOS com Xcode e configuração de assinatura para instalar em iPhone. O host desta rodada é Windows com Ubuntu WSL2 e a enumeração USB não encontrou iPhone. A validação em aparelho Android ou iOS continua sem execução neste ambiente. [Exportação iOS na Godot](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html)

## Regressões no host

As execuções abaixo usaram dados temporários isolados e a Godot 4.7.2. Os eventos e as notificações foram injetados pelo teste no host Windows.

| Ensaio | Resultado |
| --- | --- |
| Rota E2 por toque sintético | Passou da Nova história sem ferramentas à volta da Aurora, com três nabos, entrega da missão, recompensa única e retorno ao título. |
| Ciclo de vida | Passou 18 verificações de liberação de controles, suspensão, retomada, preservação de HP e energia da mineração e recuperação de falha de escrita. |
| Controles BL-050 | Passou remapeamento, conflitos, foco, mochila, leitura ampliada e pesca pelos três fluxos de entrada. |

[Rota por toque](../../../tests/test_e2_touch_story.gd) · [Ciclo de vida](../../../tests/test_app_lifecycle.gd) · [Regressão de controles](../../../tests/test_e5_controls.gd)

## Android emulado

O pacote de depuração `com.lunavale.game` usa o código de versão 801, alvo 36 e os ABIs `arm64-v8a` e `x86_64`. A instalação e as interações foram feitas no Android Emulator 37.3.10, imagem AOSP API 35 x86_64, com KVM e resolução horizontal 2400×1080. O backend `swangle` (ANGLE, OpenGL ES 3.1) exibiu o menu. O backend `swiftshader_indirect` exibiu uma tela preta com erro de limite de uniformes. A mesma combinação de engine e backend tem uma ocorrência registrada no rastreador da Godot. [Godot #109550](https://github.com/godotengine/godot/issues/109550)

No RC2, a primeira volta de um loop de áudio causou `SIGSEGV / SEGV_ACCERR` na thread `AudioTrack`, dentro de `libgodot_android.so`, com PC relativo `0x3205ebb`. Um projeto mínimo com um único `AudioStreamWAV` PCM mono de 16 bits, 22.050 Hz e loop de 16 segundos repetiu o mesmo erro ~16 segundos após o toque, usando o mesmo backend e template. A análise do ponto de falha encontrou a leitura de uma amostra de 16 bits. No código-fonte da Godot 4.7.2, o mixer pode decodificar `loop_end` antes de voltar ao início, e o setter do stream guarda apenas o PCM recebido. [Código da Godot 4.7.2](https://github.com/godotengine/godot/blob/ed1daf0bf/scene/resources/audio_stream_wav.cpp) · [Godot #119778](https://github.com/godotengine/godot/issues/119778)

A correção acrescenta uma cópia da primeira amostra ao fim do PCM dos loops, preservando o ponto de retorno, o buffer de origem e os efeitos que tocam uma vez. O teste em host comparou cinco passagens de um loop PCM com quatro valores conhecidos. O RC2 produziu um valor extraído de fora do PCM no primeiro quadro após a volta. Com a amostra adicional, a sequência esperada se repetiu por cinco ciclos. [Teste de regressão](../../../tests/test_soundscape_loop.gd) · [Correção](../../../scripts/soundscape.gd)


### RC4 em execução

`builds/e6/rc4/android/Lunavale.apk` · 209.501.891 bytes · SHA-256 `396BEFAAC1C4F36A04E8ABFCDDFB0FDDD413DC2A44A9F215E56E74D905B6AF8D` · assinatura de depuração APK v2 e v3 verificadas.

| Ensaio | Resultado no Android emulado |
| --- | --- |
| Abertura da campanha | Com o progresso de QA preservado em outro diretório no emulador, Nova história abriu o prólogo e selecionou Toque. Abrir a porta levou à fazenda. Depois de caminhar, Pausa → Salvar gravou a posição `(846,35;509,62)` no save v5 do dia 1 e capítulo 0. [Prólogo](android-prologo.png) · [Fazenda](android-fazenda.png) |
| Toque, suspensão e retomada | O joystick moveu a personagem. Ao pressionar Home, a posição no save v5 mudou de `(800,510)` para `(806,6;509,9)`. O relançamento quente recuperou o mesmo processo com Pausa. A abertura depois de encerrar o processo recuperou a posição pelo botão Continuar. [Retomada](android-retomada.png) |
| Recorte duplo e mochila | O Android informou 88 px de margem por lado em paisagem. O HUD, o joystick e os botões se deslocaram conforme o recorte. Mochila abriu por toque e exibiu os itens e seus detalhes. Pausa → Mapa exibiu a fazenda e as conexões do vale. [Recorte](android-recorte.png) · [Mochila](android-mochila.png) · [Mapa](android-mapa.png) |
| Mina da Aurora | Em um save de QA no capítulo 5, o joystick cruzou o portão e carregou o piso 1. A escada na parede norte abriu a confirmação por aproximação. O toque em Subir gravou o retorno a Pedra Clara na posição `(1184,312)` e a marca de retorno `e2_aurora_returned=true`. [Entrada](android-entrada-aurora.png) · [Piso 1](android-aurora.png) · [Confirmação](android-escada-norte.png) · [Retorno](android-saida-aurora.png) |
| Picareta | Num checkpoint junto de uma rocha de cobre com 2 HP, o slot 4 selecionou a picareta. Usar no vazio reproduziu o golpe. Dois toques mirando a rocha registraram a remoção de `ore:3:1:false:0`, uma recompensa adicional em solo e consumo de energia, persistidos após Home. [Golpe](android-picareta.png) |
| NPC e retrato | Num checkpoint junto de Célia na praça, o botão Interagir exibiu o retrato, a fala de aniversário e as opções de conversa. [Diálogo](android-celia.png) |
| Estabilidade e desempenho | O processo ficou ativo por vários ciclos de 16 segundos, incluindo a mudança de atmosfera da mina e a retomada. Nenhum erro GDScript ou novo crash apareceu nos processos observados do RC4. O Android informou uma faixa de áudio ativa. Após voltar da Aurora, o PSS foi 409.015 KiB, o RSS 529.488 KiB e o swap 0. Na praça, o PSS foi 375.253 KiB e a camada do jogo apresentou 20 quadros em uma janela de 3,93 s entre o primeiro e o último quadro (4,84 FPS). |

Capturas feitas no AVD em 2400×1080 e reduzidas a 1200×540 para leitura. A abertura de campanha e os checkpoints de região usaram o APK exportado com assinatura de depuração e os controles Android. O dado de desempenho reflete o backend gráfico por software no AVD. O driver de áudio do host WSL não inicializou PulseAudio, de modo que o resultado de áudio cobre a faixa ativa no Android e a continuidade dos loops. A validação auditiva, o desempenho em GPU e o toque em aparelhos físicos seguem pendentes.

Para repetir a abertura e a retomada no AVD API 35, instale o pacote com `adb install -r`, abra pelo launcher e use Nova história. Mova o joystick, use Home e retorne pelo launcher. Encerre o processo e valide Continuar. O recorte é habilitado na imagem AOSP com `adb shell cmd overlay enable com.android.internal.display.cutout.emulation.double`. A medição de composição veio de `dumpsys SurfaceFlinger --latency` da camada `SurfaceView` do jogo. A memória veio de `dumpsys meminfo com.lunavale.game`.

