# S3 — prova candidata com controlador, retake GPU02

**Leitura QA favorável restrita à soltura S/run3; aceite visual final da coordenação pendente.** Nenhuma publicação, AnimationReview ou contagem de cobertura foi alterada. A autorização foi para esta candidata inalterada e esta entrada, sem herdar o aceite de S7.

Executei o controlador genérico `tests/review_run_stop.gd`, sem modificá-lo. A candidata é `assets/art/motion_v5/stop_south/pose3/proposal01/candidate.json`: S3 publicada → raw2 com roupa corrigida → raw3 com roupa corrigida → idle original, duração nominal 0,20 s, fases `[0,.20,.45,.80]`. Os quatro dicionários de frame e os PNGs permaneceram congelados. Não houve desenho, serviço, novo pixel, offset/bbox, escala por quadro ou mudança de runtime.

## Rodadas e preservação

| Rodada | Resultado |
|---|---|
| Headless01 | 331 verificações; zero falhas/erros/avisos |
| GPU01 | **Inválida:** 55 falhas de foco da janela no trecho 30 Hz; 251 quadros preservados |
| GPU02 | 582 verificações; 251 quadros; 42 PNGs pontuais; zero falhas/erros/avisos |

GPU01 não foi apagada, rebatizada nem usada para completar a retake. Seu `INVALID.md`, logs, resultado, frames e o baseline original de 77 fontes permanecem preservados. A coordenação liberou uma retake exclusiva, com o guard de foco intacto, e determinou parar se a perda se repetisse. GPU02 manteve foco em todos os quadros; não houve terceira tentativa.

O novo baseline GPU02 congelou 78 arquivos: os 77 originais iguais aos da primeira tentativa, mais o helper específico de verificação da retake. Os 35 hashes acompanhados pelo harness correspondem ao headless, ao baseline e aos snapshots. `source_freeze_gpu02_before.json` e `source_freeze_gpu02_after.json` comprovam a estabilidade; `audit_gpu02.json` documenta somente a rodada válida. O helper de sucesso da primeira rodada recusou GPU01, sem produzir PASS posterior para ela.

## Entrada, atuação e término

Examinei as sequências reais de `boards_gpu02/*finite_1x.png`, os holds nearest 3×, as emendas de entrada e os registros do controlador. A entrada vem da **S/run3 publicada**, registro `(0,4)`, depois de observar outra pose da corrida. Os raws continuam `(0,0)` e o idle é o original; todos mantêm seus pivôs/rects literais. Não se corrigiu origem para encaixar os pés.

Os 15 pares outgoing→entry têm 711 pixels da paleta do ator nos crops, com 0 diferenças. A entrada pontual é run3 real → candidata 0/fase 0, posição mundial e imagem idênticas. A ocupação evita tratar uma região vazia como emenda perfeita.

Na leitura real 1×, raw2 mantém o apoio direito da entrada e faz uma compressão breve do pé livre, sem rearmar punho/joelho para outro ciclo. Raw3 baixa esse pé e o idle assenta. O pequeno recolhimento que estava em dúvida na proposta não me parece uma passada nova nesta tomada. Não observei suspensão alta dos dois pés ou deslizamento causado por reposicionar o ator. A representação por PNGs conserva pequenas mudanças de contorno da sola; esta prova não é IK ou modelo de contato físico de pés.

A alça/bolsa permanece coerente nas quatro fontes. A cabeça se endireita e os olhos/franja mudam em raw2/3; não os chamo de piscar intencional. Na passagem curta e escala 47/56 real, não leio troca dominante de identidade. Isso é o parecer sobre **esta entrada S3**, não uma transferência de S7. A coordenação deve confirmar essa leitura antes de aceitar o marco.

As quatro fontes aparecem na retake em todas as taxas. Em 30/60 Hz, os índices finitos são `[0,0,1,2,2,3,3]`; em 144 Hz são `[0,1,2,2,2,3]`. O primeiro frame do filme 144 Hz já está em fase 0,1042, mas o PNG pontual de entrada comprova fase 0 literal. Em 60/144 Hz, a amostragem 30 fps pode mostrar outra pose no último frame de corrida do filme; **não alego que esse frame é S3**. Os pares pontuais de saída/entrada são a prova específica da soltura correta.

O endpoint da candidata é o mesmo idle original que continua depois. Em 30/60 Hz há amostra em fase 1 ainda no estado de revisão, já usando a imagem literal do idle; a limpeza para idle normal aparece logo depois. Não há outra pose curta omitida. O tempo de remoção do estado é quantizado pelos updates; não foi alegado um corte contínuo entre ticks.

## Mundo, câmera e cancelamentos

Cada assentamento conserva a posição mundial: `(2048.25,2077.916)`, `(2048.25,2074.949)` e `(2048.25,2072.972)` em 30/60/144 Hz. A câmera ainda suaviza sua origem e move a imagem na viewport; isso não foi tratado como deslocamento do herói. As pranchas são crops das posições/câmeras realmente registradas.

Pausa congela fase, estado e posição; o menu encobre o corpo, portanto essa parte é prova pelos dados, sem fingir pose visível através da janela. Retomar encerra o assentamento. Movimento lateral real cancela para walk; Ctrl cancela para dash. A troca de mapa usa `set_region` direto e limpa a transição para idle. Não prova navegação de saída pelo jogador ou reenquadramento imediato do herói no destino.

O harness atravessa título/prólogo por input, declara um spawn de calibração fracionário por taxa e caminha até a fonte 3. Depois da soltura não atribui posição/facing/energia para obter uma emenda válida. O piso é uma calibração quadriculada com obstáculos, NPCs, recursos, água e saídas removidos. Não aprova cenário final, colisões de obstáculos, save pessoal, dispositivos, dungeons ou outras fases/direções.

## Mídia

`gpu02/review.mp4`: viewport 960×540. `gpu02/detail_3x.mp4`: crop do ator 288×336, ampliação nearest e legenda fora do crop. Ambos mantêm 251 quadros a 30 fps, 8,3667 s. O erro acumulado da amostragem foi praticamente 0 ms em 30/60 e no máximo 4,17 ms em 144, abaixo de um update 144 Hz; não se descartou PNG para impor cadence perfeita.

SHA do filme principal: `bbdbe965d94f6245248d01690b9baad37d2305b216317bfd4ab6179ceac90f9f`. PNGs reais e manifest de hashes em `audit_gpu02.json` são a referência sem compressão. Não houve mistura de frames da GPU01 inválida.

A leitura QA recomenda somente esta candidata S3 à coordenação. Ela não conta 10/64, não publica paradas parciais nem encerra E1.
