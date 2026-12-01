# Adendo T1 — meta monotônica, sem nova autoria

**Favorável à substituição geométrica de T1 por P `(29,38)` / S `(37,36)`.** A alternativa cabe com as mesmas seis pontes futuras e com a cronologia proposta no estudo03. Não foi alterado o pacote congelado de 13 arquivos, seu `result.json`, nenhuma fonte aceita ou o plano histórico de 14.

Foi avaliada somente esta alternativa solicitada, sem expandir a busca ou otimizar mínimo absoluto. O script lê as mesmas 66 células fechadas de toda a janela `.4..7`, reproduz os spans das cinco fontes reais e todos os limites de erro da cronologia original antes de trocar somente T1. As guardas numéricas, domínio8K, deslocamento admitido, perfil02, palmas aceitas, âncoras e tolerância2 são literais. As premissas e limitações do modelo conservador continuam as de `active_coverage_study03/BOUNDS.md`; não houve motor nativo nesta prova.

| Modo | T1 antiga `(28,38)/(36,36)` | T1 proposta `(29,38)/(37,36)` |
|---|---|---|
| Sem deslocamento de feet | `[.4058153099447569,.4463274265057622]` | `[.4,.4463274265057622]` |
| Com caixa conservadora do deslocamento admitido | `[.40613383467715986,.4460889237136363]` | `[.4,.4460889237136363]` |

Mantendo T1 selecionada apenas em `[.414,.430]`, o restante da cronologia continua suficiente. Nas emendas fechadas, os limites totais são:

| Fase | Fonte anterior | Fonte seguinte |
|---|---:|---:|
| `.414` | C1 `1.5659354878214384` px | T1 `1.3368111227533537` px |
| `.430` | T1 `1.1552344853742016` px | G0 `1.4699060718094537` px |

O pior limite da cronologia inteira continua `1.9323955507602857` px. Não é necessário consultar a origem mundial para escolher fonte.

A cadeia nativa primária passa a `(30,37)→(29,38)→(29,39)`, eliminando a inversão planejada `30→28→29`. A secundária também permanece monotônica para esquerda/baixo: `(37.7274055481,34.9294471741)→(37,36)→(36,37)`. Isso melhora o alvo de autoria; **não comprova movimento visível, braços desenhados, duas palmas reais da T1, emenda temporal ou retirada**. T1 continua uma meta sem PNG. As palmas reais de C1/G0/G1/C2/D2 não mudaram.

A contagem permanece proposta e condicional: oito fontes atuais + seis metas ativas futuras + quatro preparos estimados =18. Nenhuma nova pose foi autorizada por este adendo. A cauda longa continua rejeitada; a revisão curta tem avaliação e caminhos coordenados separadamente. Este resultado não autoriza hold com o PNG antigo nem certifica o novo PNG.

Reprodução na raiz: `python assets/art/action_v5/pickaxe_east/body_keyposes02/active_coverage_T1_addendum01/check_t1.py`. O script não importa o módulo antigo, que escreveria seu relatório; lê somente os dados congelados e grava seu próprio `result.json`.

Preservação: os 13 arquivos do estudo03 e as 29 fontes observadas foram comparados antes/depois, sem diferenças. `project.godot` permanece literal. **0 arte/Workbench/jobs/incluídas/US$, 0 Godot/import/GPU.** Aguarda coordenação para o próximo gate; não se preparou nem executou Main G0.
