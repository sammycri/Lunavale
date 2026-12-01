# Enxada oeste: revisão estática do insumo de ferramenta

29/10/2026. **Aprovada somente como insumo conceitual próprio, sem corpo ou animação.** [Parecer e hashes](review01.json), [auditor reproduzível sem motor](audit_tool_source01.py): 26 verificações/0 falhas. Inspeção visual do PNG original em tamanho nativo e comparação das ferramentas próprias E/N, mais leitura RGBA/NPZ das fontes E/S/N. Nenhum PixelLab, Godot, geração ou alteração de pixels foi executado pelo revisor.

O [PNG original](../../../../assets/art/action_v6/hoe_west_projection01/tool_draft02/full.png), SHA `fe2d7cdd359ac03ac2a54bfeea0a3d29eeab6d1bd554635e8931d39b5989bd7e`, mostra lâmina larga assimétrica à esquerda, colar metálico e cabo estreito de madeira. A silhueta comunica uma enxada, com aresta clara e plano escuro legíveis; não há o duplo bico de picareta. As sete cores opacas são exatamente as das ferramentas E/S/N existentes, sem franja de alpha.

Canvas real 48×64; limite opaco `[11,4,34,50)` e 344 pixels conectados em um único componente. A camada nativa `tool[0]` de `layers.npz` é literalmente igual ao PNG RGBA. Os quatro arquivos do recibo de download mantêm bytes/SHA originais do Workbench `dd39d393-53e5-40a0-aa04-196847cc9b39`.

Os anchors **propostos** caem em material opaco: primária `[30,44]` e secundária `[30,32]` sobre madeira; aresta `[12,10]` sobre aço claro; fim do cabo `[30,49]`. A sobra após a primária proposta mede cinco pixels nativos, cerca de 4,20 unidades na escala 47/56, e não continua abaixo dela. Isso satisfaz a proporção conceitual de cabo curto neste still; não prova que uma mão humana encaixa ou que a ferramenta mantém a proporção no gesto. Os vértices do polígono de trabalho estão em pixels reais da cabeça, sem certificar trajetória/contato físico.

O metadata `PROPOSED` ainda contém status anterior ao render e SHA nulo. Foi preservado como proposta histórica; o parecer fornece os hashes e medições observados. Antes de uso real, produzir um binding novo versionado ligado à fonte aceita, sem reclassificar a proposta como rig aprovado.

O recibo registra uma operação nativa, zero gerações AI e US$0. A coordenação informou saldo 783→783. Este parecer confere o recibo e os arquivos, sem fazer nova consulta remota de saldo.

**Não aprovados por este insumo:** anatomia, corpo W, duas mãos reais, rig, oclusão, ângulo durante descida/puxada, contato no chão, timing, ciclo, tiers, oito vistas ou publicação normal. Próximo gate: compor a pose própria W e verificar mãos, plano da lâmina e contato em 1× antes de expandir o movimento. Não há mudança de cobertura da enxada 3/8 ou encerramento de BL-011.02/E1.
