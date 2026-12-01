# BL-012.03 — família mineral e piso misto

20/11/2026, após a liberação de BL-007.08 pela coordenação. **Parecer favorável como kit candidato intacto**, com fontes próprias e a política delimitada abaixo. Revisão separada da aprovação de gestos, que pertence ao pacote de contato.

## Leitura em contexto

[Família nova1×](family_final.png) · [kit_v1 no mesmo enquadramento](legacy_comparison.png). As duas imagens usam a mesma posição do ator/recursos; o comparativo desabilita somente a apresentação candidata durante uma amostra. O legado é referência diagnóstica, não fallback adotado.

A pedra pequena tem topo angular e frente mais escura; cobre usa inclusões quentes descontínuas, ferro agrupa planos frios e cristal emerge em facetas inclinadas de alturas diferentes. O material permanece legível sobre o chão real sem halo, sombra destacada ou contorno luminoso completo. Os novos pequenos repousam na reserva; o kit_v1 de comparação aparece deslocado em altura e repete a mesma massa arredondada com veios trocados.

Pedra2×2 e cobre2×2 têm coroamentos e frentes próprios; não são os pequenos ampliados. No cobre, as inclusões assimétricas interrompidas evitam os símbolos repetidos da tentativa antiga. Os retângulos de pedra2×1/1×2 também mantêm suas fontes nativas e apoio medido; integram o repertório auxiliar, sem habilitar tamanhos retangulares no gerador. Todos os oito registros compilam, selecionam seu PNG literal e bloqueiam as células declaradas. Esta arena não prova contato atual em cada retângulo.

[Piso V2 antes do golpe](generated_before_hit.png) · [grande comHP1](partial_hp1.png) · [Continuar com pequenoHP1/grande removido](small_hp1_and_large_removed_continued.png). O piso contém pequenos e grandes na mesma escala, com os inimigos originais vivos. A rocha grande se lê como um único depósito; a remoção não deixa quatro restos nem duplica recompensa. O chão ocre repetido é contexto legado, **não aprovação de cenário de caverna**.

[Contato nativo](contact_native.png) e [ampliação2×](contact_2x.png) mostram preparo, contato/recolha e repouso. [Ciclo60fps](large_contact.mp4). O depósito mantém volume/pivô durante o gesto; a ordem das camadas e o contato saem do controlador V4. O efeito coincide com o testemunho de aço observado. As partes ocultas da lâmina não ganham certificação óptica por esse laudo; a matriz direcional de BL-007.08 trata essa dependência.

## Transações novas no controlador exato

464 verificações sem falha, cinco gestos em quatro cenas de Main. Seed82424, namespace `g2:s82424:d1:story:f1`, reserva grande em(29,11). Primeira ação pela célula(30,12) reduzHP2→1 e grava arquivo; Continuar reconstituiHP1. Segunda ação por(29,12) reduz1→0 e entrega1cobre/+8XP uma única vez. Cada acerto custa4; duas ações em célula vazia não gastam nem recompensam. As quatro células são atravessadas após remoção e novamente após Continuar. No mesmo piso, o pequeno em(35,13) recebe dano parcial; um quarto Main preserva seuHP1 e a ausência do grande simultaneamente.

Entrada pelo título/prólogo, navegação e golpes por eventos reais. Apenas seleção explícita de geraçãoV2 e entrada pública no piso são fixtures; não se alega desbloqueio/descoberta da dungeon. Nenhum ator, HP, inventário ou inimigo foi reposicionado/injetado/retirado para esse teste. [Recibo](receipt.json) · [trace completo](full_trace.json.gz) · [comandos de desenho](draw_calls.json.gz).

## Adoção e limite

O [manifesto](../adoption_manifest.json) contém oito pares material/tamanho, SHA dos PNGs/definições e seus NPZ/receitas de origem. Geometria por fonte, uma escala global, uma entidade/HP por reserva. Não selecionar apenas pelo tipo quando o tamanho for diferente; não ampliar1×1 nem deslocar depósitos para compensar alcance.

O piso piloto é deliberadamente **cobre1×1/2×2 no andar1**. Os pequenos de cobre/ferro/cristal são insumos para todos os andares, mas ferro2×2 e cristal2×2 não estão neste kit. A geração normal continuaV1 e os ponteiros do projeto normal permanecem intactos. Habilitar grandes globalmente exigirá essas massas e suas provas, além da política/versionamento explícitos. Save5/V1 não são reinterpretados por este pacote.

O aceite deste padrão intacto prepara BL-019 desgaste/quebra e o trabalho de composição. Não equivale a toda a mina pronta, publicação, aprovação humana de Sammy ou E1 concluída.
