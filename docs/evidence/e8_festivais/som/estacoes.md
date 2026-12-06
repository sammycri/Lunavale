# As festas pelo ouvido

O visitante pode reconhecer onde chegou antes de abrir a mesa. No viveiro, a flauta passa a frase para a kalimba. No lago, a gaita acompanha o casco até a corrente mudar. Na pedreira, três passos e duas batidas acompanham a roda. No brejo de inverno, a valsa tem um lugar vago que o violoncelo ocupa no último verso. O álbum conserva parte desses sons para quando a festa já acabou.

## Escutar e assistir

Os vídeos vêm do painel jogável. Cada escolha chegou pelo toque ou pelo arrasto no próprio jogo. O som foi capturado na saída do Godot com os volumes de uma partida nova. A [rodada do Correio](piloto.md) tem sua documentação própria.

| Festa | Filme da brincadeira | Música completa | O que ouvir |
| --- | --- | --- | --- |
| Varal das Estampas | [Estampar e desdobrar](filmes/linen.mp4) | [Avesso da folha](../../../../assets/audio/festivals/avesso_da_folha.ogg), 61,24 s | O ritmo em 6/8 sustenta a troca da flauta tenor com a kalimba. O contorno lá, si, ré volta do outro lado do pano como ré, si, lá. O rolo tem duas passagens. Os prendedores fecham em sequência. |
| Barquinhos do Remanso | [Desencalhar e pegar o vento](filmes/boats.mp4) | [Vento de través](../../../../assets/audio/festivals/vento_de_traves.ogg), 66,01 s | Gaita, violino, cordas dedilhadas e tambor de aro dão dois pulsos largos ao compasso. A gaita passa a melodia ao violino na rajada. Os golpes do tambor cessam entre duas rajadas. A areia prende a quilha e a água reaparece quando o barco se solta. |
| Cantoria da Pedreira | [Responder e inventar uma frase](filmes/stones.mp4) | [A pedra rachada](../../../../assets/audio/festivals/a_pedra_rachada.ogg), 73,56 s | O balafon chama, o clarinete responde. A pedra fendida tem duas ressonâncias próximas. Ao começar a brincadeira, a música recua para que se ouçam as lajes e a pausa. Ela retoma no mesmo compasso ao terminar. |
| Noite dos Caldos | [Guardar o terceiro lugar para Joana](filmes/broth.mp4) | [A última concha](../../../../assets/audio/festivals/a_ultima_concha.ogg), 70,22 s | Piano e clarinete em três tempos. O violoncelo responde ao piano quando a cadeira vazia passa a ter dona. Devolver caldo à panela produz um som mais grave. Na primeira edição, a madeira do banco cede quando Joana se senta. No ano seguinte ela já está sentada. |

As quatro composições derivam de um gesto do vale. No varal e no brejo, ré, lá e fá sustenido aparecem inteiros. No lago, a figura sobe para sol, ré e si. Na pedreira, fá natural muda o caráter da chamada, e só o fecho recupera o fá sustenido. Cada frase está escrita com pausas, duração, dinâmica, articulação e posição no conjunto. São 1.443 ataques instrumentais nos quatro temas. Os [dados das partituras](partituras.json) incluem andamento, compassos, entrada de cada seção, notas usadas, níveis e versão final.

## O lugar, a mesa e a lembrança

Cada novo tema se ouve na região da festa, do momento em que abre até o horário de fechamento. Entrar na banca, falar com alguém ou receber a obra mantém a posição musical. A passagem entre o tema do vale e o da festa dura 680 ms. Mudar de ideia durante a passagem permite voltar à frase ainda em curso. A conversa de reencontro no dia seguinte preserva a música da casa ou da rua.

O [som do próprio lugar](ar.json) só aparece ao chegar perto da mesa ou da banca. O ganho é pleno até 100 pixels do ponto mais próximo e cai suavemente até 380 pixels. Folhagem e tecido solto, marolas no píer, ar na cavidade da rocha e a fervura com pequenas crepitações do fogo têm ciclos de 16,9 a 21,7 segundos, independentes da música. Ao se afastar, a reprodução descansa. A opção de efeitos controla essa camada. A opção de música controla a partitura. As falas deixam o ambiente mais quieto. Perder o foco pausa música e ambiente e encerra os gestos em curso.

