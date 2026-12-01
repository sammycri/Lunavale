# Oito paradas O — propostas CPU, sem publicação

Foram preparados oito candidatos, cada qual começando na sua própria entrada de **run/left** e terminando no **idle/left literal**. O pacote serve à revisão artística de apoio, recolhimento dos braços e emenda ao neutro. Não recebeu aceite de gesto, cadência ou controlador, nem herda o aceite das paradas E/N.

| Entrada | Rota mínima proposta | Holds próprios | Total |
| --- | --- | --- | --- |
| O0 | R0 → W7 → W4 → idle | 30 / 45 / 55 / 70 ms | 200 ms |
| O1 | R1 → W1 → W0 → idle | 35 / 40 / 55 / 70 ms | 200 ms |
| O2 | R2 → R3 → W0 → idle | 30 / 40 / 55 / 75 ms | 200 ms |
| O3 | R3 → W0 → idle | 40 / 65 / 75 ms | 180 ms |
| O4 | R4 → W5 → W4 → idle | 35 / 45 / 55 / 75 ms | 210 ms |
| O5 | R5 → W5 → W4 → idle | 30 / 50 / 55 / 75 ms | 210 ms |
| O6 | R6 → R7 → W4 → idle | 35 / 40 / 55 / 75 ms | 205 ms |
| O7 | R7 → W4 → idle | 45 / 65 / 75 ms | 185 ms |

R é o estado **run** efetivo do catálogo v4, embora os arquivos estejam na pasta legada `hero/dash/left`. W e idle vêm do catálogo v3. Não foi usado o estado dash, nem sprite espelhado de outra vista. A roupa, alça, bolsa, rosto e assimetrias são os das fontes de oeste. Os tempos são hipóteses autorais deste estudo e não foram copiados das paradas N.

## Apoio e adjacentes

Cada `sourceN_neighbors_1x/3x.png` compara o anterior, a entrada e o seguinte, além de W0/W4/idle. `sourceN_selection_comparison_1x/3x.png` acrescenta os intermediários efetivamente escolhidos; em O5 inclui também W6/W7 para expor a alternativa rejeitada. A bota chamada dianteira é a que se projeta à esquerda da imagem, na direção de movimento; isso não identifica anatomicamente perna próxima/distante quando as silhuetas se cruzam.

- **O0:** a bota posterior à direita é o limite baixo de R0; a outra está recolhida. W7 mantém a perna posterior baixa e recolhe o braço alto antes de W4. R1 seguinte estende novamente a perna dianteira e mantém o braço de corrida; foi excluído. R7 anterior já é outra troca de apoio. O encaixe W7→W4 fecha a perna livre em uma única etapa e continua aberto à revisão.
- **O1:** R1 já dirige a bota dianteira para baixo. W1 conserva essa leitura, reduz os braços e chega a W0. A recolha W1→W0 é deliberadamente contrária ao avanço normal do walk; precisa ser avaliada para não parecer arrasto. R2 seguinte estica a perna posterior e gira a ponta dianteira, sem contribuir para uma parada curta; R0 volta à fase recolhida anterior.
- **O2:** R3 é um adjacente útil: baixa os braços, recolhe a passada e endireita o tronco de R2. A rota para antes de R4, que reabre braços e pernas para o outro impulso. W0 termina o recolhimento. O endireitamento R2→R3 é concentrado; usar um quadro de corrida existente não prova uma frenagem convincente.
- **O3:** já entra com braços baixos e passada recolhida. W0→idle é a hipótese mais curta para terminar o assentamento. R2 anterior reabre a passada, e R4 seguinte inicia o impulso oposto; não foram inseridos.
- **O4:** R4 tem a bota posterior estendida para baixo. W5 conserva a perna posterior baixa, recolhe o contrabraço e chega a W4. R5 seguinte ampliaria a extensão traseira; R3 anterior é outro apoio. A troca W5→W4 fecha a passada de uma vez e pode exigir um assentamento próprio, em vez de só outro hold.
- **O5:** R5 é a entrada com maior extensão horizontal posterior. W5 foi escolhido em vez de W6/W7 porque avança menos a bota livre; todos continuam visíveis na comparação. R6 seguinte projeta a bota dianteira e eleva o limite baixo do desenho, e R4 retorna à fase anterior. **A retração R5→W5 é o encaixe de maior risco deste grupo**, não um resultado aprovado.
- **O6:** R7 seguinte recolhe os braços e as pernas, e W4 continua a descida do desenho. R0 depois de R7 reiniciaria a corrida e foi excluído. A perna dianteira ainda está lançada em R6; a sequência de descida até W4 precisa demonstrar peso, sem ser tratada como pouso só por seus limites de alpha.
- **O7:** já começa no recolhimento da segunda metade. W4 evita voltar a R0, cujo braço sobe para o novo passo. R6 anterior retoma a perna lançada. A entrada curta não elimina a emenda da cabeça até o idle.

