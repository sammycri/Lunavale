# A chegada ao Correio de Volta

BL-107.02 integrado na campanha. A festa reuniu dois problemas que os ensaios de uma pessoa por vez não expunham. Baltazar e Téo cruzavam a porta no mesmo passo. A campanha abria as duas folhas de animação em sequência. No quadro seguinte, ambos calculavam o caminho até a bancada. A primeira pausa excedia seis quadros a 60 Hz.

## Identificação e resultado

Na primeira medição instrumentada, a atualização da amostra 94 levou **99,007 ms**. O carregamento das passadas consumiu 97,199 ms, incluindo 48,701 ms para Baltazar e 48,319 ms para Téo. Somadas, as rotinas, interações e animações de trabalho custaram 1,195 ms. Esse resultado motivou antecipar a pesquisa de passadas para o piloto.

Comparamos a versão anterior e a nova no [cenário de referência da praça](../../../atelier/medicoes.gd) no Windows, Godot 4.7.2, i5-13400F e RTX 3060 Ti. A janela privada tem 960 × 540 pixels, céu chuvoso, mesa e banca. A rotina parte da fazenda e passa pelo mesmo ponto na praça antes da festa, durante a abertura e depois do fechamento. O ensaio separa a entrada, o aquecimento de 80 passos e os 600 quadros medidos. O relógio avança em passos simulados de 1/60 s com o horário de visita fixado. A tabela resume a mediana das estatísticas de três rodadas, em milissegundos. O cenário do atelier inicia a simulação após a tela de título, sem iniciar a música de visita. A comparação com som aparece abaixo.

| Quadro da praça | p50 | p95 | p99 | Pico |
| --- | ---: | ---: | ---: | ---: |
| Controle anterior, uma pessoa | 3,595 | 4,545 | 5,063 | 53,020 |
| Controle integrado, uma pessoa | 3,824 | 4,696 | 5,225 | 6,580 |
| Correio anterior, três pessoas | 4,425 | 5,381 | 6,025 | 109,128 |
| Correio integrado, três pessoas | 4,054 | 5,325 | 5,829 | 11,856 |

A pausa recorrente da entrada caiu **89%** pela mediana dos picos. O maior quadro individual registrado nas três rodadas do Correio foi de **18,909 ms**. O orçamento de 16,67 ms ainda pode ser excedido ocasionalmente. Os [valores anteriores](../../../atelier/ensaios/post/tempos.json) e os [integrados](../../../atelier/ensaios/post/tempos_apos.json) incluem os tempos de preparação da região e dos primeiros 45 quadros. A redução descrita aqui corresponde à chegada dos moradores em uma região que já está aberta.

## Chegada com música

A [sonda](sonda.gd) chama a inicialização de áudio usada ao entrar pela tela de título, verifica a reprodução de *Dois endereços* na janela da chegada e mede separadamente os cálculos de movimento, trabalho e interação. Usamos a saída silenciosa da Godot em uma área de trabalho privada. Este ensaio exercita a reprodução interna, sem tocar o áudio nos alto-falantes do usuário.

Em um [par instrumentado com música](resultados/resumo.json), o pico do quadro completo caiu de **114,730 para 13,011 ms** e o p95 caiu de **6,555 para 5,547 ms**. Na amostra 94, a atualização caiu de 110,366 para 6,995 ms. Carregar Baltazar, já preparado antes da travessia, custou 0,040 ms. Carregar Téo, que chegou junto, custou 4,821 ms. Na amostra 95, as passadas demoraram 0,491 ms e o cálculo das rotinas demorou 8,291 ms. O registro mostra a mesma faixa em reprodução nas duas versões. Esses números vêm de uma única comparação com instrumentos adicionais. O [registro anterior](resultados/anterior/sonda/tempos.json) e o [integrado](resultados/atual/sonda/tempos.json) permitem acompanhar a aproximação e a preparação.

## O que foi integrado

O [controlador](../../../../../../scripts/e3_resident_stride.gd) consulta um [recurso Godot](../../../../../../scripts/resident_stride_archive.gd) para cada um dos 19 moradores com passadas opcionais. Ele contém a imagem RGBA original e os dados de movimento compactados. Os movimentos são lidos por direção e a pose é interpretada no primeiro uso. O repouso fica disponível sem abrir toda a marcha. O controlador mantém até duas direções decodificadas por morador. O solucionador dos pés recebe os pixels diretamente em memória. A versão anterior precisava transferir a textura de volta da GPU para a CPU.

