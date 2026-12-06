# A interface de Lunavale nos pacotes da campanha

[Voltar à E9](../README.md) · [Direção permanente](../../../27_direcao_permanente.md) · [Estabilidade do cenário](../estabilidade/README.md)

A prova acompanha o jogador do título até uma compra, uma reorganização da mochila e a retomada do progresso. Inclui a carta do vale, o diário, a conversa de Célia, as opções, os controles e o texto ampliado.

## Resultado da revisão integrada

Em 6 de dezembro de 2026, a revisão da campanha passou nas oito sessões dos quatro pacotes. Foram **781 verificações, 76 capturas internas e 480 aberturas de páginas cronometradas**. A configuração já usava a mesma cena inicial no editor e nos pacotes. A conferência após os testes encontrou os **18.057 arquivos** da cópia de trabalho correspondentes às fontes preparadas, sem ajustes de importação. O [registro de pacotes](integrado/pacotes.json) contém as assinaturas das fontes e dos binários. O [manifesto das evidências](integrado/arquivos.sha256) permite verificar os arquivos deste registro.

| Sistema | Verificações | Vista habitual | Vista compacta | Construção mediana / p95 | Até o desenho, mediana / p95 |
| --- | ---: | --- | --- | ---: | ---: |
| [Windows 11](integrado/windows.json) | 189 | 960 × 540 | 640 × 360 | 12,06 / 18,78 ms | 19,82 / 32,39 ms |
| [Linux no WSL](integrado/linux.json) | 189 | 960 × 540 | 640 × 360 | 7,85 / 17,89 ms | 23,69 / 41,80 ms |
| [Chrome](integrado/web.json) | 191 | 1092 × 540 | 728 × 360 | 14,78 / 21,54 ms | 30,09 / 43,03 ms |
| [Android emulado](integrado/android.json) | 212 | 800 × 480 | 640 × 384 | 17,19 / 50,18 ms | 271,60 / 522,51 ms |

Os [tempos completos](integrado/tempos.json) incluem o primeiro acesso e as repetições em cada página. Windows 11 Pro e Chrome 158 usaram a RTX 3060 Ti. A sessão Linux usou Ubuntu 24.04.1 no WSL com Xvfb e llvmpipe. O emulador Android usou SwiftShader, quatro núcleos, 2 GiB de RAM e superfície de 800 × 480. O desenho por software foi especialmente lento no Android. Há outras sessões de teste concorrentes na máquina. Os números correspondem a esses ambientes e aos momentos de abertura dos menus. A avaliação de fluidez no telefone físico continua pendente.

A primeira abertura do balcão concentrou os maiores picos de construção no Windows (110,95 ms), Linux (71,03 ms) e navegador (119,85 ms). No Android, a maior amostra foi de 602,03 ms na 18ª abertura do diário. Vale acompanhar a abertura inicial do comércio em uma máquina dedicada e a apresentação dos quadros em celular real. Depois de vinte aberturas por página e do último fechamento, a contagem de nós voltou ao valor inicial em cada alvo. A contagem de recursos retidos cresceu em quatro, e a memória de texturas cresceu cerca de 9,5 MiB. Na medição de depuração Android, a quantidade de nós fora da árvore permaneceu em 34 antes e depois da série.

A [comparação pareada no Windows](integrado/comparacao.json) mediu mais 480 aberturas, com 40 amostras de cada página por versão. Na construção da página, a mochila e a carta ficaram mais rápidas na mediana. O balcão e o diário ficaram mais caros. A mediana conjunta passou de 5,25 ms para 6,23 ms. O percentil 95 conjunto passou de 11,69 ms para 11,14 ms.

| Página | Mediana anterior | Mediana atual | p95 anterior | p95 atual |
| --- | ---: | ---: | ---: | ---: |
| Pausa | 3,42 ms | 3,30 ms | 4,84 ms | 6,42 ms |
| Mochila | 11,47 ms | 10,22 ms | 12,56 ms | 12,51 ms |
| Diário | 4,10 ms | 5,72 ms | 4,44 ms | 6,77 ms |
| Carta | 6,88 ms | 6,07 ms | 7,94 ms | 6,75 ms |
| Opções | 5,89 ms | 6,05 ms | 7,33 ms | 8,52 ms |
| Balcão | 3,38 ms | 7,31 ms | 3,73 ms | 8,04 ms |
| Seis páginas | 5,25 ms | 6,23 ms | 11,69 ms | 11,14 ms |

