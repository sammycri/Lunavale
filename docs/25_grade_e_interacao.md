# Grade lógica, ocupação e ferramentas

Decisão de produto de 21/10/2026, a partir do pedido de Sammy: mundo modular em células iguais; pedra comum ocupa uma célula e pedra grande ocupa quatro; usar ferramenta deve ser simples e previsível. Este contrato substitui a exigência anterior de que uma ponta pequena intercepte exatamente uma face do minério para causar efeito. Prioridade e conclusão permanecem no [backlog único](21_backlog_producao.md).

## Referência e autoria

A [análise estática da instalação autorizada](evidence/e1_tile_reference_20261021/local_mechanics.md) encontrou seleção por célula, objetos com footprint e clumps 2×2 em Stardew Valley 1.6.15.24356. O [estudo de construção visual](evidence/e1_tile_reference_20261021/visual_construction.md) distingue tamanho em tiles, retângulo de imagem, mapa de colisão e ordenação. A implementação de Lunavale é própria; não incorpora código, sprites, paleta ou mapas do outro jogo.

A referência usa constantes 16 pixels de fonte, zoom 4 e tile mundial 64. **Lunavale mantém 32×32 unidades por célula**, viewport 960×540 e perfil corporal 47/56. Não há motivo para copiar as medidas absolutas da referência. O vídeo indicado não foi reproduzido: o YouTube bloqueou a sessão com CAPTCHA. Uma passagem posterior resolveu a leitura XNB e [examinou três atlas](evidence/e1_tile_reference_20261021/visual_observation_addendum.md): exterior, construção e mina. Town/Mine foram decodificados como dados privados, sem renderizar os mapas compostos. Não se atribui à pesquisa timing da animação ou observação de gameplay em vídeo.

## Uma grade, movimento contínuo

`scripts/world_grid.gd` concentra conversão de coordenadas, centro/retângulo de célula, seleção adjacente e footprint. Coordenadas negativas usam floor. Movimento continua em Vector2, com oito direções e colisão dos pés; não há deslocamento obrigatório de um bloco nem encaixe automático do ator.

| Medida | Autoridade |
| --- | --- |
| Tile | 32×32 unidades de mundo, igual em todas as regiões |
| Pedra pequena | Uma entidade, footprint 1×1: 32×32 de chão ocupado |
| Pedra grande | Uma entidade, footprint 2×2: 64×64 de chão ocupado; um HP e um ID |
| Sprite | Canvas/pivô/escala próprios, separados da grade de ocupação |
| Herói | Pés e corpo contínuos; cabeça/cabelo não definem colisão |
| Casas/arcos/árvores | Máscaras/bases e vãos próprios; telhado, lintel e copa não preenchem células sólidas pela imagem inteira |

Minerais usam seu footprint completo como obstáculo no chão. Isso é necessário para a seleção adjacente: se o ator pudesse ocupar a mesma célula da pedra, mirar o vizinho poderia passar por cima dela. Não se aplica uma caixa inteira de telhado/copa a outros tipos de objeto. A migração modular das construções e da composição regional ainda exige arte e mapas próprios.

## Intenção capturada e efeito

1. A direção existente de teclado/controle/toque é quantizada em oito setores. O tile alvo é um vizinho da célula dos pés, com diferença de no máximo uma célula por eixo. A mesma direção seleciona o mesmo vizinho para qualquer fração válida da posição dentro da célula.
2. `WorkIntent` revisão `work-intent-3-tile-aim` captura origem, direção, célula, região, família, tier e sequência. Mouse/toque pode adicionar `pointer_point` finito numa célula vizinha (distância de Chebyshev1, excluindo a própria); essa posição escolhe a célula exata sem consultar ocupantes. Na própria célula ou fora do alcance, usa-se o vizinho direcional, sem guardar metadado de ponteiro inelegível. Dados não finitos ou adulterados são recusados. Nada depende de reconhecer uma pedra para começar o gesto.
3. `work_point = origem + direção × 25` continua como referência de apresentação. **Não determina a célula nem acrescenta uma rejeição radial de 25 pixels ao tile mostrado.** Alcance lógico de uma célula e distância visual são medidas distintas.
4. No evento de contato, a cena é consultada novamente pela célula congelada. Vazio, alvo incompatível/removido, footprint movido, metadados ambíguos, parede ou falha de transação terminam sem efeito. Não buscar uma pedra próxima para compensar a falha.
5. O mesmo ocupante grande pode ser atingido por qualquer uma de suas quatro células. Um gesto gera no máximo um contato, um custo e uma transação. Nunca uma recompensa por célula do mesmo objeto.
6. Slots, família e ação ativa precisam coincidir na revalidação. Mudar equipamento/direção durante o preparo não reescreve a intenção. Pausa, mapa, título, morte e cancelamento conservam seus contratos.

