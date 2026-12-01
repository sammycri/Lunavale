# Parecer independente — origem nativa, compensação e captura

**Favorável à alteração no escopo verificado.** Li MiningPose e MiningVisual e executei a suíte própria de precisão após o autor congelar o helper. A reconstrução local ocorre antes da soma separada de deslocamento; a amostra física mundial continua separada. A representação nativa de autoria é comparada exatamente em captured_origin, e a ponte efetiva é comparada depois da compensação em feet. Não foi acrescentado epsilon ao aceite nativo ou aos comandos.

Attempt03 passou1866 verificações com112 combinações: dois endpoints fixos decodificados de JSON × oito origens explícitas × sete desvios válidos. Inclui posições positivas, negativas, grandes e limiares de arredondamento observados anteriormente. N usa(32,03748321533203;24,960193634033203), E usa(30,37), constantes antes de qualquer feet. Os destinos raster antigos de N não são exigidos: a nova representação mudou15 destinos no diagnóstico anterior, preservado em seu próprio dossiê.

As provas novas confirmam:

- A origem canônica fixa é independente da origem mundial. O deslocamento aceito±0,009 é aplicado uma vez no preparo e no canônico, com comandos efetivos iguais na ativação e na volta pelo mesmo limite.
- O guard radial0,01 permanece: casos nominais±0,01 na origem zero continuam válidos;±0,010001 e o diagonal(0,009;0,009) são recusados, inclusive no preparo. Isso não é um controle de movimento para o jogador.
- Um ULP da origem canônica é recusado por `canonical_native_origin_mismatch` mesmo quando o desenho arredondado no testemunho coincide. O guard não depende de uma coincidência conveniente em feet.
- A ponta mundial, Stroke, intent, camadas, sockets e registro permanecem inalterados. O Q25 continua uma referência da origem capturada, sem nova autorização de efeito ou aumento de alcance.
- Configure valida o mesmo preparo compensado que resolve usará. O preparo adversarial fixo é desenhável sem compensação e inválido com ela; a captura recusa `detached_grip` antes de guardar snapshot/pose. Uma falha inicial pode ser corrigida; uma captura pronta não pode ser substituída por outra fonte inválida.
- A retirada verificada usa `MiningStroke.visual_time` com impacto no primeiro nó ativo e volta ao ramo inerte; não simula uma colisão nem comprova o ciclo corporal.

O helper compartilha `_resolve_pose` entre configure e resolve. No ramo inerte, `_compensate_authored` duplica a pose e soma o deslocamento; no canônico, usa o bind já compensado. As palmas continuam na pose do corpo em feet e o Renderer mede suas distâncias reais. Essa escolha altera explicitamente a apresentação anterior do preparo quando feet difere ligeiramente da captura: a ferramenta passa a permanecer ancorada à captura também nesse ramo. A postura do corpo não é deslocada para mascarar a mudança.

O reteste sequencial da integração Main existente passou73 verificações em `../e1_mining_visual_integration_20261021/attempt04`, com19 fontes iguais antes/snapshot/depois e teardown limpo. Ele cobre transação de início, captura congelada, sobrevivência após consumo, pausa e limpeza, usando texturas/metadados sintéticos. Não é prova de imagem nem de input humano.

Tentativas inválidas não foram apagadas: attempt01 é erro do coletor antes de Godot; attempt02 é testemunha de preparo que não cruzava2,5 devido à representação float32. A correção usa o float32 seguinte apenas no preparo adversarial, mantendo as mesmas expectativas. Os logs e snapshots permitem conferir essa distinção; não houve correção de runtime solicitada por essa execução.

Limites: nenhuma captura Canvas/GPU, nova execução dos841 endpoints reais, World/LOS, dano/custo adicional, anatomia, ciclo completo ou publicação. Os snapshots desta rodada vinculam os resultados aos bytes testados, não a futuras revisões do núcleo. A próxima integral54 pertence à coordenação e não é declarada verde aqui.
