# A mata, o pomar e as margens do vale

O jogador que desce da fazenda para a vila deve reconhecer que saiu do pomar, mesmo que esteja longe de uma placa. Trabalhamos as diferenças de porte, folhagem, cor e espaçamento como parte da geografia. Na mata aparecem clareiras entre copas altas. Perto das casas, a vegetação acompanha os muros e deixa à vista os acessos. O lago tem margens suaves, plantas baixas e espaços de pesca. No brejo as raízes e os juncos se destacam. Em Pedra Clara a vegetação cede espaço aos patamares de rocha.

**[Corte, queda e coleta no jogo](validacao/madeira.mp4)** · **[Vento na praça](validacao/vento.mp4)** · **[Artes originais e instruções de criação](originais/)**

## O que mudou no mapa

A comparação usa a mesma história no dia 1, em duas implementações da cena. A primeira contém os festivais publicados antes da reambientação. A segunda contém terreno, casario, vegetação e luz. Cada número de cobertura representa a fração da área do mapa ocupada pela silhueta de alguma árvore na imagem vista de cima. As partes sobrepostas contam uma vez. O total de árvores inclui copas que avançam sobre as bordas. O número de troncos cortáveis refere-se à madeira que pode ser obtida dentro do mapa.

| Região | Cobertura antes | Cobertura agora | Árvores antes → agora | Troncos cortáveis antes → agora |
| --- | ---: | ---: | ---: | ---: |
| Fazenda | 6,4% | 30,5% | 13 → 126 | 9 → 66 |
| Praça | 4,7% | 41,7% | 10 → 149 | 0 → 0 |
| Mata | 30,6% | 60,3% | 76 → 195 | 67 → 132 |
| Verdelume | 27,0% | 54,9% | 72 → 187 | 64 → 118 |
| Lago | 5,8% | 30,9% | 12 → 114 | 8 → 66 |
| Brejo | 5,4% | 32,0% | 12 → 120 | 8 → 72 |
| Pedra Clara | 4,6% | 23,9% | 8 → 111 | 0 → 0 |

O [levantamento de espaço](validacao/espacos.json) registra cada região e as três plantas possíveis da fazenda conforme a casa cresce. Todos os alvos antigos continuaram acessíveis na malha de 8 px. Seis regiões mantêm 100% do solo transitável na mesma área contínua. Em Pedra Clara, a fração medida passou de 99,975% a 99,972%. A diferença é de arredondamento da amostragem em torno de obstáculos. A entrada do santuário do eco tem sobreposição de 0,2% com uma copa. Na praça a sobreposição da porta do correio caiu de 21,1% para zero.

A fazenda inicial oferecia 1.266 células cultiváveis. Dessas, 38 agora abrigam troncos removíveis. O projeto preserva o plantio nas células já ocupadas por canteiros, aspersores ou mudas do jogador ao carregar uma história antiga. Os identificadores antigos de madeira e coleta permanecem válidos. Um recurso na praça mudou de posição para acomodar o casario. A reserva das últimas árvores para corte respeita as regiões que já permitem madeira. Árvores de passeio na praça, no povoado da pedreira e espécies ornamentais mantêm o papel de jardim. O ensaio repete a análise nas duas ampliações da casa. Nesta etapa externa, as plantas dos 32 interiores, os 12 andares amostrados da Aurora e os 12 do Abismo permaneceram iguais aos anteriores.

## Desenho e movimento

Partimos dos [estudos de cada região](../estudos/) e produzimos catorze pranchas próprias. As pranchas incluem árvores altas e largas, jovens, troncos tortos e bifurcados, copas quase vistas do alto, raízes alagadas, agulhas, flores, macieiras com frutos, plantas de inverno, mudas e coleta. Veja [as copas](copas.png), [o pomar](pomar.png), [as margens](ribeira.png), [os canteiros](canteiros.png) e [o inverno](geada.png). A biblioteca tem 100 formas desenhadas e 220 texturas com suas variações. A contagem inclui estados de uma mesma planta, itens, brotos e tocos.

O desenho dos agrupamentos está em [ruas.gd](ensaio/ruas.gd). O [planejador](ensaio/plantas.gd) protege caminhos, soleiras, muros, festival, pontos de coleta e áreas das casas. Usa a [planta de ruas pintada](../terreno/planos/) e os [pátios](../casario/quadras.json). A distribuição final fica gravada no projeto. A abertura do mapa lê esse arranjo e adapta a parte cultivada ao progresso salvo.

A paleta tem verde profundo nas sombras, tons quentes no alto e flores agrupadas onde há espaço para uma mancha de cor. A mudança de estação altera as espécies visíveis e a cor segundo a família. Várias copas ganham outro desenho no inverno. A macieira florida dá lugar à copa com frutos no período de colheita. Colher muda a árvore específica e o retorno das frutas segue o calendário existente.

O vento dobra a parte alta da árvore. A deformação se reduz à medida que chega à madeira. A passagem do personagem agita as plantas baixas próximas. Movimento reduzido desliga esses gestos. A luz usa o mesmo pé que a colisão, e o efeito de transparência acompanha os pixels da copa enquanto o jogador passa por trás dela. O caminho do esquilo sobe pela madeira de cada sprite, a partir da raiz. Os golpes do machado abrem a marca no tronco. A copa pivota no corte, o toco permanece preso ao chão e os itens podem ser recolhidos ao caminhar.

## O que foi conferido