A antecipação ocorre quando uma pessoa em movimento está a até 28 pixels da travessia para o mapa visível, nos dois últimos pontos do percurso. O controlador prepara no máximo **um morador adicional**. Ler o arquivo, descompactar a imagem e enviá-la à GPU acontecem em quadros diferentes, respeitando chegadas já em curso. Alterar a rota ou sair da região libera o preparo. Todo o conteúdo continua carregando sob demanda quando não houve antecipação. Permanecem as condições normais de travessia, movimento, pose, som e conversa. O arquivo compartilhado dos demais personagens continua usando o leitor original.

Também investigamos [folhas divididas em páginas menores](../README.md). Elas preservaram os pixels e os cálculos dos pés em memória. Ao desenhar em escala fracionária na GPU, mudar a origem dos retângulos alterou algumas colunas por arredondamento. Na amostra de 912 poses, uma versão mais compacta alterou 794 pixels, e a variante conservando a posição horizontal alterou 42. A solução integrada preserva a altura, a largura e as coordenadas da folha inteira para manter idêntica a amostragem. Esse formato conserva o custo de textura de cada morador visível e pode preparar uma folha adicional por um instante. É necessário medir a memória nos aparelhos de menor capacidade.

## Provas de imagem e movimento

- O [gerador](../../../../../../tools/build_resident_strides.gd) releu os 19 arquivos do disco e verificou as assinaturas das fontes, os **152.187.136 bytes RGBA**, as 152 direções, os 23.712 registros de movimento e os 152 repousos contra os originais.
- A [comparação gráfica](../../../../../../tests/render_resident_stride_archives.gd) desenhou **todas as 23.864 poses** na escala de jogo em dois conjuntos de 266 imagens, com [zero diferenças de pixels](resultados/equivalencia/desenho/render.json). Cada imagem teve sua cobertura checada antes de comparar os bytes.
- O [teste em movimento](../../../../../../tests/test_resident_stride_archives.gd) verificou 15.276 passos, 15.732 consultas e 7.385 composições dos pés. Inclui curvas sem parar, frenagem, poses de conversa, reutilização de direção, saída da área e descarte do recurso. Há ainda 12 verificações de preparação, cancelamento e chegada por estrada e porta. O [ensaio sem janela](resultados/equivalencia/simulacao/gaits.json) e o [ensaio com GPU](resultados/equivalencia/composicao/gaits.json) usaram o controlador histórico como referência.

## Distribuição

Os novos recursos somam **7.470.976 bytes** no repositório. Os originais editáveis continuam lá para o artista. O [inventário de distribuição](../../../../../../addons/lunavale_export/release_inventory.gd) inclui o arquivo compilado por morador e dispensa o par PNG/JSON correspondente no pacote. Os materiais de autoria referenciados exclusivamente pelo JSON também deixaram de ser enviados. O formato anterior continua disponível para pastas sem o arquivo compilado.

Geramos dois PCKs em uma cópia independente com o mesmo preset Windows Desktop, imediatamente antes da promoção da festa. A única alteração foi a substituição da leitura das passadas e seu inventário. O pacote passou de **198.999.208 para 152.135.004 bytes**, economia de 46.864.204 bytes, ou 23,55%. A [lista completa de diferenças](resultados/distribuicao.json) inclui as assinaturas dos pacotes e de cada arquivo novo. O tamanho da distribuição completa depende dos demais conteúdos posteriormente promovidos. Em diretórios vazios, o [teste externo](pacote.gd) carregou cada PCK como projeto e passou nas 401 verificações por versão. As assinaturas que combinam os pixels da folha, a postura em repouso e uma sequência em cada direção foram idênticas para os 19 moradores. Após a promoção da festa, as 171 verificações do inventário de arte e sons passaram também.

Os registros de desempenho e comparação visual se referem ao Windows com renderização de compatibilidade. O tamanho e a leitura do PCK foram verificados no preset citado. A memória e o tempo de carregamento em aparelhos móveis e Web ainda precisam de medição própria.

## Manutenção e reprodução

Depois de editar `poses.png` ou `stride.json`, importe novamente a arte na Godot, gere os recursos e inclua o `stride.res` atualizado junto das fontes. O modo `--check` apenas verifica. O [laboratório](ensaiar.py) cria duas cópias privadas dos scripts, usa os recursos importados em leitura e reconstitui o [controlador anterior](implantacao.diff) para a comparação. Sem parâmetros gráficos, verifica as fontes e a movimentação. Com `--sonda`, acrescenta a comparação de pixels e o ensaio instrumentado com música. Com `--gpu 3`, acrescenta três pares de tempos completos. As medições gráficas exigem Windows e pywin32.

```powershell
$exe = 'C:\caminho\Godot_console.exe'
$d = 'docs/evidence/e8_festivais/desempenho/passadas/correio'
& $exe --headless --path . --script res://tools/build_resident_strides.gd
& $exe --headless --path . --script res://tools/build_resident_strides.gd -- --check
python -X utf8 "$d/ensaiar.py" "$exe" --sonda
```
