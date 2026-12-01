# Sucessor de guarda SW02

A tentativa headless01 permanece reprovada. Nove golpes foram registrados, mas apenas oito contextos chegaram ao estado `executed`: a guarda final do nono contexto falhou. Nenhuma GPU01 foi executada.

O clique distante já produziu uma ação canônica sem `pointer_point` e uma decisão R2 negada, com ponteiro original e motivo `pointer_fallback_blocked`. O erro da guarda herdada é comparar essa célula com uma prévia **anterior ao clique**. `use_pointer_tool` muda a direção para o ponto clicado antes de capturar a ação. O casoSE anterior escondia o erro porque ambas as direções coincidiam. A prévia pré-clique não foi registrada em01; sua célulaSW é reconstruída a partir do código e do estado anterior, com esse limite explícito na contraprova.

02 preserva o mesmo evento real e todos os demais enunciados da guarda herdada. A célula esperada é prevista antes do evento: o clique +4,+4 requer SE, logo célula atual+(1,1). As propriedades de recusa do ponteiro permanecem obrigatórias. O teste registra o hover da interface, a transformação de câmera e a prévia real; exige que uma nova sequência chegue ao mundo exatamente uma vez e preserve origem, direção, ponteiro recusado e binding. Não chama `_unhandled_input`, não ignoraGUI, não move herói/pedra, não altera R2 ou custos.

O novo harness é cópia literal de01 com apenas caminho do freeze02 e override localizado da guarda herdada. A remoção desse override e reversão do caminho reconstrói exatamente os bytes de01. Main e shelf SW, fonte03, rig, ferramenta e demais296 pins seguem literais. Fontes e relatórios01 são preservados. Autor não executou engine; syntax, nove casos, GPU3 e revisão independente continuam pendentes.
