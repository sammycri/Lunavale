# Revisão independente — ciclo semear S01

**Favorável à fonte completa de11poses; libera o próximo gate isolado de Main. Não publica a família.**

As11poses foram inspecionadas no viewport nativo960×540, em1×/2×, em recortes literais dos personagens47px ampliados4× e na fonte64 ampliada4×. O gesto apresenta busca na cintura/bolsa, pinça/elevação com grão emK3/K4, palma abrindo e avançando ao sul emK5, acompanhamento e recolhimento emK6–K9, então repousoK10. A ligação do braço ao ombro e o tratamento de luz/contorno se mantêm. Não há cabeça trocada, membro duplicado ou salto de pés. O grão é pequeno em47px, mas continua distinguível na pinça; seu voo mundial não aparece nesta galeria e permanece sujeito ao próximo gate.

O composto deK0 eK10 preserva integralmente o RGBA visível e o alpha do idle próprio. Seus recortes nativos47px também são idênticos byte a byte. Cabeça/rosto/pescoço superior, peito central, braço distante e apoio dos pés permanecem exatos em todas as poses. As diferenças entre quadros ficam restritas ao braço/mão próximos, sem mover registro, cabeça ou suporte. Transparência é comparada pelo alpha; RGB escondido de pixels transparentes não é interpretado como troca visível de identidade.

K4/K5 conservam literalmente as quatro camadas RGBA dos stills02 já aceitos. As11células do atlas são cópias dos arrays nativos; o fullPNG do Workbench usa seis colunas e duas linhas, com a última célula vazia. O grão segurado copia o conteúdo opaco2×3 do próprio sprite mundial8×8. Fica ausente após a soltura. O GIF auxiliar tem as11durações declaradas, somando320ms sem quantização adicional; isso não é prova de relógio funcional do Main.

Os nativos centrais passaram66verificações sem GPU e69com GPU, sem perda de foco. A auditoria independente registra230verificações sem falhas em `review01.json`. Todos os pins do handoff, fontes normais e execuções foram revalidados. Nenhum script, asset ou runtime foi alterado pelo revisor; apenas este dossiê e recortes de diagnóstico foram criados.

Uma primeira tentativa da auditoria supôs incorretamente fullPNG em faixa horizontal e arquivo mundial do grão sem margem. Foi preservada em `attempt01/review01.json`, com sua causa e hash registrados na revisão final. A leitura do formato nativo corrigiu essas premissas; as fontes do autor não precisaram de ajuste.

O gate seguinte deve comprovar o contrato explícito de corpo sem equipamento no sampler/renderer e o fluxo real de Main: entrada, semente/espécie, consumo/custo, voo e chegada ao Q25, pausa, cancelamento, troca de slot e emendas com idle. Esta revisão não aprova esses sistemas, as sete vistas restantes ou publicação normal.
