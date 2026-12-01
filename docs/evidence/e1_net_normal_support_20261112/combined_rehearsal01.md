# Ensaio da vara e da rede no mesmo controlador

A [proposta combinada](main_patch_receipt01.json) usa o Main `514a4e22`, a vara `689b7018` e a rede `6a6f5040`. O [ensaio reversível](rehearse_rod_net01.py) recompõe os dois diffs em memória para conferir o Main exato, guarda a configuração pessoal fora do repositório e ativa os perfis temporariamente. Ele aceita o Main original ou a vara já instalada e restitui a situação inicial ao final. A simulação verificou os dois estados iniciais e a restauração com uma gravação incompleta do ponteiro da rede e alteração concorrente da configuração pessoal.

A bancada de coexistência inicia uma única cena com os seletores normais e um save privado. Ela usa o lago e o bosque, verifica transições e trocas de ferramenta e registra o resultado em headless e na janela. Prepare os sucessores da regressão antes de iniciar o ensaio, seguindo o [handoff da rede](regression_handoff01.md). Encerre outras capturas e transações de Main antes de ativar este ensaio.

```powershell
python -B docs/evidence/e1_net_normal_support_20261112/rehearse_rod_net01.py --check-only
python -B docs/evidence/e1_net_normal_support_20261112/rehearse_rod_net01.py --godot $GodotConsole --output res://test-results/e1_rod_net_active01 --legacy changed
```

`--legacy changed` acrescenta os cinco testes de comportamento alterado. `--legacy full` usa a bateria de 84 depois da prova de coexistência. O recibo registra os hashes dos perfis, a ordem das etapas e a restauração de Main, ponteiros e configuração. Se o computador desligar, confira a saída do worker e do Godot antes de usar `--recover-from` com a mesma pasta de evidência. O diretório externo do diário está no recibo.

O [primeiro ensaio](combined_smoke_review01.json) passou nos dois percursos no mesmo controlador e restaurou o Save5 privado. Foram 32 verificações sem janela, 44 na janela e cinco capturas. A regressão parou por erro de tipo no teste de movimento. O [recibo do reparo](motion_runstop_net_repair02.json) preserva o diagnóstico e o reteste do sucessor usa `--legacy-worker docs/evidence/e1_net_normal_support_20261112/run_legacy84_net_candidate02.py`.

O [reteste](combined_changed5_review02.json) passou novamente na coexistência e nas cinco suítes de comportamento. Ele verificou a captura pela abertura visível e a recusa nas antigas posições que ficam fora dela. Os 31 relatórios protegidos foram restaurados. A [evidência integral do lote focado](combined_changed5_02.zip) contém o recibo e os logs nativos.

O [ensaio completo](combined_full84_receipts01.json) passou nas 84 suítes e restaurou os arquivos. A [auditoria independente](rod_net84_independent_review01.json) conferiu a ordem e o hash dos 84 logs, os quatro relatórios finais, os dois seletores e as 31 saídas protegidas. O [gate de ativação local](local_release_gate01.json) conferiu o encaminhador padrão e repetiu o percurso da vara e da rede após instalar os perfis no jogo normal.
