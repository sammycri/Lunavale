# Quatro tradições do vale

A mesa da Feira do Retorno agora fica debaixo de uma lona listrada. Dali se veem as três bancas que vão receber as cestas. No lago, o clarão percorre as lanternas até chegar à água onde a linha pode cair. Na vigília, quem sai da marca vê o inseto se esconder. No inverno, as três mudas saem de uma pequena estufa de vidro e chegam aos caixotes do poço com folhas diferentes.

O [filme das quatro visitas](visita/gestos.mp4) reúne 36,7 segundos da campanha de distribuição, com as mãos, objetos e resultados em movimento. Os cortes correspondem às ações registradas no [índice do filme](visita/filme.json). A gravação tem 550 quadros de 960 × 540 px a 15 quadros por segundo, sem som. O jogo foi simulado a 60 passos por segundo. Os deslocamentos entre as ações ficaram de fora da montagem. O [itinerário](visita/visita.json) guarda posição, hora, tela aberta e existência do recibo em cada tomada.

| Festa | A rua | A mesa | O gesto | O resultado |
| --- | --- | --- | --- | --- |
| Feira do Retorno | [Estrada da fazenda](visita/01_return_fair_entrada.webp) | [Escolher a cesta pela alça](visita/03_return_fair_convite.webp) | [Levar os morangos](visita/04_return_fair_retirada.webp) | [As três colheitas](visita/08_return_fair_registro.webp) |
| Noite das Luzes | [Entrada do píer](visita/10_light_night_posto.webp) | [Pavio e lanterna de papel](visita/11_light_night_convite.webp) | [A boia no reflexo](visita/13_light_night_boia.webp) | [Pescaria registrada](visita/15_light_night_registro.webp) |
| Vigília do Brejo | [Mesa do caderno](visita/17_marsh_vigil_posto.webp) | [Desenhos a lápis](visita/18_marsh_vigil_convite.webp) | [Esperar a libélula](visita/20_marsh_vigil_acao3.webp) | [As três espécies em cor](visita/23_marsh_vigil_registro.webp) |
| Celebração das Raízes | [Estufa na praça](visita/25_root_celebration_posto.webp) | [Muda com torrão](visita/26_root_celebration_convite.webp) | [Plantar no viveiro](visita/29_root_celebration_acao1.webp) | [Mudas para os jardins](visita/31_root_celebration_registro.webp) |

## Rua e gesto

Cada festa ganha uma placa na entrada oeste. No lago e no brejo, há uma segunda indicação no caminho até a água. A placa traz uma seta e o símbolo da atividade. O nome aparece quando o visitante se aproxima. Os balcões entram no desenho da cena de acordo com a altura dos pés e esmaecem quando encobrem uma pessoa. No inverno, o carrinho foi recuado para deixar livre a vista da banca de pães. Na vigília, a marca está sob os pés e o inseto surge no junco à frente. Os dois têm o mesmo desenho.

A [apresentação na rua](../../../../scripts/festivals/tradition_street.gd) acompanha os marcadores já guardados pela campanha. As cestas vão da mesa à mão e da mão à bancada, com mudança de posição ao andar e virar. O protagonista leva as mudas que ainda restam. Ao plantar, o torrão entra na terra e a folha conserva seu tamanho. A duração da observação continua em 1,6 segundo, com o raio de interrupção original. O brilho da água fica dentro da área de pesca válida. A opção de efeitos reduzidos conserva as luzes, as marcas e o estado de cada objeto, suprimindo o balanço decorativo.

Mantivemos os pontos de interação, áreas de passagem, datas, horários, valores e recibos originais. A montagem é temporária. Os móveis conservam a passagem livre que já existia nessas quatro atividades. Quando a festa fecha, eles saem do cenário. O retorno à mesa durante a festa mostra o progresso atual, inclusive depois de carregar. Os [painéis](../../../../scripts/festivals/tradition_board.gd) usam as escolhas da campanha e suspendem o relógio durante a leitura. Os gestos das [ilustrações](../../../../scripts/festivals/tradition_picture.gd) demonstram o uso antes da escolha. A confirmação continua sob controle do visitante.

## Arte e leitura

