# Festas, casas e subsolo no Chrome e no Android emulado

A mesma revisão da campanha foi instalada nos dois ambientes em 5 de dezembro de 2026, depois da revisão da ocupação das células do mapa e da iluminação da mesa de inverno. O percurso reuniu **171 verificações e 20 telas em cada ambiente**. Os dois localizaram os 3.087 recursos esperados pelo inventário da versão distribuída. O navegador usou o pacote Web de distribuição. O Android usou um APK de depuração com a cena de distribuição do jogo.

[Identificação dos pacotes](arquivos.sha256) · [Dados do Chrome](web.json) · [Dados do Android](android.json) · [Assinaturas das telas originais](telas.json) · [Provas de toque e controle nas cinco festas](../festas/README.md) · [Prova das ferramentas](../ferramentas/README.md)

A [identificação dos arquivos de entrada](revisao.json) confere a cópia com o projeto de desenvolvimento. As assinaturas conjuntas dos 578 arquivos de cena, scripts e shaders coincidiram nos dois diretórios, assim como as de todos os 3.087 recursos. A coleta exclui os dois scripts do roteiro e a cena inicial alterada para chamá-lo. Essa comparação identificou 28 imagens antigas numa cópia temporária anterior. O pacote usado nesta página foi refeito após retirar as sobras e sua lista foi conferida novamente.

## O percurso

Na primeira parte, a partida chega à praça para o Correio de Volta, compra o papel da banca, separa as seis cartas e recebe o postal. O arquivo de progresso é salvo. Na visita seguinte, o viajante caminha pela praça à noite e entra na casa de chá pela porta. As imagens do cais e do bosque conferem a luz ao sair da casa. A instalação da luminária de cobre na fazenda e o desenho do quintal são conferidos nas quatro estações. As áreas seguintes têm provas próprias de interação e de desenho.

| Área | O que a partida conferiu |
| --- | --- |
| Os três santuários | Os comandos ativaram os mecanismos, o mural de cada sala apareceu no material correto e a passagem abriu. Houve retorno à superfície. |
| Aurora e Abismo | Nos andares 1, 7 e 12 da Aurora e no primeiro do Abismo, o relevo da parede chegou à placa gráfica com seu mapa de cores. O desenho da escada veio do conjunto de peças da mina. |
| A mesa de inverno | São seis fontes acesas em 4 de inverno. No dia seguinte, ainda no mesmo mapa, todas se retiram. A [comparação dos rostos e da neve](../../luz/caldos.md) está disponível em tamanho maior. |

As quatro estações são alcançadas pela passagem das noites, com a luminária instalada a partir de uma peça fornecida à mochila. Nos santuários, o roteiro começa com o reparo de Clóvis registrado. Na Aurora, começa com a conversa com Rony registrada. Para visitar o Abismo, fornece o marco final da história e solicita uma expedição ao jogo. O arquivo de progresso é validado em cada quintal, santuário e andar visitado. A entrada direta nas camadas permite examinar o desenho e a memória. A descoberta da entrada a partir da história fica fora do escopo desta prova. Os trechos do quintal, santuários, minas e mesa de inverno usam partidas próprias. O filme [Um ano de festas](../../../entrega/filme/README.md) acompanha um mesmo arquivo de progresso até a estante.

## Comparar os desenhos

Cada prancha traz o navegador à esquerda e o Android emulado à direita. As telas de origem medem 1145 × 540 e 960 × 576 pixels, respectivamente. O roteiro recolhe as notificações e os indicadores do personagem para a foto, preservando as telas da banca e do minijogo. O Android também mostra os controles de toque. Os originais foram reduzidos mantendo a proporção. Os pequenos movimentos de água, neve e personagens pertencem ao instante de cada captura.

| Prancha | Ordem das cenas |
| --- | --- |
| [Fazenda e casa de chá](chegada.webp) | Fazenda, casa de chá de manhã e à noite. |
| [Festividades e paisagem](superficie.webp) | Banca, mesa do Correio, luminária, cais, bosque e Noite dos Caldos. |
| [Quintal da casa](quintal.webp) | Primavera, verão, outono e inverno. |
| [Paredes dos santuários](santuarios.webp) | Águas, Folhas e Ecos. |
| [Camadas das minas](minas.webp) | Aurora 1, 7 e 12, depois Abismo 1. |

