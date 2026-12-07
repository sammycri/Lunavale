# O som do lugar

As festas já provavam que a distância, o material e o silêncio ajudam a reconhecer um lugar. Na campanha comum, encontramos três texturas de quatro segundos na mesma mistura, para chuva, vento e mina. Na primeira abertura, o título estava silencioso. Depois de salvar sob chuva e regressar ao título, o mesmo executável continuava tocando música e chuva. Este lote leva a ambiência de lugar à exploração e liga sua existência à partida aberta.

## O que se ouve no percurso

| Lugar | Fundo | Fontes próximas e mudança com o tempo |
| --- | --- | --- |
| Fazenda e praça | Ar aberto com capim baixo na fazenda, ar resguardado pelos telhados e tecido na praça | Pingos no poço da praça conforme a distância do objeto. A chuva no solo combina gotas curtas e um fundo suave. |
| Bosque e Verdelume | Copas em movimento irregular, com ramos mais densos no bosque e folhagem mais leve em Verdelume | Vento de copa em dias de vento. Nos dias de neve, som do lugar mais abafado. |
| Lago e Brejo | Lago aberto e fundo baixo entre os juncos | Ondas arredondadas no cais e água entre os juncos no ancoradouro do Brejo Manso. O fundo da margem desaparece ao se afastar. |
| Pedra Clara | Ar que corre sobre pedra e partículas leves | Ao descer, textura externa cede à assinatura da galeria. |
| Casa, oficinas e santuários | Ar de cômodo doméstico, sala de trabalho e recinto de pedra | Chuva mais grave sobre o telhado. Vento entra atenuado. O braseiro acompanha o objeto da ferraria e o forno da cozinha. |
| Aurora e Abismo | Caminhos minerais da Aurora, falhas metálicas do Abismo, ar úmido das Cisternas e baixa ressonância na Câmara das Raízes | Pingos junto à margem calculada do Poço da Aurora e na sala da comporta do Santuário das Águas. Clima de superfície sai ao entrar na mina. |

O movimento ouvido nas festas ganha companhia em momentos precisos da exploração. Agitação de folhas no primeiro alerta do esquilo, agitação de grama na lebre e um grasnido curto com água no pato vêm dos estados reais de encontro, com duas tomadas por espécie. Um animal fora de alcance não toca, e ficar no mesmo estado não repete o gesto a cada quadro. Forrageio, espera e caminhos vazios preservam o silêncio. A preferência de efeitos reduzidos suaviza o alerta decorativo.

Os fundos deliberadamente são discretos para deixarem ouvir a música, passos, mordidas e ataques. O uso de noite baixa a textura do lugar. Na neve usamos esse amortecimento, sem um ruído contínuo de partículas. Ao ler um diálogo, abrir o diário, a mochila ou a carta, a ambiência baixa. Em uma sequência sonora da festa, o fundo recua mais. A atmosfera da festa prevalece perto da banca e a chuva continua em volume menor. Os efeitos e a música mantêm controles independentes.

## Como foi produzido

[render.py](render.py) gera as 29 faixas originais em 32.000 Hz e dois canais. Filtramos fontes de ruído determinísticas, desenhamos envelopes de material, somamos pequenas ressonâncias e distribuímos os golpes e respingos no tempo. Ajustamos a emenda do ciclo antes de codificar com Vorbis. As faixas de lugar, clima e proximidade duram de 24 a 31 segundos. Alertas de fauna duram 0,65 segundo incluindo o decaimento. A [manifestação de origem e medidas](origens.json) registra duração, pico, RMS, diferença da emenda, tamanho e SHA-256 por arquivo. Este lote não usa gravações ou bibliotecas de amostras de terceiros. O estúdio requer Python, NumPy, SciPy, SoundFile e FFmpeg com libvorbis. O pacote só distribui os arquivos prontos. Na raiz do projeto, execute `python -X utf8 docs/evidence/e10_audio/ambientes/render.py` para reconstruir com essas ferramentas.

[world_ambience.gd](../../../../scripts/audio/world_ambience.gd) mantém seis vozes para fundos e transições e uma para fauna. Cada grupo usa duas vozes para permitir a passagem gradual entre fontes. Em trecho estável tocam até três camadas contínuas, referentes a lugar, clima e uma fonte próxima. A presença diminui suavemente de 86 a 360 pixels. Esta versão controla proximidade em estéreo com as texturas produzidas. Uma direção específica esquerda/direita da fonte a partir do personagem não é simulada. A lista de fontes vem dos objetos do mapa ou da geometria gerada, e os clipes antigos de clima saem da distribuição sonora da campanha. As preferências, a saída para título e a suspensão do aplicativo são encaminhadas pelo [controlador](../../../../scripts/audio/campaign_sound.gd).

## Provas

O [teste dos componentes](../../../../tests/test_world_ambience.gd) percorre 33 condições, inclui 22 travessias consecutivas e confirma o limite de vozes e a liberação das referências. O [teste da distribuição](../../../../tests/test_world_ambience_release.gd) passa por 23 verificações no `release.tscn`. Usa posições e clima preparados para comparar estados, visita os pisos gerados e faz **Salvar e voltar ao título** e **Continuar** de verdade, em perfil privado. Áudio medido pelo barramento de saída, sem encobrir o teste com o volume do dispositivo. [Registro do percurso](prova_campanha.txt).

| Cais do Lago Sereno e saída | Pico linear observado |
| --- | ---: |
| Som ambiente e efeitos abertos, música desligada | 0,0781 |
| Música aberta, ambiente e efeitos desligados | 0,0660 |
| Dois controles em zero | 0,0000 |
| Depois de regressar ao título | 0,0000 |

Foram 10.240 amostras por canal em cada situação no ensaio registrado. As verificações de áudio usam a segunda metade da captura para excluir o tempo de aplicação da mudança pelo driver. As medições digitais verificam roteamento, existência de som e silêncio esperado. Impressão de conforto, duração percebida e clareza em vários alto-falantes continuam critérios auditivos próprios.

Para repetir no Windows com o projeto importado e Godot 4.7.2, use um perfil novo e o driver Dummy. Substitua `$godot` pelo caminho do executável de console e rode na raiz. O script recusa um perfil de jogador.

```powershell
$p = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $p
$env:APPDATA = $p
$env:LUNAVALE_E10_PROFILE = $p
& $godot --headless --audio-driver Dummy --disable-render-loop --script tests/test_world_ambience.gd
& $godot --headless --audio-driver Dummy --disable-render-loop --script tests/test_world_ambience_release.gd
```
