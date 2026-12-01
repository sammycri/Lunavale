# Propostas de Main e ensaio isolado

O [diff somente da rede](main_net_only_proposed01.patch) parte do Main atual e o [diff após a vara](main_net_after_rod_proposed01.patch) parte do texto exato proposto pela vara. O gerador verificou os dois sentidos de cada diff e `git apply --check` do primeiro. O [recibo](main_patch_receipt01.json) vincula os hashes dos dois textos candidatos. Não foi aplicado nenhum diff.

A proposta preserva relógio, contexto global de nível, pausa, linha de visão e a transação nativa de inseto. Quando ativa, a família desenha o corpo e a rede no mesmo gesto. O evento resolve uma vez o polígono da boca usando a posição corrente do inseto. As duas chamadas de cancelamento limpam o contexto. Sem ponteiro, o Main conserva a ação atual.

O teste lê o arquivo de texto exato da proposta e o instancia como GDScript em memória. Confere primeiro que a seleção normal fica inativa. Depois carrega o perfil combinado assinado e injeta a seleção somente no objeto privado da cena. Usa input real no bosque, passa pelo erro no vazio e pela captura do mesmo inseto, verifica a abertura e restaura o progresso temporário. O caso após a vara verifica coexistência dos dois textos com a rede em uso, enquanto a vara permanece inativa.

A primeira bancada perdeu a observação da pose alta no caso de pausa. Ela só começava a procurar a pose após os três passos que abriam o menu. O [relatório inicial](south30_initial_main_report01.json) ficou preservado. A bancada 02 observa o quadro alto também antes da pausa. O [recibo do reteste](main_smoke_review02.json) cobre S a 30 Hz e N a 60 Hz, com e sem janela, em 904 verificações e 40 capturas. O conjunto inclui a abertura, o contato, o consumo único, a pausa e a volta ao repouso.

```powershell
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_main_proposal02.gd --output res://test-results/e1_net_main_proposal_S_cpu02 --mode headless --timeout 180 -- --view-south
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_main_proposal02.gd --output res://test-results/e1_net_main_proposal_N_axis_cpu02 --mode headless --timeout 180 -- --after-rod --north-axis --rate-60
```

Para capturas, repita com saída inédita e modo GPU. O seletor de produção e a regressão completa ainda requerem uma ativação de ensaio. As propostas continuam inativas.

Na regressão normal, os casos de `test_net_contact.gd`, `test_touch_input_flow.gd`, `test_integration.gd`, `test_motion_runstop64.gd` e `test_motion.gd` incluem insetos a distâncias do alcance antigo. Ao ativar a nova abertura em ensaio, revise os positivos de teste para colocar a posição no aro no instante do contato. Mantenha o movimento nativo e verifique também a recusa nas antigas posições fora da abertura.
