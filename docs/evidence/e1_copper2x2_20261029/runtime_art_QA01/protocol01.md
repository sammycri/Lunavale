# Cobre 2×2 take02 — protocolo do piloto visual no Main

29/10/2026. **Plano de execução e revisão, sem aceite de captura.** Complementa o [gate técnico](../runtime_QA01/protocol01.md) e o [parecer de fonte](../source_art_QA01/review02.md). Nesta preparação houve somente leitura de código/documentação; não foi executado motor, aberta janela, produzida arte ou criada fonte GDScript.

## Fonte e ambiente do primeiro lote

Usar o PNG `assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png` (SHA256 `23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f`) e sua `variant_pending02.json` (`4f26ffd9f47b958a83fcf859d4c3a31885448234ad598ef973eca73d310069c5`). O registro permanece pending/nonfixture. A compilação deve anteceder qualquer captura: desenho67×67, reserva64×64, células32×32, âncora40,45 e face elevada10.8875, todos pelo mesmo transform arredondado; não recadastrar para encaixar o golpe.

O Main deve consumir a família de mineração normal8×4 já publicada, sem injeção de família. Somente o catálogo mineral em memória recebe a variante do piloto, no progresso isolado. Configurar também o cobre1×1 real: `configure_tile_resource_review` assume todas as pegadas do material selecionado e não retorna ao bitmap pequeno quando falta uma variante2×2/1×1. Não publicar catálogo ou trocar o gerador padrãoV1. Registrar versãoV2, capacidades, seed nominal/efetiva, dia, piso, digest do layout, ordinal/ID do minério e pins antes/depois.

## Reaproveitamento real e limites

| Fonte existente | Reutilizar no sucessor delimitado | Não transferir como prova pronta |
|---|---|---|
| `tests/test_mining_family_v3_production_flow.gd` | Instanciar `scenes/main.tscn`, validar ponteiro/perfil normal, título por eventos, isolamento/restauração | Seu seletor registrado aceita apenas1×1; não recebe cobre2×2 hoje |
| `tests/test_large_stone_2x2_flow.gd` | As12 aproximações abaixo; oráculo independente de desenho/face, seleção por célula, registro de oclusão e PNG original | É estudo stone-only, com arena, recurso e HP20 declarados; esses writes não pertencem ao pilotoV2 |
| `tests/test_mining_family_v3_large_depletion.gd` | Estágios de captura de golpe/quebra/vazio/liberação, integridade do readback e teardown | Usa colocação explícita de pedra em piso existente; não comprova geração/save de cobre |
| `tests/test_dungeon_save5_main_flow.gd` | V2 verdadeiro, busca de acesso/caminhada, Space, ledger de energia, HP2→1→0, Continue e quatro células liberadas | Usa geometria legada declarada e não captura imagem; não aprova a fonte nova |
| `tests/real_input_driver.gd` | Eventos pelo parser de Input, caminho real e atualização determinística | Inspeciona geometria; não é teste humano, descoberta da mina, dispositivo físico ou cadência de desempenho em tempo real |

Nenhum harness existente deve ser executado com flags incompatíveis ou descrito como já cobrindo o novo caso. O próximo responsável precisa compor um **sucessor explícito**, preservando os históricos. Não inserir/reordenar/mover recursos, limpar inimigos, reposicionar ator após a aproximação, elevar HP ou ajustar socket, tempo, alcance e tolerância para obter a imagem esperada.

## Menor matriz antes de ampliar material, tier ou taxa

Primeiro lote: **starter, atualização60Hz,12 pares célula/direção**. Coordenadas abaixo são relativas à origem do minério; direção é a do golpe, não o lado onde o ator está. Os quatro pares laterais altos/baixos são necessários para o sort; oito vistas isoladas não os substituem.

| Direção | Célula(s) selecionada(s) |
|---|---|
| S | (0,0), (1,0) |
| N | (0,1), (1,1) |
| E | (0,0), (0,1) |
| W | (1,0), (1,1) |
| SE | (0,0) |
| SW | (1,0) |
| NE | (0,1) |
| NW | (1,1) |

Antes do lote, mapear acesso exterior e caminho de cada par no piso gerado. Uma capacidade2×2 não garante todo o perímetro acessível. Par bloqueado fica **não coberto**, com motivo e layout preservados; não se torna aprovado por consulta pura. Se outro piso/seed for necessário, declarar a seleção e seu contexto antes da nova execução, sem trocar terreno por arena silenciosamente. A mesma entidade precisa demonstrar os quatro endereços; outro minério pode complementar vistas, mas não substitui esse requisito.

