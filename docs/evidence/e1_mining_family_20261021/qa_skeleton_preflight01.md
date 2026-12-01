# QA pré-envio —35skeletons/sete vistas

21/10/2026. **Favorável à primeira rodada experimental das sete vistas**, com no máximo21incluídas/US$0 nesta rodada, condicionada ao serviço confirmar3por job de cinco poses. O teto42 do ledger exclusivo permite apenas retakes justificadas posteriormente; não é autorização automática de repetir ou gastar o saldo. É gate de proposta, **não arte/anatomia/ciclo aprovados**. QA não submeteu job, não gerou/editou arte e não executouGodot.

| Fonte congelada | SHA256 |
| --- | --- |
| [design_skeletons01.json](design_skeletons01.json) | `c8c87f914df99e4c331c6663fa009375dd111cf49551be8d6c669523d456935a` |
| [design_plan01.md](design_plan01.md) | `5122285ba746be6553a8d451d00c0e8b73c1e91d260d04dacad96ff1809b730e` |

## Conferência própria das fontes

Vi cada idle literal64×64 em1× e4×. São N/S/O/NE/NO/SE/SO próprios, sem usar imagem espelhada deE como corpo novo. Aparência, câmera baixa superior, cabelo castanho, roupa teal/cuffs/calça/botas e assimetria de bolsa/faixa são reconhecíveis. Os landmarks ocultos de rosto/ombros/quadril continuam estimados; sua presença no skeleton não os torna visíveis na PNG.

| Idle relativo a `assets/art/motion_v3/hero/idle/` | SHA256 |
| --- | --- |
| `up/00.png` | `20923741079e80e1d69a9d812a8f7d96dc2fbf1491d954b529bdb0646d9352a6` |
| `down/00.png` | `7008ddc583476baa12e96737634eb70f6927ee7e217c5d9964f8ecfd2e52e675` |
| `left/00.png` | `9ee1831dc84a72e2b516f56bd5394abed034eb805e9075646a754f0673681b1e` |
| `up_right/00.png` | `506329335fc53c0d7464e34167c3c2d82c0ffdaaf55165a43392b1f87cf93240` |
| `up_left/00.png` | `70542a9ef8b0b7efecded80455e3c86a75b600ac67fd608451f84f13802f36a7` |
| `down_right/00.png` | `3c025d9ad48bd0a93f294e0f00f9142fb6df637a2ab9d3dec371a792c524749c` |
| `down_left/00.png` | `bd21f2a20424bec801e5f25b4083360543a35d4d4e2aebc81cf6283dfd028c11` |

**Retratação da suspeitaNE:** a associação inicial das miniaturas em resultado múltiplo fez o designer e esteQA suspeitarem de perfilO na pastaNE. A inspeção isolada ampliada confirmou costasNE, pequena orelha direita e bolsa à esquerda. Conferi por conta própria o PNG e crop6× de `up_right`, WorkbenchID`00f11511-6417-47c0-9643-ee37ec59e079`, região17,3…49,62. `idle/up_right.png` e `idle/up_right/00.png` têm os mesmos bytes/hash acima. O bloqueio foi retirado antes de gasto; **não é necessária fonte extra de idle**. Não usar a suspeita retraída para substituir catálogo ou gerar mais arte.

## Pedido e atuação

Recalculei os sete hashes de fonte e decodifiquei somente em memória cada `first_frame_url` dos requests: os bytes são exatamente os da fonte atribuída. Primeiro quadro tem18labels únicos por vista; cada uma das35poses tem18labels únicos, coordenadas válidas no canvas e valores normalizados iguais aos nativos/64. Os arrays dos requests coincidem com os do design. Nenhuma divergência nas7fontes/7requests/35poses. A soma475ms e o efeito no início da terceira pose conferem:140ms N/O/NE/NO;190ms S/SE/SO. Política diagonal é decisão própria da coordenação, não medição adicional da referência.

Os guias propõem carga alta, avanço, contato, assentamento com cabeça/tronco/quadril/joelhos e levantamento de uma perna, seguido de recuperação próxima do idle com mão oposta livre. As duas botas não estão artificialmente congeladas; o pivô32,60/registro0,0/64×64/escala56 permanecem fixos. Guias de braço limitam alcance sem exigir alongamento explícito; isso não prova o esforço ou anatomia que o serviço desenhará. A aparência é descrita afirmativamente e a ação neutra `empty-handed overhead exercise` não pede ferramenta incorporada. O pilotoE permanece fonte separada congelada.

## Riscos a julgar no raw, sem certificação por sockets

Há projeções nas quais cotovelo distante e palma próxima ficam muito perto: N contato/assentamento≈1,12/1,14px;NE/NO contato≈1,71px e assentamento≈1,60px;O avanço≈0,86px;SE/SO carga≈0,83px e avanço≈1,86px. Não adotei distância anatômica universal para aprovar/reprovar guias: as cadeias podem se sobrepor por planos de frente/costas, com juntas atrás do cabelo/tronco e mão próxima cobrindo parte do membro distante. Também não interpreto alpha opaco como posição de junta oculta.

Não vejo bloqueador estrutural adicional que exija modificar esses guias antes da primeira rodada. **Isso não aprova esconder um erro anatômico depois:** se os pixels formarem terceiro punho, cuffs fundidos sem continuidade, braço nascendo da mão oposta, rosto indevido emN ou mão sobre a face quando deveria carregar alto, a vista ficará retida antes de máscaras. A oclusão válida precisa decorrer de corpo/planos coerentes, sem pintar mão extra só para satisfazer o socket.

Não impor8px entre todas as palmas: as projeções próprias de ferramenta têm seus anchors distintos. Depois do raw, medir palmas reais e escolher projeção rígida adequada, sem mover/reescalar corpo ou esticar cabo para caber. VisibilidadeN eventualmente `authored_occluded` deve ser fixa por pose e justificada na composição, nunca usada para fingir uma pega vista. As quatro famílias de materiais reutilizam o mesmo corpo, sem nova geração por tier.

**Próximo gate obrigatório:** cinco originais por direção, limpos e próprios, inspecionados em1× antes de partição/máscara. Depois, palmas reais/partição sem perda, composição56/47 e ciclo Main por direção/tier/taxa/contexto. Os números deste preflight e o aceite prévio doE não aprovam os35corpos que ainda serão produzidos.
