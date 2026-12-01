# G0: hipótese separada de palmas planejadas

**A hipótese geométrica é favorável para avaliar uma pose própria. Ainda não existe arte G0.** Com P(29,39)/S(36,37) fixos, o Renderer aceita G0 em todos os56 contextos nas52 amostras .420..471. Há sobreposição com C1 e G1, incluindo as três amostras .432/.433/.434 que permaneceram descobertas no estudo anterior. Isso não autoriza pintar, adotar intervalos, remover G1 ou publicar um clip.

`attempt01/` passou com **108.903 verificações de integridade,22.624 avaliações,zero falhas/erros/avisos e90 fontes antes/snapshot/depois idênticas**. São11.088 aceitações de Renderer e11.536 recusas `detached_grip`, resultados esperados de uma investigação de elegibilidade, não uma aprovação de todas as fases. Sem GPU, importação ou geração.

## O que foi medido

O domínio é exatamente o estudo anterior:101 fases .400..500 inclusivas por .001,8 origens fracionárias/predefinidas e7 deslocamentos válidos, height47, limite2px, binder/Renderer reais, perfil proposal02 literal. Nenhuma pesquisa por origem/material ou ajuste de tolerância foi feita.

C1/G1/C2 permanecem as estáticas decodificadas de seus fixtures reais. A nova entrada **G0_virtual** é uma cópia diagnóstica da metadata C1 com P29,39/S36,37 planejados, fase nominal .433 e transform nativo da ferramenta calculado uma vez nessa fase em origem zero. Os demais campos, corpo/core/pivô/registro/layers/anchors continuam os mesmos. A ferramenta nominal tem origem nativa(28.7655830383301,38.6485824584961), rotação75° e fonte E original40×56. Depois, como no estudo anterior, o binder recebe as mesmas poses fixas em cada fase/contexto; nenhum socket é recalculado por pés.

**As PNGs C1 não desenham essas palmas G0.** Elas só permitem verificar canvas/recorte/resolução no Renderer. A auditoria de pixels opacos continua aplicada apenas às três poses existentes. G0 não passa por essa auditoria de pele porque é uma hipótese explícita de sockets. Não há PNG, braço, máscara, gesto ou anatomia G0 aceitos neste pacote.

## Resultado discreto global

“Global” significa a mesma pose favorável em todos os56 contextos naquela amostra; não significa todas as posições possíveis ou o intervalo contínuo entre pontos.

| Pose | Amostras globais favoráveis por .001 | Contagem |
|---|---|---:|
| C1 real |.400..431 |32 |
| G0 virtual |.420..471 |52 |
| G1 real |.435..471 |37 |
| C2 real |.467..500 |34 |

Sobreposições globais observadas:

- C1/G0:12 amostras, .420..431.
- G0/G1:37 amostras, .435..471.
- G0/C2 e G1/C2:5 amostras, .467..471.

Não sobra amostra descoberta com G0. A combinação numérica C1/G0/C2 também cobre a grade sem G1; isso é um dado para a coordenação, **não uma decisão de excluir a arte G1 já aceita ou reduzir o plano por conta própria**. A anatomia e a transição real ainda podem exigir outros apoios/poses.

Na fase .433, G0 passa56/56. O pior contexto tem erro primário1.050483465px e secundário1.465648651px, abaixo do limite original2px; não foi usado um socket “ideal” recalculado. Em .419 ainda há contexto recusado e em .472 deixa de passar globalmente, como registrado no CSV e nas testemunhas.

As16.968 observações das três poses reais são **idênticas, campo a campo**, às do estudo anterior. Os199 arquivos do índice fechado anterior continuam exatos, SHA do índice `fee18082718449fa5db0d047b492920fab899f439d57105ceaa388415f807bba`. A ponte anterior permanece corretamente retida; esta hipótese separada não reescreve aquele resultado.

## Arquivos e limites

`prepare.py`, `derivation.json` e `observer_derivation.patch` documentam a derivação do observador anterior. `attempt01/result.json` contém as22.624 avaliações e os inputs literais; fontes e recursos nativos são congelados antes/snapshot/depois. `analysis01/phase_coverage.csv`, `boundary_witnesses.json`, `worst_G0_context_each_phase.json` e `summary.json` são leitura posterior, sem nova execução Godot. `index.json` fecha o pacote. Não houve tentativa falha neste estudo G0; a tentativa técnica inválida do estudo anterior permanece no seu próprio dossiê.

Parecer independente: **hipótese elegível para discutir uma autoria própria pequena**, com sobreposição amostrada suficiente para justificar a proposta. Não certifica pele/continuidade manga–cotovelo–cuff, duas palmas reais, volume dos braços, identidade, continuidade temporal, retirada126ms, clock de colisão, LOS, input, qualquer tier/direção adicional ou todo um ciclo. Nenhuma das90 fontes foi modificada, e não foi criado novo dado de runtime/produção.
