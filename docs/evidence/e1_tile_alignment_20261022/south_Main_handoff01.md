# Main S/starter: preparo focal, ainda sem implementação

Depende de parecer independente favorável sobre a composição/ciclo S e sua fixture literal. O gate N741be não autoriza S. Nenhum código, PNG, gate ou pointer foi alterado nesta tarefa; não executei engine. A bancada S73 ainda estava em QA no pedido deste plano.

Fixture S:`assets/art/action_v6/mining_south_projection01/fixture_pending01.json`, SHA`f18c4dfdbd7d302f9507e5b08367f5b71565f57bada4d54b4e85400eacfa8734`. Reader novo:`tests/mining_direction_review_source.gd`, SHA`bc4feba8aeb2c29ea0d641c2e83423ce5c1478b61940f05d4bf5f5279985d8db`. Revisei a correção: somente substitui a atribuição condicional por `starts:Array[float]=[]; starts.assign(...)`, preservando clocks, fontes e palmas. Root informou15boundarytests N/S aprovados; não executei nem recontei esses testes. A tentativa anterior96b4 permanece histórica, sem runtime aprovado.

## Reuso mínimo sem tocar o N congelado

Não basta trocar uma constante no entrypoint N: o adaptador fixa UP/140 em callbacks distintos, o launcher carrega o adaptador N e o capturador pina fixture/gate N. Também não se deve produzir strings de script por replace ou desviar o cache de ResourceLoader.

1. **Novo adaptador unidirecional de teste**, derivado de `tests/fixtures/north_human_playtest_main.gd` congelado4e75. Reusar seus callbacks de desenho, resolver de texturas, sinais de abort/quit e botãoSair. Sobrescrever somente configuração, seleção, resolução de pose, partição do alvo e snapshot. As variáveis/sinais internos herdados `_north_*` podem servir como compatibilidade técnica: seus dados passam a ser S, o snapshot e `source_mode` dizem S explicitamente. A configuração usa o reader bc4 e exige `direction:down/tier:starter`; não chama o loader Nf811. Se essa compatibilidade confundir a implementação, preferir um novo adaptador direto de Main com essas mesmas poucas operações, sem migrar arquivos N nem duplicar sua matriz de testes.
2. **Novo launcher S**, derivado do launcher N6a90, com bootstrap `_start` curto específico. Reusar seus helpers de caminho, monitor de save e teardown; o snapshot compatível do adaptador permite o encerramento herdado. Bootstrap valida os mesmos quatro argumentos fixture/SHA/gate/SHA, referências diretas e hashes; obtém Game, faz `load` tardio do novo adaptador, cria slot próprio `user://playtests/south_projection_<pid>_<usec>/` antes de Main e instala S. Banner, `session_scope`, janela e novo resumo identificam S; o rótulo técnico NORTH do print final herdado não pode identificar casos ou ser usado como evidência de direção. Não duplicar todo o teardown apenas para mudar esse rótulo. O recibo deve registrar escopo/direção/fixture S sem ambiguidade.
3. **Novo capturador focal S**, derivado do launcher S: duas pequenas rotinas de arena/ciclo e uma de captura orientadas por dados (heading, clock e starts). Reusar `real_input_driver.gd`, `SceneShutdown`, `SemanticRenderer`, reader e contratos de imagem; não copiar guard/matriz/integração de família. Manter o algoritmo dos quatro casos e os invariantes descritos abaixo. Nenhuma refatoração retroativa dos três arquivos N é necessária. Um executor focal parametrizado pode depois atender outras vistas; não criar agora uma hierarquia ou framework de publicação.

Os nomes novos são proposta de implementação, não arquivos já criados. Os arquivos N4e75/6a90/865 e loaderf811 continuam imutáveis. As diferenças de nomes internos herdados não autorizam trocar arte N por S nem certificar oito direções.

## Diferenças obrigatórias N→S

