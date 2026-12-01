# Recortes fora da textura — reprodução e correção

21/10/2026. O resolvedor aceitava uma textura1×1 para um retângulo64×64. O probe anterior registrou um comando aceito, sem Canvas; o renderer anterior está congelado em `before_snapshot`.

`resolve_commands` e a entrada pública de desenho agora recusam atomicamente fonte fora da textura real, vazia, fracionária, não finita ou sem Rect2. Todas as texturas/recortes são verificados antes de qualquer chamada de desenho; não se publica uma camada válida junto de outra inválida. Âncoras, alcance, PNGs, fases e geometria não mudaram.

A unidade usa uma textura sintética128×128 que realmente contém suas regiões declaradas; o antigo1×1 fica como caso negativo explícito. Passaram143verificações do compositor,110do adaptador,16de ordenação,358de gesto livre e626de contato/406eventos, sem erros/avisos. Os testes de desenho negativo usam um Canvas fora do callback: qualquer tentativa de desenhar antes de recusar seria erro do motor. Snapshots posteriores e logs estão relacionados em `result.json`.

Isso previne silêncio diante de um atlas/recorte inválido; não aprova as novas artes, importação, fluidez ou plataformas. A [nova integral de 51 suítes](../e1_regressions_51_20261021_renderer_bounds/README.md) passou com esta correção e 196 fontes estáveis. Os preflights de E/N congelam esta nova fonte.
