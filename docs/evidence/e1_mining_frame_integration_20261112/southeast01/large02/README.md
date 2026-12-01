# Sudeste no cobre autoral 2×2

A reconstrução offline reproduziu o resultado do observador nos 324 acertos gravados por teclado. Os 56 vãos se repetem nas mesmas 14 posições em todos os níveis. A borda desenhada em K2 continua na célula selecionada nos 56 casos. A rocha de controle encosta nos mesmos registros. Os dois sprites preservam reserva, canvas e âncoras de chão, ordenação e impacto. No retângulo de 67×67, o cobre autoral tem 2.125 pixels de superfície e o controle tem 2.476. A diferença vem do contorno.

Na coluna direita da primeira linha da reserva, 10 posições por nível pedem principalmente movimento para a esquerda. Na coluna esquerda, 4 pedem movimento para a direita. Todos os vãos admitem um contato mantendo a borda de trabalho e a testemunha na célula original.

## Incremento de alcance curto

A [proposta de guarda](candidate_guard01.gd.txt) aplica a correção somente ao cobre autoral 2×2 assinado, na primeira linha da reserva, depois de uma recusa por falta de contato. A coluna esquerda tenta (1,0) e (2,2). A direita tenta (−1,0), (0,1), (−1,1), (−2,0), (−1,2), (−2,2) e (−2,3). A borda e a marca precisam cair na célula selecionada. Os 268 acertos existentes preservam a pose-base nesse critério.

A regra fecha 40 dos 56 vãos. Ela usa a trajetória existente para esses vetores. K0 fica com o desenho original. A rampa de K1 vai de 150 a 190 ms, o deslocamento fica integral em K2, e o braço retorna entre 230 e 310 ms. O teste raster percorreu os estados distintos de 30, 60 e 144 Hz e amostras de meio milissegundo. As duas palmas conservaram ligação com o corpo e nenhum desses 40 casos acrescentou sobreposição visível antes de K2.

O piloto nativo manteve o cálculo de fase e o ramo 1×1. A cópia do Main encaminhou o 2×2 admitido para o leitor, que conservou a guarda de assinatura. O [patch do leitor](southeast_large02.patch) reúne as duas mudanças de scripts usadas pelo piloto. A função privada do Main só amplia a guarda de tamanhos para 1×1 e 2×2.

### Prova com entrada real

As oito sessões em cópia isolada passaram em 23.956 verificações. Das 540 posições distintas comparadas com os laudos assinados, 40 fecharam o contato, 16 mantiveram o vão e os 268 acertos anteriores e 216 gestos livres conservaram as mesmas leituras de pose e efeito. A comparação desconsidera os contadores do cache interno. Os casos reparados mantiveram a mesma célula, o tempo de 190 ms e a ausência de sobreposição visível antes do contato.

O teclado repetiu duas transações em cada nível. Na faixa −7, o passo 42 aplicou (−2,+3) e marcou (980,365). O passo 43 conservou o vão e o golpe continuou sem marca. Ambos resolveram a célula (30,11) com um único callback e 4 de energia. A inicial deixou 1 HP e os três níveis melhores quebraram a reserva e concederam um cobre e 8 XP. Os hashes instalados coincidiram antes e depois. [Recibo nativo](native01/receipt01.json) · [Laudos e fontes das cópias](native01/native_southeast_large02.zip)

## Quatro posições por nível pedem extensão de antebraço

| Faixa e passo | Coluna | Menor correção | Região para autorar em K2 |
| --- | --- | --- | --- |
| −7, 43 | Direita | (−4,+3) | Ligar ambas as palmas. As origens de junta ficam em (42,54) e (48,57) no raster local. |
| −7, 44 | Direita | (−5,+3) | As mesmas duas juntas precisam alcançar as palmas em (39,55) e (45,59). |
| +7, 14 | Esquerda | (+6,+2) | Ligar a palma menor de (50,58) até (54,59). |
| +7, 15 | Esquerda | (+4,+1) | Ligar a palma menor de (50,58) até (52,58). |

As coordenadas são pixels locais do corpo rasterizado em K2. Sirvam de guias para desenhar o antebraço e conservar a pega rígida. O deslocamento horizontal de −8 px também fecha uma posição direita, mas ficou fora do incremento de alcance curto.

No recorte maior, levar metade da extensão em K1 e recolher o primeiro quadro de K3 de (+6,+2) para (+4,+1) manteve as mangas conectadas fora de K2. As outras três posições também concentraram a separação em K2 com meia extensão em K1. Essa prova identifica onde redesenhar as mangas. Ela não mede a continuidade visual dos futuros recortes.

## Reprodução

O [relatório](report01.json) registra as assinaturas, a lista por coluna, as testemunhas e as âncoras de antebraço. Da raiz, com Pillow disponível, execute:

~~~powershell
python -B docs/evidence/e1_mining_frame_integration_20261112/southeast01/large02/audit_large02.py
~~~

A prova offline usa os laudos nativos já arquivados e reconstrói os pixels na CPU. Para repetir a integração por teclado, use o Godot de console com as texturas já importadas e escolha um destino novo.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/southeast01/large02'
python -B "$work/run_native_large02.py" --godot $godot --output test-results/e1_se_large02_repro
python -B "$work/archive_native_large02.py" test-results/e1_se_large02_repro --output test-results/e1_se_large02_archive
~~~

## Integração das duas mangas

Os [recortes por coluna](cuffs01/README.md) foram importados na mesma candidata que reúne as oito vistas. Em 540 posições distintas, os 324 golpes admitidos produziram contato. Os recortes fecharam os 16 vãos restantes. Os 308 acertos já presentes após a correção curta e os 216 gestos livres conservaram os resultados. As duas colunas passaram por teclado nas quatro picaretas. As transações de borda com a inicial e a lunar mantiveram os pontos a 30 ou 144 Hz, além da execução comum de 60 Hz. [Recibo e originais](live01/native01/receipt01.json)

A [captura na mina](live01/native01/sudeste_cobre_2x.png) verificou 62 quadros. A ligação das duas palmas ficou visível no impacto. A primeira captura revelou pele exposta demais e antebraços paralelos. O [acabamento](cuffs02/README.md) redesenhou as mangas e preservou as palmas. A [repetição no Godot](live01/native02/receipt01.json) confirmou os mesmos 324 acertos, 216 gestos livres e marcas no 2×2, com 62 novos quadros. [Prévia na mina](live01/native02/sudeste_cobre_2x.png) A [regressão](live01/regressions01/receipt01.json) manteve as leituras das 1.080 posições do 1×1 e os resultados das 256 ações nas rotas das oito vistas. A publicação continua condicionada à revisão e às faixas fora dessa varredura.
