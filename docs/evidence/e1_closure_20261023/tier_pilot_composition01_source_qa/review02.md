# QA do delta02 — janela principal e foco inicial

**Favorável a parse/validate-only e nova captura gráfica diagnóstica com fonte02/manifesto02.** Auditoria independente94/0. A fonte01 e GPU01 abortada permanecem históricas; nenhuma imagem/material recebe aceite desta revisão.

Conferi contra os snapshots realmente executados: o loader521d não mudou; `PilotBoard`/Actor/layout são literais; os12 painéis/60 bindings são idênticos. O manifesto02 tem exatamente uma substituição de bytes: pin do script83561…→f690f…. CLI, contexto headless, fresh-output, validação do loader, ciclo/clock/hash/snapshots e função `capture_frame` (incluindo os dois checks de foco e readback) são iguais à fonte01. Não há motivo de delta para repetir os seis negativos reais anteriores; novo parse e validate-only precisam observar55pins/12painéis/60bindings com a fonte atual.

O código remove `root.hide()`/`root.show()`. A promessa agora é validar antes de popular Board, reconhecendo que o motor já criou a Window principal. A sequência permanece com processamento/input/repetição desativados e idle zerado antes da aquisição. `_await_initial_focus` pede primeiro plano da própria janela, aguarda Timer50ms e exige cinco amostras positivas consecutivas, reiniciando o contador no falso. O Board é verificado após cada await. Trace inclui tempo real de cada observação; só depois da aquisição o primeiro frame é chamado. Falha retorna a aborto `initial_focus_timeout`, cycle/tick−1 e lista de frames vazia; o corpo do capturador não continua até os ciclos.

5000ms é o deadline consultado no início de cada iteração, **não uma prova de limite exato de wall-clock**: o await/tick de agendamento final pode atravessá-lo. As amostras são nominalmente50ms e os intervalos reais precisam ser lidos no trace, sem inventar aquisição de250ms. O foco permanece amostrado, sem latch sticky; perda+retorno entre observações não está coberta. Aquisição positiva, timeout e aborto não foram exercitados por esta QA. A branch real normal e seu console/trace precisam da execuçãoRoot.

Continuam os limites do gate01: GUI sem interferência durante captura e timeline auditada; 73PNG/36pares/25snapshots ainda propostos; refs não recursivos; footer baseline798/viewport800 e materiais em1×/oclusão aguardam GPU. Ferro/lunar e expansão continuam retidos. Não executei motor, desktop, nova arte ou mudança de fonte.

CLI atual, com outputs novos:

```text
<godot> --headless --path . --check-only --script res://tests/playtest_mining_tier_pilots.gd
<godot> --headless --path . --script res://tests/playtest_mining_tier_pilots.gd -- --manifest=res://docs/evidence/e1_closure_20261023/tier_pilot_composition01/manifest_pending02.json --manifest-sha=a3adbc237faa33be2b4b275cbe8d68c63fc00a80becfc56ee3e080cffd9736f5 --validate-only
<godot> --path . --script res://tests/playtest_mining_tier_pilots.gd -- --manifest=res://docs/evidence/e1_closure_20261023/tier_pilot_composition01/manifest_pending02.json --manifest-sha=a3adbc237faa33be2b4b275cbe8d68c63fc00a80becfc56ee3e080cffd9736f5 --capture-cycle --evidence-root=res://test-results/tier_pilot_composition01_GPU02
```

O gate01 não é repinado para fingir que aprovou outra fonte. Fonte02/manifesto02 dependem deste novo gate externo; a coleta02 só será aceita após console limpo, completed true, trace válido e QA dos quadros. Sem promoção de material/família/Main/publicação.
