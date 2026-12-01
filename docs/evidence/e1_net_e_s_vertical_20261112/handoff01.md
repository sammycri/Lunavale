# Rede vertical E / SE / S

Leste e sul receberam nove poses ativas próprias e nove projeções da mesma rede. O leste conduz a descida pelo braço visto de perfil e dobra o joelho sobre o apoio adiantado. O sul apoia o peso pela frente e faz o aro cair quase à frente dos pés, com a mão baixando pelo lado. As duas poses de repouso de cada vista vêm literalmente do jogo atual. A vista SE de referência conserva seus PNGs e os tempos aprovados.

As [poses em tamanho de jogo](source_E_SE_S_1x01.png), a [descida em 3×](source_E_SE_S_drop_3x01.png) e o [corpo isolado](source_E_SE_S_body_3x01.png) mostram a mão descendo em vez de varrer lateralmente. A malha nova de E/S começa arredondada acima do aro, amassa lateralmente quando o gesto desacelera e pende na retirada. A proposta para SE está registrada em [mesh_followup01.json](mesh_followup01.json).

A [comparação geométrica](reach_comparison01.json) usa os mesmos pivô e densidade. Em pixels do jogo, o centro no contato fica aproximadamente a (+28,5, −1,7) dos pés em E, (+27,7, +7,6) em SE e (+1,7, +19,3) em S. A mão fica a cerca de 19,7, 23,2 e 25,5 px do centro do aro, respectivamente. A abertura interna de cada vista deriva do aro desenhado. A facilidade de alinhar esses centros e a captura visível aguardam o ensaio no bosque.

Os dois desenhos manuais do Workbench produziram 14 [arquivos brutos conferidos](download_receipt01.json) e 20 containers PNG sem alteração de RGBA. A [fonte privada](../../../assets/art/action_v6/net_e_s_vertical01/private01/fixture01.json) está congelada. A bancada compara E/SE/S a 30/60/144 Hz e lê 36 PNGs nativos com foco contínuo. Esta entrega verifica a fonte e conserva o jogo normal.

```powershell
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/review_net_e_se_s_vertical_source01.gd --output res://test-results/e1_net_e_s_vertical_source_cpu01 --mode headless --timeout 160
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/review_net_e_se_s_vertical_source01.gd --output res://test-results/e1_net_e_s_vertical_source_gpu01 --mode gpu --timeout 180
```