Cada caso usa progresso novo e o HP real. Capturar dois gestos completos: primeiro2→1 com minério presente; segundo1→0 com remoção natural, depois um gesto vazio e retorno ao idle. Isso conserva a continuidade de dois ciclos sem o HP20 de estudo. O segundo ciclo não serve de imagem de contato pós-quebra com minério ainda presente. Registrar aproximação, pés/origem reais, heading, célula congelada, todos os quadros de preparação/descida/contato/recolhimento/idle, cinco chaves e token único; não selecionar só o melhor still. Se combate/portal interromper, preservar a tentativa e declará-la inválida, sem apagar o ambiente.

Usar um desses casos para a sequência funcional contínua com save parcial, reabertura/Continue, segundo golpe em outra célula, recompensa única e travessia das quatro células. Registrar novamente o catálogo de revisão ao recriar Main, sem gravá-lo no save. A prova Save5 histórica apoia o desenho do teste, mas não substitui esta execução com o novo PNG.

## O que a revisão artística precisa ver

- **Massa e piso:** um único corpo de cobre, escala e apoio coerentes no64×64, sem parecer deslocado entre reservas; contraste legível com o chão real da mina. Examinar o viewport nativo1× e ampliação nearest derivada do original, separadamente.
- **Contato exposto:** nas vistas realmente visíveis, ler cabeça/bico descendo com orientação plausível, duas pegas estáveis e faísca surgindo na região da célula selecionada sobre a face. Ponto lógico dentro da face não prova contato óptico; uma faísca não deve disfarçar distância visível.
- **Oclusão:** ler ator/ferramenta atrás e à frente da massa, incluindo E/W altos e baixos. N/NE/NW podem ocultar contato; nesse caso julgar somente o que aparece, o gesto e a ordenação. Não certificar palma/cabeça encoberta, ocultar a rocha ou mudar câmera para fabricar aceite.
- **Raster e perímetro:** confrontar draw rect, reserva, face, sort e marcadores de cada quadro com o oráculo independente; conservar as frações reais de chegada e o offset de arredondamento. Pés caminhados e origem congelada precisam continuar coerentes em ambos os lados. Não suavizar ou recentralizar PNG, ferramenta ou face separadamente.
- **Células e efeito:** os quatro endereços pertencem ao mesmo ID/HP; observar seleção e feedback por célula, quebra única, vazio posterior e ausência do minério após Continue. Não acrescentar exigência de ponta fina para permitir dano: a autoridade continua sendo a célula inteira capturada.

Somente após o piloto favorável definir a ampliação para cobre/ferro/lunar da ferramenta e taxas30/144. A família da picareta já aprovada não precisa ser redesenhada, mas a apresentação em contato com esta massa ainda não está transferida. Este lote starter não aprova automaticamente essas combinações, grandes de ferro/cristal, catálogo completo, piso inteiro ou publicação normal.

## Captura GPU, foco e evidência

O caminho existente já lê **a textura do Viewport renderizado**, após `RenderingServer.frame_post_draw`: `root.get_texture().get_image()`. Não fotografa o desktop. Preservar viewport original960×540, SHA dos bytes antes da codificação, PNG original imutável, dimensões e hash/round-trip após encoder, cronologia, console sem erros/avisos, fontes estáveis e teardown/restauração. Recortes e nearest são auxiliares identificados; não substituem o original nem são recomposições CPU aceitas como GPU.

O driver envia `Input.parse_input_event` e atualiza o Main de forma determinística, portanto não depende de pressionar teclas físicas. **Contudo, o Main normal recebe `NOTIFICATION_APPLICATION_FOCUS_OUT`: `handle_app_interruption` libera inputs, faz checkpoint e abre pausa.** Essa é a causa concreta pela qual a perda de foco invalida um gesto, mesmo que o readback venha da GPU. Os harnesses atuais verificam foco inicial e o guard persistente antes/depois dos quadros; mantê-los no caminho existente. Capturar só o Viewport não elimina essa dependência funcional.

Não há hoje prova de que minimizar/esconder janela, outro Viewport ou renderer gráfico sem janela conserve a mesma sequência do Main. Uma alternativa sem disputar o desktop exigiria um sucessor próprio que comprove entrega de eventos e renderização GPU em seu contexto, equivalência de relógio/seleção/câmera/sort e comportamento explícito de interrupção. Não usar headless, ignorar a notificação ou remover o guard para chamar o lote equivalente. Para o piloto atual, a alternativa já suportada é uma sessão gráfica curta com foco estável; após perda de foco, preservar o lote rejeitado e retomar em nova evidência.

## Parecer futuro

O revisor deve nomear os PNGs realmente abertos, fases/direções/células examinadas e defeitos observados, separando **fonte nativa**, **contas/diagramas CPU**, **readback GPU determinístico** e eventual **observação humana da janela**. Neste protocolo todos os campos de aceite runtime/visual/publicação permanecem pendentes. Não existe ainda captura nova aprovada por este revisor.
