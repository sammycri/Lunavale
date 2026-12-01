# Primeira guarda de retorno — falha do harness

As duas falhas ocorreram nos presets sem impacto e impacto0,50, no primeiro par que cruzava o fim ativo. O timestamp210/420 foi serializado0,21 mas a comparação binária `elapsed > .5*.42` o classificou como retorno, enquanto o par anterior ainda estava em0,209s de avanço. O aumento0,209→0,21 é avanço legítimo até a fronteira, não inversão incorreta.

Os traços originais permanecem no JSON. A guarda será aplicada apenas quando AMBOS os timestamps do par pertencem ao retorno. Não há mudança em Stroke, duração, ângulo, ponta, rig, comprimento ou tolerância espacial.
