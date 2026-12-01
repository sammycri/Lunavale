# Pré-composição N humana02 — contrato diagnóstico01

**Escopo imediato: uma estática K2 própria, N/starter.** Não é ciclo, contato aprovado, família8×4 ou publicação. O corpo usa literalmente `mining_north_human_pilot02/body_generation01/raw01/02.png`; a ferramenta usa literalmente `tool_volume02/study01.png`40², SHA `797e1c25b496b9fae66e3dc992b4ec0cd05b0d3593e19c23d20e187594757bc2`. O estudo02 pode servir à leitura de perspectiva; ainda não é projeção de contato nem master de equipamento.

## Registro e amostra K2

Corpo64², pivô(32,60), registro(0,0), escala nativa56 e apresentação47, fator comum47/56; referência adicional56 usa fator1. Um único `feet` fixo para o desenho. Proibidos escala independente da ferramenta, crop que altere densidade, giro plano para fingir perspectiva e mudança do corpo/ator/alvo para encaixar o estudo.

Guia corporal primária P(34,33), secundária S(36,27): **não são palmas observadas**. As dez amostras P/S das cinco fontes novas caem em cabelo, roupa ou alça; os [RGBA lidos](guide_readback01.json) impedem promover silenciosamente o skeleton solicitado a anatomia executada. O corpo02 altera mais a base/joelhos e o tronco do que o anterior; isso ainda precisa de leitura artística conjunta.

Na estática, usar origem da ferramenta=P(34,33), rotação0, corpo depth0 e ferramenta depth−10, `visible=true`. P da ferramenta aproximada(19,34), extremo longo(10,6). O extremo resultante é **(25,5) no canvas corporal**, enquanto o ponto canônico de apresentação N é **(32,15.914893617)**: pivô+(N×reach25−face12)×56/47. O delta é(−7,−10.914893617), módulo12.9667 nativo ou10.8828 na escala47 antes do arredondamento real. Registrar os valores produzidos pelo renderer; não corrigir esse delta por transform. Distância de um extremo não mede sozinha toda a superfície de contato ou a atuação.

Se a chamada a `prepare` precisar da secundária completa, uma hipótese explícita para o estudo é S_tool(19,28), mantendo `secondary_active=true`; comparar o erro real com a guia S, sem certificar pega. Esse ponto é hipótese de cabo por trás da adze, não pixel de madeira/palma observado. Não desligar a secundária ou afrouxar tolerância para converter o diagnóstico em aceite. A fonte de contato futura deve trazer seus anchors próprios revisados.

## Cinco chaves: contrato posterior, ainda sem ferramentas correspondentes

| Chave / início | Corpo literal | P/S do skeleton, guias apenas | Projeção necessária | Depth inicial proposto |
| --- | --- | --- | --- | --- |
| K0 /0ms|raw01/00.png|(34,19)/(37,13)|N_raise_3d, ainda não autorada|tool−10 /body0|
| K1 /100ms|raw01/01.png|(35,25)/(38,19)|N_downswing_3d, ainda não autorada|tool−10 /body0|
| K2 /140ms|raw01/02.png|(34,33)/(36,27)|estudo02 somente estático; N_contact_3d ainda por autorar/revisar|tool−10 /body0|
| K3 /180ms|raw01/03.png|(34,35)/(36,29)|N_contact_3d somente se o pitch/yaw físico puder ser compartilhado|tool−10 /body0|
| K4 /400ms|raw01/04.png|(31,41)/(34,35)|N_withdraw_3d, ainda não autorada|tool−10 /body0|

A ordem inicial constante deriva de uma ferramenta à frente/norte do personagem visto por trás. Não é aceite de oclusão; manter visível e avaliar a sobreposição resultante. Se alguma parte realmente estiver acima/à frente, a ordem será demonstrada por fontes/partições complementares revisadas, não por toggles para esconder um defeito. Não aplicar os `z_index/depth` do skeleton como profundidades runtime automáticas.

O arco deve existir no volume das projeções: elevação→avanço→impacto ao norte→assentamento→retirada,100/40/40/220/75ms. Ponta curva longa ao fundo/alto, soquete central com topo da madeira e adze larga à câmera/baixo, conforme o usuário. Não reproduzir as cinco etapas rotacionando a mesma PNG de estudo. K4 ainda recolhe, depois emenda ao idle próprio `motion_v3/hero/idle/up.png` aos475ms; as fontes atuais não comprovam sozinhas uma emenda fluida ou empunhadura contínua.

## API mínima existente, sem simular quatro tiers

Usar apenas APIs de composição já existentes: `scripts/semantic_motion.gd:65` (`decode_sample`) e`:106` (`decode_equipment`); `scripts/semantic_renderer.gd:11` (`prepare`),`:100` (`draw`) ou`:106`+`:136` (`resolve_commands`/`draw_commands`). Um clip autoral N com as cinco fontes literais e seus tempos, dataset diagnóstico comum ao equipamento, fornece a amostra K2 em fase140/475. Um Node2D de revisão desenha as texturas próprias por resolver explícito; ausência de fonte ou erro de grip aborta, sem fallback. Congelar hashes e guardar PNG original/estado calculado da prancha, sem chamar isso de frame de gameplay.

`scripts/review/mining_family.gd` exige oito direções/quatro tiers e suas quatro projeções canônicas; `mining_east_pilot.gd` exige direção direita e anchors E. Nenhum é atalho válido para este estudo N novo. Não renomear o estudo para `north_short`, duplicar starter nos quatro tiers ou relaxar esses validadores. O renderer puro já suporta retângulo/grips próprios sem esses atalhos.

Depois de aceitar corpo+projeções N reais, um **novo fixture de revisão, fora do runtime**, poderá ampliar o padrão `tests/fixtures/north_mining_static_main.gd`: substituir somente a apresentação N/starter por fontes próprias, com resolver explícito, enquanto input/intenção/origem/HP/energia e relógio475/140 permanecem reais e imutáveis. As APIs de apresentação de `scripts/main.gd:2150` (`draw_semantic_action`),`:2156` (`semantic_action_pose`) e`:2180+` (`semantic_mining_layers`) são as referências desse isolamento. Isso exige implementação e gate próprios futuros; o fixture antigo é limitado aK2/fontes antigas e não deve ser executado como se já cobrisse o piloto novo.

O próximo teste temporal limitado poderá cobrir N/starter, vazio e pedra, dois ciclos e emenda ao idle, declarando exatamente o catálogo usado. Nenhum resultado daí antecipará quatro tiers/oito vistas. O [mapa de projeções](../north_body_rig02_plan01/tool_projection_family_map01.json) permanece contrato de expansão após o piloto, não160 pedidos de arte. Esta nota não executa motor, gera imagens, altera fontes/runtime ou concede aprovação.
