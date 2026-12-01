# Preparação e tentativas preservadas

1. A receita inicial parou numa assertion local antes de enviar edições: run0 incluía x28/y30 na região de proteção do pescoço. O script foi preservado em `diagnostics/prepare_attempt01_neck_guard.py.txt`. A largura da alça foi reduzida sob o pescoço em cada receita afetada; a proteção não foi relaxada.
2. A primeira transferência dos nove JSONs via PowerShell converteu listas unitárias em dicionários. Os nove pedidos foram recusados pelo Workbench **antes de editar**, com a mensagem de --changes exigir lista. Os retornos estão em `workbench_attempt01_rejected_wrapper.json`. Depois o envelope correto foi enviado; esta é a rodada de nove edições efetivas. Não houve custo/generação.
3. O primeiro audit local concluído emitiu apenas DeprecationWarning do Pillow por Image.getdata. Os pixels/asserções passaram. O helper foi atualizado para get_flattened_data sem alterar artes/receitas; a execução final está no log próprio.

Não houve render, GPU, exportação, publicação, alteração de runtime ou substituição de provas históricas.
