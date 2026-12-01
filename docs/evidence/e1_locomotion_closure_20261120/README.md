# BL-011 — coordenação artística de locomoção

20/11/2026. **Parecer favorável para idle, caminhada, corrida, dash e transições no escopo examinado.** Não encontrei defeito que exigisse alterar a arte já aprovada. Este laudo preserva o aceite de BL-011.03 e preenche a comparação conjunta atual nos três relógios. Ações/ferramentas de BL-011.04 e o encerramento do cartão principal dependem dos respectivos pareceres; não estão aprovados por esta prova.

## Prova atual

O Main original do [release verificado](../e1_mining_release_verification_20261120/README.md), SHA `9f841364f693b33e4b932e14b2f3c62508c5d7fb2f3d4db4020acb96a46f8f65`, recebeu eventos reais de teclado. Cada frequência abre título/prólogo com save exclusivo, faz uma única colocação inicial fracionária e percorre as oito direções sem reposicionar o ator. A arena seca e o obstáculo final são fixtures explícitas de calibração.

| Atualizações | Verificações | Estados nativos gravados | Ciclo8vistas1× | Pausa/colisão |
|---|---:|---:|---|---|
|30Hz|2.856|817|[filme30](cycle_30.mp4)|[ciclo de vida30](lifecycle_30.mp4)|
|60Hz|5.282|1.623|[filme60](cycle_60.mp4)|[ciclo de vida60](lifecycle_60.mp4)|
|144Hz|12.152|3.913|[filme144](cycle_144.mp4)|[ciclo de vida144](lifecycle_144.mp4)|

**20.290 verificações, zero falhas;6.353 estados nativos.** Sequência por vista: repouso→andar→Shift/correr→soltar direção mantendo Shift→parada autoral→Ctrl/dash→repouso. Depois, corrida→pausa→Continuar→colisão→repouso e dash bloqueado. Não foram injetados relógios de animação, quadro ativo, velocidade ou posição durante o percurso. O avanço do andar/correr vem da distância; cada dash livre percorre100,8unidades.

Os filmes são composições offline dos comandos produzidos por `Main.draw_character`, com o corpo no tamanho47 lógico. **Não são capturas GPU.** Cada painel agrupa um trecho real sequencial da mesma execução; não há oito atores simultâneos no jogo. O enquadramento acompanha os pés com origem inteira para comparar a passada; isso não é uma nova prova da câmera de BL-013. Piso quadriculado, sombra e retângulo de colisão são calibração. O obstáculo nos filmes corresponde ao retângulo colocado após o último tick de retomada, não a um asset de cenário.

## Leitura artística

- [Repouso1×](idle_contact_1x.png): pés apoiados e próximos, ombros relaxados, oito orientações próprias. Não há passada congelada ou abertura exagerada de pernas no repouso.
- [Andar1×](walk_contact_1x.png): laterais mostram passagem entre contatos opostos; frente e costas alternam o avanço de cada perna. As diagonais mantêm orientação e volume, sem girar para outra vista no meio da passada. Na frente, camisa/bolsa permanecem consistentes; a marcha não volta ao problema de pernas abertas da referência inicial.
- [Corrida1×](run_contact_1x.png): extensão e recolha de pernas mais amplas, braços opostos e breves poses aéreas. O ciclo64unidades e a velocidade178 produzem2,78125ciclos/s; a caminhada usa48unidades a112,2,3333ciclos/s. O deslocamento da grade combina com essas passadas. Não há continuação da corrida no lugar depois de a base bloquear o corpo.
- [Dash sem rastro1×](dash_contact_1x.png): corpo inclina/abaixa no impulso, comprime e recupera apoio. A leitura é própria nas laterais, frente e costas; não depende de reutilizar os PNGs da corrida ou do efeito de rastro. As fontes das duas ações são distintas nas oito vistas.
- [Parada1×](run_stop_contact_1x.png): a nova rota solta o quadro4 da corrida nas oito vistas. A entrada conserva exatamente seu bitmap e registro; braços/tronco recolhem antes do repouso, sem mudar a escala. O gesto termina apoiado. Na pausa, corpo, fase e deslocamento ficam congelados; Continuar retoma o controle. Na colisão, o ator permanece fora do obstáculo e o ciclo cessa.

As [galerias de repouso](gallery_idle_1x.png), [marcha](gallery_walk_1x.png), [corrida](gallery_run_1x.png), [parada](gallery_stop_1x.png) e [dash](gallery_dash_1x.png) preservam a proporção real. Pranchas apoiam a leitura; a revisão temporal também considerou os estados consecutivos da entrada, emenda, parada e recuperação dos três relógios. Não considero contagem de PNGs ou PASS lógico uma aprovação artística por si só.

### Limite temporal explícito em30Hz

O timing publicado reserva24ms ao primeiro quadro de recuperação do dash (fase0,80–0,88). A amostragem30Hz desta rota não o exibe como quadro separado: sete vistas passam de f2 para f4, e Sul de f3 para f5. Impulso, trajeto, acomodação e neutro permanecem legíveis;60/144Hz observam todas as poses. **Não afirmo igualdade na quantidade de quadros apresentados entre relógios.** É a temporização aprovada desde21/10, sem regressão de pixels ou dinâmica. O laudo não altera essa duração para forçar cobertura de PNGs; a diferença está registrada no [recibo](receipt.json).

## Preservação de aprovação anterior

O catálogo normal continua SHA `c09948bf07bca6c0fc1cd66a8934976aa92c5aea4fac0c71359711d947086ba1`, igual ao [aceite final das64 paradas](../e1_runstop64_20261030/independent_release80_QA01/review01.json).172 pins publicados/contratos conferem;136 PNGs da [auditoria de locomoção anterior](../../../assets/art/motion_v5/evidence/locomotion_before/result.json) permanecem literalmente iguais. O overlay posterior da roupa frontal está incluído no conjunto publicado conferido.

As64 transições continuam selecionáveis sem opt-in em cada relógio. A **prova temporal nova cobre8 origens (quadro4)**; as outras56 conservam o aceite histórico individual de input/GPU por identidade das fontes e catálogo, não são apresentadas como recapturadas. O [parecer histórico do dash](../e1_motion_independent_20261021/README.md) continua válido como fonte e complemento GPU; os estados intermediários contraditórios dos READMEs antigos são históricos e não substituem C099/backlog.

## Fontes e reprodução

[Pins](source_pins.json) · traces nativos [30](trace_30.json.gz), [60](trace_60.json.gz), [144](trace_144.json.gz) · [recibo](receipt.json) · [integridade](integrity.json). Os comandos guardam path/rect/transform/tinta/posição e a ordem dos rastros/corpo. O leitor original faz a seleção de amostra e escala; o compositor não escolhe outra pose nem fabrica intermediários.

Após [montar o release](../e1_mining_release_verification_20261120/stage_verified_mining01.py), execute `source/reproduce.py --godot <Godot_console.exe>`. Fontes `.gd.txt` ficam arquivadas sem poluir a importação de scripts do jogo. As saídas novas ficam em test-results; a aceitação aqui permanece imutável. A primeira tentativa local abortou no parse por usar `normalized()` numa constante do harness; foi corrigida para dado de instância antes das três execuções válidas. Não houve alteração de runtime/ponteiros/assets, nova geração, compra ou uso do desktop/GPU.
