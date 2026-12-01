# Regressão80 após publicação das64 paradas — sucessor07

30/10/2026. Entrega de engenharia por `/root/hoe_w_cycle_qa`. **Freeze de fontes e preflight de metadados concluídos; nenhuma execução Godot, importação de assets, captura ou publicação pelo agente.** Não é um resultado80 verde.

O worker novo importa e valida a inventory06 finalizada, cujo SHA256 é `4fe18f5c63b9e338e890fb5aa3fc982c85180612241392c45d04b75421a2b1c3`. As oitenta posições permanecem;78 overlays de execução são objetos idênticos. A fonte, o wrapper, a inventory v6 e os testes históricos não foram editados. O preflight exige seus hashes originais antes de preparar qualquer execução.

## Duas substituições explícitas

| Posição zero-based | Teste histórico | Sucessor |
|---|---|---|
|53|`test_dash_publication`|`test_dash_publication_runstop64`|
|54|`test_motion_transition`|`test_motion_transition_runstop64`|

O sucessor dash mantém comparação dos pixels visíveis do neutral, pivô/registro, diferenciação de corrida/dash, frames próprios, sampler, todas as procedências e existência das revisões. Substitui somente as duas expectativas históricas de ausência de paradas: agora exige exatamente dash/run mais64 estados nomeados, uma vista e uma cobertura de origem por estado, aprovação explícita e todas as64 escolhas do seletor padrão sem `allow_pending`.

O sucessor de transição primeiro verifica64 escolhas normais aprovadas. Depois remove **somente clips cujo `transition_from.state` é `run` do catálogo em memória do teste**, preservando estados comuns, transições de outra origem e estados vazios preexistentes. Instala o mesmo piloto pendente E6 para manter literalmente os testes negativos/adversários históricos. As sete funções de input, avanço, chão e lifecycle continuam literais, incluindo pausa, movimento, dash, mapa, registro fracionário e liberação da cena. Cada término recarrega o catálogo normal. Essa injeção delimitada pertence aos negativos históricos; a prova da família publicada inteira continua no harness de produção separado, sem helper.

A saída fixa nova é `res://test-results/motion_transition_runstop64.json`. A captura opcional do sucessor, que o runner não ativa, usa uma pasta nova de `test-results` por processo/tempo; não escreve o filme antigo em assets. O relatório `motion_transition.json` original permanece intacto.

Os diffs completos estão em `test_dash_publication_runstop64_diff01.patch.txt` e `test_motion_transition_runstop64_diff01.patch.txt`. `freeze01.py` verificou32 condições sem falhas, incluindo todas as assertions não obsoletas e os corpos de funções declarados acima. Isso não substitui o parser do Godot ou a execução dos testes novos.

## Worker e preservação

`tools/run_runstop64_release_regressions_v7.py` importa os mesmos `FixedReports`, `run_one`, `protected_paths` e `snapshot` através do worker v6 congelado. O filtro estrito de erros/avisos, timeout, log completo, captura do output novo e restauração por suíte são implementações existentes, sem cópia ou relaxamento.

A união auditada contém **25 caminhos fixos originais mais o relatório novo:26**. Os caminhos efetivamente escritos passam pela mesma transação por suíte; presença/bytes dos26 são comparados antes/depois. O relatório original da transição é protegido, mas não executado nem reescrito. O worker registra todo o plano80, os hashes de fontes antes/depois, outputs antes/depois, logs e transações. Catálogo normal, fontes de jogo e configuração local são medidos no snapshot corrente; não são comparados a um catálogo pré-publicação obsoleto.

O worker para na primeira falha, preserva console e recibos e exige diretório de evidência novo. Não altera `test.ps1`, wrapper v6 ou comando normal. Não importa/exporta nem publica nada. Como o helper protege todos os scripts/testes, coordenar uma janela sem edições desses arquivos ou de seus JSONs protegidos durante a rodada.

## Execução pela coordenação

Executar **na pasta original**. Primeiro registrar a importação do snapshot publicado pelo fluxo de processo estrito já usado pela coordenação. O worker abaixo não a faz e seu relatório não a conta como uma das oitenta suítes.

```powershell
Set-Location -LiteralPath 'C:\Users\Sammy\Documents\ChatGPT\Lunavale Game'
python -X utf8 ./tools/run_runstop64_release_regressions_v7.py --preflight-only
python -X utf8 ./tools/run_runstop64_release_regressions_v7.py --godot 'C:\Users\Sammy\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe' --output res://test-results/e1_runstop64_release80_20261030/attempt01
```

Se `attempt01` já existir, escolher outra pasta; não apagar ou sobrescrever. A saída agregada será `<pasta>/report01.json`. Os sucessores têm pins fixos no próprio worker e constam em `source_freeze01.json`. O próximo gate é **importação registrada +80 execuções concluídas e auditadas**, além da validação separada da família64 no Main de produção. A entrega atual não satisfaz esse gate e não encerra E1.
