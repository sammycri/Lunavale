# BL-049 · Pose norte articulada da picareta

A corrida termina na orientação que o jogador usava. A ação inicia com o levantamento norte da picareta e articula dois braços na direção da pedra, sempre com as costas do personagem visíveis. Ao atingir o minério, as palmas acompanham dois pontos distintos do cabo original. A cabeça continua erguida. O quadril e os joelhos acompanham o alcance e as solas permanecem registradas ao piso.

Os recortes de cabeça, costas e pernas vêm das artes de Lunavale. O atlas novo contém as flexões e recortes de mangas, cotovelos, punhos e palmas. A picareta mantém o recorte e a escala originais, inclusive as quatro paletas. Os comandos do renderizador aplicam uma rotação rígida à ferramenta inteira. O método escolhe uma posição de impacto uma vez ao iniciar o golpe e reaproveita a mesma posição até a recuperação. [Implementação](../../../../scripts/vertical_slice_pickaxe_north.gd) · [Fonte do atlas](montar_partes.py)

## Ensaio da pedreira

A sonda entra pelo título, equipa a picareta e usa o clique da mira normal na Pedreira. Reproduz 48 gestos, com 32 na pedra 1×1 e no cobre 2×2 e 16 nas pedras 1×2 e 2×1. Em cada conjunto são testados os quatro materiais de picareta. Os retângulos carregam os respectivos mestres de arte em uma partida isolada. Em cada golpe, o verificador compara o raster de aço da ponta com a superfície do minério no quadro de 140 ms e exige o ponto dentro da célula selecionada.

A bancada gráfica em desktop isolado passou nos 48 casos. Cada passagem conferiu 16 instantes do gesto. As duas palmas desenhadas permaneceram a até um pixel dos pontos da haste. O recorte e o fator de escala da picareta corresponderam à pose de origem. No cobre 2×2 distante, o alcance máximo calculado entre ombro e mão ficou em 22,90 px no NE e 23,01 px no NO. O solver consumiu mediana de 3,176 ms nessa rodada. [Recibos do Godot](recibo-godot.txt)

As pranchas são composições do renderizador real em tamanho de jogo, com os atlas carregados pelo ResourceLoader. O contorno verde representa a célula selecionada. A validação de publicação usa a matriz integrada de todas as vistas. [Norte frontal](picareta-norte-frontal.png) · [1×1](picareta-norte-1x1.png) · [2×2 distante](picareta-norte-2x2.png) · [1×2](picareta-norte-1x2.png) · [2×1](picareta-norte-2x1.png)

[Sonda Godot](sonda.gd)

## Oclusão no norte frontal

A camada original sobrepunha a picareta e as mãos ao cabelo no norte frontal. A bancada seguinte apoiou as mãos na haste junto ao ombro, atrás da cabeça. A solução só se aplica quando os pés e a célula selecionada estão na mesma coluna e quando o verificador confirma a ponta na célula e pelo menos 14 pixels de aço visíveis. No controle da pedra 1×1, a haste permaneceu vertical, com 46 pixels de aço visíveis, e o ponto de contato passou em (1051,5; 584,5) nos quatro materiais.

O comparativo passou nos mesmos 48 golpes. As quatro pranchas diagonais permaneceram idênticas pixel a pixel nos 64 instantes comparados. O ajuste de camada está no delta sobre a primeira candidata. [Comparação a 4×](frontal-comparativo.png) · [Ciclo frontal a 1×](frontal-camada-ciclo.png) · [Recibos](recibo-frontal-camada.txt) · [Delta do ajuste](frontal_camada.patch)

Uma ampliação em execução sem janela totalizou 92 golpes, com posições frontais a 0 ou 14 px do centro para os quatro formatos. Todos conservaram o contato na célula. A camada lateral apareceu em 36 dos 48 frontais. Três posições junto ao limite direito da célula, em 2×2, 2×1 e 1×2, usaram a pose frontal anterior nos quatro materiais por exposição insuficiente da ponta na variante lateral. [Amostra frontal ampliada](recibo-frontal-camada-extensao.txt)

## Continuidade do torso inclinado

A revisão do render detectou faixas transparentes atravessando a roupa na aproximação distante. O gerador agora percorre cada linha de destino e calcula a linha correspondente do recorte original. As 150 lacunas em 60 das 75 poses foram eliminadas e as 75 solas ficaram idênticas pixel a pixel. A GPU em desktop isolado repetiu os 92 golpes com o atlas corrigido, todos com contato na célula. A importação da Godot terminou com sucesso para o atlas corporal de SHA-256 `5ccc08f352d734cc3c3738efd974a55ea15307c7a549110ae852056ee9a0227a`. [Antes e depois a 1×](torso-linhas-1x.png) · [Recibos após o reparo](recibo-torso-linhas.txt)

## Reprodução

Para repetir em PowerShell com o perfil de jogo separado, abra a pasta principal de Lunavale e informe o executável de console do Godot.

```powershell
$profileRoot = Join-Path ([IO.Path]::GetTempPath()) ("lunavale-north-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $profileRoot | Out-Null
$env:APPDATA = $profileRoot
$env:LUNAVALE_E5_PERF_PROFILE = $profileRoot
& $godot --headless --path . --script res://docs/evidence/e5_bl049_cardinal/picareta_norte_pose/sonda.gd -- --e3-preview --e5-playtest=campanha-a
```
