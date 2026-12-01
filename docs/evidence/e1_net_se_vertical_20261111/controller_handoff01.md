# Rede SE vertical no controlador privado

O adaptador é ativado somente pela bancada. Ele herda o início da ação e o relógio do controlador normal, conserva a orientação, a região, a posição da ação e o nível global capturados, e seleciona sempre a mesma arte SE. A troca de nível durante o gesto não muda a rede ou a abertura. As outras direções permanecem no controlador original.

O candidato a contato é o interior do aro autorado a 160 ms, com raio de inseto 3 px. A abertura é conferida em relação à fonte congelada. A captura ocorre uma vez sobre a posição corrente do inseto, respeita a linha de visão nativa e usa a mesma transação de energia, inventário, caderno de campo, XP, remoção e feedback do jogo. Gestos no vazio continuam livres. A transação já aceita no jogo é reutilizada sem alterações.

A bancada abre uma história privada, chega uma vez ao bosque e usa as teclas reais para posicionar o herói diante de um inseto nativo. Primeiro tenta perto dos pés, depois se aproxima para deixar o inseto sob o aro. Não reposiciona o inseto, não muda sua fase, não ajusta o relógio e não injeta o alvo na ação. Quatro gestos no vazio verificam os níveis globais 0–3, inclusive mudança durante o gesto, input repetido e pausa. O bosque permanece sem alterações e o progresso privado é descartado. Trata-se de percurso automático e delimitado.

```powershell
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_SE_vertical_natural01.gd --output res://test-results/e1_net_SE_vertical_natural_cpu01 --mode headless --timeout 160
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_SE_vertical_natural01.gd --output res://test-results/e1_net_SE_vertical_natural_gpu01 --mode gpu --timeout 180
```

O ensaio é apenas SE. A leitura da malha rígida deve ser revista em contexto. A autoria ainda não executou esta bancada. A família continua sem publicação.