O LOS vai da origem capturada ao centro da célula selecionada e ignora somente o próprio recurso escolhido. Paredes, água e outros minerais continuam obstáculos. A extensão dos pés participa dessa consulta, impedindo atacar pela quina de uma parede. A face visível pode fornecer o ponto de faísca/ordenação, mas não autoriza ou recusa o dano.

O indicador normal da picareta mostra o quadrado alvo inteiro, inclusive no vazio. O solo usa o mesmo centro de célula para indicação e contato. Espada e rede mantêm varreduras próprias; pesca mantém sua sessão de lançamento/boia. Este incremento não transforma combate ou captura de insetos em ataque a um tile fixo.

BL-007.07 acrescenta hover/clique de mouse e toque direto no mundo para as quatro ferramentas de solo/mineração. O apontamento explícito governa o próximo gesto; seu snapshot ativo não muda com movimento do cursor durante a ação. Movimento solicitado, dash, menu/interrupção, título e viagem limpam a mira transiente, que não é persistida. Teclado/controle sem apontamento conservam a regra do item1. Toque consumido pela GUI/botão virtual não seleciona o mundo; proveniência de toque impede um mouse emulado tardio de repetir uma ação já terminada.

## Dados e reconstrução

Recursos gerados declaram `tile_origin: Vector2i` no canto superior esquerdo e `tile_size: Vector2i`, inicialmente 1×1. O módulo aceita também 2×2. Declaração parcial, tipo inválido, duas entidades na mesma célula ou IDs ativos duplicados recusam a consulta; não escolhem um resultado pela ordem da lista. Somente registros sem ambos os campos podem usar o legado `pos → célula 1×1`, para compatibilidade explícita.

Na mina, células de origem vêm do gerador e as reservas do caminho às escadas continuam obrigatórias. Atualizar navegação reconstrói terreno e depois marca todas as células dos minerais vivos; remover uma entidade libera todo seu footprint. Não liberar uma parede junto com a pedra.

No exterior, todos os recursos estáticos passam ao centro de células 1×1 exclusivas, incluindo coletas soltas. A sequência de amostras e suas comparações antigas são mantidas separadas das posições publicadas para não rerrolar recursos/insetos após esgotamento. IDs continuam ligados ao índice e ao material original. Uma colocação que colida com célula já reservada, base, caminho ou portal pode ser omitida; ela não ganha outro ID/prêmio. As bases iniciais de insetos que coincidam com minerais são deslocadas por uma busca limitada e determinística, sem novos sorteios. Essa colocação considera também minerais removidos, para que esgotá-los não mude insetos ao reconstruir o mesmo dia. A reconstrução da mesma versão/dia deve ser determinística.

O formato de save não recebe uma segunda fonte de HP/recompensa. A transação e os IDs já existentes continuam responsáveis por energia, inventário, XP, remoção e integridade. Distribuição 2×2 na mina, arte grande própria e seu retorno após save/load ainda dependem da homologação de BL-012.03. O suporte lógico 2×2 e fixtures de teste não significam que pedras grandes já sejam geradas no jogo normal.

## Consequências para a produção

