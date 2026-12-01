# Hold L no Main — aceito somente como estática

Após liberação do núcleo e da janela gráfica, este pacote executou o hold L em três contextos pelo Main/MiningVisual real: headless01 com854 verificações e gpu01 com1747 verificações/45 quadros, sem falhas e com377 fontes estáveis. A coordenação reviu as pranchas reais1×/4× e as mãos8× e aceitou **somente o hold estático**. O exame anterior da fonte continua44/45, com cuff diagonal registrado. Veja `HANDOFF.md` e `coordination_review.md`. Não houve importação ou alteração de core, testes, catálogo, launcher, PNG ou projeto.

## Caminho previsto

O probe herda o Main e deixa seu `_draw`, ArtLibrary, Renderer e ordem de mundo intactos. A ação começa por `begin_free_tool_action(3)`, usando o profile E proposal02 literal e um catálogo opt-in apenas em memória. O Main deve comprometer um MiningVisual real; falha de captura não receberá fallback ou outro desenho. A única substituição do probe é `motion_snapshot().phase=0.30`, um seletor estático claramente rotulado. O relógio da ação não avança; isto não é gameplay/input nem prova temporal.

O fixture possui L em0/.30 e C1 literal duplicada em.39/.40, para a ponte canônica exigida na fronteira ativa. Essas entradas não adotam ritmo nem cobertura de intervalos. A janela física de proposal02 continua.40...70 e a duração0,42 s. Não há novo perfil ou curva de L. O núcleo, braços e palmas de C1 são os já aceitos; não há quarto desenho ou fechamento da mão.

Em L, primária(37,34), origem da ferramenta(37,34), rotação60°, mão livre(45,35) e `secondary_active=false` permanecem fixos. O grip geométrico S≈(43,9282;30) é registrado separadamente. A ponta autoral fica fora do alcance ativo por intenção; o ramo selecionado tem de ser `authored_preparation`, sem custo, dano ou prêmio. Nenhuma posição será ajustada por minério.

As camadas preservam as fontes: núcleo −3, braço distante −2, próximo 0; ferramenta separada a 10 com a mesma textura repartida em y0..32 à frente e y33..55 atrás; somente o subconjunto real da palma/cuff primários a 20. A mão livre continua na camada do próprio braço, sem ser promovida para fingir pega. A textura não é cortada no canvas corporal. O registro E é(0,0), pivô(32,60), densidade47/56.

Na revisão CPU anterior à execução, foi identificado que o depth +1 original promoveria o braço próximo inteiro no `world_partition`. O pacote preparado anterior está preservado em `prepared_original01/`. A correção autorizada acima muda apenas os três depths, mantendo sua ordem interna e todos os pixels, poses e transforms. `depth_revision01_permission.json` registra a autorização antes da alteração; o observador agora exige que somente `primary_front.png` tenha depth corporal positivo.

## Três contextos estáticos

Spawn de calibração único em(700,25;696,25), depois imóvel. Contextos: limpo, cobre de produção à frente e atrás do plano de ordenação, em posições fixas relativas(20,+6)/(20,−8). São fixtures visuais sintéticas, não caminhada, descoberta, acesso à mina ou contato físico. Cada contexto deve iniciar uma nova transação real e registrar o preview calculado pelo Main. **Não será injetado `active_mining_contact` para fabricar uma divisão de profundidade.** A partição nativa resultante, inclusive vazia quando aplicável, será reportada.

O plano foi cumprido em ordem: primeiro preflight headless restrito; depois45 PNGs/3 holds de15 frames a960×540. Fontes importadas Texture2D resolveram nativamente, sem cache de PNG injetado ou `--editor --import`. Cada hold teve os15 frames pixel a pixel idênticos; isso certifica repetição estática, não movimento.

## Preparação disponível e o que falta

`prepare_fixture.py` verificou os46 arquivos congelados da fonte e as duas palmas reais usando Python/Pillow; gerou `fixture.json` e `prepared_art_fixture_audit.json`. Esse resultado não é teste Godot. `prepare_harness.py` apenas leu o observador N de referência e escreveu o novo `capture.gd` nesta pasta. Nenhum arquivo daquela pasta foi alterado.

`probe_main.gd` e `capture.gd` passaram no engine após a liberação. Hashes/snapshots foram coletados somente na tentativa executada; antes/depois e os377 snapshots coincidiram. O slot temporário separado foi limpo no shutdown. README e ledger foram atualizados depois da captura; seus bytes usados continuam nos snapshots, e a auditoria final distingue essas mudanças documentais dos fontes normais intactos. Este hold não certifica cadência, fechamento, L→C1, retorno, animação, física ou publicação normal.
