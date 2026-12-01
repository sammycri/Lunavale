# Revisão complementar — ciclo de vida do feedback

21/10/2026. Terceira leitura, independente da autoria das duas limpezas da Main e de `test_world_feedback_lifecycle.gd`. Li código, relatórios antes/depois e o [parecer de QA](independent_review.md). Não executei motor, recapturei imagens ou alterei código/testes.

**Parecer favorável ao aceite funcional restrito de BL-007.06.** O texto de impacto nasce de uma transação real, conserva seu relógio no mesmo contexto e deixa de atravessar regiões/sessões. O fechamento do gate integral depende do término de Full08 e da comparação final das fontes; isto não aprova arte, animação ou E1.

`main.gd:1131` só produz `tic` depois do resultado bem-sucedido da transação; `float_text` (`1253`) cria vida de 1,2 s. A atualização (`433`) envelhece/move textos somente durante gameplay sem modal; o desenho (`2345`) não separa partículas por região. As limpezas em `show_title` (`209`) e `set_region` (`626`) são suficientes para retirar os dados antigos desse desenho, sem mudar HP/custo/recompensa. Pausa e mapa cancelado não passam por elas. `continue_game` recusa load inválido antes de reconstruir a região; `save_and_title` recusa save inválido antes de apresentar o título. Essas recusas foram conferidas por código, não são casos adicionais certificados pela suíte de 177.

A comparação [before01](feedback_before01.json) → [after01](feedback_after01.json) usa o mesmo teste `de399fe3…`; somente Main difere nos dez hashes observados, estáveis dentro de cada execução. Cai de 22 para 5 falhas, mas **nenhuma dessas tentativas é PASS**: a primeira também acumula textos entre fixtures, e o orçamento de 24 updates não alcançava a borda a 144 Hz. [After02](feedback_after02.json) preserva as duas falhas restantes e seus readbacks: mesmas chaves/quantidades, representação int→float integral após JSON.

Na fonte final, o budget é 0,4 s e o comparador aceita somente quantidades numericamente exatas, integrais, finitas e não negativas, com o mesmo conjunto de chaves. Há um caso positivo e nove adversários; não há truncamento ou epsilon de recompensa. [After03](feedback_after03.json) e [partial06](feedback_partial06.json) registram **177 checks, 136 eventos, zero falhas**, com teste idêntico e fontes estáveis por rodada. A travessia real farm→town usa 7/13/31 updates em 30/60/144 Hz; o `tic` ainda tinha respectivamente 0,7000/0,7167/0,7347 s antes da troca e chega com zero partículas ao novo mapa. Portanto a limpeza não é confundida com expiração natural.

O teste não injeta partículas: Espaço gera HP3→2/custo4, sem loot/XP/depleção. Confere preservação em pausa/mapa, título→Continuar pelos menus reais, reload/nova história como APIs declaradas, expiração normal, ausência de segunda transação e teardown liberado. A [Full08 em curso](full08.log) já contém a linha PASS 177/136/0 na leitura desta revisão; isso não antecipa as 58 suítes nem um índice final global.

Hashes conferidos nesta leitura:

| Fonte/artefato | SHA256 |
| --- | --- |
| Main atual, igual ao índice anterior de Full08 | `5c977f29674c108dd73ed22a47d109fb410cb9343822009901a7e9f5c07a9f2d` |
| Teste final de feedback | `a8b6140fc821fe3d0c8bec2855d16335eae69aec80842a7858a74b16345de504` |
| feedback_after03.json | `081a5017233befe6ab2855662e9d9c18411036854e5a21011c7424df80a5b960` |
| feedback_partial06.json | `a583302deaa923a2433d11c7cc2c5309dfb8f974697704457797bb5482063a00` |
| source_before_full08.json | `24d24af49c66cf4bbdfc357f96f22c798f8125c223ddeb3d817b0f7d1bbe903d` |
| project.godot, alteração local preservada | `5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06` |

Sem bloqueio funcional novo no escopo do feedback. A aprovação de aproximação/mira, indicadores no renderer, aparelhos e atuação artística continua nos respectivos gates; não é herdada deste parecer.

Atualização da coordenação após a revisão original: Full14 passou58 suítes+importação, com353 fontes estáveis e feedback177/136/0 na fonte final; o parecer independente final cumpriu a condição acima. BL-007.06 aceito funcionalmente, sem ampliar seu escopo artístico.
