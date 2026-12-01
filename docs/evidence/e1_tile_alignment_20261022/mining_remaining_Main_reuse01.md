# Reuso focal de Main para SE, SW, NE, NW, W e E

Plano técnico, sem implementação ou engine nesta tarefa. N e S já executados ficam congelados. O resultado S informado pelo root (quatro casos,352PNG,3701checks/0) não autoriza SE ou os demais. Cada vista depende de seu gate visual de bancada próprio antes de ser instalada em Main; não usar um gate de S/N nem gerar clearance dentro do executor.

## Escopo e arquivos propostos para coordenação

Uma implementação nova e pequena, usada por dados para as seis vistas restantes, elimina o crescimento de um launcher/adaptador/capturador completo por ângulo. Não editar os arquivos N/S congelados nem gerar código com replace.

| Novo arquivo proposto | Responsabilidade |
|---|---|
| `tests/fixtures/mining_direction_playtest_main.gd` | Adaptador unidirecional configurável, herdando callbacks de desenho/textura/quit de N. Sobrescreve somente configuração, seleção, resolução de pose, partição e snapshot. |
| `tests/playtest_mining_direction_main.gd` | Bootstrap por fixture/gate/direção explícitos, herdando monitor de save e teardown N. Divide leitura de argumentos e `_bootstrap(options)` para o capturador não duplicar a inicialização. |
| `tests/capture_mining_direction_main.gd` | Único ensaio finito dos quatro casos e dois ciclos. Recebe uma direção, nunca uma família ou matriz8×4. |

Estimativa orientativa: adaptador70–90linhas, bootstrap80–100, capturador180–240. O objetivo é uma única implementação para seis vistas, não atingir uma contagem sacrificando clareza. Não criar framework de publicação, matriz de tiers, metaprogramação, desvio de ResourceLoader ou novo renderer. Antes de escrever, root confirma ownership e nomes desses três arquivos; até lá este documento é o único arquivo desta tarefa.

O bootstrap expõe dois helpers curtos: `_read_options(extra_keys:Array[String]=[])` e `_bootstrap(options:Dictionary)`. O launcher livre usa quatro argumentos de fixture/gate mais `--review-direction`. O capturador adiciona apenas `--evidence-root`, valida saída nova antes de construir Main e chama o mesmo bootstrap. As opções desconhecidas/duplicadas, ausência de SHA/direção/gate ou divergência de identidade falham antes de Main e de criar slot. Nenhuma direção ou fixture candidata é habilitada por padrão.

## Dados literais por vista

`tests/mining_direction_review_source.gd`bc4f lê a fixture fixada pelo SHA, verifica os PNGs e decodifica samples/equipment. `tools/build_mining_direction_fixture.py` constrói somente metadados e fixa o corpo de59858; não se reconstrói rig ou ferramenta no executor. A fixture SE5578 em preparação é apenas o próximo dado, não uma constante a espalhar em três scripts. O PNG próprio, receipt e palmas/segmentos/working edges entram literalmente pela fixture/gate.

| Direção | Heading canônico de WorkIntent | CELL_STEPS | Clock contato | Tooldepth das5chaves em59858 |
|---|---|---|---|---|
| SE/down_right | índice1 | `(1,1)` |190ms| `+10,+10,+10,+10,+10` |
| SW/down_left | índice3 | `(-1,1)` |190ms| `+10,+10,+10,+10,+10` |
| NE/up_right | índice7 | `(1,-1)` |140ms| `−10,−10,−10,−10,−10` |
| NW/up_left | índice5 | `(-1,-1)` |140ms| `−10,−10,−10,−10,−10` |
| W/left | índice4 | `(-1,0)` |140ms| `+10,+10,+10,+10,+10` |
| E/right | índice0 | `(1,0)` |140ms| `+10,+10,+10,+10,+10` |

Os índices são os das listas canônicas de WorkIntent/Grid. Obter heading diretamente de `WorkIntent.DIRECTIONS`, sem trigonometria, tolerância angular nova ou normalização própria. Obter passo de célula de `Grid.CELL_STEPS` no mesmo índice. A direção solicitada, fixture e gate precisam coincidir, com tier starter/índice0. O primeiro escopo aceita somente essas seis direções: os pilotos N/S históricos continuam em seus arquivos e gates próprios.

Todas duram475ms. SE/SW usam starts0/150/190/230/400ms; NE/NW/W/E,0/100/140/180/400ms. O reader fornece os starts com tipagem explícita (`Array[float]=[]; assign(...)`), sem atribuição condicional inferida a Array tipado. O executor confronta relógio da ação normal capturada com esses dados; não configura família parcial, não sobrescreve timer/contact e não faz resampling dos PNGs. Tier0 somente; os demais ficam no perfil publicado normal.

## Seleção e resolução única

Guardar `review_direction`, `review_heading`, duração/contato, fixture/equipment/textures em uma configuração imutável por sessão. Selecionar apenas hero/pickaxe, direção solicitada igual à configurada, tier0, mineração realmente capturada e intent de mesmo heading/family/tier. Outra direção, tier, NPC, ferramenta ou idle passa pelo comportamento normal. Se a candidata selecionada não resolver, abortar; não recuperar silenciosamente arte de outro perfil.

