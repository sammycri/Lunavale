# Próxima coorte de materiais — inventário explícito reutilizável

**Plano somente.** Não editar bench02/loader521d/manif02 durante a QA atual. A próxima coorte deve combinar os três cobres originais com seis rasters revisados reais; não há positivo novo até existirem PNGs, recibos e gate diagnóstico correspondentes. Ferro/lunar retidos não recebem aceite por mudar o inventário.

## Contrato pequeno

Um JSON novo, com schema próprio `mining_material_pilot_cohort01`, `cohort_id`, `diagnostic_only:true`, `publication:false`, pinado pelo próximo manifesto. Não é perfil de família nem coleção starter.

| Bloco/campo | Conteúdo obrigatório |
| --- | --- |
|`body_refs`|Três registros explícitos de direção, fixture path/SHA, Main gate path/SHA e dataset corporal. Ligados ao master/manifesto starter pinados.|
|`materials`|Exatamente nove registros únicos: E/S/N × copper/iron/lunar. Cada um declara `direction`, `tier`, `revision` e `body_ref`; nenhuma inferência por nome de pasta.|
|Fonte material|`png_path`, SHA, canvas e `material_dataset_id` explícitos. Cobre aponta aos três originais; ferro/lunar apontam às seis revisões quando entregues. Sem fallback para starter ou outro tier.|
|Proveniência|Path/SHA do recibo/handoff nativo, witness e contrato, com identificador explícito do registro que cobre aquela direção/tier/revisão/PNG e suas cinco chaves.|
|Identidade por chave|O registro da coorte declara cinco vínculos `key`/`view_id`/ID do equipamento, sem copiar geometria. O contrato nativo pinado confirma a chave/fixture/forma original. Não reescrever os contratos antigos de cobre só para acrescentar IDs de revisão, nem descobrir direção/tier pelo prefixo de um ID.|
|Permissão de diagnóstico|Ref path/SHA do gate de fonte/material que permite compor **aqueles bytes**. Gate antigo pode continuar cobrindo cobre original; não autoriza PNG novo de ferro/lunar. Material final e expansão ficam fora deste contrato.|

Os três painéis starter são obtidos **somente dos body_refs originais**; não aparecem como tier alternativo na lista de nove materiais. A ordem das12células permanece E/S/N × starter/copper/iron/lunar.

## Pontos de consumo comuns

Após a QA final02 e aprovação deste plano, preservar snapshots do corte atual e evoluir o **mesmo loader**, sob novo SHA/manifesto. Evitar um segundo loader completo ou compositor. `read(manifest,sha)` mantém a saída existente `{entries,frozen}`; acrescenta apenas leitura do inventário pinado e resolução do registro explícito por `(direction,tier)`. O manifesto novo referencia coorte+SHA e scripts, sem copiar novamente sessenta geometrias editáveis.

Reusar a passagem atual: carregar cada fixture por `Source.read`; conferir o gate corporal; validar a associação do witness/contrato às cinco chaves; copiar o equipamento literal e aplicar **só path/id declarados**; manter `equipment.dataset_id == sample.dataset_id`; registrar `material_dataset_id` separado; `Semantic.decode_equipment`/`Renderer.prepare` e Actor atuais compõem os12painéis. Corpo/clock/origem/giro/flags/P/S/rect/aresta/segmentos, inclusive N48×64 sem segmentos, não viram parâmetros de ajuste da coorte. O loop não precisa conhecer `PILOTS`, nomes de jobs ou layouts de diretório.

Isso substitui os atuais caminhos/hashes hardcoded de produção/witness/contratos por registros pinados; não afrouxa a associação a recibos/gates. Congelar todos os arquivos efetivamente consumidos e descrever separadamente o que não é validado recursivamente. O número de pins pode mudar; não prometer55 depois de acrescentar coorte e novas referências.

## Próxima revisão e gates

No próximo delta de bancada, corrigir apenas os rodapés para **baselines780/794**, mantendo viewport960×800, painéis/atores e controles. Não fazer isso no corte02 ainda em leitura. Parse/QA da fonte nova antecedem captura nova e QA1×/2×; pins de cobre devem continuar idênticos aos originais.

Negativos focados: par ausente/duplicado/extra, revisão sem PNG real, mistura de tier/witness/gate, body_ref de outra direção, hash errado, fonte nova usando gate antigo, ID/contrato sem chave, alteração geométrica/segmentsN e tentativa de fallback. Nenhum PNG falso ou família positiva sintetizada. Revalidar JSON por valores finitos/exatos, sem truncamento ou roundtrip padrão que arredonde fases. A bancada continua diagnóstica; reader8×4, dispatch, Main e publicação permanecem indisponíveis e intocados.
