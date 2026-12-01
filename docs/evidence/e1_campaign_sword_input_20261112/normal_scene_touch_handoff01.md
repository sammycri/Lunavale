# Campanha na cena normal com espada, layout e toque

O [sucessor preparado](../../../tests/test_campaign_sword_normal_scene_touch01.gd.txt) carrega `scenes/main.tscn`. A cena inicializa a vara, a rede03, a espada e o layout a partir dos seletores e scripts nos seus caminhos normais. O teste verifica os hashes do Main `a40672cf`, do adaptador `4b791647`, do seletor temporário da espada `065ed2aa` e do perfil `2aa5f1eb`. Confere também a cena, o projeto, a vara, a rede03, o layout e o planejador. [Manifesto de fontes](normal_scene_touch_sources01.json)

A rota dos 18 capítulos e as funções de aproximação, combate e input são idênticas à [campanha privada aprovada](layout_net03_review01.json). O perfil normal da espada contém os mesmos clips, tiers, texturas e volumes de contato. Mudam apenas `status` e `normal_publication`. O título, o prólogo, o combate e Continuar usam eventos de teclado. As demais interações preservam a coreografia de colisões e chamadas de interface da bancada anterior.

## Execução coordenada

1. Aguardar a restauração da bateria 84 de toque. Materializar `tests/test_campaign_sword_normal_scene_touch01.gd` com SHA `31d6c54362a3a0c90208e4ebb4d37762feae8d9f42536e6b4c76ccde7522b1f6`.
2. Em cópia isolada ou sob o mesmo envelope reversível da [cena normal já ensaiada](../e1_sword_local_rehearsal_20261112/scene_native02.json), instalar o Main `a40672cf`, o toque `4b791647` e o seletor temporário `065ed2aa`. Preservar vara, rede03 e `project.godot`. O helper `scripts/combat_feedback_layout.gd` deve ter SHA `9f2872fd…`.
3. Rodar sem seletor de perfil pela linha de comando.

~~~powershell
python tools/run_scoped_candidate.py --godot $godot --script res://tests/test_campaign_sword_normal_scene_touch01.gd --mode headless --timeout 720 --output res://test-results/e1_campaign_sword_normal_scene_touch/headless01
~~~

O resultado esperado registra seis seleções ativas, 18 capítulos, os 12 pisos da história, combate no primeiro piso do Abismo, missão do Rony, Continuar e restauro do progresso isolado. Conferir `source_pins == source_pins_after`. Restaurar o Main, a ausência anterior do seletor da espada e o hash anterior do toque pelo envelope coordenado. O modo de toque emulado tem bancada própria. [Plano da bateria combinada](full84_normal_scene_plan01.md)


O [ensaio pela seleção normal](normal_scene_touch_native01.json) passou os 18 capítulos, 15 lutas e 3.368 eventos de entrada. A execução repetiu 142 golpes pagos, quatro sem alvo no instante de contato e zero iniciados fora do alcance. O envelope restaurou o Main, o seletor da espada e o progresso isolado. [Arquivos originais](normal_scene_touch_native01.zip)
