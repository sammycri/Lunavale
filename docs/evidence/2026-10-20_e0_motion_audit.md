# E0 — reprodução de movimento, ferramentas e dispositivos

Data: 20/10/2026. Frente: BL-003.02 / contexto de BL-001. Responsável pela reprodução: agente de animação; integração e fechamento dos cartões: coordenação.

**Esta é uma auditoria de diagnóstico. Não aprova a arte nem encerra BL-011.** Há movimento e comandos funcionais no fonte atual; a apresentação das ferramentas continua incompatível com o alvo em alguns gestos, e o dash ainda reutiliza a corrida.

## Sessão identificada e método

- Fonte `0.6.1-e0`, Godot `4.7.2.stable.official.ed1daf0bf`, cena `scenes/main.tscn`. Lançamento pelo executável encontrado por `Get-Command Godot*console.exe`, com `--script tests/render_e0_motion_audit.gd`.
- GPU: NVIDIA GeForce RTX 3060 Ti, OpenGL Compatibility. Captura 960×540, sem redimensionamento de apresentação: um pixel lógico ocupa um pixel do vídeo. As pranchas ampliam recortes por vizinho mais próximo; não redesenham sprites.
- Entrada pelo título → Nova história → prólogo. Ao final: Salvar → Menu principal → Continuar, por foco de teclado e eventos reais. Slot `user://e0_motion_<pid>_<ticks>/state.json`, exclusivo do processo e removido após desligamento. Nenhum save pessoal acessado.
- A sessão histórica de Sammy — caminho de lançamento, executável e contexto de save — continua desconhecida. Esta sessão controlada não substitui esse contexto nem atribui o relato a uma exportação antiga.
- Teclado, mouse e joypad sintético passam por `Input.parse_input_event`, com o tratamento normal de viewport. O teste não chama `use_tool`, `begin_dash`, `farm_action` ou callbacks de botões para produzir resultados.
- Fixtures declaradas: estado inicial novo, posição/orientação inicial em caminhos livres, remoção de recursos/inimigos ambiente, um minério/inseto de teste, solo preparado, maturidade da planta e tier alterado após o início do golpe. Geometria original permanece ativa. O roteiro não representa uma campanha, descoberta espontânea ou avaliação humana de diversão.
- Atualização manual do controlador em 30, 60 e 144 Hz. Vídeos sempre a 30 quadros/s, selecionando estados da simulação: **144 Hz não significa captura de tela a 144 fps**, nem este ensaio mede desempenho. Pausas e trocas acontecem durante os clipes, sem cortes internos; a troca de fixture entre casos é identificada na faixa do vídeo.
- Fontes e SHA-256 constam dos JSONs. Não houve alteração de runtime ou imagens por este agente. Nenhum job PixelLab foi enviado.

Harness: [render_e0_motion_audit.gd](../../tests/render_e0_motion_audit.gd). Reprodução:

```powershell
$godot = (Get-Command Godot*console.exe | Select-Object -First 1).Source
& $godot --headless --path . --script tests/render_e0_motion_audit.gd -- --fps=60
& $godot --path . --script tests/render_e0_motion_audit.gd -- --fps=30 --film
& $godot --path . --script tests/render_e0_motion_audit.gd -- --fps=144 --film
& $godot --path . --script tests/render_e0_motion_audit.gd -- --fps=60 --film --devices-only
```

`--fps=30/60/144` escolhe a atualização, não a taxa do vídeo. Os PNGs intermediários e traces integrais ficam em `test-results`, ignorado pelo Git. Os JSONs abaixo preservam hashes, fixtures, medições, falhas e amostras selecionadas.

## Evidência e resultado funcional

