# O estojo de viagem

A mochila de Lunavale abre como um estojo de lona, com uma tira de couro para o que fica à mão e uma ficha de papel para o objeto escolhido. O mesmo estojo vai à mesa da cozinha, ao balcão de Nilo e ao baú da casa. Essas páginas cobrem o [BL-118 e a parte comercial do BL-122](../../../21_backlog_producao.md). O BL-123 reúne o aceite da versão integrada.

[Ver o resultado dos testes e as comparações visuais](RESULTADOS.md) · [Abrir a mochila](registro/depois/normal-mochila.png) · [Ver o caderno em tela pequena](registro/depois/ampliada-opala.png) · [Conferir uma venda](registro/comercio/03-revisao-da-venda.png)

## Por que os materiais mudam

Uma pessoa que abre a mochila quer localizar algo. A tira marrom reserva a primeira linha para os sete atalhos. Os bolsos têm fundo azul escuro para destacar formas muito diferentes, da folha estreita ao minério. A seleção tem cantos claros, o item em uso tem uma marca em losango e o objeto que está sendo movido recebe uma pequena seta. Cada estado também tem nome. A ficha usa papel claro porque a leitura pede menos ruído. Na primeira visita, a imagem da porta de casa lembra de onde a viagem começa.

Na cozinha, a pessoa precisa saber o que falta e o que rende a receita. O prato e os ingredientes ficam juntos, a disponibilidade acompanha a quantidade escolhida e o botão de preparo permanece fora da área de rolagem. No baú, há duas superfícies de materiais distintos. Elas tornam visível de onde sai a pilha e para onde ela vai. O baú da família tem uma abertura própria. A ilustração da enxada no pano do pai só aparece enquanto a ferramenta ainda está dentro dele.

O comércio separa a prateleira, com nome, lote e preço, da ficha com o efeito da oferta no saldo. O rosto do morador vem do próprio jogo. A revisão da compra de Nilo e da venda ao balcão mostra o estoque antes e depois da operação. Quando Nilo sai do turno, o catálogo continua legível e a compra fica indisponível. Na ferraria, a ficha identifica o material que falta para a melhoria. O recibo aparece no próprio balcão depois do pagamento.

O caderno mostra somente o que já foi encontrado. Uma prancha combina o retrato da espécie com a margem onde foi vista. O índice conserva os 16 peixes da campanha. Oito desenhos de insetos permitem reconhecer asas, antenas e abdômens que seriam difíceis de distinguir ampliando a animação minúscula de voo. A página seguinte informa local, horário, estação ou clima quando a regra da espécie os exige. As pistas do poço aparecem após a conversa correspondente. A ficha de componentes só menciona o conserto de Clóvis quando a oficina já sabe dele e deixa de pedir as peças depois do reparo.

## Como continuar desenhando para essas telas

1. Comece pela ação que a pessoa vai tomar. Desenhe a disposição da origem, do destino e da confirmação antes de ilustrar a moldura. Faça uma captura com pouco estoque e outra com a mochila cheia.
2. Use luz do alto à esquerda, pequenas sombras de contato ao sul e vista elevada de três quartos nos objetos. Preserve o volume da lâmina, do fruto ou do prato quando reduzir para 32 pixels. Confira a silhueta sobre o tecido escuro e sobre o papel claro no tamanho final. Os ícones de itens da barra e da ficha vêm do mesmo catálogo.
3. Reserve a textura mais forte para as bordas. A trama do forro passa por uma redução de contraste no preparo do atlas. As bordas costuradas mantêm oito pixels nas peças redimensionáveis. As letras e quantidades permanecem texto real. Os números grandes têm abreviação apenas no bolso e valor completo na ficha.
4. Use as fontes e as superfícies do [ateliê](../../../../scripts/interface/atelier.gd). Fraunces distingue o título e o nome do objeto. Atkinson Hyperlegible Next atende às instruções e aos valores. Ao retirar um rótulo da faixa estreita, preserve o nome acessível e a informação por extenso ao selecionar o controle.
5. Restrinja o movimento ao que aconteceu. Ao soltar uma pilha, o objeto assenta em 120 ms. A prancha de uma nova espécie se acomoda em 150 ms. Os dois movimentos respeitam a redução de efeitos. A folha em repouso dispensa atualização contínua.
6. Confirme a leitura em capturas da campanha. A composição da arte em separado não mostra se um nome quebra em três linhas, se o foco se perde no fim da lista ou se o aviso cobre a quantidade. Mantenha a imagem anterior junto da alteração até verificar as telas menores.

