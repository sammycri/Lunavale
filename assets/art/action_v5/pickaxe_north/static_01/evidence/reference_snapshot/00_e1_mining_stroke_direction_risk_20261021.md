# BL-007.04 — risco de projeção nas sete vistas pendentes

21/10/2026. **N é o primeiro gate de risco; E não deve ser girado para preencher as outras vistas.** O guia E aprovado só demonstrou sua trajetória restrita. Alcances próximos16/8 continuam hipóteses; esta análise não aprova novos extremos, ângulos ou poses e não executa GPU/geração.

Com altura47, densidade47/56, pivô autoral e ponta `heading*r−(0,12)`, r8 em N resulta em `(0,-20)`: fica projetado sobre o casaco/tronco da referência idle de costas, não num espaço livre acima dela. A pose N aprovada tem registro próprio; não se pode removê-lo para abrir uma lacuna. Em r25, N chega a `(0,-37)`, próximo da região da cabeça. São coordenadas ilustrativas da projeção, não faixas aprovadas de ação.

| Vista | Risco a resolver por vista/gesto |
| --- | --- |
| N | Cabeça útil e cabo podem ficar atrás do tronco/cabelo em perto e longe. Apoio lateral do corpo, braços e ferramenta vistos em profundidade precisam ser autorados; deslocar o ator/pivô ou desenhar tudo na frente falsifica a profundidade. |
| NE/NW | Em r8, ponta≈`(±5,66;-17,66)`: região lateral do torso. Ombro, mãos e cabeça útil podem se sobrepor e trocar sua ordem durante o gesto. Espelhar uma solução não comprova o outro braço/oclusão. |
| S | Em r8, ponta `(0,-4)`, junto às botas/base. Haste em profundidade precisa encurtamento projetado próprio; estender braços ou inclinar a vista E pode atravessar pernas. O minério à frente também pode ocultar a parte inferior do corpo. |
| SE/SW | Ponta próxima≈`(±5,66;-6,34)` cruza a área de perna/base. Verificar entrada na face, passagem do cabo e troca de planos com o minério, sem promover todo o ator para a frente. |
| W | Mesmo um trajeto lateral plausível não herda as pegadas, iluminação e ordem de braços de E. Precisa da própria validação de vista e mão próxima/distante. |

**Oclusão correta não é erro de solver.** Parte da ferramenta pode desaparecer atrás do corpo/minério, se a sequência oferece entrada, contato e saída legíveis. Porém uma cabeça inteiramente escondida durante toda a janela não demonstra um golpe compreensível. Um marcador ou partícula isolada não substitui a prova da vista. Se não existe passagem visível plausível com os pés fixos, o rig/vista precisa revisão antes do ciclo; não aumentar headbox, mover Q, abrir transparência no corpo ou mudar offsets para forçar leitura.

Cada direção pode precisar de vista da ferramenta em escorço, com canvas/pivô, duas pegadas e working edge próprios. O encurtamento deve existir na arte/rig daquela vista, mantendo a escala global, sem esticar a imagem por frame. Dentro de uma mesma vista, os tiers preservam esses anchors e a geometria física para reutilizar a animação. Mudanças de aparência não autorizam trocar silenciosamente comprimento útil ou ponto de contato.

## Gate mínimo sem dependência circular

1. **Contrato/rig por vista, começando em N.** Propor ferramenta rígida e referências de corpo com pés/pivô fixos; conferir perto, meio e longe, duas cadeias de braço, folga da cabeça e ordem cabo/mãos/corpo. Podem ser guia e cálculos, sem contratar ciclo. Se a cadeia não fecha ou a vista fica toda oculta, revisar a hipótese agora; não escolher o alcance de produção por conveniência do sprite.
2. **Guia in-memory com oclusão normal.** Mostrar ponta física e working edge juntos em1×, na aproximação até a base, numa origem distante legal e no vazio. A versão sobreposta pode diagnosticar, mas o gate de profundidade exige também a composição real com corpo/minério. O corpo não ganha o plano do minério inteiro: a divisão atual de ferramenta/mãos na frente só é base técnica, não aceite visual dessas direções. Conferir também o contato no primeiro nó, cujo prefixo zero em E ainda não provou retirada visível.
3. **Contato corporal mínimo, antes do ciclo.** Com trajetória/vista fixadas, autorar só as poses de contato necessárias para demonstrar mãos, apoio e silhueta reais. Não aceitar sockets matemáticos como palmas. Aprovar essa prova restrita permite o ciclo; não exigir a animação completa para descobrir primeiro que N é inviável, nem gerar sete ciclos para testar anatomia.
4. **Piloto temporal/input por vista aprovada.** Perto/longe/vazio, hold/extração e planos em30/60/144, sem reposição para encaixar. Reutilizar os contratos já testados de unicidade/cancelamento, com casos novos somente onde direção/oclusão exige. A precisão de LOS≤0,25pixel continua explícita; arte/ponto visível não pode seguir outra trajetória. Fechar as sete vistas antes da publicação normal da família.

Fontes lidas: referências idle N/S/NE/SE e metadados em `assets/art/motion_v3/catalog.json`; proposta E em `pickaxe_east/trajectory_feasibility/README.md`; `MiningStroke`, `Main.semantic_mining_layers` e `SemanticRenderer.world_partition`. A alpha/cobertura do corpo indica sobreposição de pixels, não mede altura3D ou resolve anatomia. Nenhum runtime, backlog, catálogo ou arquivo de arte foi alterado.