Decodificar a pose com a direção configurada e o clip literal, preparar em47px na posição física real e registrar dataset/direção/source_mode. Para a partição, localizar o alvo capturado e confirmar posição/id/estado; resolver a pose inteira com as texturas candidatas e só então chamar `world_partition`. Não resolver partes com o catálogo antigo, trocar depth, ocultar ferramenta ou mudar o target para corrigir aparência.

**Não reaproveitar o assert S de split apenas em K2/K3.** O S literal alternava depth−10/−10/+10/+10/−10; SE/SW têm ferramenta à frente nas cinco chaves. A elegibilidade real da partição depende do plano `target_sort_y > hero.y` e dos comandos da pose. NE/NW têm ferramenta atrás. E/W podem ter `target_sort_y > hero.y` mesmo com heading horizontal; não deduzir isso só da metade sul/norte do compasso. Registrar a relação real por material e os comandos behind/foreground, verificando fontes, transforms e conservação da pose. Não exigir ferramenta exposta em uma chave legitimamente encoberta.

## Ensaio diagonal em Main

Preservar célula de minério `(25,21)`, floresta, limpeza declarada, variante1×1 já existente e os quatro casos normal/registrado×vazio/pedra. Spawn único calculado antes de jogar:

`Grid.center(ORE_CELL - Grid.CELL_STEPS[index]*2) + Vector2(.47,.47)`

Acionar as duas teclas reais apropriadas via `InputDriver.steer(review_heading)`. O `Input.get_vector` e o `world.move_actor` normais fazem movimento diagonal/slide; o harness não escreve facing, posição ou intenção. Parar no primeiro passo em que o deslocamento real diverge do heading×WALK_SPEED/60; no vazio, um passo. Soltar teclas, assentar600ms, congelar posição/facing observados e validar `Grid.target_cell(feet, review_heading) == ORE_CELL` no caso ocupado.

O deslizamento por eixo pode continuar em uma coordenada no primeiro contato. Não usar distância euclidiana até a arte, não esperar um ponto simétrico ideal e não arrastar o ator ao centro diagonal. Registrar delta real/esperado, passo de primeira colisão, pés, facing/heading e célula final. Se a célula do primeiro contato não selecionar o minério, preservar a falha e diagnosticar o contrato de aproximação; não escolher outro spawn após olhar a arte, usar pointer sintético ou mover o minério para fabricar acerto.

Nenhuma câmera/posição/escala é alterada depois da aproximação. Cada golpe parte de Space real, com origem/facing/célula/tier imutáveis e um token. HP20→19→18, energia100→96→92; vazio sem custo, prêmio ou remoção. São dois ciclos/caso e88originais/caso (12idle +29ação +6idle +29ação +12idle),352total. Endpoint475ms observado em483.333ms/tick29. Contato190ms observado em200ms/tick12;140ms em150ms/tick9. Não alegar quadro GPU em190/140ms ou GPU nos outros FPS.

## Gate, negativos e evidência

O launcher verifica os bytes e referências diretas de gate/fixture, exige approval explícita de Main isolado, direção e tier corretos e binding da fixture. Só então obtém Game, carrega o adaptador tardiamente e cria slot `user://playtests/mining_<direction>_<pid>_<usec>/` antes de Main. Congelar scripts novos/herdados, reader, PNGs/idle, variante/kit, pointer, perfil e scripts que fornecem clock/trabalho/render, antes das ações; comparar depois. Manter teardown herdado antes de restaurar override. Snapshot, título, recibo e scope dizem direção configurada; print técnico NORTH herdado não vale como identidade.

Antes do primeiro ensaio do executor novo, root executa processos reais de recusa: sem gate, gate de direção diferente, SHA errada e fixture adulterada. Comparar slots antes/depois e preservar logs/exit1; testes helper-level não substituem recusa pré-Main. Cada piloto posterior usa fixture/gate exatos e repete apenas negativos afetados se o executor não mudou.

Por Main real, dois starts de exclusão: uma direção diferente/starter e a mesma direção/copper. Exigir ação normalmente capturada, pose normal válida e source_mode diferente da candidata; não chamar esses starts de ciclos artísticos aprovados. Com candidata ativa, conferir exclusão de NPC/outra ferramenta; no idle, nenhuma seleção. Não expandir a matriz das outras vistas/tiers por acidente.

Cada output novo registra352originais, hash pré-encoder do viewport e igualdade dos pixels ao PNG decodificado, fontes/rects/comandos/partição, clock real, HP/energia/eventos, câmeras e transforms. QA independente revê as vistas e contato/oclusão/pega/retorno ao idle no contexto real. Gate favorável de SE só libera o próximo passo declarado, nunca as outras cinco vistas, tiers, rig, família ou publicação.

## Ordem proposta

Depois da aprovação da bancada SE e da coordenação de arquivos: implementar uma vez, revisão estática e recusas reais, executar MainSE e fazer QA. Com executor inalterado, novos pilotos SW→NE→NW→W→E usam somente novas fixtures/gates/output e geram evidência própria. Qualquer ajuste necessário fica em nova fonte/revisão antes de capturar; preservar as fontes efetivamente executadas e não editar o driver após terminar um lote.

O motor e a janela continuam exclusivos do root. `tools/play`, produção, publicação e E1 não mudam por este plano. O aceite de toda a família, a conclusão do BL-011.05 e os demais critérios de E1 permanecem dependências posteriores explícitas.
