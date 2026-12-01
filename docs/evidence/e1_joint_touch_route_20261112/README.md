# Toque, troca de ferramenta e suspensão na cena normal

A bancada usa a mesma célula de cultivo do [percurso das sete ferramentas](../e1_joint_tool_route_20261112/README.md). A preparação chega à célula por input de teclado. O título, prólogo, hotbar e Continuar usam eventos ScreenTouch enviados ao fluxo normal do Godot. A emulação automática do mouse fica ligada, sem injeção manual de eventos de dispositivo −1.

Em três ações de cada taxa, um dedo possui o joystick e outro possui Usar. O registrador observou o MouseDown automático antes do ScreenTouch do joystick. Esse clique não alcançou a camada de input do mundo. A troca pela barra deixou a intenção iniciada intacta.

- Perda de foco seguida de suspensão soltou os dedos, congelou a enxada, manteve o solo intocado e preservou os bytes do checkpoint privado durante a pausa. Uma nova pressão de Continuar retomou o gesto original e preparou a terra uma vez, com sementes selecionadas.
- Eventos `ScreenTouch.canceled` soltaram os dois dedos durante a semeadura. A semente já capturada chegou ao solo e saiu uma vez da mochila. O regador selecionado não disparou depois dos cancelamentos.
- Suspender com rega pendente salvou a plantação seca em Save5. Uma segunda instância de `scenes/main.tscn` abriu o título e leu o arquivo primário pelo botão Continuar. A rega interrompida não voltou. Um clique comum e novo na célula iniciou a única rega aplicada após a retomada.

Passaram 120 verificações, 90 eventos ScreenTouch e nove pares de dedos em 30, 60 e 144 Hz. Cada taxa usou duas instâncias normais e restaurou o progresso isolado. [Resumo e hashes](native_review01.json) · [Logs, readbacks e relatórios](native_joint_touch01.zip)

Materializar o [teste](test_joint_touch_route_normal01.gd.txt) em `tests/test_joint_touch_route_normal01.gd`. Usar uma saída nova para cada taxa.

```powershell
python -B tools/run_scoped_candidate.py --godot $godot --script res://tests/test_joint_touch_route_normal01.gd --mode headless --timeout 150 --output res://test-results/e1_joint_touch_route_repeat60 -- --rate=60
```

A execução é headless e envia notificações de foco e suspensão ao Main. Continua pendente a verificação em aparelhos, janelas com perda real de foco e a revisão gráfica de BL-011.04.
