# Sessão32 — QA externa da integração de fonte

23/10/2026. **Favorável a parse e smokes pinados da sessão32.** Fonte `c5f48a064275fe7f696c2a4667363da8828982dcae5394aaf098463c9ffc7679`; runtime da sessão ainda pendente. Nenhum motor ou desktop foi executado por esta QA.

Independência delimitada: o agente desta QA foi autor da candidataRun2, mas **não avalia novamente sua própria arte, prefixo ou controlador**. Esta revisão trata somente a integração de sessão32 escrita por outro agente. O aceite Run2 vem do gate independente externo `01a0efb7…`, já aceito pela coordenação; apenas seus bytes e campos de escopo foram conferidos para o vínculo da entrada. Não examinei imagens ou reemiti aceite artístico deRun2.

A auditoria independente da integração executou **140 verificações sem falhas**. Li o diff completo31→32 e a fonte congelada. As31 definições antigas continuam literais; a única nova é `run_stop_w2`, direçãoleft/fonte2, candidata `d5ba9efa…` e gate externo `01a0efb7…`. Os30candidatos anteriores ainda coincidem com seus pins preservados; W3 continua com candidata/gate próprios. Dashes, enxadas e funções de CLI, instalação, save, teardown e guard deF8 permanecem iguais à31.

O delta gated permite `frame_count:6` na definição literalW2, mantendo default5 emW3. Exige número de frames, índice de fontes e caminhos únicos exatamente correspondentes. Confere também `transition_from.state=run`, singleton de fonte validado pelo helper finito/integral e booleano estrito no gate. O helper numérico aprovado na sessão31 permaneceu literal; não há comparação ArrayFloat/ArrayInt nem roundtrip de fases por stringify. O cast de frame_count lê exclusivamente as definições literais pinadas5/6, não um valor livre do JSON da candidata.

Os6PNGsW2 e5W3 preservam seus hashes/importsidecars, com6caminhos distintos na união; sua disponibilidade de ResourceLoader ainda requer smoke real. A preparação acontece antes de Main/save. Os quatro catálogos normais, Main, SemanticMotion/Renderer e pointer de mineração mantêm os hashes protegidos. Nenhum estado extra pode ser selecionado por esse novo vínculo além deW2; a origemW3 interior não recebe aprovação nova.

Interface e relatório derivam a cobertura da quantidade carregada, e o smoke exige32estados. Esperam-se **51fontes distintas no relatório**:8dashes+3enxadas+32candidatas+2gates+6PNGs deW2/W3. Esse cálculo é de fonte, não resultado observado. A alternância normal/candidato continua via `_install` no smoke, sem pressionarF8, e não reproduz as32paradas. Botões de arranque usam input real como antes.

Próximo passo autorizado: parse e smokes headless/Windows com diretórios novos, conferindo32/64,51fontes, slots separados, restauração e liberação; depois QA dos resultados. Este gate não altera o jogo normal, launcher, backlog ou catálogo e não publica família/tiers. O aceite da sessão31 e seus históricos permanecem preservados; a sessão32 só será aceita após os smokes novos.