| Execução | Resultado | Evidência |
|---|---|---|
| Headless 30 Hz | 174 verificações / 319 eventos, sem falhas | [Resumo](e0_motion_audit_30.json) |
| Headless 60 Hz | 174 / 319, sem falhas | [Resumo](e0_motion_audit_60.json) |
| Headless 144 Hz | 174 / 319, sem falhas | [Resumo](e0_motion_audit_144.json) |
| GPU 30 Hz | 174 / 319, sem falhas; 1.159 quadros | [Vídeo](e0_motion_30.mp4), [resumo](e0_motion_audit_30_gpu.json) |
| GPU 60 Hz, primeira tentativa | 172 de 174; duas falhas de posicionamento do cursor no harness, preservadas | [Vídeo original](e0_motion_60_initial.mp4), [resumo](e0_motion_audit_60_gpu.json) |
| GPU 60 Hz, dispositivos corrigidos | 30 / 85, sem falhas; 123 quadros | [Vídeo complementar](e0_motion_60_devices.mp4), [resumo](e0_motion_audit_60_devices_gpu.json) |
| GPU 144 Hz | 174 / 319, sem falhas; 1.151 quadros | [Vídeo](e0_motion_144.mp4), [resumo](e0_motion_audit_144_gpu.json) |

A primeira tentativa de mouse a 60 Hz **não é contada como aprovação**. O cursor real da janela substituía a coordenada injetada entre eventos: o golpe orientou-se para leste e preparou outro canteiro. O mesmo caso passava headless, onde não há cursor do sistema. A correção foi exclusivamente no teste: posicionar o cursor da viewport antes de enviar os mesmos eventos. A reexecução GPU registra ponto esperado e observado iguais, `(592,656)`, a partir da coordenada de tela `(480,359)`. O comportamento original fica classificado como problema de reprodução, não como bug confirmado do jogo.

Nas três taxas headless, oito direções produziram velocidade normal de 112 px/s, corrida de 178 px/s e dash de aproximadamente 100,8 px. A duração de 0,55 s da caminhada é arredondada para um número inteiro de passos; comparar distâncias brutas sem essa duração efetiva produziria uma falsa diferença entre taxas. A corrida de 0,5 s percorreu 89 px. Após o dash finito, o herói voltou ao repouso. A [comparação da sequência sul](e0_motion_rates_walk.png), em blocos de duas linhas para 30/60/144 Hz, preserva a alternância e não mostrou uma falha específica causada pela taxa de atualização.

Enxada, regador e picareta foram acionados nas oito orientações; semente, espada, vara e rede também passaram por entrada normal. Trocar slot/tier no meio da enxada preservou família, orientação e tier capturados; a ação seguinte usou o novo tier. Pausar congelou o temporizador e o efeito pendente; retomar aplicou o preparo uma vez. Mouse esquerdo apontou/usou, direito colheu, roda mudou slot. Eixos sintéticos, L3, B, X, RB e Start verificaram movimento, corrida, dash, uso, troca e pausa.

**Limites de dispositivos e áudio:** nenhum joypad foi detectado conectado antes dos testes. Os eventos sintéticos não validam controle físico, zona morta percebida, ruído de stick, driver, rumble, foco/latência em hardware nem navegação completa das telas com controle. As gravações são silenciosas; não houve escuta, captura de áudio ou aprovação sonora nesta frente. A revisão de áudio é uma frente separada da coordenação. A aceitação humana da animação permanece pendente.

## Revisão visual e causas

Foram inspecionados quadros consecutivos do renderer de produção, o trecho sul com ciclos repetidos e transição para repouso, fontes/registro dos clipes e pranchas próximas do contato. As pranchas abaixo são índices do vídeo, não uma substituição da gravação contínua. Ordem das oito orientações: S, SE, E, NE, N, NO, O, SO.

O HUD original permaneceu visível. Perto do limite inferior da câmera, um aviso pode cobrir parte dos pés no retorno do dash; esse trecho isolado não sustenta aprovação de aterrissagem. As pranchas de ferramentas têm mãos, alvo e corpo visíveis. O vídeo registra também essa interferência da interface, sem ocultá-la para melhorar artificialmente a apresentação.

