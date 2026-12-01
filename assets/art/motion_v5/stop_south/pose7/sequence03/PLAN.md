# S7 — proposta de fechamento finito03

**Viável como proposta para decisão da coordenação sobre uma bancada. Ainda não validada temporalmente no Main e não liberada ao controlador por este arquivo.** Zero desenho, pixel novo, geração, GPU ou publicação. O escopo é somente a soltura da pose7 da corrida S; não cobre as outras sete solturas S.

Seleção: **S/run7 publicada → raw2 com roupa corrigida → raw3 com roupa corrigida → idle S original**. A raw1 suspensa da retake02 fica excluída, assim como o redraw de entrada e o idle gerado. O aceite da roupa não é herdado como aceite de atuação dos intermediários.

| Fonte | Início | Intervalo | Leitura pretendida |
|---|---:|---:|---|
| Run7 publicada | 0 ms | 35,2 ms | Preservar a pose real de soltura |
| Raw2 derivada | 35,2 ms | 70,4 ms | Concluir o apoio do pé que vinha recolhido |
| Raw3 derivada | 105,6 ms | 70,4 ms | Manter esse apoio e aproximar o outro pé do neutro |
| Idle original | 176 ms | 44 ms | Assentar no neutro literal até encerrar em220ms |

O candidato tem duração **0,22 s**, fases `[0, .16, .48, .8]`. Os holds de raw2/3 dão peso a uma única conclusão de passo; não há abertura seguinte de joelho, rearmamento de braços, loop de corrida ou deslocamento do ator previsto. Não foi inventado um interpolador de corpo para ligar as PNGs.

## Leitura das pranchas

Examinei `boards/selected_keys_1x.png`, `selected_keys_3x.png`, `cpu_timeline30hz_1x.png` e `cpu_timeline30hz_3x.png`. A entrada ainda tem o apoio baixo à esquerda da tela e o outro pé recolhido. Raw2 baixa o pé direito e recolhe o esquerdo; raw3 mantém o direito baixo enquanto o esquerdo se aproxima do chão. O idle conclui a descida deste último. Nesta seleção não vejo uma segunda passada lançada. Os braços vão para baixo em vez de se prepararem para outra corrida; a roupa não aparece apenas no endpoint.

O diagnóstico nativo do alpha inferior nas duas metades, **depois de aplicar os registros já existentes**, é `[58,54] → [54,59] → [56,59] → [59,58]`. Isso sustenta a descrição da troca de apoio; não é medida física de sola/chão, garantia de ausência de deslizamento, nem prova de qualidade. Nenhuma origem foi movida para equalizar esses números.

Há duas emendas a observar antes de qualquer aceite temporal: a transferência direta run7→raw2, sem o quadro suspenso, e a mudança de olhos/franja entre raw2 e raw3. A raw2 escurece/fecha a leitura dos olhos sob a franja, a raw3 os expõe e o idle volta ao olhar original. Não a chamo de piscar intencional. A volta à postura ereta levanta o contorno da cabeça; isso ainda precisa leitura na rasterização47/56 real e em origem fracionária. Se a bancada mostrar um salto ou troca de expressão dominante, retenho a seleção em vez de alterar registros, encurtar artificialmente o canvas ou esconder a emenda.

## Metadados e prova que existe

A primeira e a última estruturas de frame são cópias literais do catálogo atualmente publicado, resolvido em CPU na mesma ordem de overlays de `Motion.visual`. S/run7 mantém registro `(0,4)`, pivô `(32,60)` e canvas64; idle mantém `(0,0)`. Raw2/3 copiam literalmente `candidate_stop_frames.json` da roupa e mantêm registro `(0,0)`: sua referência de geração já incorporou o deslocamento original uma única vez. Não se repete o `(0,4)` nesses intermediários.

As pranchas são **holds CPU de fontes64 nativas**, com pivô comum e registro aplicado uma vez, sem alinhamento por bbox, escala por quadro ou translação mundial. A linha de referência não é uma nova colisão. A prancha temporal amostra30Hz; o último ponto em233,3ms mostra o mesmo idle literal depois da duração proposta. Não é filme, Godot, Main, câmera ou input.

`selection_audit.json` guarda11fontes e snapshots com hashes correspondentes, além dos intervalos e amostras. O helper genérico `tests/review_run_stop.gd` foi lido, mas **não foi executado**. Ele poderá receber esta candidata apenas depois da decisão da coordenação e da reserva explícita de GPU/controlador. A próxima prova deve observar entrada real7 após outra fase, posição mundial/fracionária fixa durante o assentamento, ligação ao idle e interrupções. Não transfere aceites de E ou da correção de roupa para S7.
