# Primeira repetição60 — interrompida no arco

O percurso recebeu outra perda de foco antes de concluir o arco. O relatório conserva55checagens com2falhas; suas stills não são a seleção final. A versão seguinte do harness registra a pausa, recupera foco nativo e ativa **Continuar** pelo teclado, sem desligar lifecycle nem reposicionar o herói.

Antes desta tentativa houve um erro do seletor de execução do próprio harness: uma expressão ternária produziu `Array` incompatível com `Array[int]`, antes de gravar o percurso. O processo de teste foi encerrado e apenas seu slot isolado `e1_visual_space_39348_808310` foi removido. A inicialização foi corrigida com `rates.assign([60])`. Não é uma falha de runtime nem evidência de gameplay; aquele encerramento forçado não é apresentado como teardown limpo. Os relatórios efetivamente selecionados registram seus próprios teardowns completos.
