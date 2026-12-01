# Bancada conjunta dos oito starters

Esta bancada reúne somente as oito fontes E/SE/S/SW/W/NW/N/NE já aprovadas em seus focos Main. Ela não instancia Main, não consulta catálogos, não chama Game/progresso/save e não promove metadados de produção. O projeto pode carregar seus autoloads normalmente ao iniciar Godot; o script não acessa suas APIs. Uma aprovação focal individual não é aprovação da família.

O novo `tests/playtest_starter_mining_family.gd` usa `mining_direction_review_source.gd` para validar/descarregar cada fixture e `SemanticRenderer.draw` para compor suas camadas. Não possui segunda implementação de corpo, pegada, equipamento ou profundidade. O layout nativo é 960×540, quatro colunas e duas linhas; cada célula tem 240×245, rótulos acima, composições47/56 em1× e2× lado a lado, rodapé separado para controles. A adequação real do enquadramento ainda exige a primeira captura GPU e QA independente: uma conta de layout não aprova visualmente os limites.

Um relógio comum preserva 475ms por golpe e os marcos próprios de cada vista:140ms nas cinco vistas superiores/laterais,190ms em SE/S/SW. Espaço inicia/reinicia, P pausa/continua, R alterna repetição, V alterna1×/0,5×/0,25×, setas avançam/recuam1/60s, Esc fecha. Não sincronizamos artificialmente a chave de impacto: isso apagaria a diferença literal entre os dois grupos. O passo manual percorre tempo; cada célula indica sua chave resultante.

`manifest_pending01.json` preserva o estado inicial sem gate Main W e deve ser recusado. `manifest_ready02.json` acrescenta o gate independente W que chegou durante a preparação, sem sobrescrever o rascunho. São oito direções ordenadas e únicas, sempre starter, com paths/SHA explícitos para fixture e gate Main. A carga exige `approved_focal_Main=true`, identidade/direção/tier/fixture iguais e todos os PNGs próprios presentes com seus hashes; qualquer fonte/gate divergente impede a abertura ou o próximo golpe/passo. Não se aceita fallback de fonte nem tier adicional. Não execute enquanto a coordenação não confirmar o hash final de W.

CLI, após confirmação de W e parse/revisão por outra pessoa:

```powershell
& <GodotConsole> --path . --script res://tests/playtest_starter_mining_family.gd -- --manifest=res://docs/evidence/e1_closure_20261023/starter_family_review01/manifest_ready02.json --manifest-sha=a0e9c53dc1501281945987c020bde732d2f93fdba27ba82e1d6d92c409497f87
```

Captura opcional: acrescente `--capture-cycle --evidence-root=res://test-results/starter_family_visual01`, usando pasta que ainda não exista. A coorte automática desliga o processamento/input do painel e avança seu relógio explicitamente: um idle inicial mais dois ciclos de30amostras (tick0…29, sendo29o primeiro idle após475ms) e seis retornos idle por ciclo = **73PNG nativos**. Não são73quadros de filmagem em tempo real, nem teste automatizado dos botões. O relatório registra as oito chaves por amostra, tempos próprios, hashes antes/depois, snapshots do script/reader/renderer/decoder/manifesto e igualdade dos pixels decodificados com o readback pré-encoder. `window_focused` é observado por frame; não há automação externa de foco e a bancada não contém o pause-on-focus-loss de Main.

O diretório novo e os snapshots não sobrescrevem evidências; divergência final retém a coorte sem relatório de aceite. Apenas captura não concede aceite artístico. A QA deve ler1×/2×, conferir recortes/labels, identidade e volume entre ângulos, pegada, cabo curto, preparação/impacto/recolhimento/idle e diferenças de orientação. Esta bancada não contém pedras nem prova contato/mineração, custos, drops, oclusão mundial, descoberta da mina, quatro tiers, aparelhos reais ou fluidez percebida em jogo. Esses gates continuam separados.

O implementador não executou Godot nem alterou PNGs, fontes congeladas, Main, ferramentas de lançamento ou documentação canônica. A coordenação executará parse/refusals/GPU; QA independente decide a próxima etapa.
