# BL-011.02 — uma preparação própria da enxada oeste

29/10/2026. **Preparação baixa W04 pronta para revisão independente de fonte. Não há contato, ciclo, integração ou publicação aprovados neste dossiê.** A cobertura anterior continua12 pares E/S/N×4; este trabalho não soma uma vista animada. O [backlog](../../21_backlog_producao.md) continua a autoridade de conclusão.

## Decisão anatômica e fonte

A [proposta anterior](../e1_next_20261029/hoe_plan01/west_draft02/README.md) punha a mão secundária K3 em31.117,16.170, dentro da cabeça W. O personagem não recebeu um corpo AI nessa proposta. A preparação atual avança as duas mãos para a frente do corpo, abaixo do rosto: primária21,43 e secundária17.894,31.409 no referencial do idle. O cabo levantado fica à esquerda da face e a lâmina aparece acima/à frente das mãos. Esta é uma alternativa de preparação baixa; não é o endpoint de contato nem um frame com timing validado.

O idle próprio `assets/art/motion_v3/hero/idle/left/00.png` é a base literal, sem espelhar E ou usar corpo de mineração. Cabeça, alça/base do torso e pés vêm desse W; os braços, cuffs e palmas novos foram desenhados no Workbench nativo. A antiga manga próxima foi excluída e o tecido revelado reconstruído com a paleta própria. A alça continua na camada literal, parcialmente ocluída pelo novo gesto; não foi deslocada para contornar a ferramenta.

O canvas80×64 acrescenta margem transparente, com deslocamento comum8,0 e pivô40,60. Não houve escala ou registro individual de partes do corpo. O braço distante, reconstrução, fonte literal, ferramenta, braço próximo e mãos são seis camadas separadas no NPZ. A ferramenta é substituível sem pintar metal sobre o corpo; isso ainda não certifica a troca de tier no runtime.

- [Composição W04 nativa80×64](../../../assets/art/action_v6/hoe_west_pose01/preparation_low04/full.png), Workbench `1bd6ab94-7c8e-4235-a780-e3c16163be6a`, SHA256 `3fc5d53330a8ea87a48fbd19f60807bf398ea6657f0a32c4b765687b702359e2`.
- [Ferramenta W04 separada48×64](../../../assets/art/action_v6/hoe_west_pose01/tool_short_tail04/full.png), Workbench `2ffb08b0-b4f5-4971-84a1-9b5dcac7f5cf`, SHA256 `4cc2df71fab303bf84d36dfb3db9467a522699fa3e3eb53c7c1b21fdbd4fbbee`.
- Receitas, NPZ, GIFs de um frame e recibos remotos estão ao lado dos respectivos PNGs. GIF não significa ciclo animado: é somente a prévia da mesma pose estática.

## Tentativas preservadas e correção da cauda

01 trouxe as mãos para baixo do queixo, mas a ferramenta cobriu dois pixels de cabelo e pixels da bota.02 avançou mãos/cabo2px à esquerda; ainda restaram contorno e madeira junto da bota. A leitura visual da coordenação e a segunda leitura independente retiveram02: evitar o núcleo colorido da bota não resolve a ergonomia nem garante preservar seu contorno.

03 encurtou os polígonos do cabo; a medição reteve essa fonte porque também afinou involuntariamente a haste desdey15. O [testemunho03 com falhas](measured_native03.json) permanece intacto, sem converter o resultado em aprovação.

04 mantém todos os13 comandos originais da ferramenta conceitual, limpa apenas as linhas45–63 e desenha uma tampa em29..31,y45. As pegas30,44/30,32 continuam12px separadas; o cabeçote e todo o raster0–44 são literais. A sobra agora termina junto da mão inferior, em vez de se prolongar até a bota. Corpo, mangas e mãos são byte-exatos da02: a correção atua na ferramenta, sem esconder a interseção com outra máscara corporal.

## Testemunhos e limite

O [medidor04](measure_native04.py) passou [44 testemunhos sem falhas](measured_native04.json): seis camadas recompõem a imagem; os445 pixels opacos da cabeça e141 dos pés conservam RGBA; corpo/mãos02 permanecem exatos; PNGs/NPZ/receitas correspondem aos recibos; não há pixels visíveis da ferramenta na alturay48+. São testemunhos de fonte, não aceite de anatomia, esforço, contato ou fluidez.

Custos conferidos na API:783→783 incluídas, saldoUS$0→US$0. Foram seis renders nativos gratuitos delimitados da mesma preparação e seus siblings de ferramenta, **zero geração AI/US$0**; [recibo de observação](cost_observation04.json). Nenhum skeleton ou lote de animação foi solicitado. As fontes conceituais aceitas e E/S/N permanecem intactas.

Próximo gate: a coordenação e o revisor independente devem abrir W04 em1×/nearest, julgar ergonomia, braço/torso/cuffs, duas mãos e ponta do cabo. Se aceita somente como fonte de preparação, ainda será necessário autorar contato/puxar/recolher W e depois um ciclo próprio420ms/contato210ms, com partições/tiers, input e precisão. Não herdar475ms da mineração. Nenhum Godot/GUI foi executado, nenhum catálogo/runner/runtime foi alterado e este trabalho não aprova o cobreGPU pendente, família8×4 da enxada ou conclusãoE1.