## Interações a preservar

| Página | Comportamento verificável |
| --- | --- |
| Mochila | Arrastar ou escolher origem e destino move a pilha inteira. Voltar durante o movimento devolve o objeto à origem. Um segundo Voltar fecha a página. Setas e direcional cruzam a tira e os bolsos. Tab chega à ficha e às ações antes de percorrer o restante da grade. |
| Atalhos | Número e tecla configurada acompanham a posição. Um espaço vazio continua silencioso. Para machado, bolota, composto e aspersores, a ficha oferece escolher um atalho. O jogador confirma a posição e pode pôr o objeto em uso. |
| Habilidades | Cada um dos cinco emblemas apresenta nível, experiência e bônus na própria ficha da mochila. O controle pode saltar da tira para a descrição. |
| Venda | O preço acompanha cada unidade selecionada. A quantidade máxima respeita estoque, preço e limite do saldo. Um item de história fica protegido. Voltar do caderno conserva filtro, ordem e item. |
| Baú | Guardar e retirar aceitam quantidade e arrasto entre recipientes. Ao esvaziar a origem, o foco acompanha o objeto ao destino. Baús de casas diferentes mantêm estoques independentes. |
| Cozinha | O custo de cada ingrediente muda com as porções. Se a produção exceder o espaço da pilha de saída, a receita explica a falta de espaço. A disponibilidade vem da regra de fabricação da campanha. |
| Caderno | Selecionar uma espécie atualiza a mesma página e permite ler sua nota inteira com rolagem. Uma lista vazia oferece pistas. Voltar reabre a origem. |
| Reserva | Cada entrega é recebida por inteiro quando cabe. O restante continua guardado. Um recibo entregue não pode pagar novamente após carregar o progresso. |
| Balcão | A compra cancelada conserva dinheiro e estoque. A compra confirmada os atualiza uma vez. O horário de atendimento é verificado novamente na confirmação. A venda a Nilo retorna ao balcão. A caixa da fazenda retorna à fazenda. |

## Organização do código e da arte

A campanha produz uma descrição do que está disponível. A página monta os controles a partir dessa descrição e invoca as operações já existentes quando há uma confirmação. `Game.sellable_units` consulta a mesma regra que `Game.sell` aplica. O ateliê não altera a estrutura dos arquivos de progresso.

| Área | Ponto de extensão |
| --- | --- |
| Conteúdo do item | [Catálogo](../../../../scripts/item_catalog.gd) e [inscrições](../../../../scripts/interface/mochila/inscricoes.gd). As descrições básicas ficam em memória e cada página recebe uma cópia para preencher. |
| Organização | [Inventário](../../../../scripts/interface/mochila/inventario.gd), [célula](../../../../scripts/interface/mochila/bolso.gd), [quantidade](../../../../scripts/interface/mochila/quantidade.gd) e [ficha](../../../../scripts/interface/mochila/ficha.gd). |
| Casa e recebimento | [Baú e receitas](../../../../scripts/interface/mochila/casa.gd) e [objetos guardados](../../../../scripts/interface/mochila/guardados.gd). |
| Caderno | [Índice e texto](../../../../scripts/interface/mochila/caderno.gd), [composição da prancha](../../../../scripts/interface/mochila/especime.gd) e [retratos de peixe](../../../../scripts/fish_illustrations.gd). |
| Comércio | [Balcão](../../../../scripts/interface/mochila/balcao.gd) e [etiqueta](../../../../scripts/interface/mochila/oferta.gd). O custo e a disponibilidade de cada oferta continuam nas regras do jogo. |
| Rolagem | [Área de leitura](../../../../scripts/interface/mochila/leitura.gd). Reúne os pedidos de foco e de redimensionamento e revela a seleção após a organização das linhas. |
| Arte | [Materiais](../../../../scripts/interface/mochila/materiais.gd), [pranchas](../../../../scripts/interface/mochila/pranchas.gd) e [quatro atlas finais](../../../../assets/art/interface/mochila). |