Oito estudos gerados com a ferramenta de ilustração integrada, a partir de [descrições originais](originais), deram origem a sete folhas usadas no jogo. O primeiro estudo do braço encobria a colheita vizinha. A segunda folha, com os braços inteiros e quatro posições de mão, permite acertar o contato com a alça, o pavio, o lápis e o torrão. Os [recortes do ateliê](../atelier/atlas.json) incluem os objetos sob as chaves `trad_*` e `old_backdrops`. A [auditoria da arte](arte.json) registra 33 regiões, 511.616 bytes em PNG e 1.941.504 bytes em RGBA. As imagens, a paleta e as máscaras foram recompostas pelo [verificador do ateliê](../atelier/auditar.py). Nenhum objeto das partidas de referência foi incorporado.

Na janela de 392 × 208 px, a legenda cabe em uma linha e a data cede espaço à ilustração. Os [nabos](visita/return_fair_compacta.webp), a [lanterna](visita/light_night_compacta.webp), o [caderno](visita/marsh_vigil_compacta.webp) e as [mudas](visita/root_celebration_compacta.webp) foram capturados com texto ampliado e efeitos reduzidos. O nome completo de cada ação continua disponível para os recursos de acessibilidade.

## O que passou na campanha

- Os [quatro percursos históricos](percursos.json) foram repetidos antes da revisão na RTX 3060 Ti. Depois da integração, o calendário e as quatro atividades passaram na cena de distribuição sem janela. São os mesmos 9.446 passos de simulação para as atividades. Os controles preservaram a recusa, a cesta errada, a retomada pelo menu, a linha recolhida cedo, a saída da marca, o plantio repetido, o ganho único e a edição seguinte. A verificação do calendário seleciona a festa pelo dia e a do mundo aceita as classes derivadas da expansão.
- Na [visita gráfica](registro.gd), uma só história percorreu as quatro festas a pé. A data avança pelo método de dormir, com a hora inicial preparada. A vara é obtida com Iara em conversa. Antes de confirmar, o jogador fecha cada painel e o abre de novo. Ao final, volta para examinar o resultado. Foram 16.073 passos simulados e 17.971 entradas. As 31 imagens da campanha e as quatro versões compactas passaram por [compressão sem perda](visita/quadros.json), com comparação dos pixels.
- O [teste de alcance](alcance.gd) conferiu a seleção e o efeito de E após [26 aproximações](visita/alcance.json), pela esquerda e pela direita dos quatro postos e das nove bancas ou marcas acionáveis. Foram 7.189 passos e 9.252 entradas. As lanternas do píer acendem a partir do primeiro posto. A pescaria usa o controle próprio da vara.
- O [ensaio de composição](paineis.gd) teve [3.802 verificações](visita/paineis.json), em 160 combinações de festa, progresso, texto e dimensão. Conferiu limites dos textos, separação da pintura e dos botões, quatro comparações de pixels com efeitos reduzidos e 16 sequências de controle, mouse, toque ou cancelamento. As entradas de dispositivos foram simuladas. A ação de teclado também foi exercitada na caminhada.

A parte social de BL-108.01 tem [um diagnóstico próprio](../narrativa/encontros.md). Os percursos acima verificam a interação com os objetos. A disputa da conversa de Célia com a mesa comunitária, as escolhas de Rony e as respostas anuais ficam com a frente de narrativa. A avaliação de descoberta e diversão por alguém que ainda não conhece os locais permanece aberta.

## Repetir em área de trabalho privada

Com a Godot 4.7.2, Python, pywin32 e as texturas importadas, executar na raiz do projeto. O [adaptador](../base/capturar_windows.py) usa perfil descartável e janela fora da área de trabalho da pessoa. Definir `$godot` com o executável local. O vídeo bruto requer cerca de 856 MB livres. O último comando usa Pillow e FFmpeg e recompõe os registros da pasta `visita`.

```powershell
$dir='docs/evidence/e8_festivais/tradicoes'
$run='docs/evidence/e8_festivais/base/capturar_windows.py'
$tmp=Join-Path $env:TEMP ([guid]::NewGuid().ToString())
python -X utf8 $run $godot "res://$dir/registro.gd" "$tmp/visita" --e3-preview --festival-calendar --film
python -X utf8 $run $godot "res://$dir/paineis.gd" "$tmp/paineis"
python -X utf8 $run $godot "res://$dir/alcance.gd" "$tmp/alcance" --e3-preview --festival-calendar
python -X utf8 "$dir/arquivo.py" "$tmp/visita" "$tmp/paineis" "$tmp/alcance"
```
