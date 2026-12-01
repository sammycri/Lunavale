# Rejeição de metadados

Ao refinar a base do tronco de22×11 para21×10pixels nativos, a escrita de JSON pelo PowerShell achatou a lista de retângulos. `world.add_visual_prop` recusou o prop por geometria inválida. O harness continuou e registrou falhas, nunca PASS. A correção preserva a lista aninhada e passou a interromper a captura antes de filmar se qualquer prop for recusado.

O manifesto inválido, relatório e imagens permanecem para rastreabilidade; não são um candidato artístico aceito. Nenhum runtime foi alterado para aceitar o formato errado.