## Tempo dos quadros e memória

O jogo rodou em Godot 4.7.2-stable (official) com o renderizador gl_compatibility. O Chrome identificou `ANGLE (NVIDIA, NVIDIA GeForce RTX 3060 Ti (0x000024C9) Direct3D11 vs_5_0 ps_5_0, D3D11)`. O Android emulado é um dispositivo virtual AOSP, API 35, x86_64 e quatro núcleos, com `Android Emulator OpenGL ES Translator (ANGLE (Google, Vulkan 1.2.0 (SwiftShader Device (Subzero) (0x0000C0DE)), SwiftShader driver-5.0.0))`. A memória do aparelho virtual é 2 GiB. Houve uma campanha de longa duração em execução no computador durante a medição. As duas plataformas desta prova foram executadas em sequência. O tempo da inicialização de uma nova partida até seu primeiro desenho no roteiro foi 1,11 s no navegador e 2,36 s no Android emulado. Esse intervalo começa com o jogo já carregado. O tempo de transferir e instalar o pacote fica fora dele.

A tabela usa milissegundos entre atualizações completas do cenário. As três salas dos santuários foram examinadas pela montagem do material e pela interação, sem medição de uma série de tempos. O primeiro valor é a mediana e o segundo é o percentil 95. Cada série simula o movimento com passos de 1/30 s e descarta cinco quadros de aquecimento. As séries curtas avaliam o carregamento da cena e podem refletir a compilação dos primeiros efeitos. Em séries de 18 quadros o percentil 95 coincide com o maior tempo medido. A última coluna informa a memória das texturas em MiB segundo o próprio Godot, no fim da série. Há um [retrato separado do uso de memória do processo Android](memoria-android.txt). Os tempos de GPU apresentados nos JSONs podem vir zerados ou ultrapassar muito a duração do quadro quando o dispositivo virtual ou a API Web não disponibilizam essa consulta. A tabela usa o relógio real de cada cenário. Ao final da visita, o processo do jogo no dispositivo virtual ocupava 405,7 MiB de memória proporcional (PSS) e 523,7 MiB de memória residente (RSS). A diferença inclui páginas compartilhadas com outros processos.

| Cena | Quadros | Chrome p50 / p95 | AOSP p50 / p95 | Texturas Chrome / AOSP |
| --- | ---: | ---: | ---: | ---: |
| Fazenda | 16 | 19,6 / 29,7 | 399,0 / 434,3 | 198,9 / 198,1 |
| Caminhada na praça | 45 | 27,4 / 40,5 | 392,4 / 442,5 | 201,4 / 200,6 |
| Cais | 24 | 20,3 / 46,8 | 499,2 / 551,8 | 226,7 / 226,4 |
| Bosque | 24 | 22,7 / 51,5 | 432,8 / 512,2 | 220,0 / 219,2 |
| Casa de chá à noite | 27 | 17,7 / 49,4 | 100,2 / 128,2 | 207,8 / 207,4 |
| Casa de chá de dia | 27 | 13,1 / 32,9 | 95,8 / 111,7 | 208,2 / 207,4 |
| Aurora, andar 1 | 18 | 19,9 / 30,4 | 264,2 / 283,3 | 222,8 / 222,0 |
| Aurora, andar 7 | 18 | 16,5 / 25,9 | 268,4 / 305,7 | 226,0 / 225,2 |
| Aurora, andar 12 | 18 | 21,4 / 31,9 | 309,7 / 356,9 | 224,0 / 223,2 |
| Abismo, andar 1 | 18 | 16,5 / 31,1 | 299,4 / 333,2 | 223,1 / 222,3 |
| Noite dos Caldos | 24 | 26,6 / 56,8 | 500,9 / 527,2 | 251,6 / 250,8 |

Nas [duas visitas exploratórias à mesma praça](variacao.json), com a mesma revisão dos scripts de produção, o Chrome mediu medianas de 28,7 ms e 16,8 ms em 45 quadros. Os percentis 95 foram 58,3 ms e 18,9 ms. Na visita final, a mediana foi 27,4 ms e o percentil 95 foi 40,5 ms. Houve quadros acima de 33,3 ms, o orçamento de tempo de 30 quadros por segundo. A variação entre execuções limita as conclusões sobre a fluidez. As cópias exploratórias ainda continham 28 imagens de quintal desativadas. Elas ficaram fora dos pacotes finais. A primeira versão do roteiro mudava a data do quintal diretamente e depois acabava com o calendário de exploração inválido ao salvar. A praça foi medida antes desse ponto. As telas posteriores foram descartadas. O novo roteiro passa as noites pelo calendário do jogo, valida os salvamentos e verifica o resultado antes de cada foto.

