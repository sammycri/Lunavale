# BL-011 — diagnóstico conjunto R2 / PartialWorld nas oito vistas

Plano fechado 01, 30/10/2026. **Somente proposta de revisão: não executada, não publicada.** O autor não iniciou Godot, não modificou fontes aprovadas e não redesenhou as outras seis vistas. O próximo passo é implementar os três arquivos opt-in descritos em `code_change_map01.json`, depois congelar a coorte e entregar ao coordenador para `--check-only`, headless e GPU. `code_proposal01.gd.txt` é a ponte S proposta, fora da descoberta executável de scripts; ainda não contém o observador/harness completo e não está apta a execução.

## Objetivo e base comum

Comparar os gestos existentes sobre **a mesma admissão R2, vinculação imutável e movimentação PartialWorld**. Sul usa literalmente o cache S5/materials `97089275…`; sudeste usa SE4 aprovado `010a5e5a…`; leste, nordeste, norte, noroeste, oeste e sudoeste continuam com a família normal `fca2d75c…` apontada pela publicação `e46c9809…`. A comparação não transforma o ponto visual em autoridade do golpe e não usa R8 para sul.

O Main candidato deriva de `review_main_r2_se_materials01.gd`. Os seis métodos `create_world`, `begin_tool_action`, `mining_preview`, `mining_target_cell_snapshot`, `r2_snapshot` e `r2_binding_snapshot` permanecem herdados, com seus SHA em `metadata_audit01.json`. O cache S é composto como RefCounted; **não há herança do Main S**, cuja cadeia usa R8. Não haverá edição de Core, Game, manifest, projeto, mundo normal ou PNG.

A ponte de composição substitui somente draw/partição de sul. Sudeste delega integralmente ao super aceito; os outros seis delegam à família normal sem mudar canvas, pivô, origem, rotação, trajetória ou FX. S/SE mantêm seu witness fresco no instante do evento apenas para apresentação de FX; as seis vistas normais mantêm o argumento de impacto e FX originais. Um observador diagnóstico separado recebe comandos já preparados, sem callbacks de dano/alcance/movimento. Resultado sem contato é registrado, não convertido em autorização de golpe nem em falha artificial da mecânica.

## Auditoria estática inicial concluída

`audit_metadata01.py` passou **49 verificações / 0 falhas**, sem engine, com 44 fontes da auditoria fixadas. As oito regiões K2 foram inspecionadas em crops literais ampliados por nearest. `head_definitions01.json` registra os oito contratos exatos do observador. Os pontos working_edge são pixels opacos do contorno da cabeça; nenhuma das três cores de madeira entra na máscara. O contorno escuro é uma cor compartilhada com outras bordas: sua leitura fica estritamente limitada à região da cabeça inspecionada. Relatar também somente o preenchimento de aço como análise de sensibilidade; uma diferença entre contorno e preenchimento não basta para reprovar arte. Excluir todo contorno seria igualmente incorreto: eliminaria as pontas reais em NE/SW.

| Vista | Evento | K0 / K1 / K2 / K3 / K4 (ms) | Região da cabeça no atlas | Pixels metálicos / preenchimento |
| --- | ---: | --- | --- | ---: |
| S | 190 | 0 / 150 / 190 / 230 / 400 | 87,8,18,7 | 77 / 41 |
| SE | 190 | 0 / 150 / 190 / 230 / 400 | 88,10,13,9 | 64 / 30 |
| E | 140 | 0 / 100 / 140 / 180 / 400 | 88,5,13,12 | 71 / 33 |
| NE | 140 | 0 / 100 / 140 / 180 / 400 | 96,9,12,10 | 52 / 21 |
| N | 140 | 0 / 100 / 140 / 180 / 400 | 117,41,9,16 | 89 / 44 |
| NW | 140 | 0 / 100 / 140 / 180 / 400 | 100,6,11,13 | 65 / 28 |
| W | 140 | 0 / 100 / 140 / 180 / 400 | 98,7,13,12 | 74 / 34 |
| SW | 190 | 0 / 150 / 190 / 230 / 400 | 101,7,10,9 | 50 / 22 |

