# Proposta de ativação da família 03

O encaminhador [v12](test-rod-net-release-v12.ps1.txt) usa o mesmo worker do ensaio da família 03. Ele exige o Main `514a4e22`, os dois seletores assinados, 84 suítes e 31 saídas protegidas. O [patch do encaminhador padrão](test_forwarder_proposed03.patch) muda a chamada de v11 para v12. [Hashes da proposta](wrapper_proposal03.json)

A [transação](promote_profile03.py) aceita somente o ensaio completo de 84 suítes que restaurou o ponteiro anterior. Ela confere o relatório, o log e os hashes das 84 suítes. O diário guarda os bytes do ponteiro e do encaminhador anteriores. Depois de instalar v12, o ponteiro candidato e o encaminhador, a transação exige aprovação do preflight pelo próprio `tools/test.ps1`. Uma falha restaura os três caminhos. Nenhum passo de promoção inicia o Godot.

```powershell
python -B docs/evidence/e1_net_retake_release_20261112/promote_profile03.py --plan --evidence res://test-results/e1_net_retake_full84_01
python -B docs/evidence/e1_net_retake_release_20261112/build_normal_smoke03.py --install-test
python -B docs/evidence/e1_net_retake_release_20261112/promote_profile03.py --apply --evidence res://test-results/e1_net_retake_full84_01 --journal res://test-results/e1_net_retake_promotion_01
```

Use `--rollback res://test-results/e1_net_retake_promotion_01` para restaurar o ponteiro e o encaminhador a partir do diário. O rollback remove apenas o v12 com os bytes conhecidos e registra eventual mudança externa nas configurações.

## Verificação sul e norte no jogo normal

O teste abre a cena normal por `res://scenes/main.tscn`, confere a seleção das 88 texturas da família 03 e cria seu próprio slot em `user://`. Ele aciona o título e o prólogo, chega ao bosque e usa input para capturar um inseto vivo. Cada direção inclui gesto vazio, tentativa fora da abertura, captura na boca e recuperação. O fim do teste restaura o progresso em memória e remove só os arquivos do slot de teste.

```powershell
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_retake_normal_smoke03.gd --mode gpu --timeout 180 --output res://test-results/e1_net_retake_normal_s_01 -- --view-south
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_retake_normal_smoke03.gd --mode gpu --timeout 180 --output res://test-results/e1_net_retake_normal_n_01 -- --view-north
```

Repetir em `--mode headless` com uma saída nova é possível. Em cada relatório, conferir `passed=true`, `script_or_profile_injected=false`, um único inseto registrado, nenhuma recompensa no erro e foco válido na captura gráfica. O Main deste gate usa o aviso de captura em vigor. A correção do aviso tem integração própria.

O parser do PowerShell passou. O plano foi verificado sobre os arquivos normais atuais. A ativação, o rollback explícito e o rollback por falha foram exercitados em arquivos temporários. A ativação e o teste normal ainda aguardam a conclusão das 84 suítes. [Recibo estático](promotion_static_review03.json)


A [primeira bateria integral](full84_attempt01_review.json) aprovou as 84 suítes individualmente e reprovou o controle de integridade. A bancada do teste normal foi materializada durante o ensaio e apareceu como único caminho novo. O ponteiro e os 31 relatórios foram restaurados. A segunda execução começa com as bancadas já instaladas.

O [fechamento local](local_release_gate03.json) passou no segundo ensaio integral. A promoção foi aplicada e o preflight do encaminhador padrão v12 passou. Os testes S/N abriram a cena normal e passaram com 442 verificações e 40 capturas. O jogo normal seleciona a rede 03.