O [catálogo](integrado/recursos.json) reúne **3.129 recursos**. As 42 entradas da arte e tipografia da interface incluem 17 folhas de gravuras escolhidas em execução, as fontes Fraunces e Atkinson Hyperlegible Next e suas duas licenças OFL. A parcela da interface ocupa 11,14 MiB dentro do APK. A prova confirmou que os arquivos instalados nas duas variantes Android são idênticos para essa parcela. Cada alvo conseguiu carregar as texturas e os glifos acentuados. Os dois textos OFL preservaram os bytes originais. O teste sintético de dependências também passou três vezes seguidas depois de separar o perfil temporário da pasta de importação. Houve um encerramento isolado do editor na primeira preparação desse teste sintético.

### O que a instalação independente revelou

No APK sem roteiro interno, a prova percorreu **26 estados visíveis**, com 18 toques e seis pressões do botão Voltar do sistema. Voltou à fazenda depois de fechar o processo e abrir o aplicativo novamente. Duas pressões adicionais do mesmo botão, enviadas pelo Android no aplicativo acompanhado, cancelaram a remarcação de tecla e a compra pendente. O saldo e a quantidade de itens permaneceram intactos. Os 41 casos de geometria e navegação também passaram na cópia que originou os pacotes.

- [Mochila na tela de 800 × 480 antes e depois](integrado/android-leitura.webp). As duas imagens vêm da tela do emulador, sem reamostragem. A versão anterior está acima. Compare os números dos atalhos, o texto do efeito e o nome do item.
- [Carta regional](integrado/android-carta.webp) e [arredores da fazenda](integrado/android-arredores.webp) exibidos após os toques no APK sem roteiro interno. No primeiro ensaio, Voltar nessa carta abriu o lançador do Android. Na revisão integrada, o mesmo comando retorna à pausa. O [registro nativo](integrado/nativo.json) identifica as instalações, os comandos, o progresso salvo e os quadros observados.
- [Painel da fazenda no Android](integrado/android-campo.webp) e [confirmação da compra no navegador](integrado/web-compra.webp). A oferta de Bento passou a pedir confirmação. O recibo reflete uma única compra.
- [Quatro telas compactas](integrado/compactas.webp). Da esquerda para a direita, a primeira linha mostra a pausa no Windows e a carta no Linux. A segunda mostra o diário no navegador e a mochila no Android. As imagens preservam os tamanhos originais e as margens simuladas.

Os três pacotes de desktop e navegador usam o modelo de distribuição. O Android usa o modelo de depuração para permitir a leitura dos arquivos do aplicativo de teste. A segunda instalação Android mantém a cena de distribuição original. Os dois aplicativos têm identificadores exclusivos. A prova preservou os controles, as janelas e o progresso pessoal. Mac, iOS e aparelhos Android físicos ficam fora do alcance deste registro.

## O que a prova exige

| Passo | O que precisa acontecer |
| --- | --- |
| Abastecer o pacote | A cena original e a cena com o roteiro de teste declaram o mesmo catálogo. Todas as artes da interface e as duas fontes estão presentes. Os arquivos de licença acompanham as fontes. |
| Começar | Uma partida inédita abre pelo título. O jogador pula o filme com confirmação, lê os controles e entra na fazenda. |
| Consultar | A pausa abre pelo teclado. O direcional leva à carta. Voltar devolve o foco ao botão de origem. Mochila e diário abrem pelo toque e pelo cursor. |
| Ajustar | O jogador consulta os controles de toque e ativa a letra ampliada. O relógio da partida permanece estável durante os menus. |
| Negociar | No balcão de Bento, cancelar mantém o saldo e a quantidade de cobre. Confirmar gasta 24 ouros, entrega uma unidade e mostra o recibo. |
| Guardar | Dois toques movem o cobre para o quarto atalho. Voltar ao título salva. A reabertura restaura item, atalho, saldo, dia, horário, área e tamanho da letra. |
| Compor em pouco espaço | A pausa, a mochila, o diário e a carta cabem na área segura com texto ampliado. A tela mantém a proporção do aparelho. |
| Abrir repetidamente | Seis páginas abrem vinte vezes cada uma. O roteiro mede a criação da página e o tempo até desenhar o primeiro quadro. Nos modelos de depuração, verifica também a quantidade de nós fora da árvore. |

