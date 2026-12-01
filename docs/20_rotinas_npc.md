# Rotinas de moradores — revisão 0.6

`scripts/npc_routine.gd` define destinos determinísticos para os 24 moradores. Cada morador permanece em sua região original. A rotina solicita um destino; apenas o controlador em `main.gd` movimenta o corpo, pela colisão real de `ValeWorld.move_actor`.

## Horários e lugares

| Período | Atividade |
|---|---|
| Antes de 12h | Primeiro posto de trabalho, mantendo as posições conhecidas dos serviços |
| 12h–14h | Pausa junto à mesa, praça, trilha ou margem |
| 14h–18h | Segundo ponto de trabalho próximo ao serviço correspondente |
| Após 18h | Convívio ou descanso na mesma região |
| Chuva, qualquer hora | Varanda, arco ou copa existente no cenário |

Os pontos são autorados individualmente. Bento circula entre ferraria e praça; Nilo entre loja e sementes; Lia e Sol entre clareiras e arco; Iara e Nara entre margem e cais; Flora entre viveiro e estufa. As 23 rotinas móveis têm cinco fases e posições finais separadas dos outros moradores da mesma região. Clóvis permanece junto à oficina em todas as fases. Sua condição de reparo continua pertencendo à campanha/controlador.

Abrigo significa espaço externo coberto por elemento já presente. Não foram adicionados interiores invisíveis, personagens removidos durante chuva ou teletransportes de horário. As rotinas não avançam fora do mapa ativo nem simulam viagens entre vilas.

## Contrato de integração

```gdscript
var routines = NPCRoutine.new()
routines.configure(world) # após world.configure, uma vez por entrada
var desired = routines.destination(npc, minutes, raining)
# desired: {key:String, label:String, target:Vector2, available:bool}
var path = routines.route(current_feet, desired.target)
# PackedVector2Array: origem exata, pontos intermediários e destino exato
```

`schedule(npc, minutes, raining)` é estático e retorna o pedido autorado sem consultar colisão. `destination` valida o destino e guarda o resultado por morador/fase. `route` retorna vazio para origem/destino inválido ou percurso inacessível; nunca troca uma origem inválida por uma posição arbitrária. A integração deve preservar posições durante trocas de horário e invalidar o trajeto quando a fase mudar.

A navegação usa pontos de 16px, restritos à área segura e fora de portas automáticas. As arestas cardinais começam como candidatas: ao solicitar uma rota, todas as suas arestas são verificadas com o movimento real; arestas bloqueadas são removidas antes de retornar qualquer percurso. A simplificação também amostra colisão e exige chegada válida nos dois sentidos. Assim, a grade não autoriza um salto entre pontos separados por obstáculo fino.

Grafos e arestas validadas são reutilizados quando a assinatura de geometria coincide. Alterações em obstáculos, água, cais ou portas invalidam esse cache. Fazenda, mina e interiores sem moradores não constroem grafo. Não existe escrita de save neste helper.

## Evidências

Executar:

```powershell
Godot_v4.7.2-stable_win64_console.exe --headless --path . --script tests/test_npc_routines.gd
```

Resultado medido nesta revisão: **4.991 verificações aprovadas**, 622 rotas e 71.849 passos de deslocamento real. Os destinos dos 24 moradores foram testados antes/depois de cada limite de horário, com chuva e tempo aberto. Todos os pontos autorados foram aceitos sem correção automática.

A simulação contínua executou 20 minutos por região a 30Hz, totalizando 864.000 atualizações de moradores. O relógio avança à taxa de produção, 1,35 minuto de jogo por segundo; atravessa todas as fases e alterna chuva durante deslocamentos. Nenhum corpo entrou em água, base sólida ou porta, nem sofreu deslocamento instantâneo. Casos adicionais exigiram desvios por casas, poço, arco e margem.

Na primeira medição local, construir o grafo levou 78–117ms por região e reentradas levaram 0–1ms. Na última execução conjunta, os valores foram 68–136ms e 0ms, respectivamente; a pior chamada individual de rota, incluindo desvios artificiais, levou 21,594ms. Estes são resultados locais, não garantia de desempenho em outros dispositivos. O relatório completo está em `test-results/npc_routines.json`. A bateria é headless, não utiliza GPU, não exporta executável e não lê/grava saves do jogador.

O teste do helper não substitui a integração do controlador: pausar durante conversa, preservar posições entre reentradas, respeitar a condição de Clóvis e selecionar corretamente interações continuam sendo responsabilidades de `main.gd` e seus testes.
