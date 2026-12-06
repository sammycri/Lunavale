# Instrumentos de campo

**BL-117 · E9.** Quem chega à fazenda precisa enxergar a casa, reconhecer a hora e saber por onde começar. Na versão de origem, a pausa cobria o telhado, a tarefa se perdia sobre a vegetação e uma fileira de espaços vazios ocupava o chão. A composição foi estudada sobre a campanha, a partir do mesmo ponto diante da casa, em tomadas feitas numa área de trabalho privada. O lançamento normal segue a decisão de ativação da E9 no [backlog](../../../21_backlog_producao.md).

[Chegada anterior](registro/abertura-anterior.png) · [Chegada atual](registro/abertura.png) · [Toque anterior](registro/toque-anterior.png) · [Toque atual](registro/toque.png) · [A ferraria em 540 × 320](registro/interior.png) · [Noite de inverno](registro/inverno.png)

![Mostrador com o pomar ao amanhecer, tarefa em papel e porta da casa à vista](registro/abertura.png)

A [carta do vale](../cartografia/README.md) dá continuidade aos instrumentos de campo. O [registro normal](registro/normal.json) identifica os percursos repetidos depois da ativação da interface.

## A que cada peça responde

| Momento | Sinal de jogo | Decisão de composição |
|---|---|---|
| Reconhecer o dia | Lugar, estação, dia da partida e horário | O mostrador de latão contém o pomar da fazenda. Sol, lua, luz da casa, vento, chuva e neve respondem ao relógio do jogo. A paisagem no mostrador conserva o clima de fora quando se entra num prédio. A inscrição abre a agenda. |
| Lembrar a próxima ação | Tarefa e título de capítulo | Um bilhete de fibras claras mantém as letras escuras legíveis sobre as flores, a água e a neve. Na tela compacta, a ação fica inteira e o título pode ser consultado no diário. Pressionar e soltar sobre o bilhete abre a página. |
| Acompanhar o próprio estado | Vida, energia, saciedade e ouros | Cada canal tem emblema, cor, graduação e valor. Ao gastar energia ou perder vida, uma faixa clara conserva brevemente a medida anterior. A opção de reduzir efeitos elimina esse atraso e o movimento climático do mostrador. O valor em ouros abre a mochila. |
| Equipar um item | Posição real, quantidade, ícone, comando remapeado e seleção | Um estojo de sete nichos usa os mesmos ícones da mochila. Fica guardado até existir item disponível ou o jogador percorrer os atalhos. Uma seleção vazia permanece silenciosa. A borda e o entalhe superior identificam a seleção em tons de cinza. |
| Perceber uma ação ou resultado | Oferta de interação, coleta, identificação de origem | A instrução ganha espaço sobre o estojo. O recibo em papel busca uma posição junto à margem onde não cubra o personagem. Ao passar por trás de um instrumento, só a peça sobreposta se torna translúcida. |
| Pescar | A boia belisca e submerge | A boia visível encurta à medida que afunda. Na fisgada, um sinal de latão surge sobre a água. O estojo se recolhe e o comando permanece no rodapé, fora do enquadramento da linha. No toque, estão disponíveis recolher e cancelar. |
| Usar os polegares | Analógico à esquerda e ações à direita | Uma placa reúne os três acessos de menu perto dos medidores. Os controles mantêm o roteamento de dedos da campanha. O ícone de uso corresponde ao item equipado. A marca de deslocamento perde opacidade se passar por cima do personagem. |

[Filme do cais, 13 s, 30 quadros/s, sem áudio](registro/cais.mp4) · [Fisgada no toque](registro/fisgada-toque.png) · [Recibo de mineração e combate](registro/mineracao.png) · [Encontro na Aurora](registro/duelo.png)

## Arquivos de arte e montagem

As [seis matrizes originais e instruções de geração](atelier/) foram produzidas para a E9. A matriz das estações parte da vista da casa da campanha. A madeira de pereira recebe o relevo na borda iluminada, o azul petróleo delimita os lugares de leitura e o papel distingue o lembrete e o recibo. As peças foram examinadas a 1× no cenário. A primeira tentativa deixava o bilhete alto demais antes de o texto adquirir a largura definitiva. A correção mede a escrita no tipo final, inclusive com o peso variável e texto ampliado. As ranhuras dos medidores precisaram de mais altura para mostrar três dígitos sem tocar a borda.

