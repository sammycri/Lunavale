# Locomoção e dash — BL-011.03

**Estado atual, 21/10/2026:** dash próprio nas oito direções aprovado e ativo no jogo normal. As oito entradas de parada E foram aceitas somente na sessão de revisão; outras direções continuam em produção. O primeiro piloto S/pose 7 foi retido; a segunda tentativa, após corrigir a referência, também foi retida por apoio e continuidade de roupa. A auditoria compara o catálogo resolvido antes de nova autoria. O orçamento próprio total é de duas gerações incluídas/US$0 em `stop_south/ledger.json`. O [backlog único](../../../docs/21_backlog_producao.md) mantém os critérios e as dependências vigentes.

Os registros abaixo são cronológicos e preservam tentativas e estados anteriores. A autorização original de dash limitou esse lote a 20 gerações incluídas e US$0; dez foram consumidas. As paradas têm seus próprios ledgers. Isso não publica uma família parcial de paradas nem encerra BL-011.03.

## Revisão da locomoção existente

`evidence/locomotion_before/review.mp4` contém 180 quadros em 960×540 a 30 fps. O corpo foi desenhado pelo `Main.draw_character` no tamanho lógico real de 47, sem desenho ampliado independente. As fases são controladas numa bancada estacionária: não é percurso de controle, prova de desempenho ou avaliação de Sammy.

O relatório registra 143 fontes com hashes estáveis. A revisão de animação independente examinou PNGs consecutivos de um ciclo de caminhada (18–31) e corrida (18–29), entrada (16–20) e saída (159–164), nas oito direções. Aceitou repouso neutro, apoios alternados, passagem e emenda dentro dessa bancada. A coordenação também inspecionou quadros em 1×. Isso não prova pés ancorados durante translação, colisão, pausa ou mudança de direção no controlador; essa verificação pertence ao percurso final.

O dash atual compartilha fontes de corrida nas oito direções, confirmado no relatório; permanece reprovado para o gesto próprio. Filme SHA256: `d4608f5af570524a7ac783e8e312cb2834b83bb0ed177549e460156b82b0597e`.

## Percurso parcial no controlador

`evidence/locomotion_route/review.mp4` registra o Main real em 1×, com teclado sintético pelo fluxo normal: 16 trechos de andar/correr nas oito direções, soltura entre eles, pressão contra a base do poço, pausa e retomada pelo menu. Foram 781 verificações, 723 quadros a 30 fps/60 atualizações, 80 eventos, fontes estáveis e liberação limpa de cena/áudio. Houve uma única posição inicial; os demais deslocamentos aconteceram por movimento real. A superfície quadriculada é calibração explícita, não reconstrução de cenário. Essa captura ainda aguarda revisão visual independente e não contém o dash novo ou ações semânticas.

Tentativa01 tinha erro de expressão constante no harness; tentativa02 chamou o callback do chão com assinatura errada. Apesar da impressão de PASS lógico da tentativa02, seu SCRIPT ERROR torna a tomada inválida. Log e relatório foram preservados como falha; somente tentativa03 é a captura limpa usada no filme atual. Nenhuma dessas correções alterou o runtime.

## Tentativas de dash

1. `dash_east/source_frames`: seis PNGs nativos 64×64 do template `running-slide`, uma geração incluída. Coordenação e animação rejeitaram a redução visível de cabeça/volume e o término suspenso, sem apoio neutro. Não foi publicado, ampliado ou ajustado por quadro. Fontes originais, recibo e hashes preservados.
2. `dash_east/retry_02`: V3 com referências neutras idênticas no início/fim, para compressão, impulso baixo, aterrissagem e recuperação. Job `c796a15b-eca9-4fa2-b8de-4e8a2487bba5`, concluído com uma geração incluída. Fontes e resultado recuperados pelo mesmo ID, sem duplicação.

O pivô e a margem comum serão definidos pela referência e pelos bytes de saída, sem inferir um alinhamento diferente por frame. Uma redução da silhueta pela postura não justifica corrigir escala ou identidade.

Parecer artístico independente favorável para o dash E V3 em bancada: 180 quadros, nove fontes estáveis, filme SHA256 `f23d3793bfb307af50df765e78e4be5baab70f628eb3d9e4d1cee77f7e53d1e9`. A bolsa recebeu 326 ajustes exatos de paleta via PixelLab Workbench, sem mudança de alpha. Nove canvases 64×80 compartilham as mesmas margens transparentes de 8px; um único recorte 64×64 e pivô (32,60) evita salto de escala. O fechamento usa a referência neutra exata; a última fonte com deriva de 51 cores foi preservada. As primeiras três poses estão perto do repouso e ainda precisam confrontar o início do deslocamento físico no controlador. Nenhum dash foi publicado no catálogo normal. Consumo desta frente: duas gerações incluídas, US$0.

## Estado corrente do lote

Os registros acima preservam as primeiras entregas. O dash E corrigido recebeu aceite independente no controlador; N recebeu aceite artístico de orientação/registro na bancada. As sete vistas seguintes passaram pelos pilotos técnicos de 2.150 verificações e 336 quadros cada em 30/60/144 atualizações. A revisão independente integrada dessas vistas continua pendente. Todas as fontes foram recuperadas pelos trabalhos originais, inclusive NE/NW após erro de entrega do serviço. Consumo do lote: dez gerações incluídas de vinte, US$0. O catálogo normal ainda não publica o conjunto.

O dossiê corrente é [dash no controlador](evidence/dash_controller/README.md), com rejeições, fontes congeladas, filmes e correção do relógio dos rastros. A parada E tem orçamento separado de cinco incluídas, uma consumida: a primeira sequência foi retida e a reseleção/controlador segue em revisão, com cobertura restrita a E/pose 6. Veja [piloto de parada](evidence/stop_east/controller02/README.md). Os relatos acima de consumo menor são históricos, não totais atuais.

A sessão `./tools/play.ps1 -AnimationReview` instala os candidatos somente na memória de um progresso separado e mostra a cobertura. Aprovação e ordem de expansão continuam no backlog único; esta página não substitui seus gates.
