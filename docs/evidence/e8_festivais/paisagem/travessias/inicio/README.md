# O primeiro passo dos moradores

A primeira visita exige preparar 34 ambientes onde os moradores circulam. Cada ambiente possui uma cópia de sua geometria, mantida fora da árvore de cena. As cópias são liberadas ao fechar a campanha. Os 34 nós fora da árvore registrados nas amostras da jornada também incluem essa geometria. É importante acompanhar a variação desse contador durante a partida e confirmar a liberação na saída.

O cálculo da malha verificava a presença dos recursos do mapa em cada posição candidata. O mundo agora projeta as bases ativas uma vez sobre a malha de posições dos pés. A base de uma parede permite encostar em sua borda direita ou inferior. Um recurso sólido bloqueia o contato até na borda. A geometria de água, portas, chão de interior e mina continua sendo consultada na posição exata. Essa preparação também é usada pela rotina que conduz as partidas de teste. A malha de teste tem espaçamento de oito pixels e a dos moradores, de dezesseis. As duas são independentes da grade de plantação.

| Verificação | Resultado |
| --- | --- |
| [Posições de passagem](equivalencia.json) | 3.089.280 consultas em 123 cenários, nenhuma diferença entre a malha e a colisão do jogo. |
| [Construção pareada](pareado.json) | 34 ambientes, 43.430 vértices por rodada. Mesmos vértices, ligações e componentes conectados nas seis rodadas. |
| Custo agregado das rotas | A mediana das seis somas caiu de 2.130,4 para 679,6 ms. O tempo das demais tarefas de construção de cada ambiente, medido separadamente, somou 196,9 ms na mediana. Ainda se percebe a preparação inicial. |
| [Medição sob carga](sob_carga.json) | Série separada, com várias partidas de validação abertas. A comparação acima usou somente a jornada longa em paralelo. |

Para repetir, [equivalencia.gd](equivalencia.gd) compara as duas malhas em sete datas, depois da remoção de recursos, nas casas, na Aurora e em uma expedição válida do Abismo. A primeira montagem da prova não iniciou a expedição antes de solicitar os andares. Foi interrompida e descartada. O registro válido usa a mesma preparação de piso do jogo. O perfil precisa ser isolado como nos demais ensaios da [travessia](../README.md).

[preparo.gd](preparo.gd) mede a versão atual. Para obter a comparação, trabalhe numa cópia descartável, duplique `scripts/npc_routine.gd` como `rotas_base.gd` na raiz dessa cópia, retire a declaração `class_name` do duplicado e aplique [repor.diff](repor.diff) sobre ele. Use `-- --pair` no roteiro. A ordem de construção das versões é invertida a cada rodada. Os tempos nos registros estão em microssegundos. As medições foram feitas no Windows com a Godot 4.7.2.