A [prancha pronta](registro/placas.png) contém 82 recortes em 512 × 368 px. O jogo carrega um [recurso](../../../../assets/art/interface/hud/instrumentos.res) de 111.578 bytes com o índice das peças. O plano RGBA sem compressão corresponde a 736 KiB. As matrizes de trabalho ficam na documentação, excluída dos pacotes. O [montador](atelier/montar.gd) define a dimensão nativa de cada peça, monta o recurso e confere a leitura dos pixels. Foram consultadas as referências da Godot para [PortableCompressedTexture2D](https://docs.godotengine.org/en/stable/classes/class_portablecompressedtexture2d.html) e [StyleBoxTexture](https://docs.godotengine.org/en/stable/classes/class_styleboxtexture.html).

Os [componentes](../../../../scripts/interface/hud/) cuidam de apresentação e comandos de navegação. A campanha continua responsável por inventário, relógio, estado de pesca, ações e recompensas. O [coordenador](../../../../scripts/interface/hud/board.gd) recalcula a faixa de cima quando muda um dos dados que determinam sua geometria. O estojo mantém as dimensões dos nichos ao trocar de seleção. A arte usa filtragem de vizinho mais próximo. A fonte de leitura usa o acabamento tipográfico do [ateliê](../../../../scripts/interface/atelier.gd). A interface anterior permanece disponível nas cenas históricas.

## Provas na Godot 4.7.2

| Prova | Resultado |
|---|---|
| [Área visível](registro/ocupacao.json) | Nove lugares em oito formatos, 72 pares de tomadas por versão. A mediana da área alterada pela HUD passou de 17,75% para 12,05% com teclado e de 28,28% para 22,03% com toque. Na faixa que contém o alto central da fachada, passou de 15,06% para 0% e de 29,70% para 2,68%, respectivamente. |
| [Medidas](registro/geometria.json) | 2.640 combinações, 41 nomes de lugar, 19 objetivos, 11 formatos com e sem recorte, toque e texto ampliado. Foram conferidos 14.520 retângulos e 21.640 legendas. Nenhuma linha omitida ou interseção entre os elementos avaliados. A menor largura lógica de um nicho foi 33 px na faixa de 480 px. |
| [Entrada](registro/entrada.json) | 191 verificações em cinco formatos, incluindo arrastar para fora de uma peça, abrir e fechar diário, agenda, mochila e pausa, trocar o item de posição e selecionar espaços vazios. |
| [Cais com teclado](registro/percurso-cais.json) e [com toque](registro/percurso-toque.json) | Caminhada, seleção da vara, lançamento, beliscadas, fisgada e peixe na bolsa. Nenhum quadro com a instrução sobre o retângulo da ação. |
| [Percursos publicados](registro/percursos.json) | Nove percursos aprovados na Aurora, poço, cais, coleta no chão, trilhas, controles e páginas da campanha em cópia descartável. O percurso entre a pausa e o mapa foi repetido após corrigir a disposição da pausa. Cada resultado registra a cópia usada. |
| [Custo](registro/custo.json) | Duas séries por versão na RTX 3060 Ti de desenvolvimento, 40 quadros de aquecimento e 210 amostras por estado. Em rotina, o percentil 95 do envio dos dados e da oclusão ficou entre 0,194 e 0,217 ms em 960 × 540 e entre 0,244 e 0,258 ms em 640 × 360 com toque. Na sequência intensa chegou a 0,661 ms. A referência original chegou a 0,684 ms na sequência intensa. |

O [método de ocupação](medir.py) compara cada imagem com a mesma tomada sem os instrumentos e preserva o filtro de clima. Conta pixels cuja diferença de pelo menos um canal alcança 12/255. A faixa alta corresponde ao terço superior entre 42% e 58% da largura. Os valores descrevem as tomadas controladas. A prova de medidas percorre uma distribuição de nomes e tarefas e inclui a série inteira de objetivos no nome de lugar longo da oficina de barcos. As entradas de controle e toque são injetadas no motor. A medição de envio exclui renderização. O registro de GPU contempla a cena inteira e sofreu variação com a carga concorrente da máquina. Aparelho físico e avaliação humana seguem os aceites registrados no backlog.

## Repetir as provas

Na pasta do projeto, aponte `$godot` para o executável gráfico da versão 4.7.2. O capturador de Windows usa Python com pywin32, áudio silencioso e perfil descartável. Escolha uma pasta nova em `$saida`. A opção `--candidate` aciona a composição da E9 antes da publicação. Sem ela, a prova usa a cena do lançador normal.

```powershell
$captura = "docs/evidence/e8_festivais/base/capturar_windows.py"
$hud = "docs/evidence/e9_interface/hud"
$saida = Join-Path $env:TEMP ([Guid]::NewGuid().ToString())
foreach ($prova in "vistas", "oficina", "gestos", "pulso") {
    python $captura $godot "res://$hud/$prova.gd" "$saida/$prova" --candidate
}
python $captura --movie 30 $godot "res://$hud/cais.gd" "$saida/filme" --candidate
python $captura $godot "res://$hud/cais.gd" "$saida/toque" --candidate --touch
python "$hud/percursos.py" $godot "$saida/percursos"
```

Para repetir os ensaios com a campanha normal, retire `--candidate` dos comandos gráficos e acrescente `--normal` a `percursos.py`. O lote foi ampliado em BL-121 para cobrir também os dois percursos da carta e da navegação subterrânea. Os testes históricos da E2 e da E5 preservam suas cenas de origem.

Para remontar a prancha, use `LUNAVALE_HUD_ASSET` com o caminho de destino do recurso e `LUNAVALE_HUD_QA` com uma pasta para imagem e índice. Execute `& $godot --headless --path . --script res://docs/evidence/e9_interface/hud/atelier/montar.gd`. O [índice de referência](registro/pecas.json) permite conferir os recortes. Para recalcular a área visível, execute `python docs/evidence/e9_interface/hud/medir.py <vistas-origem> <vistas-atualizadas> <resultado.json>` com NumPy e Pillow.
