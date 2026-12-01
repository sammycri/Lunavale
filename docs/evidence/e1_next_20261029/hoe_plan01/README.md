# BL-011.02 — retomada da enxada e próximo piloto oeste

29/10/2026. Leitura das fontes e dos gates existentes, sem Godot, PixelLab, geração, mudança de arte ou catálogo. Este pacote é um handoff de produção; o [backlog único](../../../21_backlog_producao.md) continua a autoridade de prioridades e conclusão.

**Há 12 combinações aceitas como lote parcial: E/S/N × inicial/cobre/ferro/lunar. Faltam 20 combinações: W/NE/NW/SE/SW × quatro tiers.** O `pending` literal do perfil não é um defeito reaberto: o arquivo histórico continua uma fixture parcial e não deve ter seus campos reescritos para aparentar publicação completa.

## O que foi recuperado e conferido

- [Inventário de cobertura](coverage_inventory01.json): perfil `608ff7d9`, 15 poses por vista, corpo compartilhado entre os quatro materiais, 420 ms de duração e contato em 210 ms/K7. Não aplicar os 475 ms da mineração.
- [Revisão gráfica03](../../e1_hoe_family_20261022/qa_capture03_review.md): 12 pranchas, 936 PNGs de ciclos válidos a 60 Hz e 12 endpoints separados. Aceita o lote E/S/N, com limitações declaradas de oclusão e captura.
- [Revisão da precisão](../../e1_hoe_family_20261022/qa_precision02_review.md): 360 grupos/901.176 preparações finitas; máximos aplicáveis de pega 1,431/1,482 px. Não é prova universal de posição ou contato visual.
- [Full02](../../e1_tile_alignment_20261022/full02_gate.json): 67 suítes e importação da revisão daquele momento. A [release de mineração de 24/10](../../e1_closure_20261024/full_family_matrix_QA01/RELEASE_gate01.json) posteriormente concluiu importação e 70 suítes; não acrescenta vistas de enxada ausentes.

O [auditor local de inventário](build_inventory01.py) leu os arquivos e passou 150 verificações, com 75 fontes pinadas e nenhuma falha. Conferiu 37 fontes históricas contra seu freeze, presença/tipo dos três clips, 12 PNGs de ferramentas e igualdade dos campos geométricos entre tiers. Não reproduziu buffers no motor ou aprovação artística. As oito referências idle nativas próprias também foram pinadas.

## Próxima entrega de arte: W inicial antes dos tiers

O [contrato de produção W](west_production_contract01.json) fixa a referência própria `assets/art/motion_v3/hero/idle/left/00.png`, o plano de gates e as decisões ainda necessárias. A fonte é 64×64, com alpha bbox `[18,4,43,60]`; não é um espelho automático do idle E. Preservar a identidade e a posição da bolsa do W real. Esses números medem o arquivo, não propõem reancoragem individual do corpo.

1. Rever a referência W no tamanho nativo e a sequência E aprovada apenas para a intenção **levantar → alcançar o solo → puxar a enxada → recolher**. Corpo de mineração não serve como substituto do puxar. Não espelhar o corpo E nem recuperar o gesto genérico.
2. Antes de gerar o corpo, desenhar a projeção própria W da enxada e um endpoint de contato composto com as duas mãos reais. Fixar pegas, lâmina/aresta de trabalho, oclusão por segmento, pivô comum e o referencial da célula. Um cálculo de ponta a 25 px é diagnóstico da apresentação, não requisito radial extra para dano e não autoriza deslocar alvo/ator.
3. Emitir uma proposta de skeleton W a partir da identidade W e dessa projeção, com keypoints próprios e contatos apoiados. A referência local já existe; os joints W e a projeção não existem e **não foram inventados neste handoff**. Revisão da proposta precede qualquer job de corpo.
4. Produzir/recuperar um piloto de contato W inicial, preservar recibos e rejeições, revisar anatomia/pegas/câmera; só então gerar o ciclo W. Separar corpo/mãos/ferramenta por partições complementares e autorar a oclusão real. Não pintar mãos por um socket matemático.
5. Validar W integrado em opt-in: uso vazio/solo válido/incompatível, aproximação por input, célula capturada, custo/efeito únicos, pausa/cancelamento/troca e retorno. Conferir 30/60/144 Hz e precisão finita 47/56, além de leitura visual em 1×. Só após o piloto aceito aplicar os materiais canônicos e repetir composição/troca em W×4.
6. Continuar as quatro diagonais com fontes e projeções próprias, aproveitando arquitetura e ferramentas compartilhadas, sem transferir aceite de pixels. Publicar a família 8×4 atomicamente somente após seus gates completos.

