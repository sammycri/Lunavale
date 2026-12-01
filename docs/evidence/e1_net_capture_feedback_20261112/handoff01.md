# Aviso de captura da rede

No contato sul, o nome do inseto passa sobre o rosto do herói e aparece novamente na confirmação do caderno na interface. O texto de mundo nasce 42 px acima do inseto, sobe durante 1,2 segundo e é desenhado depois do herói. A [captura sul original](../e1_net_descent_review/combined_candidate01/native_combined01.zip) está em `south_gpu30/14_natural_capture_pose06.png`.

O [patch](main_net_feedback_proposed01.patch) remove somente a chamada que desenha o nome no mundo após a captura. O aviso com o nome e o registro no caderno continua na interface. A transação, o som, as mensagens de recusa e o efeito compartilhado das outras ações preservam seu código. A proposta parte do Main com vara e rede ativas. O diff atual da espada atua em outras funções e preserva a âncora da captura de insetos. A aplicação da espada ainda pode exigir sua própria atualização de base.

A bancada carrega cada texto exato de Main em memória, com os dois seletores normais, e repete o percurso de captura real no bosque. Ela verifica a mesma transação, o erro sem notificação, a contagem da cópia flutuante e o ciclo do efeito compartilhado. O comparador confere pose, contato e pixels do aviso da interface. O som foi preservado por inspeção do diff.

```powershell
python -B docs/evidence/e1_net_capture_feedback_20261112/build_net_feedback01.py --install-test
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_feedback_native01.gd --output res://test-results/e1_net_feedback_before_s_gpu01 --mode gpu --timeout 180 -- --view-south --baseline-feedback
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_feedback_native01.gd --output res://test-results/e1_net_feedback_after_s_gpu01 --mode gpu --timeout 180 -- --view-south
python -B docs/evidence/e1_net_capture_feedback_20261112/review_net_feedback01.py --before res://test-results/e1_net_feedback_before_s_gpu01/native --after res://test-results/e1_net_feedback_after_s_gpu01/native
```

Para repetir sem janela, use saídas novas e modo `headless`. A proposta permanece privada até a revisão das capturas.

