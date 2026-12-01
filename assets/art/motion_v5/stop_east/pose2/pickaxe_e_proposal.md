# Proposta técnica — próximo piloto picareta E / BL-011.02

Estado: **proposta apenas; nenhuma arte ou geração de picareta iniciada, nenhum orçamento reservado**. Depende do aceite do contrato livre de ferramentas BL-007.03, atualmente sob QA. O custo e o escopo precisam ser autorizados separadamente; não usar as três incluídas restantes do ledger de parada nem o saldo de enxada/dash.

## Contrato atual lido no disco

`ActionDefinitions` declara `heavy_strike`, duração 0,42 s, contato 0,21 s e energia 4 no contato. `WorkIntent` captura origem física, uma das oito direções, região/tier/sequência e Q no chão a 25 unidades, sem puxar o herói para o minério. A revisão livre em `Main` permite completar o gesto no vazio e consulta o minério compatível novamente no instante do contato. A geometria mineral usa face elevada em **12 unidades**; o gesto não recebe distância ao alvo para ajustar alcance.

Assim, para E: chão Q = origem+(25,0); centro canônico da cabeça de trabalho M = origem+(25,−12). No canvas corporal 64×64, pivô(32,60), densidade56→47: **M=(61,787234;45,702128)**. Q e M têm papéis diferentes e não devem ser misturados para fazer a animação alcançar uma pedra distante. No vazio o mesmo gesto termina sem impacto/recompensa; poeira, brilho, som de acerto e HP exigem contato válido.

O `manifest.json` semântico normal ainda está vazio; os pilotos existentes de enxada são fixtures específicas. Não interpretar o aceite da enxada como disponibilidade de picareta, nem reaproveitar `dig_pull` como um golpe pesado. O renderer já aceita corpo, mãos/antebraços e segmentos rígidos de uma mesma vista, além da partição de profundidade para minério à frente; não há necessidade demonstrada de ampliar sua API agora.

## Vista e pose propostas para revisão antes do ciclo

Desenhar uma vista E própria no Workbench gratuito: canvas preliminar40×56, cabo de madeira, cabeça de aço curva com ponta útil distinta de lâmina de enxada. Coordenadas propostas: grip primário(14,40), secundário(14,30), ponta útil(28,18). A ponta deve corresponder a pixels opacos reais; polígono de contato será traçado sobre a silhueta desenhada, não em torno de transparência.

Uma configuração geométrica inicial usa rotação autoral100° no impacto. Com esses pontos, o grip primário corporal fica aproximadamente **(42,553;28,095)** e o secundário **(52,401;29,831)**, atingindo M com erro matemático zero antes do raster. Ombros/torso precisam girar plausivelmente para o gesto E sem esticar o braço distante. Esses números são insumo de desenho, não autorização para pintar uma mão no socket ou adequar o corpo por escala.

Antecipação levanta os braços e a ferramenta atrás do ombro; descida aplica peso do torso; impacto é único; recuperação recolhe o golpe diretamente. **Não há a puxada horizontal de terra da enxada.** Ambos os pés mantêm apoio definido, cabeça/bolsa conservam volume e a saída retorna ao idle exato. Corpo não contém ferramenta ou minério pintados.

No contato, corpo0, mãos/cuffs20; ferramenta principal10 e cauda do mesmo bitmap atrás do corpo quando necessário. Recortes devem cobrir a vista inteira sem mover âncoras, esticar o cabo ou esconder a ponta. E será revisto com minério real e no vazio; S/N e a partição frontal ficam para etapas posteriores, sem publicar uma direção isolada como família completa.

## Sequência de produção proposta e custo

1. **Vista Workbench e cálculo de contato:** custo incluído0. Conferir duas pegadas, ponta opaca, desenho de picareta reconhecível e corpo de referência no mesmo47/56. Root revisa a pose difícil antes do ciclo.
2. **Sonda de três poses de corpo com mãos vazias, esqueleto autoral:** custo esperado2 incluídas. Mesma referência original E, tornozelos fixos e ombros/cotovelos descritos no guia; rótulo positivo neutro, sem nome de ferramenta/minério para evitar itens embutidos. Revisão de uma composição de contato real em1× com duas mãos anatomicas, ponta emM e superfície mineral.
3. **Somente após contato aceito, ciclo de15 poses:** custo esperado4 incluídas. Contato no quadro7/fase0,5; recuperação sem arrasto no chão. Preservar fontes e retocar localmente no Workbench apenas quando a anatomia já existir; nenhuma correção de pivô ou escala por quadro.
4. **Main/input30/60/144:** fixture em memória; gesto no vazio e acerto real em cada um dos quatro minérios, alterações de cena/linha de visão/remoção entre início e contato, pausa e troca de slot/tier. Conferir commit único, custo e ausência de efeito em falhas. A intenção permanece imutável; o recurso é resolvido novamente pelo mundo no contato conforme BL-007.03. Vídeo1×, Q/M, fonte/hash e revisão independente antes de ampliar direções ou tiers.

Estimativa total do piloto E: **6 incluídas, US$0**, com gates que evitam gastar o ciclo4 se o contato2 falhar. Essa é uma estimativa de solicitação futura, não uma autorização obtida ou valor debitado. Se a coordenação preferir outra abordagem, primeiro revisar o contrato e a cotação; não reduzir a picareta a um swing genérico para caber no orçamento da parada.
