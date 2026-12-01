# Norte e variantes de leste da picareta

A exportação acrescenta as poses norte aos dados pendentes de sul, sudeste e sudoeste. Os valores e as assinaturas das três vistas anteriores foram preservados. O leste tem uma definição própria de variantes, mantida fora do seletor estático até a prova de cada faixa no `Main` base.

## Norte

- Quatro níveis e ramos livre e admitido. Os cinco quadros usam 0, 100, 140, 180 e 400 ms. O contato permanece em 140 ms e a duração em 475 ms.
- O ramo livre usa as duas poses compactas de preparação K0/K1 e a pose K2 de golpe no vazio. O ramo admitido preserva as poses de ombro, mãos e atlas do controlador combinado. As poses publicadas de abertura admitida e saída fecham o ciclo.
- O exportador testou 40 quadros, 360 reconstruções em nove posições do personagem e 720 comandos. As posições incluem coordenadas fracionárias, negativas, inteiras e dois exemplos da mina. Os offsets de corpo e arma são aplicados antes de arredondar. As quatro máscaras admitidas no marco de contato foram vinculadas pelo comando e pelo hash do atlas.
- Três camadas de corpo do ramo livre foram copiadas byte a byte para `assets/art/action_v6/mining_frame_family_candidate01/north/`. Os caminhos de evidência e as classes de teste ficam no gerador.

## Leste

Cada nível guarda quatro quadros comuns e três variantes K2. Em `contact_by_band[band]`, `frame` contém os comandos sem ajuste espacial, `head` traz a definição de contato e `semantic_offset` traz o deslocamento x/y do ponto de trabalho antes de arredondar. `semantic_offset` é independente do ocupante da célula. Use os dados em ambos os ramos, conforme `branch_applies_to`.

1. Calcule `fposmod(feet.y,32)`. A faixa alta termina antes de 13 px, a baixa começa acima de 19 px e os valores de 13 a 19 px ficam no centro.
2. Some o `semantic_offset` ao pé em precisão escalar, antes de converter o ponto para `Vector2`. O deslocamento horizontal vale +2 px quando a coluna local do ponto é menor que 3. Para a linha centralizada no limite da célula, o deslocamento vertical vale −2 px no intervalo `[-2,0)` e +2 px em `[0,2)`.
3. O contato K2 usa o deslocamento inteiro. Nas outras fases, multiplique por `smoothstep(0.04,0.14,t)` antes de 140 ms, por 1 até 180 ms e por `1 - smoothstep(0.18,0.28,t)` depois. Arredonde o deslocamento obtido e aplique-o após a projeção somente à ferramenta e à camada das palmas. Se K0 usar deslocamento vertical negativo, selecione o PNG de punho declarado no campo `negative_key_zero_bridge`.

O gerador reproduziu exatamente 27.680 reconstruções de pose, incluindo todos os comandos de cada quadro em comparação com `EastGrip`/`EastRamp`, cobrindo 11 deslocamentos resultantes. Ele percorreu cada milissegundo da ação nos quatro níveis em 14 posições de pé, incluindo as fronteiras das bandas, e usou pontos adicionais nas bordas das janelas de linha e coluna. Trata-se de equivalência de projeção. A seleção, a oclusão e o efeito ainda precisam ser verificados nas três bandas em jogo com o leitor do candidato.

## Reprodução e recibos

- [Perfil de quatro vistas](samples/profile_four_static01.json) · [máscaras de contato](samples/contact_heads01.json)
- [Variantes de leste](samples/east_variants01.json) · [recibo de reprodução](samples/report01.json)

Da raiz do projeto, com as fontes assinadas da bancada disponíveis, execute o extrator em uma nova pasta de resultados. O montador reaproveita os valores do perfil sul original diretamente. Assim evita alterações de precisão causadas por uma segunda passagem pelo leitor JSON do Godot.

```powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/all01/tiers01'
python -B "$work/run_joint_all_tiers01.py" --godot $godot --output test-results/mining_pose_prepare --prepare-only
python -B "$work/pose_export02/run_pose_export02.py" --godot $godot --output test-results/mining_pose_north_east_new
```

O `Main`, o catálogo e o seletor normais não são acionados pelo extrator. As variantes oeste, nordeste e noroeste ainda precisam de exportação e prova próprias.