O processamento gráfico do Android acontece por software no emulador. O tempo de cada quadro também depende da carga do computador. Essa prova confirma carregamento, funcionamento dos materiais e os gestos descritos acima. Fluidez, autonomia de bateria, calor, toque real e desempenho de um telefone físico precisam ser medidos no aparelho. Os tempos do navegador foram observados em uma GPU de desktop. Os [dados anteriores](../README.md) incluem uma comparação com renderização por software no navegador.


## Espaço ocupado

| Conteúdo medido | MiB |
| --- | ---: |
| Pacote de recursos do navegador | 183,17 |
| Módulo WebAssembly do motor | 37,68 |
| APK com o motor e o roteiro de medição | 222,26 |
| Pranchas antigas de moradores dentro do APK | 42,51 |
| Quintais sazonais dentro do APK | 7,90 |
| Artes e sons na família de festivais dentro do APK | 6,32 |
| Materiais de santuários e minas dentro do APK | 3,86 |
| Materiais da família de luz dentro do APK | 0,54 |

O [inventário de tamanhos](peso.json) associa cada caminho lógico do catálogo aos arquivos de que precisa dentro do APK, incluindo sua textura importada. Examina também os dados brutos presentes no pacote. Todos os caminhos previstos foram encontrados por esse segundo método. Há ainda 126 scripts compilados dentro da pasta de arte que ficam fora da lista mínima, incluindo roteiros de captura antigos. Ocupam 0,50 MiB. A instalação medida usa a configuração de depuração. A versão de loja requer sua própria medição.

A maior família de imagens do APK pertence aos moradores antigos. Os retratos de conversa recortam essas pranchas e há poses que as usam quando falta um quadro de movimento próprio. Uma eventual redução precisa preservar os recortes de rosto e todas as poses ainda visíveis. O tamanho no arquivo, a transferência real pelo navegador e a memória em uso representam custos diferentes. A medição do pacote é anterior à compressão de rede.

## Repetir

O [roteiro de execução](../medir.gd) usa a herança normal de `release_campaign.gd`. Os comandos do [ensaio inicial](../README.md) preparam a cópia descartável, a lista de recursos e as duas exportações. Para comparar os arquivos do projeto e da cópia, execute o [verificador de revisão](revisao.py) duas vezes com `python revisao.py PASTA_DO_PROJETO LISTA_GD SAIDA_JSON`. Use a mesma lista `probe_paths.gd` nas duas chamadas e compare os arquivos gerados. O preparador agora registra quais arquivos ele mesmo copiou para retirar os que deixarem de existir na origem. O [teste do preparador](test_preparacao.py) confere três execuções na mesma cópia, preservando o arquivo local e arquivando a imagem obsoleta com seus dados de importação. Se usar uma edição anterior com um marcador vazio, a preparação em pasta nova evita manter esses arquivos antigos. Use `--gpu` em `navegador.py` para utilizar o adaptador gráfico no Windows. Defina `LUNAVALE_EMULATOR_CORES=4` antes de executar `android.sh`. Crie um diretório vazio e portas exclusivas para cada execução. A janela e o áudio do emulador ficam desativados. A rotina encerra sua própria instância ao terminar.

Para conferir o peso e as assinaturas, organize a cópia do projeto em `game`, os arquivos Web em `web` e o APK em `mobile/landscape.apk`. Execute `python peso.py PASTA_SAIDA` a partir da pasta que contém essas três pastas. Use o caminho completo do [script de inventário](peso.py).

Para remontar estas pranchas, mantenha os diretórios resultantes com `benchmark.json` e os PNGs. Use `python organizar.py PASTA_WEB PASTA_ANDROID PASTA_SAIDA` com Pillow instalado. O programa confere a dimensão e o número de bytes de cada imagem, registra a assinatura SHA-256, verifica as duas listas de recursos e reúne as medições. Os pacotes de teste e o progresso descartável permanecem fora do projeto.
