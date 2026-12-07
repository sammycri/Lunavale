# Nove temas da campanha

As composições da E10 partem da célula **ré, lá, fá sustenido** do Lunavale. Ela aparece espaçada no piano da fazenda e chega invertida ao clarinete da praça. As galerias usam fá natural, com reaparições pontuais do fá sustenido. O parentesco se ouve na melodia e na resposta entre instrumentos. Cada lugar tem seu próprio andamento, ambiente e modo de terminar a frase.

| Música | Onde se encaixa | Arranjo | Duração |
| --- | --- | --- | ---: |
| [Fazenda do Recomeço](../../../../assets/audio/campaign/fazenda_do_recomeco.ogg) | Casa e fazenda | A primeira frase começa ao piano. Flauta e violoncelo entram na segunda parte. Na volta, a harpa toca a resposta enquanto o piano mantém só o apoio harmônico. | 72,81 s |
| [Praça de Lunavale](../../../../assets/audio/campaign/praca_de_lunavale.ogg) | Praça e comércio | Clarinete, marimba e pizzicato. A marimba assume a primeira voz antes de um trecho mais vazio de harpa. A praça conserva o tema quando a voz principal muda. | 74,66 s |
| [Mina da Aurora](../../../../assets/audio/campaign/mina_da_aurora.ogg) | Galerias da Aurora | Violoncelo, piano grave e harpa. Ataques de pedra acentuam pontos isolados. Os intervalos entre frases deixam espaço para picareta, passos e inimigos. | 82,88 s |
| [Margens serenas](../../../../assets/audio/campaign/margens_serenas.ogg) | Lago Sereno e Brejo Manso | Flauta, harpa e violoncelo em três tempos. O baixo da harpa se desloca para acompanhar uma melodia que troca de margem. | 71,34 s |
| [Entre folhas](../../../../assets/audio/campaign/entre_folhas.ogg) | Bosque, Verdelume e viveiro | Kalimba, flauta e harpa em seis oitavos. A parte da estufa desacelera discretamente. O último compasso deixa espaço para a fauna antes do retorno. | 67,01 s |
| [Pedra Clara](../../../../assets/audio/campaign/pedra_clara.ogg) | Pedra Clara e seus interiores | Harpa, violoncelo e clarinete em cinco tempos. A pedra soa entre os acentos, com ataques curtos e distantes. | 67,95 s |
| [Sob a Aurora](../../../../assets/audio/campaign/sob_a_aurora.ogg) | Abismo | Pedais longos, notas graves de piano e respostas altas de harpa. A figura do vale aparece apenas uma vez com fá sustenido, no último trecho. | 90,75 s |
| [Luzes acesas](../../../../assets/audio/campaign/luzes_acesas.ogg) | Superfície à noite | Piano, flauta baixo barroca, harpa e violoncelo. A primeira exposição em si menor se abre para ré maior quando a frase do vale volta. Acompanhamento encolhe entre as frases. | 79,50 s |
| [Sob o mesmo teto](../../../../assets/audio/campaign/sob_o_mesmo_teto.ogg) | Casas dos moradores | O motivo da fazenda volta em três tempos e em sala menor. O violoncelo fala entre os dois trechos do piano. Vozes em registro médio preservam a leitura dos diálogos. | 65,54 s |

A música de cada festival e do prólogo tem suas próprias gravações. A proposta desta série é dar aos percursos cotidianos a mesma atenção a harmonia, articulação e espaço sonoro. Os nove temas novos são composições e arranjos originais para o Lunavale. Os timbres usam notas acústicas isoladas da Versilian Studios, em CC0, com percussão de pedra modelada localmente pelo ateliê da E8. O [manifesto](origens.json) identifica a biblioteca, revisão, caminho e SHA-256 de cada amostra. O [ateliê da E8](../../e8_festivais/som/estacoes.md) informa os créditos das bibliotecas e como foram preparadas. A composição usa as notas acústicas de origem e timbres produzidos para o Lunavale.

## Partitura e reprodução

Cada arquivo Python declara a harmonia, a frase e as pausas por compasso. As respostas são escritas separadas da voz principal. Dinâmica, posição estéreo, ligeira antecipação de sopros e fôlego de cada trecho entram na renderização. A sala é calculada sobre o ciclo completo para que a reverberação da frase final atravesse a emenda. Não há síntese musical quadro a quadro durante o jogo.

[Partituras e medições](partituras.json) registra duração, seções, andamento, instrumentação, perfil do áudio e SHA-256 do OGG. Os arquivos são estéreo a 32 kHz. O FFmpeg mediu de **−24,7 a −24,6 LUFS integrados** nas nove faixas, próximo da referência dos festivais. O maior pico verdadeiro foi **−8,5 dBTP**. O salto na emenda de cada OGG é menor que o percentil 95 das diferenças entre amostras adjacentes daquele arquivo. Essa medição detecta descontinuidades de amplitude. A continuidade musical também depende da interpretação e das transições no jogo.

## Como reconstruir

Execute a partir da raiz do projeto. As ferramentas usam Python com NumPy, SciPy e SoundFile, além do FFmpeg com libvorbis. O primeiro comando busca as notas acústicas por revisão e confere os hashes. Com a biblioteca preparada, a reconstrução não depende de internet.

```powershell
$work = 'D:/Lunavale-estudio'
python -B docs/evidence/e10_audio/partituras/preparar.py "$work/notas"
python -B docs/evidence/e10_audio/partituras/renderizar.py "$work/notas" "$work/campanha" fazenda praca aurora margens folhas pedra abismo noite casa
```

O diretório de trabalho guarda WAV, OGG e medições. Apenas o OGG final entra no jogo. Em Godot, use a opção **Loop** na importação. O [ensaio de repetição](ver_repeticao.gd) lê os nove masters importados, verifica a volta do cursor e registra as amostras reais do barramento estéreo antes e depois da emenda. Configure `APPDATA` para uma pasta temporária, aponte `LUNAVALE_COMPOSITION_PROFILE` à mesma pasta, defina `LUNAVALE_COMPOSITION_REPORT` e execute com as opções `--headless --audio-driver Dummy --script res://docs/evidence/e10_audio/partituras/ver_repeticao.gd`. A [prova arquivada](repeticao.json) usa uma importação em projeto mínimo no Godot 4.7.2. A integração na campanha e a escuta em alto-falantes têm provas separadas.