Todas duram **475 ms**. A tabela literal independente será o oráculo temporal do novo harness; o gesto SE antigo não pode ser reaproveitado com seus 190 ms fixos para todas as direções. No evento amostrado a 30/60/144 Hz, 140 ms é cruzado em aproximadamente 166,667/150/145,833 ms; 190 ms em 200/200/194,444 ms. Não são novos relógios do jogo.

A família publicada posiciona seu landmark em Q25 menos 12 px verticais nas oito direções. As seis vistas preservadas mantêm exatamente essa trajetória aprovada. As substituições próprias S e SE já têm contratos de contato distintos: S ideal47 relativo aos pés **(+1,033281; +21,425497)**; SE **(+17,677670; +17,677667)**. Estes números derivados do JSON são **deslocamentos ideais**, não o ponto renderizado/arredondado, nem uma prova de contato entre pixels. O candidato observará separadamente native_working_edge, working_edge após arredondamento do compositor e testemunha de pixels opacos reais. Não reescrever S para Q25; não baixar as outras seis pontas automaticamente. A estimativa anterior informal de Y≈21,068 para S foi substituída por esta leitura literal do contrato.

## Matriz inicial delimitada

`matrix_plan01.json` enumera **72 casos planejados**: 8 direções × centro / primeiro R2 elegível / primeira colisão × 30/60/144 Hz de ação. Navegação real com o driver existente permanece a 60 Hz e velocidade de caminhada, sem segurar Shift. GPU somente os 24 casos de ação60. Esta distinção deve aparecer no relatório; não afirmar desempenho real de apresentação com base em deltas simulados.

A pedra fica fixa em `ore:1:1:false:1`: Game seed81427, efetiva82424, dia1, V2/floor1, capacidades e tamanhos1×1/2×2 já usados, HP2, starter0. O mundo canônico, recursos e inimigos são preservados. Reusar `_pair_approach` e `_walk_pair` com input real, mas **não `_matrix_anchor`**, pois este procura outra pedra com perímetro mais favorável. Acesso ao piso é fixture explícita `set_region` como no SE4; não vender a matriz como teste de descoberta da dungeon.

Pares do harness antigo usados: S=south_right1; SE=corner8; E=east_bottom5; NE=corner10; N=north_right3; NW=corner11; W=west_bottom7; SW=corner9. Os quatro outros pares cardinais0/2/4/6 ficam identificados como cobertura pendente: o diagnóstico72 não substitui a campanha completa12 aproximações.

- **Centro:** endpoint real de `_walk_pair`; registrar o estado R2, sem impor que toda direção esteja negada.
- **Primeiro R2 elegível:** segurar a direção até o primeiro estado elegível ou primeiro desvio físico. Parar antes de consultar o ocupante. Não prosseguir até uma célula/pose mais favorável se a primeira seleção diferir.
- **Primeira colisão:** parar no primeiro desvio do movimento proposto; registrar terreno, corpo proposto e IDs sobrepostos. Obstrução por outra pedra/parede é resultado de contexto, não motivo para mover cenário ou atribuir uma posição ao herói.

Se a rota, célula ou ocupante original não for alcançável, a linha planejada continua no relatório com trace e motivo `blocked_context`; o golpe dependente é omitido. Não golpear outra entidade só para completar a contagem. Separar planejados/tentados/executados/bloqueados/falhos. Falha de coorte, configuração, parsing ou input abortado é **falha técnica**, não bloqueio de cenário. Não declarar 72 sucessos se parte não executar. Não fixar uma coordenada SE em outras direções; referências de pés são por par+condição e apenas comparadas entre taxas.

## Oráculos mecânicos, ópticos e limites

A admissão independente usa o corpo retangular de18×10 centrado nos pés e a célula inteira selecionada: vizinha não atual, mesma requisição nativa/pointer e distância retângulo→retângulo ao quadrado ≤4. Nenhuma distância até centro de minério, máscara alfa ou ponta de ferramenta entra no alcance. O evento mantém intent, seleção capturada, força1, custo4 e um único token. Em contexto nativo elegível esperado: HP2→1 uma vez, sem recompensa/XP ou remoção; negado: zero dano/custo/recompensa, gesto completo livre. Todos os quatro espaços da pedra e os vizinhos permanecem intactos.

