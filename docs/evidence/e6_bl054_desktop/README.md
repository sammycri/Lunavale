# BL-054 · Validação desktop da 0.8.0-beta.1

A bancada abre os binários exportados com entrada do sistema operacional. O Windows usa um desktop privado e o Linux usa X11 isolado. A captura é produzida pelo modo Movie Maker do próprio executável. As medições de velocidade da execução comum são feitas em outra sessão. [Roteiro externo](../../../tests/e6_desktop_smoke.py)

A partida começa pelo título e prólogo em um perfil limpo. A ida à Aurora usa um Save5 descartável em Pedra Clara, com a entrada liberada e posição inicial declarada. A caminhada percorre os trilhos, cria o primeiro piso, usa a picareta, grava e reabre o piso, alcança a escadaria norte e confirma o retorno à superfície. A bancada da ferraria usa um segundo Save5 para observar Bento e abrir seu diálogo. [Preparação das partidas](../../../tests/e6_desktop_fixture.gd)

## Ambientes

- Windows 11 x86_64 em hardware de referência com NVIDIA GeForce RTX 3060 Ti. Entrada por mensagens Win32 dirigidas à janela do jogo. [Adaptador](../../../tests/e6_desktop_window.py)
- Ubuntu 24.04.1 LTS x86_64 no WSL2 com Xvfb, Openbox e Mesa llvmpipe. Entrada pelo X11. O ambiente exercita o binário Linux com renderização gráfica por software. [Adaptador](../../../tests/e6_desktop_x11.py)
- O pacote macOS segue para validação em uma sessão de macOS. A máquina local tem host Windows e um ambiente Ubuntu no WSL2. A disponibilidade verificada neste host permite inspecionar o `.app` universal e seu PCK.

## Percursos completos no RC2

| Verificação | Windows 11 | Linux Ubuntu 24.04.1 no WSL2 |
| --- | --- | --- |
| Título, prólogo e Save5 novo na fazenda | Passou | Passou |
| Entrada e uso da picareta no primeiro piso da Aurora | Passou | Passou |
| Salvamento manual, fechamento do processo e continuação no mesmo piso | Passou | Passou |
| Confirmação da escadaria norte e salvamento em Pedra Clara | Passou | Passou |
| Bento na bigorna e retrato aberto por interação | Passou | Passou |
| Resolução 640 × 360 selecionada, tela cheia e retorno à janela | Passou | Passou com mensagens de desconexão do menu |
| Janelas nativas 1024 × 768 e 1280 × 800, com redimensionamento pelo sistema | Passou | Passou |

As posições gravadas na Aurora e no retorno foram iguais nos dois pacotes. O save apontou para o piso 1 em `(272, 304)` e voltou a Pedra Clara em `(1184, 312)`. A captura 16:10 é acompanhada pela geometria medida da janela. Movie Maker gravou em 960 × 540. [Windows e SHA-256](windows/resultado.json), [Linux e SHA-256](linux/resultado.json), [Confirmação da escadaria](windows/12-confirmacao-da-escadaria.png), [Diálogo com Bento](linux/16-retrato-bento.png).

- Windows. A sessão comum chegou ao piso da Aurora a 960 × 540, com limite de 120 FPS. Em 11 amostras, o log mostrou 75 FPS no início, 101 e 115 nas transições e oito amostras de 120. Nenhum erro ou aviso foi registrado nesses percursos. [Log em tempo real](windows/tempo-real.txt), [Picareta no piso](windows/08-picareta.png).
- Linux. A sessão comum chegou ao piso da Aurora a 960 × 540. As amostras de 37 a 91 FPS descrevem o renderizador de software no WSL2. O Xvfb reportou VSync indisponível. A saída padrão de áudio passou para Dummy, pois o Ubuntu da bancada estava sem dispositivo ALSA e sem a biblioteca PulseAudio. A saída do processo da Aurora listou instâncias `AudioStreamPlaybackWAV`. A escolha de resolução repetiu duas mensagens de desconexão de sinais do menu na sessão comum e no Movie Maker. O controle fechou, a resolução persistiu e a tela cheia alternou corretamente. [Log em tempo real](linux/tempo-real.txt).
- Os arquivos WAV exportados pelo Movie Maker contêm áudio estéreo de 48 kHz na fazenda e na mina nos dois alvos, com picos PCM registrados nos JSONs. A gravação usa avanço fixo do jogo. O percurso em tempo real é a referência de velocidade, e a saída física de som exige uma sessão com driver de áudio ativo.
- macOS. O ZIP RC2 contém o `.app` universal arm64 e x86_64 com identificador `com.lunavale.game`. A versão numérica é 0.8.0.1 no bundle e o PCK começa com `GDPC`. A execução aguarda uma máquina macOS à qual a equipe tenha acesso. [Estrutura e SHA-256](macos-estrutura.json).