| ID local / vínculo | Evidência observável | Classificação e próximo dono |
|---|---|---|
| MOT-01 — BL-011 | [Caminhada sul](e0_motion_walk_down_contacts.png) mostra passagem e alternância dos dois pés; no fonte atual não ficou travada numa única passada aberta. O corpo/rosto oscila em orientação durante o ciclo e merece avaliação de identidade e peso. | A reclamação histórica não é encerrada. Animador valida dois ciclos, apoio/passing/apoio oposto, emenda e retorno em 1×; julgamento estético final é humano. |
| MOT-02 — BL-011 | Os oito clipes `run` apontam, quadro a quadro, para os mesmos oito PNGs de `dash`. [Trecho de dash sul](e0_motion_dash_down_contacts.png) mostra pernas de corrida, com rastro e aceleração diferenciando a ação. | Causa confirmada nos catálogos v3/v4 e no vídeo. Animação cria gesto de dash próprio; gameplay conserva duração, colisão e responsividade. |
| MOT-03 — BL-011 | [Enxada em oito direções](e0_motion_enxada_contacts.png): ao sul a terra muda embora a cabeça fique próxima dos pés e distante do centro do canteiro, marcado em ciano. A pose é rígida e o cabo cruza a frente do rosto em algumas vistas. | Defeito visual reproduzido. Corpo, empunhadura, ponto de trabalho e alvo precisam ser tratados juntos no piloto agrícola. |
| MOT-04 — BL-011/013 | `main.gd:1459–1468` mira o alvo, mas limita `projected_length` a 1; `main.gd:1505` comprime **cabeça e cabo inteiros** no eixo local Y. Isso não cria alcance adicional nem articulação corporal. | Causa de apresentação confirmada. Remover o uso de deformação por quadro como solução do contato; direção de arte define geometria e densidade antes de lote. |
| MOT-05 — BL-011 | [Picareta](e0_motion_picareta_contacts.png) compartilha o mesmo gesto/registro corporal. A posição de recurso usada como alvo é sua base; o sprite de rocha se estende acima dela. A prancha é imediatamente anterior ao commit, preservando a rocha visível. | A diferença até a **base** não prova, sozinha, que a cabeça nunca toca uma face da rocha. É necessário definir um marcador de contato semântico na face do minério; não aceitar nem reprovar mineração apenas pelo erro até o chão. |
| MOT-06 — BL-011 | [Regador](e0_motion_regador_contacts.png) usa poses reaproveitadas e uma rotação 2D do objeto. A fonte `ACTION_PROVENANCE.md:20` declara `[0,7,6,6,6,6,7,8]` do swing. Bico, mão e orientação para frente/trás não formam um gesto dedicado de verter. | Reuso confirmado; qualidade do gesto insuficientemente resolvida. Animador produz família de verter; renderer usa bico autoral e camadas corretas por orientação. |
| MOT-07 — BL-007/011 | A rede concede o inseto no próprio evento, com `net_timer=0.32` e fase corporal `0.0`. O vídeo mostra a varredura depois da captura. `main.gd:1331–1356` realiza busca/recompensa imediatamente. | Timing visual/efeito confirmado. Gameplay define janela de captura da rede; animação oferece marcador correspondente. Continua captura direta, sem minigame. |

Exemplo geométrico reproduzível de MOT-03: herói `(528,600)`, alvo `(528,624)`, sul, frame autoral de contato 5. A mão relativa fica em `(-1,679,-17,012)`; distância até o alvo: **41,047 px**. O maior raio possível de qualquer pixel do retângulo da enxada inicial, em sua escala atual, é **28,421 px**; da picareta, **29,407 px**. A enxada não alcança esse ponto de solo por mera rotação. Para minério, aplicar a ressalva de MOT-05: base física e face de impacto não são automaticamente o mesmo ponto.