- BL-007.05 fixa e verifica esta base antes da nova expansão de animações/minérios.
- BL-007.04 passa a provar aproximação natural e leitura da célula no jogo, sem o antigo alvo de poucos pixels. Os dossiês antigos de face/varredura permanecem históricos e identificados por suas fontes.
- BL-011.05/E1 substitui a animação de mineração pelo movimento/ritmo medidos de Stardew, com sprites e código próprios, após BL-007.04.
- BL-011.02/04 continuam responsáveis por peso, pegada, fluidez, equipamento substituível e oito vistas. O envelope de 18 fontes e os planos T1/W0 estão preservados, mas a autoria dependente de mineração deve ser recalibrada para o novo contrato antes de gastar novos assets. Dezoito poses não são pré-requisito de dano por tile.
- BL-012.03 deve homologar pedra pequena 1×1 e grande 2×2 com massa própria, distribuição/ocupação e reconstrução. Não ampliar a PNG pequena como arte final da grande.
- Quebra, desgaste, drops no chão e combate permanecem na primeira fatia E2 já documentada; não foram entregues por esta alteração de seleção.

## Verificação deste incremento

O teste puro de grade cobre bordas, frações, negativos, oito direções, quatro células de um clump, metadados inválidos, remoção e identidade ambígua. A prova do Main usa input real de Espaço em arenas iniciais declaradas, sem override de trajetória: oito direções, duas posições fracionárias, 30/60/144 Hz, delta grande, alvo inteiro, paredes/quinas, remoção de navegação e custo único. Casos anteriores de capacidade, troca de alvo, intenção, campanha e doze pisos continuam obrigatórios.

Capturas do indicador comprovam apenas a leitura dessa interface no renderer. Não aprovam a animação completa, arte grande, toda composição de cenários, aparelhos móveis ou descoberta humana da mina. Resultados executados e limitações finais estão registrados em [evidência do incremento](evidence/e1_tile_reference_20261021/README.md).

O estudo opt-in `tests/test_mining_stroke_flow.gd` exigia aproximação e acerto na antiga base/face fina e foi retirado do gate padrão após a mudança expressa de requisito. Sua tentativa Full01 e seu código permanecem preservados, sem trocar expectativas para chamá-los de aprovados. Full04 homologou55 suítes: as54 anteriores, duas novas de grade/input e esse estudo aposentado. O incremento posterior acrescentou aproximação natural, apontamento e ciclo de vida do feedback, com execução/revisão próprias. Primitivas de varredura, pose e vínculo visual continuam verificadas separadamente; não são a autoridade do novo efeito por tile.

Esse incremento posterior passou no [gate Full14](evidence/e1_natural_approach_feedback_20261021/full14_gate.json):58 suítes+importação,353 fontes estáveis. Aproximação soma8.935 checks/388casos; ponteiro400 e feedback177, sem falhas. No renderer,8.941+406 checks e seis indicadores foram conferidos na mesma fonte. Mouse usa a posição do próprio evento transformada pelo canvas, como toque; consultar o cursor vivo divergia na execução gráfica por input injetado. A [evidência completa](evidence/e1_natural_approach_feedback_20261021/README.md) preserva as falhas e correções, incluindo emulação tardia e orientação idle de rede. A qualidade do contorno sobre o corpo ao norte segue em BL-011.04; esses resultados não aprovam atuação, cenário ou aparelhos.

## Registro visual e retângulos — incremento de 22/10/2026

O feedback sobre a pedra fora do quadro abriu a correção em BL-012.03. A grade aceita explicitamente footprints 1×1, 2×1, 1×2 e 2×2; o produtor visual exige uma variante própria correspondente. Centro lógico da reserva, ponto de apoio no canvas e imagem são dados diferentes. O novo resolver opt-in mede alfa do PNG, confina a pedra na reserva e transforma apoio, face, sort e efeitos pelo mesmo retângulo raster fixo. Não amplia a PNG pequena nem completa uma variante ausente.

O [diagnóstico e gates](evidence/e1_tile_alignment_20261022/README.md) documentam a divergência anterior e o piloto. A seleção de ferramenta pertence ao chão, abaixo de objetos e atores. Copas, telhados e partes elevadas preservam seus contratos de projeção, base e oclusão; seu canvas não se torna colisão inteira. Suporte geométrico retangular e aprovação estática de um piloto não significam novos tamanhos gerados, arte grande aprovada ou migração de saves concluída.