| Gesto | Regra da cena |
| --- | --- |
| Manusear, comprar, receber | A banca usa seu próprio material. O pagamento mistura uma moeda ao gesto de entregar o item. O som do prêmio depende do resultado confirmado pelo salvamento. O convite usa a folha de papel do Correio. |
| Folha, rolo, tecido e pregador | A duração do rolamento acompanha as duas passagens da madeira. Movimento reduzido usa tomadas curtas para o rolo, o desdobrar e o prendedor. O álbum abre o tecido. |
| Largar, mudar a vela, passar, encalhar, soltar e atracar | Duas mudanças de vela no mesmo quadro formam uma só puxada. Passar pela boia nesse quadro conserva o segundo contato. Ao rever a rota no álbum, só soam as boias alcançadas na obra salva. O cais soa na chegada. |
| Lajes e sino | A funda é ré, a clara é lá, a fendida é fá com duas ressonâncias próximas. Os impactos têm separação de 580 ms e terminam antes do tempo seguinte. A pausa não emite impacto. A partitura cai até o limite de −100 dB em 75 ms, incluindo na escuta em casa. O sino só participa quando o visitante comprou a peça. O álbum conserva o ritmo mesmo com movimento reduzido. |
| Caneca, concha, devolução, cobertura e banco | O som da cerâmica entra quando se coloca o recipiente. A última entrega do primeiro ano acrescenta a madeira do banco. A lembrança reproduz o número de medidas da receita salva e o contato da cobertura. No movimento reduzido há uma única entrega, assim como há uma única chegada no barco. |
| Quatro encontros anteriores | A Feira do Retorno tem o vime da cesta ao erguer e a madeira da banca ao pousar. Na Noite das Luzes, a chama se acende junto do vidro. A pescaria conserva o som de captura. Na Vigília, o caderno abre antes da espera e o lápis só risca quando a observação termina. Nas Raízes, ouvem-se a muda recebida e a terra comprimida. O transporte de 410 ms da cesta e da muda tem contato final próprio e versão curta. |

O [controlador](../../../../scripts/festivals/sound.gd) mantém no máximo um tema e um ambiente de festa carregados. O ambiente usa um único tocador adicional compartilhado pelos quatro lugares. Os 72 WAV, incluindo os 17 do Correio, usam as quatro vozes de efeitos já existentes na campanha. Os arquivos são abertos no primeiro uso e guardados durante o dia. O registro de tomadas é limpo ao mudar de data. Os nove Ogg e 72 WAV ocupam 4.656.771 bytes de arquivos-fonte, sem contar as instruções de importação. Os sons dos materiais são modelos físicos originais de atrito, ressonâncias, contato e pequenas bolsas de ar na água. A síntese ocorre na preparação dos arquivos.

## Evidências e limites

