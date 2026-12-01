# QA independente — preflight estático E/W 01

**Favorável à autoria de um K3 novo de assentamento para E e W. Não aprova ciclo nem publicação.** Li as 12 pranchas nativas (30 comparações) e as 12 candidatas ampliadas 6×: E com o corpo antigo K3 e picareta a 90°, W com corpo e rig antigos K3 literais. Nos quatro minerais 1×1 e nas duas células laterais da pedra 2×2, o metal encontra a massa visível sem a faixa de chão que separava o K2 anterior. Não foi necessário alongar o cabo, aproximar o ator ou deslocar o recurso.

As duas mãos continuam legíveis em torno do cabo, com os cuffs sobre a ferramenta conforme as camadas existentes. O cabo termina junto à mão próxima; o cabeçote fica fora do rosto. As botas, identidade e apoio são os da fonte original K3. No 2×2, o contato superior encontra o ombro da rocha e o inferior encontra a face frontal. A posição da faísca nos dois casos inferiores está acima/mais para dentro que a extremidade do metal: **não certifico coincidência exata entre o marcador e a aresta** nem uso a faísca para encobrir um vão. O contato foi julgado pela massa/contorno da ferramenta e da rocha nos PNGs.

| Casos | Candidata lida | Parecer estático |
|---|---|---|
| Stone, copper, iron e crystal 1×1, E | old K3 + E90 | Favorável nas quatro fontes; metal adjacente/sobre a superfície visível |
| Stone, copper, iron e crystal 1×1, W | old K3 literal | Favorável nas quatro fontes; sem o vão anterior de K2 |
| Stone 2×2, E top/bottom | old K3 + E90 | Favorável no ombro superior e face inferior |
| Stone 2×2, W top/bottom | old K3 literal | Favorável no ombro superior e face inferior |

A auditoria independente `qa_ew_static01_audit02.json` concluiu **885 verificações, zero falhas**: 30 PNGs originais 960×540 com RGBA igual à SHA pré-encoder, 30 recortes literais, 30 ampliações nearest exatas, 12 pranchas, 87 fontes atuais iguais ao before/after e 40 recortes originais mantendo cinco rasters distintos por direção. O perfil a071, as pedras, os equipamentos, Main e o ponteiro normal não foram alterados. Todos os casos aqui usam a partição observada `split=true`; isto não cobre o plano oposto. O log nativo está limpo e declara 742/12/30/0; QA não executou Godot.

Li o harness e sua subclasse: a família original completa continua instalada, sem duplicar frames nem relaxar a guarda de cinco fontes distintas. Após nove ticks de entrada real a 60 Hz, o estado está congelado em 150 ms lógicos (K2), com um contato, HP19 e energia96. A substituição de `semantic_action_pose` muda somente a fonte exibida e, em E90, o ângulo/origem previstos. Ator, alvo, câmera, seleção, intenção, relógio e efeitos são iguais entre controles. A fonte exibida K3 em 150 ms é uma **comparação estática declarada**, não demonstra a nova sequência.

O primeiro auditor externo exigiu igualdade decimal exata da rotação serializada e reteve os 24 controles: por exemplo, `1.3258176636680326` no perfil vira `1.32581766366803` no JSON nativo. Preservei script/resultado iniciais. O sibling 02 compara exclusivamente essa rotação com precisão absoluta de serialização de 1e−14 rad; origem, palmas, profundidade, view e camadas continuam exatos. Não houve alteração de fonte ou tolerância do renderer de 2 px. Os erros máximos nas candidatas deste conjunto são P0,552869/S1,093182 px; estes valores não substituem a leitura visual.

Pode seguir a autoria corporal do assentamento, começando de palmas reais e reconstruindo pescoço/ombros/cintura/braços. O rascunho cabeça/torso +1 e braços +2 ainda não é anatomia aprovada. Preservar apoio, identidade, cabo curto e cinco fontes distintas; revisar cada PNG novo antes da partição. Depois serão necessários o ciclo K1→K2→K3→K4/idle, precisão fracionária, contatos e custos em 30/60/144 Hz, os materiais/tiers pertinentes e as partições aplicáveis. As retenções e erratas anteriores de E/W continuam válidas até esse gate. Nenhuma reprodução humana em tempo real, outra taxa/tier, desempenho, Save ou encerramento de E1 foi certificado.

As referências e SHAs exatas estão no sibling `qa_ew_static01_review.json`. Todo histórico permaneceu intacto.