- [Teste funcional e de desenho](validacao/verificacoes.json) com 40.089 verificações em 28 visitas, cobrindo as quatro estações em sete regiões. Compara máscaras de transparência, pés, entalhes, crescimento, frutos, células de coleta, plantio sobre progresso antigo, visibilidade e sobreposição. As 31.480 amostras de contato do esquilo incluem vento forte.
- [Percurso real de corte](validacao/queda.json) com três cliques de machado na árvore, queda, aparecimento da madeira e da bolota no chão e recolhimento por aproximação. A prova prepara a ferramenta no inventário e a posição de partida. O filme usa o recorte da imagem renderizada pela Godot a 30 quadros por segundo e oculta os avisos de texto durante a captação.
- `test_e7_woodland` e `test_e7_tree_occlusion` passaram com a nova paisagem e com a base anterior. Há um cenário de regressão específico para o esquilo que encontra uma árvore sem dados de tronco, caso de conteúdo antigo.
- [Comparação de plantas do mundo](comparar.py) e amostragem das regiões pelo próprio [inventário da Godot](inventario.gd). A resolução da malha espacial limita a precisão a 8 px. Fluxos de missão e visitas prolongadas requerem as jornadas da campanha.

## Como reproduzir

Na raiz do projeto, use Godot 4.7.2 e Python com Pillow, NumPy e SciPy. O perfil segue em pasta temporária. Os comandos abaixo usam o PowerShell.

```powershell
$g = (Get-Command Godot_v4.7.2-stable_win64_console.exe).Source
$v = 'docs/evidence/e8_festivais/paisagem/vegetacao'
$root = Join-Path $env:TEMP ([Guid]::NewGuid().ToString('N'))
$profile = Join-Path $root 'perfil'
New-Item -ItemType Directory -Force $profile | Out-Null
$old = $env:APPDATA
$env:APPDATA = $profile
$env:LUNAVALE_E8_PROFILE = $profile
try {
    foreach ($mode in 'before','light') {
        $out = Join-Path $root $mode
        New-Item -ItemType Directory -Force $out | Out-Null
        $env:LUNAVALE_E8_OUTPUT = $out
        & $g --headless --path . --fixed-fps 60 --script "res://$v/inventario.gd" -- "--candidate=$mode" --homes
        python "$v/ensaiar.py" $g "$root/regressao-$mode" --mode $mode
    }
    & $g --headless --path . --fixed-fps 60 --script res://tests/test_landscape_vegetation.gd -- --candidate=light
    python "$v/comparar.py" "$root/before/inventario.json" "$root/light/inventario.json" "$root/espacos.json"
} finally {
    $env:APPDATA = $old
    Remove-Item Env:LUNAVALE_E8_PROFILE,Env:LUNAVALE_E8_OUTPUT -ErrorAction SilentlyContinue
}
$p = 'docs/evidence/e8_festivais/base/capturar_windows.py'
python $p $g "res://$v/movimento.gd" "$root/filmes"
python $p --timeout 600 $g "res://$v/medir.gd" "$root/custo"
python "$v/resultados.py" "$root/custo/quadros.json" "$root/custo/resumo.json"
```

Para refazer apenas o arranjo, execute `montar.gd` para gerar o protótipo e depois `ensaio/mostrar.gd -- --sites=town,forest,grove,marsh,stone,lake,farm` no mesmo perfil isolado. Execute `registrar.py` com a pasta de saída e `assets/art/landscape/vegetation/`. Para refazer também as texturas de distribuição, use `montar.gd -- --output=res://assets/art/landscape/vegetation/` e reimporte o projeto no editor. Os originais e o compilador permitem repetir a preparação sem gerar novas artes.

## Custo durante as caminhadas

A cena com árvores pequenas e a versão com a nova vegetação percorrem as mesmas posições por comando de movimento. Terreno e casas são compartilhados. Em cada rodada percorremos as sete regiões em quatro passagens, alternando a ordem com e sem a alteração. O teste despreza os 35 quadros iniciais e conserva 180 por região, passagem e modalidade. Ao todo registra 2.520 quadros de cada versão. O ensaio usa o renderizador Compatibility numa GeForce RTX 3060 Ti sob Windows.

Compare [o ensaio inicial](validacao/quadros-a.json) com [o ensaio final](validacao/quadros-b.json). No primeiro, o percentil 95 do tempo total variou entre 4,85 e 7,99 ms nas caminhadas com a nova vegetação. Em seguida reunimos 113 imagens de plantas baixas num atlas de 768 × 455 px, passamos a desenhar apenas os canteiros próximos da câmera e retiramos o desenho da folhagem rasteira antiga. A sombra fica sob responsabilidade da iluminação nova. As formas de flexão das copas são compartilhadas e as máscaras usadas na transparência vêm gravadas em bits.

No ensaio final, a média dos percentis 95 de cada par de passagens variou de 7,74 a 11,39 ms com a alteração e de 8,46 a 12,25 ms na cena de controle. Houve um quadro acima de 16,67 ms na versão nova e oito na de controle. Houve variação relevante de carga entre as passagens até na mesma versão. O resultado atesta a viabilidade do desenho neste computador, sem demonstrar um ganho de velocidade atribuível à vegetação. Entrar numa região e preparar o primeiro quadro frio têm custos maiores. Esses tempos aparecem separados nos registros. Os testes de dispositivos físicos continuam na frente de plataformas.
