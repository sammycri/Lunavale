# Ponte privada da espada com vara e rede

O [patch combinado](main_rod_net_sword_proposed01.patch) parte do Main publicado `514a4e22` e produz o [candidato](main_rod_net_sword_candidate01.gd.txt) `8df40020`. As alterações da espada reproduzem a ponte 8×4 assinada. A única âncora que precisou ser reposicionada foi a configuração inicial da espada, antes do carregamento da vara. A correção do aviso duplicado da rede foi incorporada. O [recibo](main_bridge_rebase01.json) registra a reversão byte a byte e a preservação do trecho nativo de dano, recuo e recompensa.

A [bancada](smoke_sources01.json) compila o candidato em memória. A vara e a rede usam seus seletores normais. A espada usa o perfil assinado em seleção privada pelo leitor de produção. A pesca, o erro e a captura da rede e quatro casos da espada passaram em 556 verificações, com 10 imagens GPU. A espada causou 14 no acerto leste inicial e 38 no acerto norte lunar, com as nove poses e um único evento por gesto. [Recibo do ensaio](smoke_review01.json).

O layout de combate continua na frente própria. A bancada cobre duas das oito vistas e dois dos quatro tiers no controlador combinado. A família completa tem evidência anterior no controlador privado da espada.

```powershell
python -B docs/evidence/e1_sword_rod_net_bridge_20261112/build_bridge_rebase01.py
python -B docs/evidence/e1_sword_rod_net_bridge_20261112/build_smoke01.py --install-test
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_sword_rod_net_bridge_smoke01.gd --output res://test-results/sword_rod_net_bridge_next --mode gpu --timeout 180
```

## Regressões de contato preparadas

| Posição na bateria de 84 | Resultado da inspeção |
| --- | --- |
| 52, movimento | A posição leste a 32 px continua dentro da lâmina. Manter o teste de progressão por tier. |
| 60, recompensas | A posição do guardião a 24 px intersecta nas quatro vistas cardeais. Revalidar a recompensa e a abertura da passagem no Godot. |
| 65, integração | O positivo leste a 24 px e o negativo atrás continuam válidos. O alvo da parede a 64 px ficou fora da lâmina, então foi acrescentado um caso separado com alvo dentro do volume e linha de visão bloqueada. |
| 66, campanha | O piloto ainda se aproxima até 60 px e inicia ataques abaixo de 74 px. O sucessor só registra distância, volume, linha de visão, custo e a situação antes do contato. O resultado vai orientar a decisão de alterar o piloto. |
| 67, ferramentas | O slime sul a 38 px fica 9,93 px do eixo da lâmina, com raio de 3,36 px. O sucessor mantém essa posição como erro e usa um novo positivo a 23 px. |

Os [sucessores privados](regression_sources01.json) usam o mesmo candidato por seleção em memória. O instalador cria apenas scripts novos. Nenhuma suíte ativa da bateria foi alterada. As saídas dos dois testes com relatórios usam nomes próprios. O teste de integração escreve o resultado no console.

```powershell
python -B docs/evidence/e1_sword_rod_net_bridge_20261112/build_regressions01.py --install-tests
& '<Godot console>' --headless --path . --script res://tests/test_integration_sword_bridge01.gd
& '<Godot console>' --headless --path . --script res://tests/test_tools_input_flow_sword_bridge01.gd
& '<Godot console>' --headless --path . --script res://tests/test_campaign_sword_diagnostics01.gd
```

As regressões adicionadas e o diagnóstico da campanha aguardam execução. A espada continua sem ponteiro normal.