## Como a jornada funciona

O ponto de entrada é a cena de distribuição `res://scenes/release.tscn`. A preparação cria uma cópia de trabalho e um perfil com identidade exclusiva. Na validação final, os scripts da campanha são idênticos aos do projeto. A cena recebe um nó filho que acompanha a sessão. Ele envia eventos de pressionar e soltar pela entrada da Godot, espera a apresentação dos quadros e grava capturas do próprio jogo. A aproximação de Célia e do balcão usa posicionamento direto para reproduzir o estado da conversa e da compra. A navegação dos menus, a compra e a reorganização da mochila passam pelos controles da interface.

Os relatórios distinguem duas sessões. No início da segunda, o título precisa oferecer **Continuar**. No Windows e no Linux, o primeiro processo termina e um novo processo usa o mesmo perfil descartável. No Android, o sistema encerra e reinicia o aplicativo da prova. No navegador, a própria página recarrega na mesma origem local, preservando o armazenamento de progresso.

Apenas na série de tempos, a atualização do mundo fica suspensa para manter a cena estável. O tempo de construção termina quando a função abre a página. O tempo até desenhar termina após a Godot apresentar o primeiro quadro. Essa segunda medida inclui a renderização do mundo e a espera pelo próximo quadro. As séries comparam o custo de abrir as páginas. Para avaliar caminhadas, viagens e pausas na partida, consulte a [investigação de estabilidade](../estabilidade/README.md).

A medição pareada no Windows usa a campanha local de depuração e a mesma fazenda inicial. Cada versão passa por dois processos, na ordem anterior, atual, atual e anterior. A única alteração entre eles é o retorno de `uses_crafted_interface()` na cópia de trabalho. O roteiro restaura o arquivo original depois da comparação. O custo do modelo de depuração e a concorrência de outras sessões limitam a interpretação dos tempos absolutos.

## Teste adicional do toque no Android

O pacote chamado `natural` mantém a cena original e exclui os scripts de prova. O emulador instala esse aplicativo com identidade própria. O roteiro externo usa as posições dos controles medidas na primeira instalação. A cada passo, confere a imagem produzida pelo sistema antes de tocar. A sequência segue a entrada da fazenda, quatro páginas acessadas pela pausa, o retorno ao título, a gravação e a retomada em um novo processo. Na primeira passagem, Voltar com a carta aberta encerrou o jogo e mostrou a tela inicial do Android. No piloto de correção, o mesmo botão precisa abrir ou dispensar a confirmação de pular o filme, retornar da carta para a pausa e alternar entre pausa e campo. O aplicativo acompanhado também pede ao Android uma pressão do botão enquanto a remarcação de tecla e a confirmação de compra estão abertas. Confere que descartar cada operação preserva as teclas, o saldo e o estoque.

Esta prova usa o emulador AOSP com Android 15. Ela cobre a entrega dos toques pelo sistema e o desenho final na tela virtual. Os testes em aparelhos físicos, as diferenças de densidade, o consumo de energia e a leitura por pessoas continuam exigindo seus próprios registros.

## Aprendizado para próximas interfaces

Compare a captura interna da Godot com a tela produzida pelo aparelho. O primeiro APK preparava uma textura de 960 × 576 e a exibia em 800 × 480. As letras pequenas perdiam traços inteiros ao reduzir a imagem. Uma captura da própria textura preservava todos esses traços e escondia o problema. O ajuste móvel mantém a base original onde há espaço, usa o tamanho da superfície em telas intermediárias e mantém uma base mínima de 640 × 360 em aparelhos menores. O desenho continua expandindo conforme a proporção. Quando a tela física fica abaixo do mínimo, a redução ainda pode ser necessária.

