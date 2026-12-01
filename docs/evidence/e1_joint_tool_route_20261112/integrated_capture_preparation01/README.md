# Preparação da captura contínua de BL-011.04

O preparador deriva um ensaio do percurso existente das sete ferramentas.
A cópia usa a cena normal, com Main e perfil de mineração fixados por SHA-256.
Cada atualização do percurso aguarda o desenho real e escreve o frame observado,
foco, região, piso, direção, fase, família, nível, célula, HUD, estado do contato
e marcas. O testador usa o MovieWriter para registrar as imagens do próprio
viewport a 1× e associa o vídeo à linha temporal.

Os scripts preparados passaram em `--check-only` no Godot
4.7.2. A preparação usou o espelho privado do controlador atual e o
perfil publicado nessa cópia. A captura gráfica começa após as dependências
e a seleção da candidata final.

## Sequência da revisão

1. Executar o percurso contínuo conhecido, a 30, 60 e 144 Hz. A rota
   reúne o plantio, a rega, a caminhada por bordas, a boia, recolha, rede e
   espada. Conferir troca de slot durante ação, pause, retomada, cancelamento
   e energia/itens. Anotar direções e níveis efetivamente usados no índice.
2. Acrescentar o trecho de mina já exercitado pela campanha real, incluindo
   entrada, contato e retorno em um único percurso. Conferir preparação,
   impacto, recolhimento, troca e repouso nos casos das oito vistas que
   faltarem no percurso anterior. Os quatro níveis só se aplicam a famílias
   com variações visuais. Comparar a ordem de mira, camada do metal e corpo.
3. Reproduzir lado leste/oeste com dano recebido, cifra, barra de HP e outro
   inimigo sobrevivente. Repetir com o aviso de quebra ainda ativo, incluindo
   960×540 e 640×360, dois avisos e troca de tamanho. Na área de toque, confirmar
   joystick, pausa, troca e Continuar pelos ensaios dedicados.
4. Reunir vídeos, originais, timestamps, pinos de fonte e matriz de entradas.
   Revisar anatomia, mãos, mira e legibilidade a 1×. Marcar execução com foco
   perdido como inválida e guardar o recibo. Conferir a locomoção contínua e
   as transições em janela antes de aceitar o cartão.

O trecho de mina, as variações de nível e a janela compacta completam a
cobertura depois da captura do percurso base. O [roteiro de lacunas](../gate_gap_audit01.md)
guarda os comparadores e pontos de controle de cada trecho.

## Execução do percurso base

O [preparador](prepare_joint_capture01.py) recebe um espelho privado já
importado, com o perfil instalado pelo carregador normal. Rode com uma área de
trabalho livre. O MovieWriter usa caminho absoluto de saída e o mesmo FPS nas
atualizações da rota.

~~~powershell
python -B prepare_joint_capture01.py --stage $mirror --main-sha256 $mainSha --profile-sha256 $profileSha
& $godot --path $mirror --write-movie $video --fixed-fps 60 --script res://tests/test_joint_tool_route_capture01.gd -- --rate=60 --evidence-root=res://test-results/joint_capture_60
~~~

O roteiro grava `native_timeline01.jsonl` e `report01.json`. Os carimbos
`observed_frame` e `time` ligam os frames efetivamente desenhados aos passos
do simulador. Examine foco, direção, perfil e sinais da transação antes de usar
a gravação como prova.
