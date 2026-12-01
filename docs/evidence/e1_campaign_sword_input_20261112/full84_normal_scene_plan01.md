# Bateria 84 com Main da espada e toque corrigido

A base de comparação é o [sucessor 84 do toque](../e1_touch_emulation_order_20261112/touch_release84_sources01.json). O novo plano deve preservar os identificadores, a ordem, o inventário e os 31 alvos protegidos. A composição precisa usar a cena normal, Main `a40672cf`, toque `4b791647`, vara `c29b80a9`, rede03 `3723cd9f`, seletor de espada `065ed2aa` e layout `9f2872fd`. A prova de sete casos da cena confirmou essa seleção durante a transação. [Recibo nativo](../e1_sword_local_rehearsal_20261112/scene_native02.json)

## Sucessores obrigatórios ou condicionais

| Posição zero-based | Alteração e critério |
| --- | --- |
| 65 · Integração | Derivar de `test_integration_net03.gd` e transplantar somente o caso de linha de visão do `test_integration_sword_bridge02.gd.txt`. Preservar os casos da rede03 e a parede do mapa real. O novo alvo deve estar dentro da lâmina, com origem e destino caminháveis. A barreira bloqueia o dano com um custo e um contato consumido. Removê-la deve restaurar a linha de visão. |
| 66 · Campanha | Usar a [rota pela cena normal](normal_scene_touch_handoff01.md) e adaptar somente as saídas ao contrato `fixed_reports_transaction`. Preservar `campaign_work_report.json` obrigatório, `campaign_work_failure.json` condicional e os campos consumidos da prova original. A rota exige 18/18, pisos 1–12, Abismo 1, Rony, Continuar, restauração e os seletores reais. |
| 67 · Ferramentas | Derivar de `test_tools_input_flow_net03.gd` e transplantar somente `_sword_inputs()` da revisão privada. Alvo sul a 23 px deve acertar com tier capturado. O antigo alcance de 38 px deve gastar uma única ação e falhar no volume assinado. Preservar a agricultura, mineração, pesca, os casos e o oráculo da abertura rede03. |
| 80–83 · Matrizes normal | Quatro freezes novos mudam apenas o pin de Main `514a4e22` para `a40672cf` e quatro leitores mudam apenas o literal do freeze. Derivar 80/82 dos freezes de rede e 81/83 dos freezes de toque. Preservar o pin `4b791647` nas duas últimas derivações e os casos, guardas e relatórios das quatro matrizes. |
| 52 · Movimento e tiers | Primeiro executar o script net03 assinado. Preservar o alvo leste a 32 px, o timing 340/120 ms, o custo, a troca tardia de tier, a progressão e os 12 casos da abertura da rede. Somente criar sucessor se o ensaio demonstrar uma suposição legada. |
| 60 · Recompensas | Primeiro executar o teste assinado. O guardião a 24 px intersecta os volumes cardeais na inspeção anterior. Exigir XP único, remoção do guardião, abertura de piso e persistência da recompensa ao continuar. Só alterar o fixture se a direção escolhida falhar no espaço real. |

Os testes 14, 58 e 68 continuam com as fontes atuais no primeiro ensaio. O 14 troca de slot durante um trabalho já capturado. O 58 mede dinamicamente Main e toque e protege a entrada da rede. O 68 lê o Main ativo e preserva os 42 contatos da abertura. Acrescentar prova focal de toque automático com o gesto autoral da espada, os limites do HUD e um clique comum, além do percurso de campanha por teclado.

## Validação do novo worker

Separar o Main histórico `514a4e22`, usado na prova da linhagem da vara/rede, do Main ativo `a40672cf`, usado nos novos freezes e nos oráculos de execução. Verificar os hashes dos arquivos históricos e a transformação exata dos quatro freezes, preservando todas as dependências ativas além do pin de Main. Os oráculos da rede/toque passam a exigir `a40672cf` nos relatórios que já leem Main e `4b791647` no toque. Proteger o seletor e o perfil da espada, as fontes referenciadas, o helper de layout e os três arquivos temporários da transação.

Primeiro rodar 65, 66 e 67, depois 52/60 e as matrizes 80–83. A execução completa deve registrar 84/31, ausência de falhas e restauro do adaptador, Main e seletor conforme o estado anterior. As duas provas anteriores de rede e toque preservam seus planos e recibos. [Revisão anterior dos consumidores de espada](../e1_sword_rod_net_bridge_20261112/handoff01.md)


O [manifesto dos sete sucessores](sword_normal_consumers02.json) contém as três adaptações e as quatro matrizes. A [geração](prepare_sword_normal_consumers01.py) preserva os testes anteriores e deixa os `.gd.txt` no dossiê. Materializar os sete pelos nomes correspondentes em `tests/` e usar `--consumers` no [ensaio reversível](../e1_sword_local_rehearsal_20261112/rehearse_scene_sword01.py) para passar também pelas duas suítes intactas. Esse lote focal ainda precisa de execução.
