# Adapter v2 parcial — source QA02 do teste de roundtrip

23/10/2026. **Favorável a novo parse/CPU02**, teste `432d0295f40a736397d863decde1b8873181824224ba37487002dc0e245d0aed`, reader `8333d53f…` e coleção `74bd47b0…` intactos. Execução positiva CPU02 ainda pendente; CPU01 permanece retido com1falha em1.356checks.

Li o diff completo e os arquivos congelados: o único delta é trocar o positivo de roundtrip por `JSON.stringify(raw,"",true,true)` e acrescentar negativo que exige recusa do stringify padrão arredondado. Reverter essas duas linhas reconstrói todos os bytes do teste01. A auditoria independente executou84verificações sem falhas e reconferiu as referências anteriores, exceto a troca deliberada do teste. Reader, metadados, PNGs, rig, clock e tolerâncias não mudaram.

A prova nativa feita pela coordenação foi lida e pinada separadamente: direto aceita; stringify padrão recusa `literal_body_or_clock_mismatch:right`; full_precision aceita. A fase original0.2105263157894737 vira0.210526315789474 no formato padrão e permanece original com full_precision. Portanto o positivo antigo alterava seu próprio input pinado antes de testar a igualdade numérica. A correção preserva dados no positivo e mantém a recusa do arredondamento no negativo; não torna o reader permissivo.

O recibo real CPU01 tem72arquivos estáveis, parse0 e CPU1; a falha e o teste01 permanecem arquivados. O gate de fonte01 também não foi alterado nem usado como aceite runtime. A revisão estática01 não antecipou a precisão perdida por stringify padrão; somente o probe real confirma a causa na Godot4.7.2.

O escopo continua oito starters/40IDs/41PNGs, sem suporte8×4, Main, PCK/plataforma, contato/rig oculto ou publicação. Permanecem os limites anteriores: texturas em memória no teste, flags/materiais não aprovados por CPU, CLI duplicada usa último valor e hashes externos de código/dependências precisam conferência antes/depois. Após este gate, a coordenação pode retestar com diretório novo e enviar o resultado para QA de execução; não há resultado positivo antecipado neste documento.
