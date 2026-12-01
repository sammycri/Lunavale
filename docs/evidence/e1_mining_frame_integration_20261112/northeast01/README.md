# Leitor das poses de mineração a nordeste

O módulo `scripts/mining_frame_northeast.gd` usa o [perfil assinado](../../e1_mining_joint_scene_20261112/all01/tiers01/pose_export04/samples/northeast_variants01.json) das quatro picaretas. Ele verifica o relógio, as duas poses de preparação livre, a ordem das partes, a definição de metal e as 34 regiões de corpo. A família compartilha os validadores de quadro, testemunha de contato e textura com as outras vistas.

## Contrato

- `configure(raw, read_frames, matches_contact)` retorna `valid` com `tiers`, `variants` e `sources`. Cada nível contém `free, admitted, head`. As variantes usam o início do quadro em milissegundos. Carregue as texturas pelo verificador assinado da família.
- `capture_plan(intent, admitted, target)` congela sequência, célula, ramo, tamanho, ID e posição. O alvo admitido precisa ter `cell, resource_id, resource_position, footprint` coerentes com a célula do seletor. O gesto livre usa o próprio plano e as duas poses de preparação assinadas. A posição capturada define a extensão do golpe 2×2 até o fim do movimento.
- `depth_target_id(plan, age)` retorna um ID apenas em K2 de um golpe admitido 2×2. O chamador pode procurar essa reserva no índice ou aproveitar o recurso já localizado pelo callback. A observação viva tem `id, pos, removed, geometry`, com `valid e sort_position` na geometria. Use as mesmas informações para o desenho e o efeito anterior à alteração de HP.
- `apply(pose, variants, plan, age, head, live_target)` recebe uma pose recém-reconstruída. Aplica a rampa de extensão, substitui o recorte do tronco e mantém os pés. Em K2, a cabeça vai de −10 a +10 apenas se a reserva capturada ainda existe no mesmo lugar e à frente dos pés. A profundidade retornada em `pose.contact_head.expected_depth` deve alimentar o efeito. O outro segmento da ferramenta conserva −30. Após a quebra, a extensão fica e a cabeça volta a −10.

## Prova focal

O [recibo](report01.json) registra 7.200 composições comparadas com os dados e o controlador de referência. Foram 252 preparações livres, 10 texturas importadas verificadas e 864 solicitações de observação durante K2. Somente as 108 composições com reserva viva à frente usaram profundidade +10. As 108 após a quebra e as outras 864 comparações K2 mantiveram −10. O ensaio também verifica recusas de dados e limites do relógio. A prova ocorreu sem janela e cobre a leitura e composição. O percurso com entrada, dano e desenho na cena integrada requer o ensaio da família.

Na pasta do projeto, execute com `$godot` apontando para o executável de console e os PNGs assinados já importados.

~~~powershell
python -B docs/evidence/e1_mining_frame_integration_20261112/northeast01/run_frame_northeast_reader01.py --godot $godot --output test-results/e1_frame_northeast_reader_repro
~~~
