# Piloto autoral de cobre 2×2

29/10/2026. Frente de BL-012.03 liberada pela coordenação após o gate funcional versionado. **O piloto foi produzido e aguarda QA independente de fonte e espaço.** A campanha normal de 80 suítes terminou antes da gravação dos novos sprites; a coordenação liberou explicitamente execução remota e depois download. Fontes novas estão isoladas, sem importação, catálogo ou publicação. O estado inicial de plano sem fonte permanece no `planning_receipt01.json`.

## Diagnóstico das referências próprias

O cobre 1×1 aceito tem host baixo e largo em tons oliva, borda escura de um pixel, planos claros no alto à esquerda e três inclusões de cobre laranja com tamanhos diferentes. A inspeção nativa confirmou 12 cores: 571 pixels opacos no canvas 40×40, com 73 pixels nas quatro cores de cobre. A proporção é uma observação da referência, não uma quota automática para a fonte grande.

A pedra 2×2 take02 define contrato espacial e densidade: canvas 80×80, anchor de chão `[40,45]`, reserva de 64×64 no mundo, volume irregular e planos abertos. Sua primeira tentativa foi retida por medalhão/anel e facetas concêntricas; a take02 resolveu isso com massa própria e quebras assimétricas. O cobre grande não copiará esses polígonos nem ampliará qualquer PNG.

Imagens locais inspecionadas: `small_family02/copper/take01/source.png`, `large_family01/stone_2x2/take02/source.png` e sua comparação 4× com o personagem. Inspeções remotas gratuitas dos desenhos existentes `f9f8490b-1f40-4274-947a-09ab79f9f1dd` e `199703cc-b32b-45a8-b15b-96c7d6565337` confirmaram a mesma paleta/câmera. Os IDs de inspeção são registros de leitura, não fontes novas aprovadas.

## Decisão para uma única amostra

- Canvas transparente 80×80, desenho nativo do zero no Workbench, sem imagem de origem.
- Silhueta própria e conectada: ombro esquerdo alto, coroamento deslocado, frente baixa e recortada, volumes de alturas desiguais.
- Paleta exata do cobre pequeno, com luz no alto à esquerda. Sem brilho de ouro, cobre líquido, borda alaranjada contínua ou símbolos decorativos.
- Dois veios interrompidos e desiguais encaixados na rocha; uma inclusão pequena na frente. Nenhum veio fecha anel ou substitui a massa rochosa por um ícone metálico.
- Apoio intencional centrado em `[40,45]`, com desenho contido no espaço 2×2 e margem transparente. A fonte real deverá ser medida antes de fechar geometria/altura/sort; o plano não é um perfil já aprovado.
- Apenas um primeiro render revisável. Corrigir somente defeito observado, preservando cada tentativa; não gerar lotes cegos ou todos os materiais grandes de uma vez.

A [receita autoral](pilot_recipe01.json) usa camadas editáveis host/front/top/mineral/detail e só polígonos/paths nativos. Nenhuma cópia, escala, recolor de outra fonte ou arte de Stardew está incluída. É o mesmo fluxo nativo gratuito usado nas fontes próprias aceitas; não uma imagem de IA com paleta aproximada.

## Gates seguintes

Após a liberação de escrita, executar a receita, guardar recibo completo, recipe normalizada, PNG e NPZ em pasta nova. Rever a fonte nativa em 1× e nearest, com a referência pequena e o personagem no mesmo contexto. A autoria relata observações e limites; a coordenação e QA independente aprovam fonte e espaço antes da integração no piso.

Depois da fonte: medir alfa, componentes, margem, apoio, face opaca, altura própria e âncoras; somente então preparar variante isolada e captura no piso. Não mover o jogador, a reserva ou os minerais existentes para forçar contato. Arte de desgaste/quebra, loot, demais tamanhos/materiais e distribuição normal continuam com seus gates próprios.

## Custo e estado

Saldo antes/depois dos dois desenhos: assinatura ativa, 783 gerações restantes e US$0; nenhuma geração de IA ou débito. Foram um draw original e uma revisão mínima no Workbench nativo gratuito, preservados separadamente. Não houve salvamento na galeria, lote paralelo, exportação ou publicação.

## Resultado e entrega para o próximo gate

Take01 `c7365a96-c512-4c04-8712-012673bb0d99`: o render real em 1× e 4× confirmou os sinais em S previstos pelo revisor. O autor reteve a tentativa e guardou todos os arquivos intactos. Take02 `8a3972af-3285-439f-b98c-262a7d4c95fc`: alterou somente os nodes upper_copper/right_copper, com bolsões quebrados/desiguais em vez de duas faixas. Em 1× o autor lê nódulos de cobre numa massa conectada; isso é observação de autoria, não aceite independente.

Fontes e metadados: `assets/art/tile_resources_v1/large_family01/copper_2x2/take01/` e `take02/`. A segunda contém PNG/NPZ/recipe, comparações literal 1× e nearest, diagrama CPU com grid32/reserva64 e chão explícito, medições e variante `pending`. Alfa/base foram medidos dentro da reserva; face/sort/impacto e altura própria já estão autorados, porém o compilador e o contato no motor ainda não foram executados.

O [handoff pinado](source_handoff02.json) vincula os arquivos. A [QA artística independente](../e1_copper2x2_20261029/source_art_QA01/protocol01.md) usa sua própria pasta; não há duas filas de produção. O próximo gate é compilar a geometria real e testar o piloto Main em piso V2 após o aceite de fonte/espaço. Não expandir ferro/cristal grandes nem publicar o catálogo antes dessa prova.