As sete folhas [originais](originais/) foram criadas para Lunavale com geração de imagens. Cada uma tem seu texto de direção no arquivo de mesmo nome. O [compilador](compilar.gd) recorta as células por coordenadas revisadas, ajusta a cobertura dos pixels transparentes, reduz os materiais e monta quatro texturas. Os descritores JSON registram retângulos, contagem de pixels e SHA-256 das fontes. O editor ignora as fontes e o pacote de distribuição exclui a documentação. O jogo usa as regiões dos atlas e a arte original do catálogo para os demais objetos.

Para reconstruir somente esses atlas, use o executável do Godot da versão do projeto na raiz do repositório. A importação seguinte é feita ao abrir o editor.

```powershell
& $godot --headless --path . --script res://docs/evidence/e9_interface/mochila/compilar.gd -- --compile
```

Os controles formam uma subárvore antes de entrar na cena. A inspeção, a seleção de uma habilidade e a troca de dois bolsos atualizam os mesmos controles. As folhas de habitat só entram em memória quando são consultadas. Para mudanças de desenho ou de navegação, consulte as referências da Godot para [foco e controles](https://docs.godotengine.org/en/stable/classes/class_control.html), [rolagem](https://docs.godotengine.org/en/stable/classes/class_scrollcontainer.html) e [texturas com margens fixas](https://docs.godotengine.org/en/stable/classes/class_styleboxtexture.html).

## Reproduzir as verificações

No Windows, o lançador de capturas já usado pela E8 cria uma área de trabalho privada por execução. É necessário Python com `pywin32`, o projeto importado e o executável de console do Godot. O roteiro confirma que o diretório de progresso pertence ao perfil descartável criado pelo lançador. As entradas são eventos entregues à janela desse processo. O teclado, o mouse e o progresso da pessoa que está jogando ficam disponíveis.

Os comandos abaixo usam a cena normal. Durante a revisão, o argumento `--candidate` seleciona a cena de avaliação. A série regular executa as interações, o percurso de Nilo, a matriz de janelas, a comparação de custo, os catálogos e as capturas anterior e atual. O segundo comando arquiva os relatórios e os quadros representativos.

```powershell
$godot = (Get-Command godot).Source
$dir = "docs/evidence/e9_interface/mochila"
$out = Join-Path $env:TEMP ("lunavale-estojo-" + [Guid]::NewGuid().ToString("N"))
python -X utf8 "$dir/executar.py" "$godot" "$out" --series regular
python -X utf8 "$dir/arquivar.py" "$out" --series regular
```

Se o Godot estiver fora do PATH, atribua o caminho do executável de console a `$godot`. A série `smoke` percorre uma rodada do ensaio prolongado e registra seu tempo. A série `soak` mede 90 minutos por padrão. Faça a medição longa na versão integrada e mantenha os arquivos de origem estáveis durante a coleta.

```powershell
python -X utf8 "$dir/executar.py" "$godot" "$out" --series soak --seconds 5400
python -X utf8 "$dir/arquivar.py" "$out" --series soak
```

O processo termina na primeira rodada completa após o tempo solicitado. O relatório `uso/uso.json` é atualizado a cada rodada e informa horários, duração real, versão, dispositivo, perfil verificado, SHA-256 dos arquivos no início e no fim, gestos, eventos, quadros desenhados, custo de entrega do evento, tempo até o próximo quadro, nós, recursos e memória. O tempo até o desenho inclui a cadência escolhida para esse ensaio, limitada a 30 quadros por segundo. A comparação de custo registra separadamente a chamada síncrona de abrir, inspecionar e mover com salvamento. As medições de desempenho são locais e precisam ser repetidas nos dispositivos de destino.
