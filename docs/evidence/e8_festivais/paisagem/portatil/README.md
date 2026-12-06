# Caminhada pelo pacote de paisagem

A [avaliação mais recente no Chrome e no Android emulado](atual/README.md) cobre a campanha após a integração dos quintais, dos três santuários, das minas e da iluminação da Noite dos Caldos. Esta página guarda as medições da integração inicial.

Veja os ensaios das [cinco festas com toque e controle](festas/README.md) e da [residência das texturas das ferramentas](ferramentas/README.md).

[O percurso no Chrome](cenas/web.webp) · [O percurso no Android](cenas/android.webp) · [Luz dos exteriores](../luz/README.md) · [Luz dos interiores](../interiores/luz/README.md)

A prova usa o jogo completo com o plugin de empacotamento da distribuição. O cenário é a candidata que reunia os terrenos, a vegetação, as fachadas, a luz e os interiores mobiliados. Uma derivação da cena inicial conduz a visita num perfil separado. O executável de teste, os arquivos pessoais de progresso e as imagens de terceiros ficam fora do repositório. Os [resumos](arquivos.sha256) identificam a revisão dos componentes e os binários medidos.

## O que foi jogado

O roteiro abre o título, começa uma história na fazenda e avança pelo calendário até a Feira do Correio. Na banca, realiza a compra de papel via o comando da loja, debitando 48 moedas. Depois abre o jogo de triagem, identifica os destinos das seis cartas, espera o término de cada animação, escolhe o selo e recebe a recordação. A casa guarda o resultado em um arquivo de progresso válido.

No quinto dia o personagem atravessa um trecho da praça à noite, percorrendo 186,67 pixels em resposta ao comando de andar. Ao se aproximar da porta de Célia, a passagem interna é disparada pelo movimento. A prova acompanha a mudança de cor na sala de chá, o regresso ao ar livre no cais e a luz da manhã no bosque. O brilho, a sombra, o contato e a projeção de vidro são conferidos pelo conteúdo efetivamente produzido na superfície de iluminação de cada plataforma. O catálogo produzido antes da exportação é confrontado com os caminhos disponíveis no pacote já em execução.

Há 64 verificações, 2.939 arquivos presentes e oito cenas fotografadas por execução. As três execuções passaram. A lista mudou com o desenvolvimento dos móveis e reflete a revisão congelada, cuja coleção de arte da paisagem e das festas ocupava 559 entradas. A sessão automatizada posiciona o personagem no início de cada caso, fixa os horários, pula a apresentação do filme e faz as escolhas de menu por eventos de entrada. Há controle de movimento real nos trechos de caminhada e da porta. A prova atesta funcionamento nas situações cobertas. A experiência contínua de uma pessoa, FPS em celular físico, toque físico e desgaste de bateria exigem outras formas de verificação.

## Correção de empacotamento

A primeira visita ao Android revelou erro de leitura em `ArtLibrary._init()`. O plugin sabia seguir caminhos de arquivo, mas um script do jogo chegava a `ArtLibrary` pelo nome global da classe. O catálogo de 18.054 bytes estava fora da lista de recursos. A coleta usa agora o catálogo de classes da Godot e segue as referências a classes globais nos scripts alcançados. Comentários e valores de texto são ignorados ao buscar os identificadores. Referências posteriores a caminhos de arquivo continuam sendo seguidas. O ensaio sintético `tests/test_inventory_preloads.py` cobre classe usada como tipo, herança, arquivos em subpastas, comentário, texto multilinha e classe sem uso.

Na [cópia congelada](alcance.json), a nova ligação tornou acessíveis 27 arquivos, somando 33,21 MiB na origem e 25,69 MiB adicionais no pacote comprimido. Os 12 arquivos NumPy usados na produção de camadas deixaram de ser contados como recursos do jogo. Esses arquivos continuam junto aos originais e nenhuma peça visual ativa foi retirada. A revisão seguinte já carrega a arte antiga conforme o uso. Ao analisar outra árvore de desenvolvimento, houve diferença adicional de 149 arquivos de documentação e produção citados por metadados das artes. 148 estavam sob diretórios com `.gdignore`. A prova aqui empregou a cópia de distribuição do projeto, que exclui essas pastas. O APK e o navegador passaram sem erros de script após a correção.

## Tempos na candidata