- As [filmagens](filmes.json) somam 3.112 quadros em 704 × 448. O [Movie Maker do Godot](https://docs.godotengine.org/en/stable/tutorials/animation/creating_movies.html) gerou os quadros e o sinal estéreo a 48 kHz no mesmo relógio a 30 FPS. Os resultados das quatro brincadeiras coincidem com a [primeira prova de interação](../jogos/README.md). Dez imagens de inspeção são idênticas pixel a pixel. As quatro da mesa dos caldos preservaram de 99,13% a 99,83% dos pixels, com neve animada. Essa captação usa tempo simulado. A taxa de saída do filme não é medida de desempenho em tempo real.
- Identificamos **68 contatos de 68 esperados** no sinal misturado, com correlação mínima de 0,7465. São 6 no varal, 27 no barco, 15 nas lajes e 20 nos caldos. A vela mudou duas vezes no quadro 66. Nessa situação só uma puxada deve soar. A ocorrência da onda ficou entre 1,40 e 10,73 ms depois do quadro de referência. Todos os contatos também foram confirmados nos [MP4 já codificados](codificacao.json). Esse intervalo mede o relógio digital da captura. Ele não inclui teclado, dispositivo físico ou alto-falante.
- O [teste do som](../../../../tests/test_festival_audio.gd) passou nas [542 verificações](misturador.json), incluindo todas as tomadas, sobreposição de vozes, níveis e silêncio. A [prova dos lugares](../../../../tests/test_festival_place_audio.gd) passou nas [369 verificações da candidata](lugares.json). Ela usa a cena de distribuição com datas e posições preparadas em perfil isolado. Exercita abertura, chegada, afastamento, mudo, perda de foco, conversa, lançamento, escuta no álbum e os quatro encontros anteriores. Verifica as obras em 30, 60 e 120 atualizações por segundo, incluindo movimento reduzido. O controle independente dos canais e a perda de foco foram medidos no sinal final. As janelas de mudo contêm somente zeros depois da drenagem. O [resultado posterior no calendário normal](calendario.json) registra o mesmo teste com as datas já liberadas.
- Na candidata, o maior percentil 95 para carregar uma festa após a primeira visita foi 1,59 ms em 18 retornos por lugar. A atualização do controlador durante movimento levou até 17 µs no percentil 95. O estado parado chegou a 3 µs. São tempos do controlador nesta máquina, separados do desenho do jogo. O [teste dos ciclos](ciclos.json) percorreu duas emendas completas dos nove recursos importados com blocos de 512 amostras a 44,1 kHz. Os dois trechos em torno da emenda tiveram correlação de pelo menos 0,9924. Não houve blocos perdidos, saturação ou amostras não finitas. O maior percentil 95 do tempo de decodificação por bloco foi 28 µs.
- Os testes das quatro brincadeiras passaram 4.423 verificações. Os das páginas do álbum passaram 5.313. A [conferência do inventário](../../../../tests/test_festival_inventory.gd) passou 756 verificações no momento da integração, incluindo as referências a todos os sons. A [reconstrução](reconstrucao.json) produziu os **63 novos arquivos idênticos byte a byte** em uma pasta limpa. A reprodução da versão anterior de *Dois endereços* está registrada no [piloto](piloto.md).
- As medidas usam Windows, Godot 4.7.2, dispositivo de áudio silencioso e, nos filmes, RTX 3060 Ti em área de trabalho privada. Não houve escuta humana, saída em aparelho físico nem medição de latência de Bluetooth. A estética musical e o conforto durante partidas longas continuam sujeitos ao ouvido do jogador.

## Partituras, créditos e reconstrução

[Varal](varal.py), [lago](remanso.py), [pedreira](pedreira.py) e [caldos](caldos.py) contêm as partes escritas para cada instrumento. O [conjunto](tessitura.py) preserva os ataques, modula a pressão no sopro e evita cortar a primeira nota na emenda. A sala é calculada antes da distribuição. As faixas têm níveis integrados de −24,7 a −24,6 LUFS, próximos da música comum do vale. [Gestos das mesas](oficios_som.py), [gestos antigos](tradicoes.py) e [ambientes](ar.py) são modelados localmente.

As 85 notas acústicas isoladas são da [Versilian Community Sample Library](https://github.com/sgossner/VCSL/blob/c1ea7bcc3c7309650ab0da9d15c9cd1fbc4a4c7e/LICENSE) e da [Versilian Studios Chamber Orchestra 2 Community Edition](https://github.com/sgossner/VSCO-2-CE/blob/440300901dfe9275fd84e0b7763af1f8443ae62e/LICENSE), ambas em CC0. O [manifesto](origens_estacoes.json) identifica repositório, revisão, caminho, identificador do arquivo e SHA-256. O jogo distribui as composições prontas. Não há gravações dos jogos de referência na música ou nos efeitos. A conexão com os repositórios é necessária somente para preparar uma nova biblioteca de notas para o estúdio.

Para repetir a produção no Windows, defina `$godot` como o executável Godot 4.7.2. As ferramentas do estúdio usam Python, NumPy, SciPy, SoundFile, Pillow e FFmpeg com libvorbis. O executor gráfico usa pywin32. Execute na raiz do projeto.

```powershell
$s = 'docs/evidence/e8_festivais/som'
$tmp = Join-Path $env:TEMP ('lunavale-musica-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $tmp | Out-Null
python -X utf8 "$s/preparar_notas.py" "$tmp/notas" --estacoes
python -X utf8 "$s/reconstruir.py" "$tmp/notas" "$tmp/originais"
python -X utf8 "$s/registrar.py" --check

$names = 'APPDATA', 'LUNAVALE_E8_PROFILE', 'LUNAVALE_E8_OUTPUT', 'LUNA_SOM_TEMP'
$old = @{}
foreach ($key in $names) { $old[$key] = [Environment]::GetEnvironmentVariable($key) }
try {
    foreach ($key in $names) { [Environment]::SetEnvironmentVariable($key, $tmp) }
    foreach ($test in 'test_festival_audio', 'test_festival_place_audio', 'test_festival_inventory', 'test_festival_pages', 'e8_craft_activity_test') {
        & $godot --headless --audio-driver Dummy --path . --script "res://tests/$test.gd"
    }
    & $godot --headless --audio-driver Dummy --path . --script "res://$s/provar_ciclos.gd"
    python -X utf8 "$s/conferir_ciclos.py" "$tmp" "$tmp/analise.json"
} finally {
    foreach ($key in $names) { [Environment]::SetEnvironmentVariable($key, $old[$key]) }
}

foreach ($id in 'linen','boats','stones','broth') {
    python -X utf8 docs/evidence/e8_festivais/base/capturar_windows.py --movie 30 $godot "res://$s/gravar_mesa.gd" "$tmp/captura/$id" $id
}
python -X utf8 "$s/montar_filmes.py" "$tmp/captura" "$tmp/filmes" "$tmp/filmes.json" --encode
python -X utf8 "$s/conferir_filmes.py"
```
