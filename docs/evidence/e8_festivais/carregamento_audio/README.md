# BL-109.08 · O som na abertura da campanha

**Integrado e validado em 5 de dezembro de 2026.** Ao escolher **Nova história** ou **Continuar**, o jogo abre um arquivo de som preparado durante o desenvolvimento. Antes, a campanha calculava as ondas da melodia, dos efeitos e do ambiente no próprio instante em que o jogador esperava a próxima cena. A tela de título continua sem carregar esse arquivo.

## O que mudou para quem joga

Na cena de distribuição, a mediana da chamada que começa a história caiu de **412,124 para 40,827 ms**. Cada tentativa abriu um processo novo com perfil vazio. A faixa observada em cinco tentativas foi de 391,103 a 673,006 ms [antes](campaign-before.json) e de 36,571 a 43,432 ms [depois](campaign-after.json). Medição em Windows, Godot 4.7.2, sem janela e com som silencioso. A chamada inclui preparação do mundo, abertura da apresentação e gravação inicial. O tempo até a apresentação física do primeiro quadro fica fora dessa medição. O custo do som foi isolado em um segundo ensaio.

## Integridade, custo e limites

Os dados de **todos os 36 sons** foram idênticos em cada par de execuções, incluindo os 1.561.904 bytes de amostras, formato, taxa, canais, modo e posições da repetição. A nota adicional no fim dos ciclos também se conserva. Seis pares por ambiente alternaram a ordem de execução. O relógio mede a inicialização do som em um nó novo e para antes da comparação e da escrita de resultados. As medianas incluem leituras com o arquivo já em cache. Há uma coluna para a primeira leitura da versão preparada. A primeira leitura aconteceu depois da inicialização da versão antiga no mesmo processo.

| Ambiente | Mediana com síntese | Mediana com arquivo | Primeira leitura | Resultado |
| --- | ---: | ---: | ---: | --- |
| [Windows, dispositivo Dummy](desktop-release.json) | 446,301 ms | 5,111 ms | 5,354 ms | 36/36 |
| [Chrome, Web sem threads, AudioWorklet](web-release.json) | 431,790 ms | 30,565 ms | 35,200 ms | 36/36 |
| [Android API 35, AVD x86_64](android-release.json) | 438,729 ms | 6,777 ms | 24,909 ms | 36/36 |

O ensaio verifica se a música e um efeito permanecem em reprodução após 96 ms e registra a posição. O Chrome foi executado sem janela, com perfil privado, saída silenciada e reprodução automática habilitada para o teste. O Android usou o aplicativo de teste em um emulador sem janela e sem saída de áudio. Os tempos são do ambiente local. Ficam em aberto o desempenho em celulares físicos, o comportamento em iOS e a escuta em alto-falantes. Na Web a chamada ainda ultrapassa um quadro de 60 Hz. Ela ocorre uma vez, ao entrar na campanha.

Os testes de regressão da versão integrada passaram com 542 verificações do som das festas, 369 dos ambientes e 797 do inventário de distribuição. O inventário inclui o arquivo novo. Volume, silêncio, foco e transições continuam nos componentes que já os controlavam. A preparação das 36 faixas preserva o arranjo e a mixagem existentes. As músicas próprias das festas mantêm o carregamento por proximidade.

## Decisão de armazenamento

A primeira versão guardava uma coleção nativa de recursos WAV comprimidos em 1.405.314 bytes. A versão escolhida guarda as mesmas amostras de 16 bits, mono a 22.050 Hz, em uma sequência comprimida sem perdas com Zstandard. O índice associa o nome a uma região de bytes e aos limites de repetição. O [arquivo final](../../../../assets/audio/vale/sons_do_vale.res) ocupa **1.091.470 bytes**. O [carregador](../../../../scripts/audio/prepared_vale.gd) conserva a síntese como alternativa se uma faixa não estiver disponível. O teste de integridade exige que o arquivo esteja completo para impedir que essa alternativa esconda uma falha de distribuição.

