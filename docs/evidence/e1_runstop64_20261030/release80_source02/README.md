# Sucessor80, fonte02 — cobertura numérica JSON

A primeira execução focal da coordenação reteve64 assertions do sucessor dash: eu introduzi uma comparação entre o Array numérico decodificado do JSON e um Array construído com inteiro. Os valores eram equivalentes, mas a igualdade desses Arrays não os aceitava. A fonte01, o worker01, seus hashes, o console da falha e os recibos anteriores permanecem preservados. Não se trata de defeito da arte ou do catálogo publicado.

Antes da correção, os dois testes e o worker foram copiados byte a byte para `../release80_source01/source_snapshot01`, com recibo. O handoff01, a freeze01 e seu README não foram reescritos.

## Correção limitada

`test_dash_publication_runstop64.gd` agora verifica a cobertura com `_single_frame_coverage`: Array de exatamente um item; tipo int ou float; número finito, integral e exatamente igual ao índice esperado entre0 e7. Booleano, string, NaN/Inf, fração, repetição ou cobertura fora do domínio são recusados. Positivos int/float e os negativos estão no próprio teste. Não existe tolerância numérica ou conversão indiscriminada de texto/booleano.

As demais assertions, a seleção normal64 sem opt-in e todas as verificações históricas de dash continuam. `test_motion_transition_runstop64.gd` permaneceu literal, SHA `fe15e49f3f7e4c289ca93385675f790b66af7b072d78efeef84b7f0bde1ec3db`; a leitura dessa fonte não encontrou outra igualdade com Array literal. Os testes negativos antigos de registro continuam intencionais.

No worker mudou somente o pin do sucessor dash em `SUCCESSORS`. A fonte v6, inventory finalizada, helpers, ordem80,78 execuções idênticas e a união26 de relatórios mantêm seus contratos. Os diffs01→02 completos estão neste diretório, incluindo um diff vazio do motion preservado.

## Freeze e próxima execução

`audit02.py` passou24 verificações documentais/pins e repetiu o preflight de metadados, sem iniciar Godot. O parser e a execução focal real ainda precisam ser conferidos pela coordenação; este resultado não é chamado de teste de runtime aprovado.

- Dash02: `da2190323cbe536eae530b302350cb3025047c42ca1e9ee46c908a3a3eebed53`.
- Worker02: `da037cebf06f5c6627fb08e7eda85d5f5e9cabfcabfdac691d2c7df0ddca3f3f`.
- Freeze02: `173c06413c978d2cf16333d747934b6bcb0e8e8ed5886b55cc9a6dbadfea7817`.

Repetir os focais em pasta nova; se passarem, registrar importação e a campanha80 pelo mesmo CLI do dossiê01, usando outra pasta ainda inexistente. O worker não importa/exporta/publica. Não editar fontes protegidas durante a rodada.
