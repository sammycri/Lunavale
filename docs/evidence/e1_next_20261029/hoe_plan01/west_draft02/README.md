# Enxada W — projeção e quatro keyposes propostas

29/10/2026. Sibling de autoria nova solicitado pela coordenação depois do inventário. **A ferramenta isolada já foi renderizada pelo Workbench e aguarda revisão visual; rig e corpo continuam propostas, sem geração ou integração.** Nada neste pacote substitui o lote E/S/N aceito ou a mineração publicada. As instruções de render abaixo registram a proposta executada; o estado atual está no recibo acrescentado ao fim.

## Primeira operação concreta para a coordenação

Renderizar [tool_W_PROPOSED_native_recipe02.json](tool_W_PROPOSED_native_recipe02.json) no Workbench nativo gratuito. A receita usa o formato `job/scene` já utilizado no projeto: canvas 48×64, um frame, uma vista, sete cores e um node com desenho próprio. Não importa nem espelha pixels E; a identidade material vem da mesma paleta da enxada. A lâmina W é uma placa assimétrica para a esquerda, com fio claro, plano superior e colar distinto; a haste termina cinco pixels além da pega primária. Isso é uma decisão de desenho candidata, não prova de qualidade antes de ver o resultado.

[Metadados da ferramenta](tool_W_PROPOSED_metadata02.json): pega primária `[30,44]`, secundária `[30,32]`, aresta `[12,10]`, dois segmentos de profundidade e polígono de trabalho proposto. O último comando da receita fixa a aresta em steel_light e as pegas em madeira, mas somente a leitura RGBA do render real certificará esses pixels e a geometria. Não preencher SHA ou marcar accepted sem esse retorno. Nenhum corpo/idle é desenhado como se fosse um contato.

## Quatro decisões de movimento agora autoradas

O [rig e keyposes](keyposes_and_rig_PROPOSED02.json) parte da imagem W própria observada e mantém tornozelos fixos `[26,51]`/`[33,58]`, sem espelhar corpo E. Os pontos anatômicos são autoria manual proposta, não landmarks estimados ou medições precisas da imagem. Precisam de inspeção sobre a referência antes de qualquer job.

| Chave | Intenção | Decisão candidata |
| --- | --- | --- |
| K3 | Preparar | Lâmina levantada no alto à esquerda; pega principal `[38,26]`, ferramenta −35°. A secundária cruza a região da cabeça e exige revisão de anatomia/oclusão antes de gerar. |
| K7 | Contato | Tronco inclina à esquerda, ambas pegas abaixo e afastadas do rosto, lâmina no ponto de apresentação `[2,212766;60]`, ferramenta −110°. |
| K9 | Puxar | Mesmo ângulo, aresta continua no solo e retorna 6 px nativos em direção ao ator. Não é segundo golpe nem segundo evento de efeito. |
| K12 | Recolher | Levantar a aresta do solo, desfazer inclinação e preparar o retorno ao idle W verdadeiro; pega principal `[38,5;34]`, ferramenta −65°. Profundidade da mão perto da bolsa ainda precisa de arte real. |

A geometria de K7/K9 fecha analiticamente com erro zero e mantém 12 px entre pegas. Os intermediários de duas pegas derivam a secundária de um único cabo rígido; não interpolam duas mãos independentemente encolhendo a distância. Esse cálculo é uma proposta de rig. Não demonstra mãos reais, volume, esforço, pixels de contato ou fluidez.

O ponto a 25 px lógicos do ator foi usado como construção da apresentação já existente nos pilotos. O efeito continua pela célula capturada; não reintroduzir um alcance radial/aresta como condição para dano, nem deslocar a célula/ator para encaixar no desenho.

## Propostas prontas de request, não executadas

- [Probe de três poses](skeleton_probe3_PROPOSED_request02.json): aproximação K5, contato K7 e puxar K9. Verifica anatomia antes de arriscar o ciclo completo; não é filme de 420 ms nem tem o contato temporal declarado como índice 7 de três frames.
- [Ciclo de 15 poses](skeleton_full15_PROPOSED_request02.json): mesmos 420 ms/210 ms da família, com identidade W em `first_frame_url` como data URL exata da imagem própria. O estado do pedido é externo no [recibo de preparação](production_state02.json); os dois JSONs contêm apenas argumentos de API.
- [Guia vetorial nativo](skeleton_W_keyposes_DIAGNOSTIC_native_recipe02.json): quatro frames de articulações/pegas/aresta em canvas128×96, com legenda por cor e baseline. É um diagrama, sem corpo desenhado. Pode auxiliar a revisão antes de compor landmarks sobre a referência em uma operação nativa; não é sprite nem aprovação de anatomia.

Os metadados da ferramenta `animate_with_skeleton_v3` expostos em 29/10 dizem: três frames custam duas gerações incluídas; quinze frames custam quatro. Não foi consultada a conta nem reservado/gasto crédito. A coordenação confere saldo/limites e o recibo atual antes de executar; sem fallback pago. Um resultado incerto não autoriza repetir job automaticamente.

**Risco pendente explícito:** K3 põe a mão secundária perto/dentro da silhueta da cabeça. Não gerar ou encobrir o defeito como se isso estivesse aprovado. Rever primeiro o guide/reference; caso a pose não permita pegas humanas legíveis, corrigir o sibling de rig antes do probe. K7 exige duas mãos reais conectadas; K12 exige verificar bolsa/braço/oclusão. Z-index e matemática não certificam nada disso.

O [builder](../build_west_draft02.py) escreveu somente JSON e passou preflight de 15×18 coordenadas válidas, tornozelos fixos, pegas rígidas nos intermediários ativos e contato/puxar no referencial proposto. Não escreveu raster, chamou serviço ou executou Godot. Ao entregar a proposta, a ferramenta aguardava render gratuito e revisão; a execução posterior da coordenação está registrada a seguir. O corpo ainda não foi produzido.

## Retorno nativo executado pela coordenação

A coordenação renderizou somente a ferramenta com o Workbench `dd39d393-53e5-40a0-aa04-196847cc9b39`: [fonte preservada](../../../../../assets/art/action_v6/hoe_west_projection01/tool_draft02/full.png), camadas NPZ e receita nativa devolvidas, [recibo de download](../../../../../assets/art/action_v6/hoe_west_projection01/tool_draft02/download_receipt01.json). A leitura deste agente conferiu os quatro arquivos contra os SHA/bytes do recibo, sem editar os outputs. O [ponteiro de retorno](native_return_pointer02.json) mantém os vínculos separados da proposta.

Uma operação nativa gratuita, zero geração AI e US$0. A coordenação registrou saldo 783 antes/depois da operação; este agente não consultou a conta. O estado do recibo é `needs_visual_review`: a revisão independente está atribuída pela coordenação. Uma imagem de ferramenta sozinha não certifica pegas/rig, anatomia, ângulo em movimento, contato ou família. Os metadados propostos permanecem intactos e sem hash de equipamento aprovado. Nenhum pedido de skeleton foi executado nesta entrega; a mão na preparação deve ser revista antes de qualquer consumo.
