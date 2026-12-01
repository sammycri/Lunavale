# S7 sequência03 — controlador candidato

**Parecer QA favorável restrito à soltura S/run7, sujeito à revisão independente da coordenação. Nenhuma publicação ou incremento de cobertura foi feito.** Esta seleção usa roupa autorada por QA; a revisão independente da roupa já veio da coordenação, e ela também aceitou a proposta CPU para permitir esta execução. O resultado funcional não substitui sua revisão visual final.

Executei o harness genérico `tests/review_run_stop.gd`, sem modificá-lo, com a candidata congelada em `assets/art/motion_v5/stop_south/pose7/sequence03/candidate.json`. Headless primeiro, uma captura GPU depois, com inicialização e texturas nativas. Não houve injeção de PNG no cache, nova geração, novo desenho ou mudança de runtime. A candidata foi instalada apenas em memória; a produção continuou sem parada S publicada.

| Prova | Resultado |
|---|---|
| Headless | 339 verificações, sem falhas/erros/avisos |
| GPU | 671 verificações; 332 quadros; 42 PNGs pontuais |
| Input | 96 eventos, 848 updates em 30/60/144 Hz |
| Fontes | 77 snapshots antes da GPU e conferidos depois; 35 também acompanhadas pelo harness |
| Emendas de entrada | 15 pares ocupados, 738 pixels da paleta do ator em cada crop, 0 diferenças |
| Poses no filme | Todas as quatro poses aparecem nas três taxas |

Os logs e relatórios brutos estão em `headless01/` e `gpu01/`. Os campos de snapshot da candidata e das fontes mantêm a cronologia desta rodada. `source_freeze_before.json`, `source_freeze_after.json` e `audit.json` guardam a verificação; nenhuma prova histórica foi reexecutada. O resultado do harness antes/depois é igual ao baseline e aos snapshots. O projeto local do usuário permanece com seus bytes capturados.

## Leitura visual

Examinei os pixels reais das sequências em 1× e os crops nearest 3×, incluindo todos os holds finitos em 30/60/144 Hz e os pares outgoing/entry. A entrada usa exatamente a run7 **publicada**, com registro `(0,4)`, não o redraw gerado. Raw2/3 permanecem em `(0,0)` e o endpoint é o idle original. Não houve correção de bbox/offset, translação do ator ou escala por quadro para encaixar as botas.

Leio o resultado como uma única conclusão de passada: raw2 baixa a bota direita na tela; raw3 mantém esse apoio enquanto a esquerda desce; idle assenta o pé restante. Não vejo o relançamento de joelho/braços para outro ciclo nem a suspensão das duas botas que fez raw1 ser excluída. A entrada não salta de imagem: os 15 pares ocupados são iguais, com frame 7 real seguido de candidata 0/fase 0. A rasterização intermediária tem pequenas mudanças de sola próprias das PNGs; esta prova não é um modelo de pés/IK ou uma aprovação de contato de todas as animações.

A alça clara e a bolsa continuam presentes nas quatro fontes. A cabeça se endireita nos intermediários. Em raw2 os olhos ficam mais cobertos/escuros sob a franja; em raw3 eles se expõem antes de voltar ao olhar original do idle. A diferença é visível, mas nesta sequência curta e na escala 47/56 real não leio uma troca dominante de cabelo/identidade. **Não a declaro um piscar autorado intencional.** A coordenação deve confirmar essa leitura nas mídias antes de aceitar o marco.

Em 30/60 Hz, as poses finitas amostradas são `[0,0,1,1,2,2,3]`; em 144 Hz, `[0,1,1,2,2,2,3]`. A entrada fase0 em 144 Hz tem PNG pontual próprio, embora o primeiro frame do filme já esteja em fase 0,0316. O PNG de entrada e a pose 0 capturada não devem ser confundidos. O último frame da candidata usa exatamente o idle original; depois dela o idle normal continua. Nenhum endpoint curto ficou oculto da cobertura.

O mundo fica imóvel em cada assentamento: posições finitas `(2048.25,2107.581)`, `(2048.25,2104.615)` e `(2048.25,2105.11)` para 30/60/144 Hz. A câmera ainda se aproxima do centro; por isso a posição aparente na viewport muda. Os crops usam a posição mundial e a origem de câmera registradas, não offsets alterados no personagem. O erro acumulado máximo da captura 30 fps foi ≈0 ms em 30/60 e 4,17 ms em 144, menor que um update dessa taxa. O filme mantém os 332 PNGs, sem descarte.

## Interrupções e limites

O menu realmente se abre e encobre o ator durante a pausa; o estado/fase/posição congelados foram comprovados pelos dados, não por alegar que a pose ficou visível através do menu. A retomada conclui a candidata. Movimento lateral real cancela para walk; Ctrl cancela para dash. O caso de mapa chama `set_region` diretamente e comprova limpeza do estado: **não é navegação/transição de tela pelo jogador**. O frame imediato após a troca não é prova de reenquadramento ou visibilidade do herói no destino.

O harness passa pelo título/prólogo, usa um spawn de calibração declarado por taxa e depois deslocamento por teclado até alcançar a fase7 após outra fase de corrida. A área remove obstáculos/NPCs/água/saídas e usa piso quadriculado. O assentamento mantém a posição original; pausas/interrupções continuam reais. Isso não aprova cenário final, colisão de obstáculos, saves do usuário, dungeons, dispositivos ou outras sete solturas S. Nenhum aceite de E foi transferido.

`gpu01/review.mp4` preserva a viewport 960×540; `gpu01/detail_3x.mp4` mostra crops do ator, com legenda separada, em 288×336. Ambos têm 332 quadros a 30 fps, 11,0667 s. SHA do filme principal: `fe21cdcd023066a5a7470bbfaf8e33a59d9bfcde928c43dc24d0bf27d6e4140a`. Os PNGs são a referência sem compressão. `boards/` reúne as sequências por taxa e as emendas. Não há publicação normal nem alegação de família completa/E1 concluída.