| Cenário | Tamanho em jogo | Medianas de quadro nas seis tomadas | Maior percentil 95 | Custo de Nova história até primeiro quadro | Texturas no título / no cais |
|---|---|---|---|---|---|
| [Chrome D3D11, RTX 3060 Ti](web.json) | 1145 × 540 | 16,52–16,93 ms | 18,66 ms | 1.412 ms | 219,2 / 258,6 MiB |
| [Chrome SwiftShader](software.json) | 1145 × 540 | 45,59–120,53 ms | 169,12 ms | 1.179 ms | 219,2 / 258,6 MiB |
| [AOSP 35 x86_64, SwiftShader](android.json) | 960 × 576 | 99,19–619,50 ms | 1.241,95 ms | 3.832 ms | 218,6 / 258,3 MiB |

As medições seguem uma ordem fixa, com cinco quadros de aquecimento por tomada e 16 a 45 quadros observados. A simulação avança em passos de 1/30 s, os tempos são do relógio real. A GPU no teste de Chrome acelerado também atendia a um percurso separado a 30 Hz. Na praça, a mediana da atualização do jogo foi 1,90 ms e o quadro completo ficou próximo de 60 Hz. O tempo até o primeiro quadro inclui trabalho de renderização e compilação inicial. Só a chamada síncrona de Nova história custou 50 ms no Chrome acelerado, 63 ms no Chrome por software e 83 ms no AOSP. Os tempos absolutos variam de execução para execução.

O emulador usou KVM, duas CPUs, 2 GiB de RAM e gráficos traduzidos para SwiftShader. A memória proporcional do processo foi 378,6 MiB ao fim do percurso. Os gráficos em software consomem CPU e são a principal limitação dessa configuração. A prova de renderização conseguiu verificar a imagem e o funcionamento, mas os tempos do emulador ficam muito acima da meta. Nenhuma conclusão de fluidez em um telefone físico parte desse teste. O campo de luz utilizou uma amostra a cada três pixels nas duas plataformas.

O pacote Web da prova mede 178.248.612 bytes no PCK. O APK de diagnóstico mede 219.146.521 bytes e contém as bibliotecas nativas. No título, a lista de recursos em cache inclui 1.127 texturas, com 157 MiB nominais se lidas em RGBA8. As maiores famílias foram poses de ferramentas (65,1 MiB), passos dos moradores (27,1 MiB) e a vara (22 MiB). O relatório separa a estimativa por largura × altura dos [monitores de memória da Godot](https://docs.godotengine.org/en/stable/classes/class_performance.html). O consumo efetivo inclui superfícies e texturas criadas durante a execução. Há investigação própria de [compactação das ferramentas](ferramentas/).

## Repetição

Use Godot 4.7.2 com modelos de exportação da mesma versão. Para Android, configure o SDK e JDK 17 no editor. Para o emulador, use SDK Linux com imagem AOSP API 35 x86_64 e KVM. A opção `--rooms` permite verificar a integração antes de a distribuição herdar a campanha das casas. Em revisões já integradas, omita essa opção. A cópia de teste deve ficar fora da árvore do jogo.

```sh
D=docs/evidence/e8_festivais/paisagem/portatil
python "$D/montar.py" "$WORK/game" --rooms
godot --headless --path "$WORK/game" --editor --import
godot --headless --path "$WORK/game" --script res://lista.gd
mkdir -p "$WORK/web" "$WORK/chrome" "$WORK/android"
godot --headless --path "$WORK/game" --export-release Web "$WORK/web/index.html"
godot --headless --path "$WORK/game" --export-debug Android "$WORK/test.apk"
python "$D/navegador.py" "$CHROME" "$WORK/web" "$WORK/chrome/benchmark.json"
bash "$D/android.sh" "$SDK" "$WORK/emulator" "$WORK/test.apk" "$WORK/android/benchmark.json"
```

O navegador roda em segundo plano, com perfil novo e servidor restrito ao próprio computador. `--gpu` na ferramenta do navegador seleciona D3D11 no Windows. O emulador roda em outra instância, sem janela, câmera ou áudio. Dois argumentos opcionais selecionam as portas se as portas padrão estiverem ocupadas. O aplicativo de QA tem identificador próprio. Leia `failures` e `status` no JSON para o resultado. Os adaptadores também guardam as oito capturas PNG na pasta de saída. Não instale o pacote de medição em um telefone pessoal.

