# BL-050 · Controles e acessibilidade

**Opções → Controles** permite alterar teclas físicas, as duas teclas de cada direção, os sete atalhos e os botões digitais do controle. A confirmação mostra o novo comando antes de gravar. Conflitos indicam a ação que já ocupa a entrada. A restauração recupera os padrões de teclado e controle. As preferências ficam em arquivo próprio, com publicação por arquivo temporário e preservação dos comandos ativos se a gravação falhar.

As setas e Enter no teclado e o direcional, A e B no controle continuam disponíveis para navegar nos menus. O analógico esquerdo move o personagem e os botões virtuais conservam seus nomes. O prólogo, o guia, as legendas da barra e as indicações contextuais consultam a configuração atual. Selecionar um atalho vazio permanece silencioso.

**Opções → Acessibilidade** amplia o texto narrativo do prólogo, dos diálogos e do diário. A redução de efeitos decorativos remove rastros da esquiva, chuva animada e partículas ambientais da mina, mantendo o dano visível com um tom estável. A pescaria mostra um comando textual destacado com seta. A opção de ampliar a janela acrescenta 0,75 s à reação após a fisgada e inicia desativada.

## Verificação

- [Ensaio integrado](../../../tests/test_e5_controls.gd) com a campanha expandida e progresso isolado. Rejeitou conflitos de teclado e controle, cancelou alterações em revisão, recuperou o foco, simulou falha de gravação e confirmou a persistência e a restauração. Os atalhos foram acionados por tecla remapeada, controle e toque. A mochila reuniu o fluxo de seleção pelo direcional, por toque e por arrasto com mouse.
- [Suíte de interface E2](../../../tests/test_e2_vale_interface.gd) aprovada. Inclui o prólogo, o guia, a área segura do toque, o mapa, o diário e a navegação por controle. O teste seleciona a aba de toque explicitamente e considera o recorte da região rolável.
- [Suíte da pesca](../../../tests/test_fishing.gd) aprovada com 11.051 verificações da linha do tempo e dos comandos padrão. O ensaio integrado confirma a pesca assistida sem som, após o limite padrão, por teclado, controle e toque.
- A checagem headless em 640 × 360 lógicos, com margens de toque, verificou a visibilidade do foco no último atalho após cancelar uma alteração, da última escolha de um diálogo ampliado e das opções de acessibilidade. Nesse tamanho, as escolhas longas rolam e o aviso da pesca se posiciona abaixo dos painéis que ocupa em largura.
- Uma verificação de preferências preservou o preset 800 × 450 de um arquivo legado após remapear, recusou dimensões de retrato e recuperou o modo automático. A verificação foi executada em headless sobre o arquivo de configuração.
- O desktop privado do Windows acionou a interface gráfica da campanha a 960 × 540 com progresso temporário. Persistência e entrada foram exercitadas também em headless. Os eventos de controle e toque foram simulados. As sessões com jogadores com necessidades diferentes foram registradas em BL-048.01 e a validação de hardware móvel segue na E6.

[Conflito no remapeamento](controles.png) · [Acessibilidade](acessibilidade.png) · [Diálogo ampliado](dialogo_ampliado.png) · [Aviso da pesca](aviso_da_pesca.png)

A captura de Controles registra a revisão gráfica anterior ao ajuste que reuniu os botões de rodapé para liberar espaço de lista em viewports compactos.

## Execução com dados temporários

```powershell
$godot = 'C:\caminho\para\Godot_v4.7.2-stable_win64_console.exe'
$env:APPDATA = Join-Path $env:TEMP ('lunavale-e5-controls-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path $env:APPDATA > $null
$env:LUNAVALE_E5_CONTROLS_APPDATA = $env:APPDATA
& $godot --headless --path . --script res://tests/test_e5_controls.gd -- --e3-preview
```
