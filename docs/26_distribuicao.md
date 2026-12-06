# Guia de distribuição da beta de Lunavale

O pacote local `0.8.0-beta.1` abre a campanha solo completa pelo título e registra o progresso no perfil da campanha. A RC4 é a entrega técnica da E6. O aceite em Mac, Android físico e iPhone está previsto na E7. [Backlog](21_backlog_producao.md#e7-revisão-final-e-escopo-condicionado)

A entrega técnica da E6 está em `builds/e6/rc4/` na pasta principal do projeto. O inventário registra os artefatos da RC4 e os relatórios indicam os ambientes em que foram testados. [Inventário por SHA-256](evidence/e6_distribuicao/pacotes.json) · [Relatório da E6](evidence/e6_distribuicao/README.md)

## Abrir e usar

| Alvo | Arquivo local na RC4 | Como abrir e cobertura |
| --- | --- | --- |
| Windows x86-64 | `windows/Lunavale.exe` | Abra o executável. Em **Opções**, ajuste o tamanho da janela e a tela cheia. Testado no Windows 11. |
| Linux x86-64 | `linux/Lunavale.x86_64` | Execute em uma sessão gráfica com OpenGL Compatibility. Se a extração removeu a permissão de execução, use `chmod +x Lunavale.x86_64`. Testado em Ubuntu no WSL2. |
| macOS Universal 2 | `macos/Lunavale.zip` | Extraia o aplicativo `.app` em um Mac. Arquitetura e dados auditados. Assinatura e sessão nativa previstas na E7. [Documentação da Godot](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_macos.html) |
| Web | `web/index.html` e os arquivos da pasta | Sirva a pasta por HTTP e use a mesma origem em cada sessão para retomar o save. Abra o índice e clique no jogo para iniciar o áudio. Testado no Chrome com WebGL 2. [Documentação da Godot](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html) |
| Android | `android/Lunavale.apk` de depuração | Instale em um ambiente de QA e use o toque com o jogo na horizontal. Testado em Android API 35 emulado. Sessão em aparelho físico prevista na E7. [Documentação da Godot](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html) |
| iOS | `ios/Lunavale-data.pck` de auditoria | Dados auditados. Para instalar na E7, configure o App Store Team ID no preset iOS, gere o projeto, compile no Mac com Xcode e instale no iPhone da equipe. [Documentação da Godot](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_ios.html) |

A cena `res://scenes/release.tscn` é a entrada da distribuição e do projeto aberto no editor. Use **F5**, `godot --path .` na raiz ou `./tools/play.ps1` pelo PowerShell. Na mesma instalação, os três acessam `user://campaign/state.json` e `user://campaign/preferences.cfg`. **F6** no editor executa a cena da aba atual. Consulte a [prova de seleção da cena e isolamento do progresso](evidence/e9_interface/inicio/README.md). A prévia anterior mantém seu próprio progresso com `-E3Preview`. O parâmetro `-LegacyE1` abre o progresso histórico da primeira base. Para observações independentes, use `-E7Playtest` com um perfil. Os pacotes da RC4 correspondem ao registro da E6. A geração local usa Godot 4.7.2 e os templates da mesma versão. [Perfis da E7](evidence/e7_rodada_final/README.md) · [Projeto](../project.godot) · [Configuração de exportação](../export_presets.cfg)

O seletor de resolução funcionou no Linux da bancada, com mensagens internas da Godot ao fechar o menu. No Chrome, o rodapé ficou pequeno em 640 × 360. As medições de desempenho e a atividade de áudio do Android emulado correspondem ao emulador por software. [Desktop](evidence/e6_bl054_desktop/README.md) · [Web](evidence/e6_bl054_web/README.md) · [Móvel](evidence/e6_bl055_mobile/README.md)

## Controles

Use WASD ou as setas para andar, Shift para correr, Ctrl para esquivar, E para interagir e Espaço ou clique esquerdo para usar a ferramenta. I abre a mochila, J abre o diário, M abre o mapa e Esc pausa. As teclas 1 a 7 selecionam posições da barra configurável. **Opções → Controles** mostra o esquema completo e permite remapear comandos. No toque, a mochila, o diário, o uso de ferramentas e a pausa ficam disponíveis na interface. [Comandos do jogo](../scripts/control_bindings.gd)

## Progresso e recuperação

O pacote guarda `campaign/state.json` e `campaign/preferences.cfg` na pasta de dados do jogo indicada por `user://`. **Salvar e voltar ao título** grava o estado que **Continuar** reabre. Preserve uma cópia do progresso antes de testar a recuperação. O sistema guarda o save anterior em `state.json.bak` e tenta recuperá-lo quando o principal falha na validação. [Ensaios de recuperação e compatibilidade](evidence/e5_bl052_resilience/README.md)

O arquivo principal usa JSON com `version: 5`. Ele reúne posição, região, inventário, progresso de missões e estado do mundo, incluindo dungeons e recibos de recompensa. O carregador valida as versões 1 a 5 e migra o estado compatível para o formato atual. [Implementação Save5](../scripts/game_state.gd)

Para testar um progresso da prévia E5 no pacote desktop, use uma cópia do `state.json` em uma pasta de dados isolada. Verifique se `campaign/state.json` está livre antes de copiar. O original continua no perfil da prévia. No navegador, a versão mantém os dados no armazenamento do site, que depende da origem HTTP usada para abrir o jogo. [Perfis da prévia](evidence/e5_bl048_sessions/README.md)

## Autoria e licenças

Lunavale parte da história e da direção de arte do projeto. Os registros de produção documentam os sprites, texturas, retratos, ferramentas de criação e fontes de cada lote. O jogo usa a Godot Engine, sob licença MIT, e os componentes de terceiros indicados pela versão da engine. Os avisos foram extraídos da Godot 4.7.2 usada na exportação. As setas suplementares da Web foram desenhadas para Lunavale. [História](../luna_vale_historia.md) · [Direção de arte](05_direcao_de_arte.md) · [Autoria dos moradores](08_elenco_visual.md) · [Avisos da engine](evidence/e6_distribuicao/GODOT_COPYRIGHT.txt) · [Licença da Godot](https://godotengine.org/license)

## Registrar um defeito

Informe a versão do pacote, plataforma, navegador ou aparelho, resolução, tipo de controle e os passos desde o título até o problema. Para falhas de progresso, guarde uma cópia do save e do backup antes do reteste. Registre o efeito observado, o resultado esperado e se o problema se repete após **Continuar**. Vincule o relatório ao cartão do sistema afetado para que o reteste encontre o mesmo caso. [Backlog](21_backlog_producao.md)

Produção prioriza travamentos e perda de progresso. Plataforma reproduz o problema nos alvos afetados. QA repete o percurso após a correção e registra versão, hash e resultado. Se um pacote for reexportado, atualize o inventário e os recibos da rodada, preservando a evidência anterior.

## Testes nativos da E7

- **Mac · BL-054.01.** Use o ZIP Universal 2 da rodada e registre a arquitetura do Mac, a versão do sistema e a assinatura do aplicativo. Abra o título, crie uma partida, grave e reabra pelo menu. Na Aurora, use uma ferramenta, confira a escada norte e confirme a volta à superfície. Verifique retrato, rotina de morador, áudio, desempenho, mudança de resolução e tela cheia. [Cartão macOS](21_backlog_producao.md#bl-05401-validar-o-pacote-macos-em-um-mac)
- **Android físico e iPhone · BL-055.01 e BL-055.02.** Em cada aparelho de referência, confirme o caminho da campanha até a volta da Aurora usando somente toque. Alterne primeiro plano e segundo plano, reabra depois de encerrar o processo e confira o último estado gravado. Registre resolução, recortes, controles, menus, arte, áudio, taxa de quadros e memória. [Cartão Android](21_backlog_producao.md#bl-05501-validar-em-android-físico) · [Cartão iPhone](21_backlog_producao.md#bl-05502-compilar-e-validar-em-iphone)