O terminal é a postura tranquila literal do jogo. Esta vista lateral sobrepõe as pernas e tem profundidade no desenho; **alpha inferior não prova dupla plantada física**, nem permite rotular automaticamente cada metade da imagem como uma perna. `boot_bounds.json` registra somente linhas opacas inferiores, e as pranchas de botas são recortes diagnósticos, sem segmentação ou alteração de pixels.

## Achados abertos após inspeção 1×/3×

As oito cronologias foram inspecionadas. O3/O7 oferecem o recolhimento mais curto; O2/O6 usam os adjacentes R3/R7 por sua função visual, não por obrigação de avançar o loop. O0/O4/O5 ainda concentram a recolha de uma perna e a recuperação do torso em poucos desenhos. Este pacote não fornece uma pose nova para preencher esses encaixes, nem certifica que sejam suficientes. Se a revisão os rejeitar, a lacuna é um assentamento específico daquela entrada/apoio, preservando identidade e apoio mundial; não é autorização para gerar ou para compensar com registro.

Há também uma **emenda comum nas fontes finais**: o idle se volta um pouco mais à câmera e alarga rosto/cabelo em relação ao walk de perfil. O topo opaco registrado passa de y−54 em W0, ou y−53 em W4, para y−56 no idle. São respectivamente 2 e 3 px de elevação da borda superior, com os pés mundiais fixos no diagnóstico. Isso mede a silhueta, não um movimento rígido do crânio; a mudança de desenho continua perceptível. Não foi escondida por alinhamento de cabeça, bbox, tradução ou novo neutro. Prolongar um hold não corrige essa diferença de vista.

Os braços saem do gesto de corrida para a postura baixa dos sprites existentes. O estudo escolhe a rota que evita um novo contragolpe, mas não demonstra que a desaceleração corporal/peso seja fluida. A avaliação seguinte deve distinguir aterrissagem/recolha aceitável de troca instantânea de pernas, e olhar a cabeça/ombros na saída para idle.

## Arquivos e limites

`sourceN_proposal01/candidate.json` contém somente a entrada própria em `transition_from`, quadros/metadados literais, tempos, motivo da seleção, adjacentes rejeitados e gate aberto. `sourceN_keys_1x/3x.png` conserva todas as chaves. `sourceN_timeline30hz_1x/3x.png` amostra os holds a 30 Hz; alguns estágios aparecem uma única vez ou podem não coincidir com uma amostra. O quadro `end` apenas estende a leitura do idle depois do fim e não alonga o candidato. `timeline_samples.json` registra os tempos exatos.

Todos os boards são **composições CPU nativas**, em pés de calibração fixos, com ampliação nearest 3×. Não são Main47, câmera de jogo, movimentação mundial, tween ou prova temporal por input. `walk_literal_4x.png` é uma inspeção adicional dos bitmaps, sem registro, explicitamente distinta dos boards registrados.

Pivô (32,60), canvas 64×64 e escala-base 56 foram preservados. R0..R7 usam registro (0,2); W0/W7 (0,1), W1..W6 (0,2), exceto W2/W3 que usam (0,3); idle (0,0). Esses valores são copiados do catálogo efetivo, não escolhidos para alinhar a parada. `resolved.json` contém a resolução literal v3/actions/v4/v5 por substituição do clip inteiro, seus proprietários e hashes. `audit.json` confere fontes, candidatos e preservação dos índices anteriores; `index.json` fecha somente esta pasta diagnóstica.

Zero novos pixels de jogo, jobs, custo, Godot, importação, GPU, alteração de registro, catálogo, launcher ou projeto. A `.gdignore` impede importar as pranchas como texturas. O hold L já foi fechado com aceite estático restrito; não foi reaberto por este estudo. Próximo gate: parecer artístico CPU independente das oito rotas; nenhuma execução ou publicação foi autorizada por este pacote.
