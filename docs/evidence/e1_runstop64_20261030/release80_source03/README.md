# Sucessor80, fonte03 — término autoral da corrida

A campanha `attempt01` executou53 das80 suítes:52 passaram e a posição zero-based52, `test_motion`, falhou somente na expectativa antiga de idle100ms após soltar movimento mantendo Shift. A família publicada tem uma parada corporal finita legítima mais longa. Fontes e relatórios foram restaurados na campanha retida; nenhum comportamento do jogo deve ser alterado para acomodar essa assertion obsoleta.

O relatório agregado53/80, console da falha e record de transação foram copiados literalmente para `failure_snapshot01`, com recibo. Os originais continuam em `test-results`. Os bytes do worker02, wrapper01, testes de publicação02 e `test_motion.gd` foram preservados antes da mudança em `source_snapshot02`. Os dossiês, freezes e handoffs01/02 não foram reescritos.

## Terceiro sucessor explícito

`tests/test_motion_runstop64.gd` mantém o teste histórico inteiro, exceto o pequeno bloco temporal em `_test_running` e seu relatório próprio `res://test-results/motion_report_runstop64.json`.

No novo bloco, o movimento ainda é solto com a ação mapeada de Shift/run pressionada. O teste consulta o seletor **normal**, sem opt-in, usando a direção e o frame de corrida realmente exibidos. Após um tick, exige a parada autoral escolhida, duração finita maior que0 e no máximo500ms, identidade do frame de origem, `running=false`, ação run ainda pressionada e posição mundial preservada. Espera a duração declarada mais um tick e exige idle normal, transição esvaziada e a mesma posição/input. Metadados inválidos falham, mas a espera é limitada para não causar loop infinito no teste.

As demais957 verificações históricas permanecem; sete novas verificações substituem somente a expectation obsoleta. Esse total é derivação da fonte anterior958/uma substituída, **não um resultado de execução do sucessor**. A auditoria reconstruiu o arquivo original inteiro ao desfazer apenas esse bloco e o caminho do relatório: igualdade literal do texto, sem mudanças nas outras funções. O mapeamento físico de Shift/Ctrl continua sendo conferido pelo trecho original; a nova asserção mantém a ação run pressionada, como a fixture histórica.

## Plano80 atualizado

| Posição zero-based | Sucessor selecionado |
|---|---|
|52|`test_motion_runstop64`|
|53|`test_dash_publication_runstop64` fonte02, inalterada|
|54|`test_motion_transition_runstop64`, inalterado|

As outras77 execuções são objetos idênticos da inventory06 finalizada e validada. A ordem e os pins históricos continuam fixos; nenhuma suíte foi retirada. A união protegida passa a **27 caminhos:25 originais e os dois relatórios novos de motion/transição**. As saídas novas usam o mesmo `FixedReports/run_one`, com logs/timeout/backup/cópia/restauração estritos.

O worker v7 recebeu apenas a terceira substituição, seu pin, a declaração de saída e os contadores/descrição correspondentes. Não houve edição de `test.ps1`, v6, helpers, arte64, Main ou Game.

Pins novos:

- `test_motion_runstop64.gd`: `7c187fd0c42e9fd9fb15dddbfaaec0c54d7e5a42418539614dfb203b872cb772`.
- Worker03: `918ca2f37cdabbd5f7fbda47c5ff0908ba15005153f8995a867bc285d7318ae0`.
- Freeze03: `a7a1d5fbe6cf20585903a1b90746534eb419c36afae613675bee47b5e1adec2b`.

## Wrapper e próxima execução

`wrapper01_to02_patch.diff.txt` propõe somente trocar o pin do worker02 para03 e a mensagem correspondente. O agente de integração é o responsável por aplicar esse patch ao wrapper e emitir seu novo freeze/handoff, preservando a versão01 já copiada aqui. Este agente não editou o wrapper efetivo.

`audit03.py` passou26 verificações de fonte/proveniência e o preflight novo80/77/27. **Nenhum Godot, importação ou focal foi executado por este agente.** A coordenação deve executar o focal novo de motion em pasta nova, conferir seu resultado e depois repetir importação+80 em outra pasta ainda inexistente, com o wrapper atualizado. Se alguma fonte mudar, emitir novo freeze antes de repetir; não sobrescrever `attempt01` ou seus recibos.

CLI direto de preflight: `python -X utf8 ./tools/run_runstop64_release_regressions_v7.py --preflight-only`. O CLI de execução80 permanece o mesmo dos dossiês anteriores, exigindo caminho real do Godot e `--output` novo. O worker não importa/exporta/publica. O resultado desta entrega é fonte pronta para verificação, sem alegação de runtime verde, arte nova ou encerramento de E1.
