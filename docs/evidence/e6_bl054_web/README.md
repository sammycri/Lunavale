# BL-054 · Web

A versão de jogo `0.8.0-beta.1` passou na exportação Web RC4, em `builds/e6/rc4/web/index.html`. O ensaio usou Godot 4.7.2, Chrome 158.0.8127.38 em Windows, WebGL 2 e o preset de uma thread. Um servidor HTTP de loopback entregou os arquivos exatamente como exportados. As sessões usaram perfis do navegador criados para o ensaio. [Exportação Web na Godot](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html) · [Chrome Headless](https://developer.chrome.com/docs/automation-and-testing/headless)

O PCK pesa 179.442.116 bytes e tem SHA-256 `8a038491634aae3b080eaf05f4e0366ac69f8cced0c3604433db03b0af818fc9`. O WASM pesa 39.514.754 bytes. O roteiro verifica os hashes antes e depois da sessão. O navegador registrou zero erros de rede e de execução. [Recibo do jogo exportado](rc4-web.json)

## Sessão de jogo

- **Criação e retomada.** A partir de Nova história, o roteiro percorreu o prólogo, andou na fazenda e salvou com o menu. Depois de recarregar a página, acionou Continuar e deslocou o personagem novamente. O IndexedDB confirmou as três gravações Save5 e uma posição diferente a cada percurso. [Fazenda retomada](fazenda-retomada.png)
- **Mina da Aurora.** O roteiro recarregou um checkpoint preparado pelo fluxo nativo até Pedra Clara no capítulo 4, com 11.420 quadros e 11.984 eventos. Na versão Web, caminhou até a entrada da Aurora, entrou no piso 1, recarregou a página e retomou no mesmo piso. Caminhou até a escada ao norte e selecionou Subir para Pedra Clara. O progresso persistiu na superfície, no capítulo 5, com 340 ouros e um único recibo `quest:4` após o pagamento de 40 ouros. [Checkpoint](aurora-checkpoint.json) · [Preparação da rota](aurora-route.json) · [Recibo da preparação](fixture-native.txt) · [Entrada](entrada-aurora.png) · [Piso retomado](aurora-retomada.png) · [Saída](confirmacao-retorno.png) · [Superfície](retorno-a-pedra-clara.png)
- **Arte em execução.** O jogador empunhou a picareta em Pedra Clara e o quadro de ação alterou 901 pixels na região da ferramenta e do personagem, com retorno ao repouso. Entrou a pé no Ateliê de Mara e aproximou-se para iniciar o diálogo. Dois quadros em repouso do jogador registram a ação de lapidação, com 614 pixels alterados no recorte da moradora. O retrato abriu com seu diálogo e menu. [Antes do golpe](picareta-antes.png) · [Golpe](picareta-durante.png) · [Repouso](picareta-depois.png) · [Lapidação A](mara-trabalho-2.png) · [Lapidação B](mara-trabalho-3.png) · [Retrato](retrato-de-mara.png)
- **Canvas e entrada.** O canvas preencheu 640×360, 960×540, 1280×720 e 1280×800, com superfície de 1600×1000 pixels a 125%. Navegação por teclado, clique nos menus e os dois sentidos do seletor Tela cheia passaram. A ativação do seletor no pressionamento do botão no Web permite que a chamada ocorra durante o gesto autorizado. A API do navegador registrou `fullscreenchange` e o elemento correto ao entrar e sair, no Chrome Headless e no Chrome normal em um desktop Windows privado. O roteiro repetiu os cliques após redimensionar para 640×360 e 1280×800 a 125%. O modo de janela em tela cheia do navegador passou no percurso de jogo. [640×360](titulo-640.png) · [1280×800 a 125%](titulo-1280-dpi125.png) · [Tela cheia](menu-tela-cheia.png) · [Modo janelado](menu-modo-janelado.png) · [Janela do navegador](titulo-tela-cheia.png) · [Ponteiro a 640×360](ponteiro-640.png) · [Ponteiro a 125%](ponteiro-1280-dpi125.png) · [Eventos do canvas](rc4-fullscreen.json) · [Chrome em desktop privado](rc4-fullscreen-private.json) · [Permissão no Web](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html#full-screen-and-mouse-capture)
- **Leitura.** As setas ↑↓←→ apareceram no rodapé da confirmação e do diálogo, e ↖ apareceu na placa da Aurora. A fonte autoral de apoio tem 1.712 bytes e dez glifos, de U+2190 a U+2199. O teste da Godot verificou a cobertura das duas fontes de interface e cenário e a preservação das larguras de texto em português. Em 640×360, o texto auxiliar do rodapé fica pequeno, embora os controles principais continuem visíveis e respondam ao clique. [Gerador da fonte](../../../tools/build_lunavale_symbols.py) · [Integração](../../../scripts/e6_web_symbols.gd) · [Teste de glifos](../../../tests/test_e6_web_symbols.gd)
- **Áudio.** O WebAudio entrou em estado `running` após a entrada de jogo. O contexto em tempo real de 48 kHz avançou entre leituras na fazenda, na Aurora e no Ateliê de Mara. No ateliê, o relógio seguiu avançando após 28 s no mesmo contexto, tempo maior que os 16 s do loop de ambiente. O grafo registrou o destino e o AudioWorklet. A medição foi feita no contexto de áudio do navegador. [Recibo e grafo](rc4-web.json)

## Desempenho

O RC4 iniciou em 16,44 s na primeira abertura e entre 7,24 s e 8,99 s nas recargas em loopback. Cada cena teve 119 intervalos de `requestAnimationFrame` por medição. A mediana foi 16,7 ms nas duas cenas. O p95 foi de 33,4 ms na Aurora a 960×540 e 33,3 ms em Pedra Clara a 1280×720, com um intervalo máximo de 166,7 ms em Pedra Clara. [Medição RC4](rc4-web.json) · [Protocolo DevTools](https://chromedevtools.github.io/devtools-protocol/)

## Pacotes anteriores

O primeiro PCK tinha 324.942.156 bytes e exibiu falhas ao abrir os atlas de Bento. O navegador também registrou chamadas incompatíveis ao resolver teclas físicas. O RC1 corrigiu os dois problemas e o RC2 integrou as setas e os recursos originais de vara e rede. O RC3 ajustou o instante em que o menu pede tela cheia. O RC4 incorporou o reparo do buffer do loop de áudio e repetiu a sessão inteira, a alternância de tela cheia e os testes de ponteiro. [Execução RC3](rc3-web.json) · [Repetição RC3](rc3-web-repeat.json) · [Tela cheia RC3](rc3-fullscreen.json) · [Sessão privada RC3](rc3-fullscreen-private.json)

## Reprodução

Da raiz do projeto, com Node.js 22 ou posterior e a exportação RC4 disponível, execute:

```powershell
node tools/e6-web-check.mjs --root builds/e6/rc4/web --scenario tests/e6_web_scenario.json --fixture docs/evidence/e6_bl054_web/aurora-checkpoint.json
node tools/e6-web-check.mjs --root builds/e6/rc4/web --scenario tests/e6_web_fullscreen.json
```

A automação aponta a pasta temporária do relatório e das capturas. O Chrome local é usado por padrão. A opção `--chrome` recebe o executável de outro Chromium. [Automação](../../../tools/e6-web-check.mjs) · [Roteiro de jogo](../../../tests/e6_web_scenario.json) · [Roteiro de tela cheia](../../../tests/e6_web_fullscreen.json)