## Receita nativa disponível agora

[Receita de inspeção](west_identity_inspection01.json) e [emissor do payload](emit_inspection_payload01.py) preparam **somente uma junção literal das quatro referências idle cardinais próprias**, 64×64, sem escala/crop/espelhamento. O payload segue a operação `join … --as sheet --columns 4`, já usada no suporte histórico. São quatro fontes existentes pinadas, não um pedido AI ou uma animação W pronta. A coordenação pode executá-la no Workbench gratuito, caso a leitura lado a lado seja útil; não é necessário gerar novamente as referências.

Não há receita de animação final W executável neste pacote porque faltam decisões de projeção, duas pegas e keypoints próprios. Copiar o request E e trocar `direction` produziria o atalho que o projeto rejeita. O contrato indica exatamente o que falta para fechar esse request, sem deixar campos falsos em um payload de produção.

## IDs reaproveitáveis e custos

O inventário registra recibos e hashes locais. Recuperar esses IDs somente se os arquivos locais falharem na integridade; não recriar jobs concluídos:

| Insumo histórico aceito | ID |
| --- | --- |
| Corpo/ciclo E | `50baadab-159b-4292-924f-d212c3065d84` |
| Probe de contato S | `55b90f62-39e2-4358-a5d7-7ed84f09605e` |
| Probe de contato N | `c32d9c4c-3952-4d43-8c38-3ba86ab3db77` |
| Ciclo S | `c287ea38-ffbb-4e07-b38f-14d80169810f` |
| Ciclo N | `212f1769-c5f6-4c39-adef-c595444a0bab` |
| Ferramenta S nativa | `a96da200-84dc-422e-8ef8-7dd7aee4c603` |
| Ferramenta N nativa | `1789f9f9-8483-4399-9bfc-4171aadaffca` |
| Reparo dos 12 pixels cinza N2 | `c73be000-c769-426d-b765-a369706698f6` |
| Personagem/rotações próprias, recuperação se necessária | `51ec39a9-5a3a-4f37-b30e-6d8c43e55e34` |

Os nove materiais derivados e partições possuem seus próprios Workbench IDs no inventário. Não consumir os três créditos históricos não gastos como se fossem autorização corrente. Este agente gastou **zero gerações e US$0**; não consultou saldo atual nem afirma saldo disponível. O skeleton15 histórico custou quatro incluídas por job, mas isso não é cotação atual do serviço; a coordenação deve conferir a API/saldo antes de reservar um novo lote. Não usar fallback pago.

Não foram alterados `project.godot`, mineração publicada, perfil/PNG aceitos, scripts, saves ou runner. Nenhum cartão foi encerrado por esta documentação.

## Continuação de autoria solicitada pela coordenação

O sibling [west_draft02](west_draft02/README.md) acrescenta uma receita própria W da ferramenta e quatro keyposes propostas com duas pegas/aresta, além de requests de probe3/ciclo15 ainda não executados. Supera a ausência de uma proposta concreta no inventário inicial; não a apresenta como arte aceita. A coordenação já renderizou a ferramenta isolada no Workbench gratuito, com [fonte e recibo pinados](west_draft02/native_return_pointer02.json), estado `needs_visual_review`, nenhuma geração AI e US$0. A mão secundária de preparação cruza a região da cabeça e precisa de revisão antes de qualquer job de corpo; o idle W não foi chamado de contato. Fontes E/S/N aceitas permanecem intactas.
