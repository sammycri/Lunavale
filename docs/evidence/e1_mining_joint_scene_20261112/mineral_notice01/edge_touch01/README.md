# Aviso de minério nas bordas e nos controles de toque

A bancada usa o mesmo controlador assinado do [aviso sul](../README.md) e o mesmo cobre 2×2 na faixa −4 px. As quatro combinações usam 60 Hz, com viewports lógicos de 960×540 e 640×360 e margens assimétricas de 42 px à esquerda, 28 no alto, 36 à direita e 24 embaixo. O ensaio de borda usa Espaço e o de toque envia pressão e soltura de um dedo ao botão Usar real do jogo.

No primeiro quadro de cada aviso, a bancada desloca somente a câmera. A faixa preferida passa 10 px pela borda esquerda no ensaio por teclado. No ensaio por toque, a faixa cruza a caixa do botão Usar. A verificação exige que o aviso completo esteja dentro da área segura, afastado do personagem, da ferramenta, do efeito e dos controles, com um trecho do ator ainda visível. As posições dos pés, o minério, a intenção capturada e a transação da ação são as do controle. A exposição é forçada pela câmera da bancada para testar o posicionamento adverso sem tocar no controlador da candidata.

A prova usa o layout, os eventos de toque e as etapas lógicas nativas do jogo em modo headless. O ensaio de borda cobre a lateral esquerda. O ensaio de toque cobre o botão inferior direito no tamanho lógico de cada bancada. O conteúdo do jogo fica na versão normal já assinada e a prova privada usa a picareta de cobre.

## Resultados

As quatro rodadas completaram 12 gestos e 5.208 verificações. Os oito golpes que quebram o cobre produziram 568 amostras de aviso. Em 542, a faixa preferida cruzava a borda ou o botão. A caixa apresentada permaneceu integralmente na área segura e livre de bloqueadores nas 568 amostras. Cada toque gerou uma pressão e soltura de Usar e liberou o dedo ao terminar. Todos os campos de mineração dos 12 gestos coincidiram com os casos do laudo original, incluindo seleção, posições dos pés, custo, HP, recompensa e efeito.

| Cenário | Amostras com a faixa preferida no obstáculo | Deslocamento inicial da caixa | Maior passo entre amostras no mundo |
| --- | ---: | ---: | ---: |
| Borda 960×540 | 142 | 34,55–34,92 px | 71,25 px |
| Usar 960×540 | 126 | 14 px | 1 px |
| Borda 640×360 | 142 | 387,83 px | 0 px |
| Usar 640×360 | 132 | 75,69 px | 0 px |

A prova confirma a separação do aviso. O acabamento ainda tem dois problemas. Na borda 960×540, o posicionador recalcula a menor distância e troca o lado vertical do personagem entre as amostras 60 e 61, o que move o texto 71,25 px em um passo. Na borda 640×360, o espaço livre entre o ator e as caixas da HUD empurra o aviso de (34; 32,63) para (403; 152) na emissão. A caixa fica legível, longe do ponto de mineração. Esses casos precisam de um comportamento de continuidade e um limite de afastamento antes da publicação. [Recibo](native_notice_edges01.json) · [Relatórios originais](native_notice_edges01.zip)

## Proposta de continuidade

Na emissão, calcule o contorno que reúne a pose atual, os quadros restantes do gesto e a saída para o repouso, acrescido da margem visual. Perto da borda esquerda, fixe a faixa no lado inferior desse contorno. Alinhe o início da caixa em `safe.position.x` e use o maior limite inferior do contorno mais a folga. Guarde esse lado e a posição na partícula. Durante a subida, mantenha a caixa no último lugar seguro quando o próximo passo encostar no contorno. Só procure uma nova faixa se a posição anterior ficar inviável com câmera, HUD ou controles. Nesse caso, procure primeiro no mesmo lado e a até 16 px da posição atual. A avaliação deve seguir a posição anterior, mesmo que o ponto oposto se torne mais próximo da faixa preferida.

A reprodução estática sobre os bloqueadores originais confirmou que a caixa **(44, 335, 135, 20)** cabe em todos os 142 quadros das duas quebras de borda em 960×540. Esse ponto serve de contraprova do salto e de referência visual. A implementação deve calcular a posição a partir dos limites reais, para preservar margens e escalas diferentes.

Em 640×360, a busca em coordenadas inteiras sobre os bloqueadores das 71 amostras por quebra não encontrou uma faixa fixa a até 96 px do ponto preferido. Use 96 px como limite inicial de teste. Se não houver espaço para uma faixa de mundo dentro desse limite, encaminhe a recompensa a um aviso curto na HUD, com fila para não apagar mensagens ativas. Escolha a modalidade na emissão e mantenha-a durante todo o aviso. A próxima prova deve aceitar zero cortes e sobreposições, nenhuma troca de faixa no cenário reproduzido de 960×540 e uma única entrega na HUD no cenário compacto. A candidata e os laudos desta prova preservam os hashes acima.

## Reprodução

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/mineral_notice01/edge_touch01'
python -B "$work/prepare_notice_edges01.py"
python -B "$work/run_notice_edges01.py" --godot $godot --output test-results/e1_notice_edges_replay01 --jobs 2
python -B "$work/archive_notice_edges01.py" test-results/e1_notice_edges_replay01 --output-prefix test-results/e1_notice_edges_replay01/receipt
~~~

O argumento `--resume` preserva os laudos que já passaram e reexecuta as demais combinações em pastas novas se uma captura concorrente bloquear a inicialização.
