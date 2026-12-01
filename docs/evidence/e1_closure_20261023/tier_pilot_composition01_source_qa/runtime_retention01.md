# Retenção da execução gráfica01

A tentativa gráfica01 terminou com código1, **antes do quadro0**, sem PNGs preservados e sem leitura visual de materiais. O console registra `Can't change visibility of main window` em `run` linha38 (`root.hide()`), seguido de aborto por foco inicial ausente. O relatório declara `completed:false`, `cycle:-1`, `tick:-1`, `frames_preserved:[]`.

Conferi os snapshots executados: script83561bb0…, loader521d3712… e manifesto f8ce6924… correspondem ao corte01 revisado. As guardas root registram fontes estáveis antes/depois. Isso identifica um bloqueio real da implementação de visibilidade/início de foco, **não prova interferência do usuário**, nem reprova a arte por uma imagem que não existe.

Parse/validate-only e negativos anteriores permanecem evidências de seus respectivos contratos, sem converter esta tentativa abortada em captura válida. O gate de fonte01 é histórico, não resultado GPU; não foi reescrito. A correção precisa de fonte/manifesto02 e QA independente do delta antes de repetir em output novo. Não transpor hashes da revisão anterior, omitir o erro, aproveitar a pasta abortada ou ampliar qualquer aceite material/família/publicação.

Nenhum motor, desktop, fonte ou arte foi alterado por esta conferência. Aguardo a entrega congelada02 do autor.
