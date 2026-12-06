# Os três santuários

O [dossiê da Aurora e do Abismo](minas/README.md) reúne o restante da viagem subterrânea, com as 36 plantas, dois percursos filmados e as medições das seis formações geológicas.

Os caminhos do Lago Sereno, de Verdelume e de Pedra Clara agora continuam por dentro dos arcos. **Integrado à campanha em 5 de dezembro de 2026.** O nível da água, os registros da horta e a escuta dos sinos continuam sendo os próprios enigmas da história. A [comparação das três salas](resultados/salas.webp) mostra os enquadramentos anteriores à esquerda e os novos à direita.

| Sala | O que se pode observar | Visita filmada |
| --- | --- | --- |
| [Santuário das Águas](resultados/water_shrine-agora.webp) | Uma cisterna de pedra calcária. A água reflete as arcadas e desce junto às paredes quando o volante gira. A régua acompanha a maré. O vau surge, a comporta desliza, a bica verte água e o flutuante sobe preso às duas margens. Os [dois peixes devolvidos](resultados/water_shrine-depois.webp) nadam no viveiro. | [21,5 s](resultados/water_shrine.mp4) |
| [Santuário das Folhas](resultados/leaves_shrine-agora.webp) | Uma estufa entre raízes e samambaias, com pólen no ar. Cada registro desvia a água entre um dreno e um canteiro. As flores mostram quais margens recebem água. A luz da veneziana alcança a ponte, que cresce a partir das duas pontas. A [nascente replantada](resultados/leaves_shrine-depois.webp) floresce acima da bacia. | [23 s](resultados/leaves_shrine.mp4) |
| [Santuário dos Ecos](resultados/echo_shrine-agora.webp) | Um campanário sobre uma fenda de xisto violeta. O desenho em cada pedra corresponde a um dos três ressonadores. A leitura deixa pontos gravados para lembrar a quantidade de ecos. As respostas iluminam os condutos e as três cavidades da porta. Ela se recolhe ao receber a sequência correta. A [gravação restaurada](resultados/echo_shrine-depois.webp) ganha duas gemas e a engrenagem central. | [32,5 s](resultados/echo_shrine.mp4) |

## Como a arquitetura foi construída

O levantamento extraiu os [planos reais](plantas.json) da campanha, inclusive a largura das passagens. As três salas medem 1024 × 704 pixels de mundo. O primeiro estudo posicionou piso, apoios e escada conforme essas medidas. No [piloto da cisterna](resultados/water_shrine-piloto.webp), a escada chegava à água e os apoios se repetiam. Essa deficiência levou a uma segunda pintura completa para cada sala, orientada pela primeira composição. Agora o caminho de saída segue até a borda sul.

As [pinturas e os pedidos de ilustração](fontes/) são originais de Lunavale e foram produzidos com geração de imagem. As amostras iniciais de pedra e ferragens foram compostas sobre a planta em [palcos.py](palcos.py). A [cisterna](fontes/reservatorio.png), a [estufa](fontes/estufa.png) e a [torre](fontes/torre.png) da segunda versão foram ajustadas para corresponder ao terreno. Uma projeção triangular testada no estúdio curvava os pilares e os degraus. A [projeção final](perfil.py) conserva os eixos verticais e ajusta as quinas nos dois eixos de maneira monotônica. A posição das peças decorre das mesmas constantes usadas para a interação.

Os mecanismos vêm de [três estudos de peças](mecanismos.py) e de uma [coleção de oferendas](fontes/reativacao.png). Os altares de Lunavale mantêm a silhueta que tinham ao serem introduzidos na história. As peças elevadas entram na ordenação de profundidade do personagem. As ilustrações estáticas deixam livres as travessias que surgem durante o jogo. A arquitetura inclui uma margem de 64 pixels com queda de luz para telas mais largas.

## Resposta e acessibilidade

As variáveis visuais acompanham o estado atual da sala. A mudança de um mecanismo leva até 420 ms. O estado físico responde imediatamente, e a imagem já nasce na posição correta ao voltar à sala. As correntezas, os anéis sonoros, os registros no diário e os nomes das interações continuam disponíveis.

O modo de movimento reduzido estabiliza os efeitos de ambiente e apresenta o estado final sem esperar a interpolação. O alto contraste acrescenta descrições às peças e identifica a saída. Veja a [régua](resultados/water_shrine-contraste.webp), os [registros](resultados/leaves_shrine-contraste.webp) e as [leituras](resultados/echo_shrine-contraste.webp). As pistas sonoras dos ecos também continuam descritas em texto na inscrição.

## Validação

A execução usou Godot 4.7.2, OpenGL Compatibility, Windows e RTX 3060 Ti. Os ensaios com janela usam uma área de trabalho e um progresso descartáveis. As capturas da integração usam `scenes/release.tscn`. Cada visita começa fora do santuário com Clóvis e os materiais das oferendas disponíveis. A automação atravessa o arco, caminha pela geometria, usa E e as teclas dos menus, completa a oferenda, sai, volta para verificar a restauração e sai outra vez. Os filmes silenciosos acompanham o trecho entre a entrada e a oferenda, na câmera de jogo 960 × 540, com 20 imagens por segundo de movimento simulado. A saída e a volta estão no [registro de etapas](resultados/visita.json).

