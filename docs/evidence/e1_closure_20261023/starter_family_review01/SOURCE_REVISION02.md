# Revisão de fonte02 — idle inicial

A QA de fonte01 identificou que a bancada entrava na árvore com repetição/processamento ativos durante cinco frames antes da captura. Em uma máquina lenta, esse intervalo poderia iniciar o golpe antes do frame inicial. Isso invalidava a promessa de um idle inicial determinístico; não havia execução GPU homologada desta versão.

Antes da alteração, a fonte01 foi copiada byte a byte para `source_revision01.gd`, SHA `c7a9af711a33155ab47aff72e58769289fd1334e81c40eb12ae8bbe9e7fdacaf`. Os recibos e o plano01 continuam históricos. As referências antigas à fonte em `tests/` descrevem aquela versão, recuperável por esse snapshot; não foram repinadas retroativamente.

Na revisão02, o modo captura desativa process/input, repetição e ação, zera elapsed e pausa **antes de inserir o painel na árvore**. Após `_ready`, repete a desativação de process/input antes de qualquer await. A rotina de captura também reafirma `active=false`, `elapsed=0` antes do primeiro readback. Assim, a espera de cinco frames apenas estabiliza a apresentação do idle. As duas ações continuam iniciadas explicitamente pela coorte determinística. Fonte, manifesto, renderer, marcos e arte não receberam mudanças de conteúdo visual.

Conversei com a QA independente: somente gate Main/fixture/PNGs são validados pelo loader; não há validação recursiva dos `evidence_refs` dos gates Main. Isso é limite deliberado de uma bancada visual separada, não uma reexecução dos dossiês Main. O relatório agora declara `gate_evidence_refs_transitively_validated=false` e inclui esse limite. Os gates próprios continuam pinados, com identidade e aprovação focal obrigatórias.

Os dois manifestos anteriores permanecem intactos. O ready02 mantém SHA `a0e9c53dc1501281945987c020bde732d2f93fdba27ba82e1d6d92c409497f87`, com W confirmado pela coordenação. Código e recibo02 aguardam nova leitura independente e parse/refusals/GPU do coordenador. O implementador não executou motor nem alterou PNG, fonte congelada externa ou produção.
