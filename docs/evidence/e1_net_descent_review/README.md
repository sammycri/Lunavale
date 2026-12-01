# Revisão do gesto da rede

A referência do jogador é passar o aro por cima de uma estaca vertical. O personagem eleva a mão com o cotovelo flexionado, posiciona a abertura acima do inseto e a abaixa no mesmo plano, com o peso do corpo acompanhando o gesto. Depois do contato, recolhe a rede perto do corpo. Nas vistas em que a profundidade encurta o cabo, a silhueta do aro e a posição da mão ainda devem explicar a empunhadura.

A [prévia de referência a 1×](baseline/gesto_1x.gif) e a [ampliação a 2×](baseline/gesto_2x.gif) reproduzem as poses privadas que já haviam passado nos percursos de captura. As prévias usam as fontes e os tempos do perfil, em velocidade reduzida para leitura. O [registro de trajetória](baseline/trajectory.json) mede os centros do aro e da mão na escala de exibição do herói.

No sul e nas duas diagonais para baixo, a abertura aparece à altura do peito no início e o cabo termina visualmente mais longo. No contato, a distância projetada da mão ao aro fica entre 25,48 e 26,34 px, ante 18,41–19,67 px nas laterais e 13,03–15,01 px de costas. As três vistas de costas têm uma preparação elevada e um trecho de descida no mesmo eixo horizontal. Nas laterais há um trecho alinhado, mas a passagem inicial da mão para cima do alvo precisa de revisão. As medidas são projeções da mesma ferramenta e servem para comparar a leitura das poses.

O [piloto frontal em movimento](../e1_net_front_raised_20261112/frente_antes_depois_2x01.gif) sobe a mão com o cotovelo flexionado, posiciona o aro no eixo do alvo e mantém quatro passos de descida. A distância mão–aro no contato passou para 23,89 px no sul e sudoeste e 24,80 px no sudeste. O topo começa em 32 ms nessas vistas, de modo que aparece na primeira atualização a 30 Hz. O contato segue em 160 ms com o mesmo polígono. A [comparação no bosque](../e1_net_front_raised_20261112/bosque_frente_2x01.png) e o [recibo](../e1_net_front_raised_20261112/native_front_review01.json) cobrem nove percursos, 1.914 verificações e 57 capturas. A tentativa inicial a 60 Hz no sul capturou o inseto e ficou retida pelo limite de deslocamento do teste antigo. O novo teste mede o deslocamento contra a trajetória autorada e considera até um pixel de diferença por arredondar duas posições da mão.

O [perfil combinado](combined_candidate01/merge_receipt01.json) acrescenta novas poses de preparação a leste e oeste. Nas laterais, a abertura desce no mesmo eixo em quatro passos de 8,39 px na escala do jogo. As três vistas de costas mantêm a preparação elevada original. A [prévia combinada em 1×](combined_candidate01/gesto_1x.gif) e a [ampliação em 2×](combined_candidate01/gesto_2x.gif) mostram as oito vistas juntas. Cada uma mantém a abertura de captura no lugar em que o aro chega ao alvo.

O [ensaio combinado](combined_candidate01/native_summary01.json) passou 24 percursos por input no bosque, 4.951 verificações e 152 capturas de tela. Cada direção passou a 30 e 60 Hz e tem prova gráfica a 30 Hz. A bancada do perfil conferiu os tempos a 30/60/144 Hz e os pixels visíveis das 88 texturas importadas. A [prancha do contato](combined_candidate01/bosque_8_vistas_2x01.png) mostra o resultado no quadro da captura. A notificação com nome do inseto ainda cruza o rosto do herói em parte das vistas e segue em BL-011.04. A integração com o controlador normal e as regressões de publicação continuam pendentes.

O [ensaio do controlador candidato](../e1_net_normal_support_20261112/main_smoke_review02.json) passou em quatro execuções com S e N, 904 verificações e 40 capturas adicionais. Ele executou as duas propostas de código em memória. O próximo passo é repetir o teste pelo seletor de produção e executar a bateria de regressão.

Para gerar uma prévia de outro perfil, execute da raiz do projeto:

```powershell
python -B docs/evidence/e1_net_descent_review/audit_descent.py <perfil.json> <pasta-da-previa>
```

Para repetir o ensaio combinado, defina `LUNAVALE_NET_REVIEW_PROFILE` como `res://assets/art/net_actions_v1/family_raised_candidate01.json` e `LUNAVALE_NET_REVIEW_SHA256` como o SHA do [recibo](combined_candidate01/merge_receipt01.json). Execute `tests/test_net_descent_profile01.gd` no modo gráfico pelo `tools/run_scoped_candidate.py`. Use `tests/test_net_descent_natural01.gd` para o bosque. As vistas aceitam `--view-east`, `--view-southeast`, `--view-south`, `--view-southwest`, `--view-west`, `--view-northwest`, `--north-axis` e `--view-northeast`. Acrescente `--rate-60` para a rodada a 60 Hz.
