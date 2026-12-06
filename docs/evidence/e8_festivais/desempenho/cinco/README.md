# Os moradores nas cinco festas

A chegada a uma festa populosa carregava duas coleções de arte para os mesmos moradores. O desenho usa as passadas e os repousos específicos de cada um. A preparação comum ainda carregava a coleção anterior inteira, incluindo vistas que ninguém chegava a usar. O carregador agora consulta a apresentação ativa da campanha. O herói, os inimigos, os moradores sem apresentação própria e os modos antigos mantêm seu carregamento habitual. Uma pose excepcional ainda pode solicitar a arte anterior. A correção também mantém o pé plantado durante a pausa. No diálogo, o interlocutor continua virando para quem fala.

## O que mudou na entrada

O [ensaio alternado](entradas.gd) usa o mesmo processo do jogo, o mesmo instante e a mesma posição dos moradores em cada par. Após o elenco chegar pelas rotas usuais, o ensaio repõe suas posições, passa pela região vizinha e volta. A preparação da arte antiga é ligada e desligada quatro vezes em ordem balanceada. A tabela mostra a mediana do tempo de configuração somado ao primeiro quadro efetivamente desenhado. Disco, paletas e motor já estão aquecidos. Não há captura de imagem ou salvamento nesse intervalo. A memória corresponde à redução de texturas informada pelo Godot ao fim da janela.

| Local | Antes, ms | Depois, ms | Redução de texturas, MiB |
|---|---:|---:|---:|
| Correio | 243,59 | 101,64 | 24 |
| Folhas | 259,97 | 107,85 | 24 |
| Barcos | 193,59 | 72,53 | 32 |
| Lajes | 232,72 | 112,51 | 24 |
| Caldo | 292,07 | 107,66 | 32 |

O custo do primeiro desenho isolado variou entre −4,15 e +2,65 ms. Nas trinta apresentações seguintes, a mediana dos piores quadros por local ficou entre 8,51 e 12,55 ms. A carga dispensada não reapareceu nessa janela. A troca completa de região ainda excede 16,67 ms. A montagem do terreno, a leitura de fachadas/vegetação, a apresentação das pessoas presentes e o início do áudio contribuem para o custo. BL-111 e BL-113 devem medir novamente a passagem com a nova paisagem e contemplar preparação antecipada dos recursos realmente usados. A configuração inicial da rede de deslocamento da vila constitui outra pausa, anterior ao trajeto da visita.

## O que aparece na tela

A [prova individual](poses.gd) renderiza o método da campanha em um palco vazio. Os 24 moradores têm oito vistas de repouso e oito de caminhada. Os 384 quadros com o jogo em movimento ou em repouso coincidem pixel a pixel entre as versões. Em cada caminhada abri uma sobreposição sem avançar o relógio. Antes, 176 de 192 vistas trocavam de imagem durante a pausa. Depois, as 192 preservam a imagem anterior. A mediana da preparação mais o primeiro quadro para um único morador caiu de 58,10 para 12,85 ms. A abertura da sobreposição em seu primeiro rumo levou até 0,73 ms na candidata. Os hashes e tempos individuais estão nos dados. A [verificação anterior da família completa](../passadas/correio/README.md) continua válida para as sequências das passadas e para os recursos de distribuição. Esta alteração modifica apenas dois scripts existentes e não acrescenta recurso de arte ou dependência ao pacote.

## O que aconteceu nas visitas

Cada [visita](visita.gd) começa em um perfil descartável, avança os dias pelo calendário, passa pela estrada usando as entradas normais, aguarda a chegada dos moradores, joga a atividade, guarda a lembrança, compra uma peça e uma comida, sai, volta e observa o encerramento. A câmera é reposicionada perto das atividades e das estradas. O relógio é fixado em quatro horários para reproduzir as mesmas rotas. Os comandos do minijogo passam pelos controles reais a 60 passos simulados por segundo. São 20.788 quadros por versão entre a primeira estrada e o encerramento. A verificação confere os hashes de posição, orientação, caminho, atividade e estado da interface em todas as etapas. Também compara os resultados, o registro de participação, as compras e o número de entradas. As cinco visitas coincidiram. Cada faixa própria estava tocando na chegada. A saída física de som ficou silenciosa no perfil isolado.

As duas séries de visitas foram executadas antes e depois de uma interrupção, em condições distintas de carga do computador. Os tempos dessas séries descrevem as sessões e não estabelecem o efeito da correção. O maior p95 de uma etapa de atividade, chegada, banca ou encerramento na segunda série foi 16,83 ms. Ela ainda teve quadros acima de 16,67 ms. A evidência causal é a alternância dentro do mesmo processo, complementada pelos pixels e pelos inventários das texturas. O perfil é de Windows, Godot 4.7.2, RTX 3060 Ti, OpenGL Compatibility, 960 × 540, sem sincronização vertical. Não foram avaliados aparelhos móveis neste ensaio.

## Repetição e rastreabilidade

Os [dados](dados.json.gz) incluem as duas visitas completas por festa, as imagens individuais reduzidas a hashes, as quatro repetições alternadas por local e os ensaios iniciais antes da decoração suspensa. O [resumo](resumo.json) identifica os scripts e cenas das duas cópias congeladas. Ambas já tinham as cinco trilhas e a decoração suspensa. O calendário dessas cópias ainda precisava de ativação pelo mecanismo de teste em perfil isolado. O comando abaixo funciona com o calendário público atualizado. O [lançador](ensaiar.py) monta duas cópias temporárias de scripts, mantém os recursos compartilhados somente para leitura e desfaz a [alteração](proposta.diff) apenas na cópia de controle. A pasta de saída deve estar livre. Requer Windows, Git e Python 3.11+ com pywin32, e projeto já importado. Os casos são executados em área de trabalho privada sem tocar no teclado, mouse ou progresso do jogador.

```powershell
$d = 'docs/evidence/e8_festivais/desempenho/cinco'
python -X utf8 "$d/ensaiar.py" 'C:\caminho\Godot_console.exe' "$env:TEMP/medicao-festas"
```

Para repetir só as passagens, acrescente `--only entradas`. Para repetir as imagens, use `--only poses`. O nome interno de uma festa também é aceito. A opção `--trace` instrumenta os métodos da cópia temporária para investigar causas. Esses tempos incluem a instrumentação e devem ficar separados das medições oficiais.