Observar K0..K4 reais e todas as transições amostradas, custo descontado com o oráculo de regeneração existente. Capturar origem/câmera/canvas/pés, fontes/prepared commands, grupos frente/fundo realmente aplicados, recurso presente e vida antes/depois. O observador K2 mede metal versus parte opaca do minério, oclusão pelo próprio ator e cobertura real do alvo. Não usar metadata K2 para medir K1/K3 que têm projeções próprias. Não afirmar visibilidade geral atrás de NPCs/outros props com o observador de ator/alvo; registrar essa limitação e conferir a imagem original.

GPU: no máximo cinco PNGs originais por caso executado — idle_before, último K1, primeiro K2, primeiro K3, idle_settled — até120 PNGs. Registrar os índices efetivos, intent, clock e hashes de cada original. A sequência evento−1/evento/evento+1 permanece nos registros de todos os ticks, mas pode ser K1/K2/K2; não chamá-la falsamente de K1/K2/K3. As três chaves visuais selecionadas são um conjunto distinto. Se todas as ações executarem sem interrupção, a previsão é2928 linhas de observação:24×(18+32+72). Contagens finais derivam das ações reais e não podem ocultar linhas bloqueadas. Foco perdido invalida a captura correspondente. Nenhum outro agente abre painel/imagem durante a janela do coordenador.

Os seis normais podem apresentar gaps: isto é a finalidade do diagnóstico, **não se exige witness=true para aprovar a coleta**. Separar evidência mecânica correta de defeito visual confirmado. S/SE podem recusar apenas FX em um novo contexto sem witness, preservando o golpe; não forçar contato para conservar o resultado de um teste anterior. Só propor reparo por direção/contexto após analisar o original e sua proveniência, distinguindo alcance, obstáculo, oclusão e arte.

## Progresso privado, coorte e execução

Reusar o fluxo UI seguro04 com Main carregado após Game, contexto privado provado e `has_save` antes do clique de Nova história; confirmação real apenas no ramo em que o save já existia. Sem excluir saves nem usar Game.new_game direto. Novo namespace e diretório por caso; Game.pack antigo, Game.unpack ao terminar e override restaurado. Save5 nativo após cada ação executada, hashes e estado HP/parcial conferidos. Não afirmar roundtrip Game.load; não ler progresso pessoal.

`cohort_proposal01.json` fixa **221 fontes existentes**, incluindo as210 do SE4 comprovadamente intactas, os caches S e toda a família normal publicada. Não é freeze de código ainda não escrito. Na implementação adicionar apenas três candidatos novos e metadata fechada; nada de glob global de scripts. Input/fixture defeituosos abortam cedo, sem sequência de falhas dependentes. Root executará sintaxe primeiro, depois72 headless; GPU24 apenas após setup/mecânica íntegros. Sucesso da coleta não publica alcance global, família32, E1 ou alterações normais.

**As12 condições diagonais rápidas30Hz×420 continuam PENDENTES**, com seus dados literais copiados para `fast12_pending01.json`: SE/SW/NE/NW × três fases de origem. O estudo World as registrou com outro tile selecionado na primeira restrição, ainda no mesmo minério. Caminhada60 deste plano não as testa nem dispensa. Não mudar regra de seleção, raio, colisão ou arte para esconder esses casos; campanha rápida própria depende do diagnóstico básico e de decisão do coordenador.

## Entrega e próximo passo

Concluídos: auditoria estática8K2, relógios, paletas/máscaras, coorte existente verificada, matriz explícita72/24, ponte S proposta e limites de interpretação. Pendente: revisão deste plano pelo coordenador, autoria dos três candidatos opt-in, freeze novo, execução nativa exclusiva do root e revisão independente dos originais. Nenhuma nova correção visual foi selecionada ou aplicada antecipadamente.