## Reteste no RC4 com a correção de áudio

Os binários RC4 de Windows e Linux passaram na fazenda, na entrada da Aurora, no salvamento do piso 1, na reabertura e no retorno a Pedra Clara. As sessões gravadas produziram áudio estéreo de 48 kHz na fazenda e na mina. No Linux, a caminhada de volta avançou por quadros do motor para preservar o tempo de simulação com a captura mais lenta. [Resultado Windows e SHA-256](windows/resultado-rc4.json), [Resultado Linux e SHA-256](linux/resultado-rc4.json).

Em sessões comuns, os dois pacotes entraram na Aurora e ficaram 22 segundos no piso 1 com áudio ativo. Esse tempo excede o ciclo de 20 segundos da música na mina. O Windows usou WASAPI estéreo a 48 kHz. O Ubuntu usou PulseAudio estéreo pelo RDPSink do WSLg, com bibliotecas carregadas de um diretório temporário. Os dois processos encerraram sem erro ou instâncias restantes nessa configuração. No Xvfb, permaneceu o aviso de VSync indisponível. O modo Movie Maker no Linux ainda reportou entre seis e oito instâncias no encerramento das sessões gravadas. [WASAPI](windows/rc4-audio-tempo-real.txt), [PulseAudio](linux/rc4-audio-tempo-real.txt), [Aurora após 22 segundos](linux/03-apos-22s-na-mina.png).

No Weston/XWayland do WSLg, o seletor do RC4 fechou e guardou 1024 × 576, medida confirmada na janela. Os dois avisos de desconexão do Xvfb também ocorreram ali. Uma exportação mínima do Godot 4.7.2 com `OptionButton` reproduziu as mensagens sem invocar a configuração do jogo. O redimensionamento funcionou com a ligação síncrona e com `CONNECT_DEFERRED`, e as mensagens apareceram em ambos os casos. [Registro do seletor](linux/rc4-seletor-x11.txt).

A auditoria estrutural do ZIP macOS RC4 está na matriz de distribuição. O fluxo jogável nesse alvo continua pendente de uma sessão no macOS. [Pacotes da distribuição](../e6_distribuicao/pacotes.json).

## Reprodução

Na pasta principal de Lunavale, faça o Godot preparar perfis descartáveis. Use o caminho do executável de console em `$godot`.

```powershell
$fixture = Join-Path ([IO.Path]::GetTempPath()) ("lunavale-e6-fixture-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $fixture | Out-Null
$env:APPDATA = $fixture
$env:LUNAVALE_E6_DESKTOP_PROFILE = $fixture
& $godot --headless --path . --script res://tests/e6_desktop_fixture.gd
$evidence = Join-Path ([IO.Path]::GetTempPath()) ("lunavale-e6-desktop-" + [guid]::NewGuid().ToString("N"))
python tests/e6_desktop_smoke.py builds/e6/rc4/windows/Lunavale.exe $fixture $evidence
```

No Linux, execute o mesmo roteiro Python com o caminho para `Lunavale.x86_64`, os três arquivos da preparação e um diretório de evidência novo. Reserve um display Xvfb com 1440 × 960, Openbox e `xdotool`. O seletor de tamanho foi calibrado para a janela de 960 × 540 do ensaio. O pacote é copiado antes de iniciar e identificado por SHA-256. O JSON registra as resoluções, as amostras de áudio, o save final e os avisos da execução.