| Verificação | Resultado |
| --- | --- |
| Estados observados | 5 da água, 17 das folhas, 12 dos ecos. A varredura inclui a restauração de cada sala. |
| Planos na campanha | Os arquivos completos de descritores coincidiram byte a byte antes e depois em cada comparação. Estão incluídos obstáculos, objetos, colisões, portais, correntes, pontos de interação e origem do personagem. A [cópia dos planos](resultados/planos.json.gz) e os [resumos](resultados/referencias.json) permitem conferir. |
| Terreno | 382.976 pontos a cada 8 pixels, comparados por coordenada e por estado. Nenhuma divergência de passagem, água ou força da correnteza. |
| Transições | 34 respostas intermediárias aos 21 ms, estados finais aos 500 ms e respostas imediatas com movimento reduzido. Nenhuma pintura permaneceu retida após sair. |
| Visita com teclado | 6.690 atualizações de jogo e 5.972 eventos de tecla, incluindo pressionamentos e liberações. As três oferendas e os três retornos passaram. Naquela dos ecos, uma resposta errada depois da primeira nota reiniciou a sequência. |
| Animação na GPU | Entre 10,0 s e 12,6 s mudaram 17.195, 26.610 e 19.802 pixels nos trechos amostrados do ambiente. Com movimento reduzido, mudaram zero nos três. Também houve mudança na região de cada oferenda e nas legendas de alto contraste. As [contagens](resultados/animacao.json) e as [regiões de medida](pulsos.gd) estão arquivadas. |
| Distribuição | A [lista resolvida pelo exportador](resultados/inventory.json) contém as três pinturas, com 2.182.509 bytes ao todo. O empacotador verifica os bytes de cada plano de cor, tabela e folha de peças após a leitura. |

O teste com teclado dispõe de navegação automatizada e conhece as posições dos comandos. Ele comprova que o percurso funciona. A clareza do enigma para quem o descobre pela primeira vez ainda depende de observação humana. O ensaio gráfico deste dossiê cobre o computador descrito acima. A frente de portáteis acompanha Web e Android.

## Materiais de execução

O [catálogo do jogo](../../../../../scripts/landscape/depths/chamber.gd) carrega uma pintura por sala. A [tabela de cores](embaixar.py) usa 512 tons em dois bancos. A textura principal usa duas componentes de oito bits por amostra, uma para a posição na tabela e outra para o material e o banco. O [material da Godot](../../../../../scripts/landscape/depths/vault.gdshader) reconhece água, cataratas, folhas, luminárias e mineral. A ilustração se mantém fixa onde há alvenaria. Há uma folha de peças decorativas por sala. A liberação da sala remove as referências às duas texturas de cor e à folha de peças.

Os preços de memória e armazenamento diferem. Os 2.182.509 bytes medem os três arquivos comprimidos. Só o campo de pigmentos ativo mede 860 × 621 × 2 bytes antes da tabela e da folha de peças. A compressão dos recursos usa [ResourceSaver](https://docs.godotengine.org/en/stable/classes/class_resourcesaver.html) e o material usa a interface de [CanvasItem](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/canvas_item_shader.html). O conteúdo antigo permanece como alternativa de carregamento se um pacote incompleto omitir um dos recursos.

## Reprodução

Os comandos abaixo partem da raiz do projeto, com os recursos importados. A verificação pura pode rodar em qualquer sistema com Godot. A produção das texturas requer Python, Pillow, NumPy e SciPy. A captura privada em Windows usa o lançador do projeto e PyWin32. A conversão dos filmes precisa de FFmpeg e FFprobe.

```powershell
$d = 'docs/evidence/e8_festivais/paisagem/profundezas'
$launch = 'docs/evidence/e8_festivais/base/capturar_windows.py'
$work = Join-Path $env:TEMP ('LunavaleSalas' + [guid]::NewGuid().ToString('N'))
$godot = (Get-Command godot).Source
& $godot --headless --script res://tests/test_landscape_vaults.gd
python "$d/reconstruir.py" $godot --out "$work/fonte"
python $launch $godot "res://$d/verificar.gd" "$work/planos" --expect
python $launch $godot "res://$d/pulsos.gd" "$work/pulsos"
python $launch $godot "res://$d/visita.gd" "$work/percurso" --film
python "$d/filmar.py" "$work/percurso" --clear
```

A reconstrução só altera os arquivos do jogo se receber `--apply`. Para revisar o primeiro estudo sem alterar nenhum recurso, acrescente `--study` ao comando de reconstrução. O passeio sem `--film` gera as imagens das etapas sem gravar os quadros intermediários. Em `--film`, reserve aproximadamente 2,4 GB temporários. O codificador confere a contagem de quadros antes de liberar os arquivos RGB descartáveis.
