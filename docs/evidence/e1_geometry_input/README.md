# Revisão independente de geometria e entrada — BL-013

Executada em 20/10/2026, Godot 4.7.2 ed1daf0bf, Windows/headless. Esta prova valida contratos e percursos sintéticos na cena Main verdadeira. Não aprova qualidade artística, movimento em GPU, diversão, descoberta humana ou hardware móvel. BL-013 ainda depende da revisão gráfica e da transformação real de apresentação/área segura.

Complemento posterior: [parecer gráfico independente](visual_review.md) favorável ao perfil de BL-013, com suas limitações e a seleção explícita das gravações.

## Resultado e fontes

- tests/test_visual_space_flow.gd: **2.798 verificações, zero falhas**, 6.302 eventos de entrada, 10.232 frames a 60 Hz, 170,53 segundos simulados. [Resultado com fixtures, trace e SHA-256 de cada fonte](result.json).
- tests/test_visual_prop_geometry.gd: **545 verificações**, metadados históricos e de produção em 47/56 e 1:1.
- tests/test_resource_transactions.gd: **252 verificações** após corrigir uma consulta de fixture: LOS ignora somente candidate.id, como faz o controlador. Colisões de todos os outros objetos continuam valendo.
- SceneShutdown: recursos liberados, sem avisos; 359 ms após destruir a cena. Um playback ainda existia antes da destruição e foi liberado dentro do prazo, sem suprimir diagnósticos.

Os testes usam um slot user:// único por processo e removem somente seus próprios arquivos. Não abriram saves pessoais nem produziram executáveis. O piloto BL-010 foi preservado: SHA-256 330b047c184e7cc860375ac6aee750aed952c2cba9cbea4ff5a0d4b938bc813f. A execução usa space_v1 SHA-256 0f77eaf417dd1ec2620facaf1b4429b7ed9904cc1c821e1528f43790ae0aae46; demais hashes estão no JSON.

## O que foi demonstrado

Nova história e prólogo são acionados por teclado real da UI. Um autopiloto inspeciona geometria para escolher caminhos e envia InputEventKey/InputEventMouse pela entrada normal. Não chama use_tool, collect_resource, interact ou sinais de botões para executar ações. As mudanças de região, isolamento de combate/transições e criação dos alvos iniciais são fixtures declaradas; não representam progressão conquistada.

Os cinco props de produção passam pelo mesmo world.add_visual_prop do jogo. O percurso atravessa o arco nos dois sentidos, pressiona os pilares, raízes, poço e paredes, passa atrás dos volumes altos, verifica o fade no primeiro frame de ocultação e sua recuperação fora. A câmera mantém o envelope de ação nas quatro bordas e sob insets sintéticos; pesca usa água raster, enquadra corpo/linha/boia e recusa um enquadramento impossível antes de energia/RNG.

A revisão identificou que os 16 px nativos da casa/oficina cobriam apenas a fundação frontal. A projeção de chão de produção foi aprofundada para 48 px, conservando largura e borda frontal, sem mudar PNGs, portas ou escala. **48 px é uma decisão autoral de projeção, não uma profundidade 3D medida na arte frontal.** Norte e sul bloqueiam o corpo; a antiga área rasa sob a parede é sólida; contorno lateral e passagem traseira a −52 unidades continuam livres, com o herói revelado pelo fade.

Dois minerais declarados permitem verificar colisão corporal e dash, passagem atrás da silhueta superior, profundidade de apoio e LOS. Ignorar o próprio alvo libera sua consulta de mineração, mas outro minério continua bloqueando. HP parcial mantém colisão; esgotamento por contato real abre movimento e LOS. O observador confirma windup sem efeito, energia cobrada no contato, loot apenas no esgotamento e ausência de repetição na recuperação. A ordenação gráfica efetiva ainda precisa de revisão em GPU; o teste headless confere o apoio e a integração de fonte.

Na mina real de seed 81427, dia 1, piso 1, a rota até a escada contém 44 pontos livres antes de minerar. O recurso ore:1:1:false:13 foi esgotado em dois golpes por entrada normal; a célula do AStar abriu, a revisão da navegação mudou de 8 para 9 e o driver refez sua rota automaticamente antes de caminhar pelo antigo obstáculo. O alcance de gameplay continua 56 unidades; o novo contrato de contato de ferramenta de BL-011 não foi alegado como integrado.

Na fazenda real, remover farm:1:21 e reconstruir no mesmo dia conservou exatamente os 24 recursos e seis insetos por ID, espécie/tipo, posição e fase. Essa prova cobre a separação entre chão fixo usado na geração e colisão dos recursos vivos.

Dois saves legados explícitos testam coordenadas agora ocupadas por minerais. Continuar pela UI recuperou a fazenda de (1096,982) para (1084,970). Na mina, a revisão de fonte identificou uma substituição prematura pela escada em set_region; a reprodução após a correção do coordenador confirmou (656,678) recuperado para (644,666), mantendo distância da entrada (1040,496). Itens, habilidades, flags, remoções, ledger de dungeon e HP do obstáculo permaneceram iguais no domínio serializado. Um frame normal posterior não repetiu a recuperação.

## Revisão do teste progressivo de exploração

O método de test_integration.gd foi revisado por leitura: exige caminho físico até a escada antes de minerar; flood verifica destino, ponto intermediário e move_actor; percorre os pais do flood até uma abordagem alcançável; chama o contato real e exige a abertura da navegação após o commit. Refaz a busca até todos os centros livres serem alcançáveis e cada minério remanescente ter abordagem/LOS válidos. Se não há avanço, os requisitos finais continuam falhando.

Uma sala opcional bloqueada por minério no piso 8 é compatível com mineração; ignorar esse collider ou remover o minério diretamente não seria uma prova aceitável. A bateria de integração usa seed 81427/dia 1/pisos 1–12, energia reposta e combate/portais isolados. Não equivale a um percurso completo por input nem a campanha/sobrevivência; o caso de entrada normal acima é complementar.

## Falhas do observador preservadas

[Primeira execução ampliada](energy_observer_before.json): 2.776 verificações, três falhas de comparação de energia. O intervalo incluía regeneração natural durante windup entre golpes. O observador passou a esperar a recuperação natural até o máximo antes de comparar uma cobrança; nenhum estado de energia foi forçado para fazer a asserção passar.

[Primeiro caso de Continue na mina](legacy_numeric_observer_before.json): 2.798 verificações, três falhas de igualdade de dicionários. JSON retorna números como floats; igualdade de dicionários distingue Variants aninhadas de int/float. Agora ambos os lados são serializados e parseados antes da comparação, preservando todas as chaves e valores. Nenhum campo de progresso foi omitido. A comparação assim normalizada passou.

## Parecer limitado

O perfil **47/56 com origem de câmera inteira e apresentação em escala inteira** é aceitável para prosseguir: a comparação controlada anterior distinguiu a perda espacial de detalhe da fonte e o shimmer temporal, e a integração funcional não encontrou um novo bloqueio geométrico após as correções descritas. Não restaura detalhe perdido pela redução. Os PNGs provisórios de contato norte/sul e lançamento mostram herói e linha legíveis, mas não substituem o filme final, nem encerram a investigação de área segura/transformação física em janela 2×.
