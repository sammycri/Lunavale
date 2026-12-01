# Originais de runtime preservados

Os arquivos `.zip` e `.tar.xz` selecionados para versionamento guardam os bytes originais de cada execução, inclusive tentativas retidas. O formato sólido `.tar.xz` reduz a repetição entre PNGs; nenhuma imagem foi redimensionada, repintada ou recodificada. Os originais continuam em `test-results`. Cada recibo declara raiz original, SHA256 de cada membro e do arquivo, tamanho e verificação de roundtrip.

O [índice final](index01.json) confere os SHA256 dos39arquivos:460,8MB preservam4,65GB de entradas originais. Os recibos mantêm os membros e raízes exatos, incluindo a regressão retida, os focais de precisão e a execução verde pelo comando padrão.

Para conferir ou recuperar uma execução, na pasta do projeto:

```powershell
python tools/restore_mining_runtime_evidence.py --receipt res://docs/evidence/e1_closure_20261024/runtime_archives01/mining_v3_depletion_2x1_GPU01.tar.xz.receipt.json
```

O recuperador verifica o arquivo e todos os membros antes de gravar. Só cria arquivos ausentes dentro da raiz declarada em `test-results`; um arquivo existente com bytes diferentes interrompe a operação. Não extrai paths arbitrários nem substitui uma execução divergente. Rodar com originais presentes faz apenas a conferência; o primeiro controle verificou17membros e restaurou zero arquivos.

Os gates independentes preservam os paths originais e seus hashes. Depois da recuperação, esses paths voltam a estar disponíveis exatamente como foram auditados. A compressão de evidências não concede aceite artístico ou de publicação.
