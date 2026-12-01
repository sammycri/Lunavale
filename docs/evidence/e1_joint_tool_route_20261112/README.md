# Percurso conjunto das sete ferramentas no jogo normal

O [teste](test_joint_tool_route_normal02.gd.txt) abre o título e o prólogo na cena publicada, com progresso separado. Cada taxa usa uma sessão contínua, com caminhada real de Fazenda → Lunavale → Lago Sereno → Lunavale → Bosque. As três sessões usam o Main `74167b3a…` e as famílias ativas, incluindo picareta e espada. Os alvos declarados são um cobre na borda da fazenda, uma borboleta com órbita no bosque e um slime passivo para medir o golpe. Terreno, colisões, entradas, navegação e outros objetos da cena permanecem ativos. A pesca usa a margem e a sessão reais.

- Enxada, sementes e regador começam na mesma célula. Trocar de slot e apertar Espaço outra vez antes do contato preserva a ação capturada. A pausa congela a enxada. Cada ação produz uma marca, debita três de energia uma vez, e o plantio continua regado no bosque.
- A picareta conserva o alvo quando o jogador escolhe a espada. Abrir e voltar do mapa congela o feedback sem trocar de região. Ao caminhar pela borda, o texto do minério ainda tem cerca de 0,67 s de vida. A chegada limpa o texto e a marca, enquanto o cobre ganho permanece no inventário.
- A vara bloqueia a troca durante a sessão. Escape recolhe sem recompensa. O segundo lançamento, seguido de um novo toque de Espaço com a boia submersa, concede dois peixes. A viagem seguinte mantém os peixes e termina com o contexto de pesca limpo.
- A rede consome uma captura mesmo após trocar para a espada. A categoria sobe uma unidade, a espécie entra no caderno e a confirmação aparece no HUD, com zero partículas no mundo. A primeira execução da bancada confundiu a chave da espécie com a pilha da categoria. Os brutos preservam a falha e a versão seguinte confere as duas contagens separadamente.
- A espada acerta uma vez mesmo após trocar para a rede. O número de dano mantém a identidade do slime e o layout calcula os limites do inimigo no controlador. A recuperação libera os dois contextos e não repete o dano.

Passaram 62 verificações em cada taxa, com 2.256, 4.068 e 10.984 eventos reais de entrada. As fontes permaneceram estáveis e o progresso privado foi restaurado. [Resumo dos três ensaios](native_review01.json) · [Logs e relatórios](native_tool_route01.zip)

Materializar o teste em `tests/test_joint_tool_route_normal02.gd` e usar saída inédita para cada taxa.

```powershell
python -B tools/run_scoped_candidate.py --godot $godot --script res://tests/test_joint_tool_route_normal02.gd --mode headless --timeout 170 --output res://test-results/e1_joint_tool_route_repeat60 -- --rate=60
```

O ensaio cobre o equipamento inicial e as direções efetivamente usadas no percurso. Revisão gráfica de todas as vistas e tiers, contato óptico da mineração, oclusões e dispositivos permanecem no escopo maior de BL-011.04.
