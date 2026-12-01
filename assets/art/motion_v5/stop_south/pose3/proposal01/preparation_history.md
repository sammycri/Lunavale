# Diagnóstico CPU corrigido

A primeira comparação numérica das fontes walk usou um laço fixo64×64 herdado das fontes run. Walk S v4 tem canvas64×84 e pivô32,70; por isso os números inferiores de alpha do walk ficaram truncados. As PNGs e a composição visual já usavam o arquivo inteiro, mas os rótulos/métricas estavam errados.

Os helpers, JSONs e a prancha walk com os rótulos anteriores foram preservados em `diagnostic_attempt01_walk_bounds/`; não são evidência válida para comparar apoio. A correção percorre a dimensão real de cada fonte e mantém seus próprios pivôs/registros. `route_geometry_diagnostics.json` e as pranchas atuais são posteriores à correção. Nenhuma PNG de arte, metadado normal ou tolerância foi alterada. Não houve engine, GPU, serviço ou custo.
