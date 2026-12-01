# Captura Main v2 — foco correto; reparar retomada de corrotinas

23/10/2026. Revisão estática integral/diff, sem engine ou janela. Fonte lida `tests/capture_directional_human_main_v2.gd` SHA`30fb8897f13aa4165e96098018a90882c6eb04710ff3ff5ec8df25d2f8a8ecb3`. Originalb1e76aef, launchere52a1200 e Main90904303 preservados. **Reter execução de aceite até corrigir as duas retomadas abaixo.** Não alterei fonte.

A mudança de foco é adequada ao ensaio: cinco consultas verdadeiras separadas por50ms antes de qualquer input, timeout5s, sinal `root.focus_exited` que permanece marcado mesmo se o foco voltar, e `_frame` recusa salvar o PNG ao detectar a perda. Não desativa a pausa da produção, não recupera um gesto contaminado e mantém custo/clock/casos/imagens iguais ao original. O v2 se inclui nos hashes antes/depois. No encerramento desarma/desconecta o sinal, libera driver e usa o teardown herdado antes de restaurar save.

O problema é o fluxo após esse encerramento assíncrono. Em`:169`, `_frame` chama `await _finish()` e retorna{}; o teardown herdado já pode ter colocado `main=null` e o capturador põe `driver=null`. `_idle` detecta `closing` e retorna, porém:

- Se a perda ocorrer no `idle_after` do segundo ciclo, `_case` retoma após`:154` e chama `main.motion_snapshot()` em`:155`, sem verificar `closing`.
- Mesmo que `_case` retorne corretamente, se for o quarto/último caso, `_start` retoma após`:59` e acessa `driver.failures` em`:60`, também sem guard. O teste no início da próxima iteração não cobre o fim da última iteração.

Correção mínima: retornar imediatamente se `closing` após cada `await _idle` e `await _case`; aplicar a mesma disciplina nas retomadas de bootstrap/título/negativos/arena/input quando puder ocorrer fechamento da janela. Isso evita tocar referências liberadas depois do abort. A perda marcada durante título/negativos também pode ser consultada entre essas etapas para abortar antes de mais inputs; atualmente o primeiro guard vem após todos os negativos. Nenhum desses pontos requer trocar a lógica de produção ou o arquivo original.

O parse positivo informado pelo root não cobre essas rotas. Depois do reparo e de novo SHA, fazer um ensaio positivo e verificar abort real em uma etapa tardia, saída parcial/exit1, ausência de erro por instância nula e teardown completo. Cinco amostras comprovam cinco consultas, sem provar ausência de transientes entre elas; antes de armar não houve input. O sinal armado é o que impede aceitar uma coorte que perdeu foco depois. Não é possível identificar o aplicativo causador pela fonte. Nenhum resultado GPU, fonte artística ou gate de família foi aprovado por este review.
