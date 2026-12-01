# Piloto S — compositor isolado de contato autorado

Fontes novas: `scripts/review/authored_contact_pose.gd` e `tests/test_authored_contact_pose.gd`. API: `prepare(sample, equipment, feet, contract, height=47)`. O autor não executou motor, janela ou geração e não tocou o renderer/Main/catálogo normal.

O contrato `lv_authored_contact_still_review1` declara explicitamente S/picareta, dataset, canvas/pivot, contact_native, altura47, registrozero, feet fixos, equipamento rígido e publicaçãofalse. A declaração de contato deve coincidir com a aresta realmente obtida por origem+rotação da ferramenta; ela não é usada para calcular ou corrigir a origem. As duas pegas seguem a tolerância de raster normal, e todos os segmentos da ferramenta conservam o mesmo transform.

O helper devolve comandos no mesmo formato de `SemanticRenderer.resolve_commands/draw_commands`, além de aresta nativa/mundial e erros. Um contato fora do raio25 é um domínio de revisão explicitamente diferente. Não se renomeia a família para escapar da checagem, não se adulteram dados enviados ao prepare normal, não se altera alcance global e não se move o ator. **Não usar como fallback de uma falha do renderer normal.** O teste exige que o prepare normal continue recusando o contato não canônico.

O teste puro usa paths PNG virtuais e uma pose sintética64×80. Confere rig, origem arredondada, feet positivos/negativos, recusa de alvos/offsets/altura/declaração falsa, isolamento de dados e troca da fonte de equipamento com o mesmo rig. Não valida arte, anatomia ou pixels. A tela64×80 preserva pivot32,60 e densidade47/56; o padding não redefine a altura do personagem.

Este incremento é apenas uma **pose de contato estática**. Não fornece ciclo nem temporização e não aprova todo o corpo, golpes, superfície, faísca, elegibilidade por célula ou família8×4. A fonte humana que a coordenação está preparando não foi duplicada. Depois de sua autoria, os anchors precisam de leitura independente dos pixels de pele/metal e de um consumidor opt-in próprio. Root executa o teste puro primeiro; normal permanece separado.

`source_handoff01.json` contém os campos, exemplo declarativo e pins. O exemplo exige coordenadas medidas no desenho real; seus placeholders não são um contrato executável nem um alvo a ser alcançado automaticamente.

## Sucessor02 antes do primeiro ensaio

As propostas helper8ef/testd125 não foram executadas e foram preservadas literalmente. O sucessor02 exige explicitamente ferramenta visível e segunda pega ativa para esta pose S de contato de duas mãos, com dois negativos próprios. O contrato e a composição permanecem iguais. Ver `source_handoff02_two_hand_guards.json`. A futura fonte64×96 pertence à coordenação; o helper já admite esse canvas sem alterar a referência56/densidade47/56, mas não valida seus pixels ou anatomia.
