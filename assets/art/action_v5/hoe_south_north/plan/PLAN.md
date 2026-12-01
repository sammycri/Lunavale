# Proposta dos pilotos S/N — enxada BL-011.01

Estado: proposta geométrica/anatômica e sondas de contato em produção. E aprovado e preservado; isto não aprova S/N nem publica família/tiers. A autorização interna recebida é 24 gerações incluídas no total, 9 consumidas antes de S/N, US$0. Primeiro duas sondas de 3 poses custam 2 incluídas cada; somente após revisar o contato composto, dois ciclos de 15 poses custam 4 incluídas cada. Plano de 12 incluídas, com 3 de reserva; preservar recibos e IDs antes de aguardar. Vistas da ferramenta são desenhos nativos próprios no Workbench gratuito, sem girar/reescalar a imagem E para simular outra perspectiva.

## Referência e espaço

Os dois corpos usam o idle existente da direção correspondente, mesma roupa/cabelo/bolsa, câmera low top-down. Canvas de autoria96×112, pivô(48,72), altura de referência56→47. Apenas margem transparente comum será acrescentada à referência64×64, sem reescala. S usa deslocamento(16,12). N usa(16,14), incorporando o `registration_offset(0,2)` já declarado no idle N de `motion_v3/catalog.json`; não é recentralização por bbox. Conferir a igualdade integral dos pixels visíveis antes de enviar.

Tornozelos permanecem fixos nas poses. A origem física do herói e o ponto de trabalho não dependem do desenho. Em coordenadas desse canvas: Qs=(48;101,787234) e Qn=(48;42,212766). Não deslocar Q, herói ou pés para corrigir desenho gerado.

## Vista S: haste frontal longa e corpo inclinado

Desenho original48×80; haste vista de frente, lâmina larga trapezoidal voltada à câmera, colar/corte com a rampa de metal já observada. Grips(24,24)/(24,36), aresta útil(24,72), rotação0 no impacto. Assim os punhos devem estar em(48;53,787234)/(48;65,787234). O comprimento é fixo para toda a sequência; não esticar no impacto.

O corpo comprime por flexão real de quadril/joelho: cabeça em torno de(48,37), pescoço(48,48), ombros(40,52)/(56,52), quadril(42,60)/(52,60), cotovelos(39,57)/(55,59). A descida dos ombros encurta a projeção do tronco, mantendo braços com cadeias aproximadas de15/17 pixels, em vez de esticá-los desde um peito alto. Uma mão fica abaixo do peito e a outra adiante, perto da altura das canelas na projeção, com braços ligados à manga. Não abaixar só o sprite nem ampliar braços. Anticipação leva os dois punhos acima do ombro pelo lado direito; contato baixa a lâmina à frente dos pés; puxada recolhe6 pixels nativos ao longo do chão antes de levantar.

No contato: corpo0, cauda da haste atrás do corpo−10, parte útil10, punhos/cuffs20. Recortes da MESMA vista: y0–23 offset−20; y24–79 offset0, com tool.depth10. Antecipação pode usar tool.depth−10 para evitar haste sobre rosto. O corte é fixo e não altera pixels/âncoras/comprimento. Rever a separação das duas mãos frontalmente, sem fundir punho e rosto.

## Vista N: projeção curta e inclinação lateral para abrir o contato

Não usar uma haste E/S longa apontada simplesmente para cima: isso exigiria mãos abaixo dos pés ou faria a lâmina desaparecer na cabeça. Desenho original48×48, com haste diagonal em perspectiva, lâmina vista pelo dorso/face superior e encaixe lateral. Grips(12,36)/(20,28), aresta útil(16,16), rotação0 no impacto. Os punhos ficam em(44;62,212766)/(52;54,212766), com separação projetada de11,31 pixels nativos. Isso é uma vista própria, não compressão de bitmap.

O herói dobra joelhos/quadril e inclina cabeça/peito para a esquerda, com torção do tronco para trabalhar pelo lado direito. Cabeça planejada em torno de(30,33), pescoço(35,45), ombros(34,51)/(43,49), quadril(39,61)/(48,61). Cotovelos(38,58)/(48,48) ligam os punhos à manga; as cadeias dos braços ficam aproximadas de15/13 pixels. O punho baixo emerge junto da borda inferior/lateral da manga e o alto fica fora do flanco direito, sem membro extra. O contorno direito da cabeça deve terminar antes de x43 para Qx48 permanecer descoberto. Se o modelo não preservar essa abertura, rejeitar a pose; não pintar a lâmina sobre a cabeça.

A ferramenta N trabalha à frente do corpo no mundo, portanto fica atrás dele na ordem de desenho: tool.depth−10 no impacto; mãos/antebraços visíveis têm recorte explícito, sem copiar o corpo inteiro. O head da lâmina deve aparecer pela abertura à direita da cabeça. Recortes da mesma vista: y0–36 offset0 e y37–47 offset−20. Não promover a ferramenta inteira à frente para esconder auto-oclusão. A puxada recolhe somente4 pixels nativos antes de levantar, sem levar punho abaixo do apoio.

## Relógio e revisão

15 poses: repouso0, preparação1, ápice3, descida5, impacto7/fase0,5, puxada9, levantar11, guardar13, repouso14. Poses intermediárias interpolam juntas/rotação do guia; o corpo gerado exige inspeção pixel a pixel e em sequência. Duração0,42s e contato0,21s continuam no contrato de ação; o quadro7 precisa ser retido até fase8/14 para contato em30/60/144 atualizações.

Solicitações usam rótulo neutro de alcance/recolhimento e descrição positiva de mãos vazias, sem nomes de ferramenta/terra para evitar itens pintados no corpo. Toda saída permanece fonte intacta. Retoques locais são derivados guardados por receita; necessidade de redesenhar anatomia inteira implica rejeição.

Primeiro revisar cada vista nativa junto do corpo/chão e seus grips/aresta, depois gerar os dois corpos. Rever impacto S e N em1× com ferramenta real antes de completar retoques da sequência. Após parecer de bancada, testar intenção/soloQ/contato/input/pausa/cancelamento no Main em slot isolado. Sem tiers, outras famílias ou outras direções até esses aceites.

## Entrega recuperada

Os contatos isolados S/N receberam parecer independente favorável antes da geração dos ciclos. Ambos os trabalhos de 15 poses foram recuperados pelos IDs originais; os candidatos completos passaram na bancada e na verificação técnica de Main com entrada normal. Cada vista tem 227 verificações lógicas, 735 gráficas, 251 quadros e nove contatos em 30/60/144 atualizações. O dossiê corrente é `docs/evidence/e1_hoe_direction_input/README.md`.

Usa-se um recorte transparente comum de 64×64 por vista, com todos os pixels originais preservados e o registro de N incorporado ao pivô. Não se publicam os ciclos no manifesto normal: a revisão independente dos ciclos e das mãos frontais continua pendente. As três gerações restantes do orçamento de ações não autorizam iniciar a expansão antes desse aceite. O backlog único continua responsável pela próxima prioridade.