A renderização 1× não reproduziu troca para apenas quatro direções no herói auditado. Isso não valida NPCs antigos nem elimina problemas de perspectiva/densidade de cenário. Essa frente não gera uma aprovação geral de elenco ou mapa.

## Contrato proposto para BL-011

Preservar a separação já existente entre regra, instância da ação e efeito único; substituir o improviso visual por dados autorais verificáveis:

1. **Definição de ação:** `id`, `family`, duração, antecipação, janela ativa, recuperação, evento(s) de contato e política de cancelamento. Famílias mínimas: preparar/puxar terra, golpe pesado de mineração, corte de espada, verter, lançar/sustentar/recolher vara, varrer rede e dash. Compartilhar tiers dentro da família; não obrigar todas as famílias a um `swing`.
2. **Instância imutável:** sequência única, família, direção, tier, alvo/célula, região e relógio. A troca de slot afeta a próxima ação. Revalidar alvo, alcance, linha de visão, energia e inventário no contato. Não conceder efeito em fase inicial apenas porque a animação começou.
3. **Quadro corporal:** canvas estável, pivô de apoio, mãos primária/secundária, orientação do punho e ordem de camadas. Corpo desarmado. Não recortar cada pose por uma caixa diferente nem reescalar corpo/ferramenta por quadro para disfarçar variação de desenho.
4. **Equipamento:** grip local, eixo do cabo, marcador da lâmina/cabeça/bico, tamanho canônico, vistas necessárias e regras de oclusão. Usar camadas que permitam mão/braço à frente do cabo e ferramenta atrás do tronco quando necessário; um único `behind` para a peça inteira não resolve toda empunhadura.
5. **Alvo:** solo usa ponto de trabalho do canteiro; minério usa face/volume de impacto; espada usa volume válido de golpe; água usa destino do fluxo e bico; rede usa região varrida no instante de captura. Marcador físico e marcador visual devem estar documentados, não inferidos do rodapé do sprite.
6. **Temporização:** `contact_frame` por direção continua útil; um evento normalizado precisa alinhar o commit à pose de contato, mesmo com quadros autorais diferentes. Em 30/60/144 Hz, disparar ao cruzar o marco, uma única vez. Meta do piloto: cabeça/ponto autoral a até 2 px lógicos do alvo acordado na pose ativa; sem esticar o bitmap nem deslocar o personagem artificialmente até o alvo.
7. **Dash:** clipe finito próprio, com impulso corporal legível, deslocamento/voo ou deslizamento coerente, aterrissagem e recuperação. O corpo precisa comunicar o gesto sem rastro. Preservar inicialmente a especificação funcional atual: 0,24 s de deslocamento, 100,8 px em campo livre e 0,06 s de recuperação visual. Qualquer mudança de balanceamento exige decisão própria.

## Gate antes de produção em lote

Ainda depende dos contratos de câmera/densidade de BL-010/013. Primeiro fazer um piloto lateral e outro sul ou norte difícil, com corpo, ferramenta real, canteiro/minério e efeitos reais. Mostrar 1× e ampliado, em vídeo, com repetição, troca de tier, pausa e as três taxas de atualização.

O piloto passa somente quando a ação é reconhecível, mão e grip se mantêm unidos, o ponto de trabalho chega ao alvo correto, camadas não atravessam o corpo indevidamente e o efeito coincide com o gesto. Reprovar a família antes de gerar as outras seis direções/tiers se o piloto falhar. Guardar referência, prompt, retorno integral, metadados e motivo das rejeições. A contagem de quadros/PNGs ou esta bateria funcional não autoriza o lote.

As evidências das três taxas estão anexadas; esta frente fornece o diagnóstico E0 e os donos das correções. O coordenador deve integrar os limites de hardware e a revisão de áudio separada antes de fechar a etapa. Isso não é aprovação de BL-011, do kit PixelLab ou da fatia vertical.
