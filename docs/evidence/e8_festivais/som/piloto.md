# O som do Correio de Volta

[Ouça uma rodada na praça](mesa.ogg) ou [a composição completa](dois_enderecos.ogg). A rodada foi gravada pela saída interna da candidata do BL-107, com a chuva de primavera, música em 50% e efeitos em 70%. O silêncio de meio segundo no começo corresponde à simulação de perda de foco. Depois dele, a primeira carta volta à mão. Seguem-se seis entregas, a impressão da marca e o recebimento do postal. O arquivo de demonstração conserva o volume do jogo.

## Lugares e gestos

[Dois endereços](README.md) é uma composição original de 56 s. A harpa e a flauta baixo repartem a frase de ré, lá e fá sustenido que abre a música de Lunavale. A partitura, os créditos das notas acústicas CC0 e a medição da emenda estão no [estudo anterior](README.md). O arquivo importado é o mesmo estudado, com repetição habilitada no Godot.

Em 4 de primavera, a música da praça começa às 10h. Ir até a banca, conversar com as pessoas e jogar conserva o mesmo compasso. A música do vale descansa quando a da praça atinge o nível pleno. Ao sair ou às 16h, ela retorna em uma passagem de 680 ms. Voltar no meio da passagem inverte o movimento a partir do ponto atual. O tema da festa deixa a memória quando a passagem termina. O som da chuva recua 3,9 dB durante o Correio. A música cai a 78% durante a triagem e a 44% ao ler a carta. Na visita a Célia, a redução se aplica à música da casa.

| O que se vê | O que se ouve |
| --- | --- |
| Virar uma carta | A folha se curva e volta a ficar plana. Há três tomadas com rigidez e duração diferentes. |
| Acertar o malote | O papel desliza, encosta na madeira e se acomoda. Há duas tomadas. |
| Receber a carta de volta | A borda bate primeiro. A folha se solta e raspa no tecido ao recuar. Há duas tomadas. |
| Escolher o carimbo | Contato seco com a mesa e uma separação breve da borracha. A marca aciona o som ao atingir o papel. |
| Comprar na banca | A bolsa abre e a moeda bate no balcão. A confirmação depende da compra salva. |
| Receber o postal | A folha grossa desliza para dentro do álbum, seguido pelo contato da capa. |
| Escrever, enviar ou guardar | Dois ritmos de traço para a escrita. Na entrega há dobra, deslizamento e contato dentro da caixa. Ao guardar, a gaveta corre na guia e fecha. |
| Sentar com Célia | Duas canecas de tamanhos distintos pousam na madeira. A colher toca a borda uma ou duas vezes, conforme a resposta. Escolher café puro mantém o silêncio. |

Os 17 WAV somam 369.870 bytes e o Ogg ocupa 530.571 bytes. O jogo usa quatro vozes de efeitos compartilhadas com o restante da campanha. O [gerador de materiais](gestos.py) calcula as fricções, ressonâncias e contatos antes da importação. Os [arquivos de produção](../../../../assets/audio/festivals/) são PCM mono de 16 bits a 32 kHz e música estéreo em Vorbis. Os efeitos são inteiramente sintetizados. [Medidas de cada tomada](gestos.json).

## O que foi verificado

O [teste do misturador](../../../../tests/test_festival_audio.gd) passou nas [280 verificações](piloto.json) com Godot 4.7.2 em Windows. Inclui abertura, região, encerramento, nova edição, título, mina, ganho independente dos canais, conversas, carta particular, alternância de tomadas, avanço da frase e 24 saídas e retornos. Música e efeitos em zero, volume geral em zero e perda de foco produziram amostras exatamente nulas depois da drenagem do dispositivo. A frase voltou do ponto de pausa e nenhum efeito interrompido voltou a tocar. A sobreposição de quatro gestos com música e chuva no volume máximo atingiu pico de 0,41. A primeira entrada custou 3,19 ms, o percentil 95 nas entradas seguintes foi 0,48 ms. A atualização da transição levou 8 µs no percentil 95. Esses tempos medem o trabalho do controlador de áudio nesta máquina.

A [visita renderizada](provar_visita.gd) aciona os controles da campanha em uma área de trabalho privada com perfil descartável e dispositivo silencioso. A [análise](conferir_visita.py) busca cada forma de onda no sinal final, com a música e a chuva tocando. Foram 23 verificações funcionais e 17 gestos identificados por rodada. A menor correlação entre a tomada e a mistura foi 0,8968. A [medição](visitas.json) vem de uma RTX 3060 Ti em 960 × 540. O quadro mais lento foi incluído porque a média pode ocultar uma pausa.

| Limite de quadros | Média medida | Quadros observados | Percentil 95 | Mais lento | Gestos no sinal |
| --- | --- | --- | --- | --- | --- |
| 30 | 30,0 FPS | 273 | 33,36 ms | 33,52 ms | 17 de 17 |
| 60 | 60,0 FPS | 539 | 16,68 ms | 18,84 ms | 17 de 17 |
| 120 | 120,0 FPS | 1.068 | 8,36 ms | 19,16 ms | 17 de 17 |

Na primeira execução a 60 FPS, perder o foco apenas 50 ms depois de acionar uma carta interrompeu a tomada antes que pudéssemos identificá-la. Registramos 16 de 17 nessa condição. O teste atual aguarda 170 ms, ainda antes da devolução, para comprovar também a reprodução da folha. A perda de foco é uma notificação simulada. A captura digital não mede latência até o alto-falante. As rodadas cobrem os sons da mesa e da entrega. O teste isolado cobre todas as tomadas, inclusive as da banca e da casa. Não houve avaliação auditiva humana nem medição em aparelho móvel.

O [inventário de distribuição](../../../../tests/test_festival_inventory.gd) confere os 18 recursos pelo grafo da cena normal. No momento da medição, a candidata estava separada da distribuição. O integrador deve executar esse teste ao alterar a cena normal. Para repetir a visita na distribuição, acrescente `release` depois do limite de quadros no comando de captura. O custo anterior de sintetizar a música cotidiana no início da partida pertence à revisão de desempenho do BL-109.08.

## Reproduzir

A partir da raiz do projeto, use o executável do Godot em `$godot`. A análise precisa de Python com NumPy e SciPy. O executor gráfico de Windows usa pywin32.

```powershell
$s = 'docs/evidence/e8_festivais/som'
$tmp = Join-Path $env:TEMP ('luna-audio-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $tmp | Out-Null
python -X utf8 "$s/gestos.py" "$tmp/efeitos" "$tmp/gestos.json"
$perfil = $env:APPDATA
$saida = $env:LUNA_SOM_TEMP
try {
    $env:APPDATA = $tmp
    $env:LUNA_SOM_TEMP = $tmp
    & $godot --headless --audio-driver Dummy --path . --script res://tests/test_festival_audio.gd
} finally {
    $env:APPDATA = $perfil
    $env:LUNA_SOM_TEMP = $saida
}
foreach ($hz in 30,60,120) {
    python -X utf8 docs/evidence/e8_festivais/base/capturar_windows.py $godot "res://$s/provar_visita.gd" "$tmp/$hz" $hz
}
python -X utf8 "$s/conferir_visita.py" "$tmp/visitas.json" "$tmp/30" "$tmp/60" "$tmp/120"
```
