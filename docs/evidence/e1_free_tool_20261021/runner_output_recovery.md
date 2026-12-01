# Saída transitória do runner — registro de recuperação

A coordenação identificou que o novo harness escrevia `free_tool_latest.json` dentro deste dossiê mesmo em uma rodada headless comum. O índice anterior registrava esse ponteiro transitório com SHA bd21b1ceafdb83fed10317b9b6af6a76e0af6152048d15bda9cdacd09db5b53a. Os bytes foram sobrescritos por uma regressão antes do checkpointc0edaad e não foram recuperados; não se afirma sua preservação.

Os relatórios aceitos nomeados, incluindo `free_attempt03_pass.json`, os seis logs aceitos e todas as tomadas gráficas continuam com seus hashes originais. O aceite funcional usa esses relatórios, não o ponteiro latest. O novo relatório do runner foi preservado em `../e1_regressions_48_20261021_retake02/free_tool_runner_report.json`.

`free_tool_latest.json` passou a ser uma cópia explícita de `free_attempt03_pass.json`. O índice anterior está preservado em `index_before_runner_output_recovery.json`; o índice atual declara esta recuperação. A saída padrão do harness foi transferida para test-results antes da conclusão da integração, evitando reescrever evidências em execuções comuns. Essa correção é do ferramental de evidência; não alterou runtime ou o resultado dos testes aceitos.