Comparamos dois pacotes do mesmo projeto de teste, com e sem o carregador, o índice e as amostras. A [diferença medida](pacote.json) foi de **1.093.932 bytes** no PCK Web e **1.094.057 bytes** no APK de depuração. A cópia do arquivo de som extraída do APK possui o mesmo SHA-256 do original. O cálculo estima o acréscimo isolado no tamanho transferido. Os pacotes usados nessa comparação contêm somente o ensaio de áudio.

O arquivo comprimido e a sequência expandida são temporários. Em reprodução permanecem as faixas separadas, com a mesma quantidade de amostras e vozes de antes. Durante a abertura coexistem o arquivo de ~1,09 MB, a sequência de ~1,56 MB e as faixas em criação. O pico de memória do processo não foi instrumentado. As operações usam as APIs documentadas de [PackedByteArray](https://docs.godotengine.org/en/stable/classes/class_packedbytearray.html) e [AudioStreamWAV](https://docs.godotengine.org/en/stable/classes/class_audiostreamwav.html).

## Reproduzir

Na raiz do repositório, o teste compara a síntese atual com as amostras em distribuição. Pode ser executado sem salvar uma partida.

```sh
godot --headless --audio-driver Dummy --script res://tests/test_prepared_audio.gd
```

O desenvolvimento da música do vale ainda parte de `scripts/soundscape.gd` e `scripts/vertical_slice_sound.gd`. Após alterar a síntese, gere o arquivo em um projeto temporário. O procedimento abaixo usa um diretório novo e Godot 4.7.2. Se a quantidade ou duração das faixas mudar, revise as expectativas do teste junto da mudança de áudio.

```sh
D=docs/evidence/e8_festivais/carregamento_audio
WORK=$(mktemp -d)
python "$D/montar.py" "$WORK/release"
godot --headless --path "$WORK/release" --editor --import
godot --headless --path "$WORK/release" --audio-driver Dummy --script res://tools/gerar.gd -- "$WORK/novo.res"
```

A geração foi repetida e produziu o SHA-256 `6be1044a1beeb4acba39c8d6591ded1b88c3c1b791be8f53b91d8ea0d6ab5b83`. Para distribuir uma alteração intencional, copie o novo recurso para `assets/audio/vale/sons_do_vale.res` e rode o teste de integridade. A geração usa compressão de nível 19 no projeto temporário. O jogo normal só descomprime.

Para repetir os ensaios de exportação, instale os modelos de exportação 4.7.2 e configure SDK Android e JDK no editor. No projeto temporário, use o executável do Chrome como `$CHROME` e o SDK Linux, contendo AVD API 35, como `$SDK`. O ensaio Android usa aceleração KVM. As portas locais podem ser ajustadas nos dois argumentos opcionais de `android.sh`.

```sh
python "$D/montar.py" "$WORK/baseline" --baseline
for p in baseline release
do
  mkdir "$WORK/$p-web"
  godot --headless --path "$WORK/$p" --editor --import
  godot --headless --path "$WORK/$p" --export-release Web "$WORK/$p-web/index.html"
  godot --headless --path "$WORK/$p" --export-debug Android "$WORK/$p.apk"
done
LUNA_BENCH_OUTPUT="$WORK/desktop.json" godot --headless --audio-driver Dummy --path "$WORK/release"
python "$D/navegador.py" "$CHROME" "$WORK/release-web" "$WORK/web.json"
bash "$D/android.sh" "$SDK" "$WORK/device" "$WORK/release.apk" "$WORK/android.json"
python "$D/pacote.py" "$WORK"
```

A prova de abertura completa usa `tests/perf_audio_open.gd` na raiz do jogo. Aponte `LUNA_SOM_TEMP` e `APPDATA` (Windows) ou `XDG_DATA_HOME` (Linux) para o mesmo diretório temporário vazio antes de iniciar com `--headless --audio-driver Dummy`. O teste recusa gravar se o diretório de usuário não estiver dentro do perfil. Para refazer o controle anterior em uma cópia de trabalho, altere somente a herança de `scripts/festivals/sound.gd` para `res://scripts/vertical_slice_sound.gd` e repita com outros perfis.