| Ponto | Requisito S |
|---|---|
| Seleção | `hero/pickaxe`, direção solicitada down, tier0, ação realmente capturada, intent.heading exatamenteVector2.DOWN e intent.tier0. Fora desse conjunto chama comportamento normal, inclusive N. |
| Pose | `Semantic.decode_sample(...,"down",phase,fixture.clip)`; renderer47px, mesma origem/pivô/registro. `source_mode:isolated_south_starter_review`. Guardar direção/clock no snapshot. |
| Relógio | Captura normal publicada precisa fornecer475/190ms. Não configurar uma família parcial, não sobrescrever timer/contato nem reutilizar140ms de N. StartsS em segundos:0,.150,.190,.230,.400. |
| Arena | Mesma forest/célula25,21/limpeza canônica. Spawn único `Grid.center(ORE_CELL-Vector2i.DOWN*2)+Vector2(.47,.47)` =816.47,624.47. Caminhar DOWN por eventosS até primeira diferença física; no vazio apenas um passo. Assentar600ms. Nenhum teleport, fitting ou alteração de câmera depois. |
| Alvo e profundidade | Aproximação S deixa o minério à frente, normalmente `target_y>hero.y`. Medir a relação real nos dois materiais. Resolver a candidata **também** em `semantic_mining_layers`, com direçãoDOWN e texturas próprias, preservando alvo capturado/posição e `world_partition`. Não usar o resolver do perfil antigo para as novas fontes. |
| Ordem por chave | Tooldepth−10/−10/+10/+10/−10. Corpos em0, mãos em20. Segmentos literais do shaft têm offsets0/−20: registrar comandos efetivos. Não tornar tudo foreground, esconder ferramenta ou alterar depth para fazê-la atingir a pedra. |
| Mãos | P/S0–3 têm testemunhos históricos; S4 é placeholder inativo. Preservar flags e proveniência. Nenhum gate exige enxergar através do corpo; nenhuma guia passa a palma observada automaticamente. |

**Risco principal:** N normal aproximava por baixo; S exerce o ramo frontal da ordenação. Um desenho correto no vazio pode perder a ferramenta ou a mão diante do minério se `semantic_mining_layers` continuar com UP/resolverN. A partição deve usar uma única pose completa resolvida e depois distribuir os mesmos comandos, sem carregar/ajustar partes separadamente. A identidade é a Lunavale própria com duas pontas curvas estreitas; não introduzir lâmina larga.

## Ensaio finito depois do gate S

Quatro casos novos:normal_catalog/registered_review ×empty/ore, somenteS/starter60Hz, dois ciclos por caso. Usar kit normal aprovado e a variante stone1×1 já existente; não criar recurso grande, tier adicional ou fonte substituta. HP20→19→18 e energia100→96→92 no minério; vazio não cobra energia. Intenção/origem/facing/célula/tier ficam imutáveis; um token por ciclo, sem recompensa/quebra dessa amostra. Main continua dono da colisão, efeitos e relógio.

A190ms corresponde a primeira observação60Hz em200ms, tick12; nunca alegar um quadro GPU exatamente190ms. K1 começa no tick9/150ms, K2tick12/200ms, K3tick14/233.333ms e K4tick24/400ms. Endpoint475ms observado no tick29/483.333ms, capturado no primeiro idle seguinte. Mesmo arranjo88originais/caso (12idle+29ação+6idle+29ação+12idle),352total, com ordem real e readback/PNG decodificado iguais. Registrar fontes, rects, source_mode, comandos/partição, HP/custos, câmera e transform; verificar retorno ao idleS, botas e mãos junto ao minério. Destino novo, recusando overwrite.

Antes de iniciar, congelar fixture/gate/reader/adapter/launcher/driver, PNGs próprios/idle, variante/kit, pointer e perfil publicado que fornece o clock, além dos scripts action/family/renderer/work. Isso evita repetir a lacuna de proveniência complementar do primeiro N. Registrar snapshots efetivos e hashes depois. Save/preferências exclusivos, Game obtido antes do load do adaptador e teardown antes de restaurar override; não apagar slot do usuário ou da evidência.

Controles negativos limitados: gate ausente/deN ou fixture alterada recusa antes de construir Main; N/starter e S/copper capturados normalmente não resolvem `isolated_south_starter_review`; NPC/outra ferramenta/idle também não selecionam a candidata. Verificar essas rotas sem expandir a matriz8×4 e sem chamar esse controle de aceite artístico das outras vistas/tiers. Não fallback silencioso se uma candidataS selecionada falhar: abortar sessão e preservar saída parcial.

Depois: nativepass só prova execução/contratos. QA precisa reler S no cenário e autorizar o próximo passo. Não herdar o aceite N, ativar tools/play para S, mudar catálogo/pointer, exportar ou promover família neste ensaio. Implementação e execução só após o root confirmar o gate S.