A Godot [encerra o aplicativo por padrão quando o Android pede para voltar](https://docs.godotengine.org/en/stable/classes/class_scenetree.html#class-scenetree-property-quit-on-go-back). Receber o pedido e entregá-lo à ação lógica de pausa permite que a página ativa resolva a operação. O filme pode abrir sua confirmação, e uma ficha pode descartar a edição. Isso também evita tratar Voltar como tecla física candidata durante a remarcação.

Um redimensionamento físico com a mesma proporção pode preservar o tamanho lógico do viewport e não emitir o sinal usado pelo layout. A [notificação de redimensionamento da janela](https://docs.godotengine.org/en/stable/classes/class_node.html#class-node-constant-notification-wm-size-changed) pertence à própria janela. O componente móvel compara o par de dimensões físicas e atualiza a escala apenas quando ele muda. A [base de desenho da janela](https://docs.godotengine.org/en/stable/classes/class_window.html#class-window-property-content-scale-size) e a configuração de saída anteriores são restauradas quando o componente deixa a árvore. A instalação é restrita à campanha no Android e no iOS. A política de Voltar é específica do Android.

## Repetir em uma cópia limpa

O [teste local](../../../../tests/test_e9_mobile_presentation.gd) exercita tamanhos horizontais, margens, retorno e restauração da configuração. O [teste de dependências](../../../../tests/test_inventory_preloads.py) inclui duas fontes no disco e confere que a fonte referenciada leva a própria licença. Use Godot 4.7.2 com os modelos de exportação correspondentes. A exportação Android usa o SDK e o JDK configurados no editor. A verificação das imagens precisa do Pillow em Python. A execução no Windows usa `pywin32`. Crie uma pasta nova fora do projeto e execute os comandos a partir da raiz do jogo. No exemplo, ajuste o caminho do editor e a pasta de trabalho.

```powershell
$g = 'C:\Ferramentas\Godot_v4.7.2-stable_win64_console.exe'
$q = 'D:\Testes\Lunavale-E9'
$r = 'docs/evidence/e9_interface/portatil'
python "$r/preparar.py" "$q/game"
python "$r/empacotar.py" "$g" "$q/game" "$q/pacotes" android natural windows web linux
python "$r/windows.py" "$q/pacotes/windows/Lunavale.exe" "$q/windows-prova"
python "$r/web.py" 'C:\Program Files\Google\Chrome\Application\chrome.exe' "$q/pacotes/web" "$q/web-prova"
python "$r/comparar.py" "$g" "$q/game" "$q/par"
python "$r/preparar.py" "$q/game" --check
```

No Linux, use um servidor X virtual com `Xvfb`, `xkbcomp` e Mesa instalados. Para Android, use o SDK Linux, o emulador, a imagem AOSP API 35 x86_64 e acesso à virtualização KVM. Os dois números de porta do exemplo precisam estar livres. Os diretórios de resultado devem ser novos. Ajuste os caminhos para os mesmos pacotes preparados anteriormente.

```bash
q=/mnt/d/Testes/Lunavale-E9
r=docs/evidence/e9_interface/portatil
sdk=/caminho/sdk-linux
bash "$r/linux.sh" "$q/pacotes/linux/Lunavale.x86_64" "$q/linux-prova"
bash "$r/android.sh" "$sdk" "$q/emulador" "$q/pacotes/android/Lunavale.apk" "$q/android-prova" 5580 5097 "$q/pacotes/natural/Lunavale.apk"
```

Ao terminar os quatro alvos, reúna a prova em uma pasta nova. O arquivamento confere os relatórios, os arquivos no APK, as licenças e cada captura antes de montar as imagens e os registros.

```powershell
python "$r/arquivar.py" "$q/pacotes" prova "$q/registro" --pair "$q/par"
```

O parâmetro `--candidate` da preparação serve apenas aos ensaios anteriores à ativação. Para uma entrega, confira que o campo `candidate` do registro de fontes ficou falso. As pastas de trabalho guardam os binários, os perfis descartáveis e as capturas integrais. Os arquivos de evidência no projeto são selecionados depois da conferência e da inspeção visual.
