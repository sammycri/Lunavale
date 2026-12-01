# Encaminhador da bateria normal com vara e rede

A [proposta v11](test-rod-net-release-v11_proposed01.ps1.txt) reutiliza a execução e os registros do wrapper v10. Ela exige o Main combinado `514a4e22`, os dois ponteiros assinados e o plano de 84 suítes com 31 relatórios protegidos antes de resolver o executável do Godot. A validação também verifica os hashes dos sucessores e protege os PNGs da rede durante a importação.

Na ativação aprovada, copie o texto assinado para `tools/test-rod-net-release-v11.ps1`. Aplique o [patch a partir do encaminhador Water v9](test_forwarder_net_proposed01.patch) ou o [patch a partir do encaminhador da vara v10](test_forwarder_net_after_rod_proposed01.patch), conforme os bytes instalados. Os hashes dos três encaminhadores constam no [recibo](net_wrapper_proposal01.json).

```powershell
./tools/test.ps1 -PreflightOnly -EvidenceRoot res://test-results/rod_net_release_v11_preflight
./tools/test.ps1 -EvidenceRoot res://test-results/rod_net_release_v11
```

O parser do PowerShell e a verificação do patch direto passaram. O preflight passou com os dois seletores reais ativos, caminho inválido para o executável e Godot parado. O teste carregou o wrapper em memória para manter o encaminhador normal intacto. As cinco regressões de comportamento passaram 2.934 verificações no ensaio combinado. A bateria completa do wrapper continua aguardando execução própria. [Evidência de verificação](net_wrapper_preflight_review01.json).

