# Primeira ponte difícil E/0 — proposta, sem autoria executada

21/10/2026. Apenas preparação enquanto a sonda da picareta processa. Não houve chamada Workbench para esta ponte, alteração de bitmap/catálogo ou reserva de gerações. E/2 e E/6 aceitos permanecem intactos.

## Entrada, destino e dificuldade observada

A entrada é `motion_v4/catalog.json → hero.states.run.right.frames[0]`: PNG original `motion_v3/hero/dash/right/00.png`, recorte(0,0,64,64), pivô(32,60), registro(0,1). A saída é o idle E original, recorte/pivô iguais, registro(0,0). O candidato reutilizará esses dois dicionários completos; não trocará a entrada por E/2 ou E/6. A parada física continua imediata.

`reference_comparison_4x.png` compara os pixels existentes de E/0, E/2, intermediários1/2/7 de E/2 e idle. É uma prancha de inspeção, com nearest4×, sem composição ou correção de fonte. Em E/0 as pernas ainda estão dobradas para trás e o punho próximo está adiantado. A ponte precisa trazer a perna para baixo da bacia e baixar os braços uma vez. Saltar diretamente para o miolo E/2 mudaria a configuração dos apoios; esse reaproveitamento não está aprovado.

## Piloto proposto: somente esta entrada

Workbench gratuito, quatro intermediários locais no máximo, duração inicial0,18s:

| Tempo | Conteúdo proposto |
|---|---|
|0,000|E/0 original, inclusive registro(0,1).|
|0,035|Desdobrar o joelho próximo e iniciar a descida do antebraço; manter cabeça, volume e bacia.|
|0,070|Trazer a bota próxima para baixo da bacia; recolher a outra perna sem lançar nova passada.|
|0,115|Estabelecer os dois apoios com flexão curta de joelho; ombros começam a relaxar.|
|0,150|Assentamento único, braço próximo baixa e bolsa acompanha o tronco; sem relançar as botas.|
|0,180|Idle E original completo, registro(0,0).|

Os tempos são proposta de bancada e podem precisar de ajuste após leitura1×. Não são promessa de quatro quadros suficientes. Antes de autorar a sequência inteira, entregar **um único intermediário difícil**, o proposto para0,070s, com E/0 e idle ao lado, em1× pelo Main. Só depois de aprovado, elaborar os demais intermediários.

## Recortes de autoria e registro

Cada derivação nasce do E/0 original, preservado sem sobrescrita. Workbench recebe máscaras explícitas por membro: perna próxima, perna distante, braço próximo e braço distante. Tronco, roupa, cabelo, rosto e bolsa ficam protegidos no primeiro quadro difícil; qualquer necessidade de redesenho substancial dessa região será reportada como falha desta estratégia antes de continuar.

Pés/joelhos/antebraços são **redesenhados por articulação**, usando a rampa existente, não esticados, escalados ou arrastados como blocos. Preservar pixels do resto do corpo não dispensa conferir volume e conexão de cada membro à manga/bacia. Não colar a bota neutra embaixo de uma coxa incompatível.

Intermediários terão um canvas/recorte/pivô/registro comuns e declarados antes da primeira captura. A entrada conserva seu registro original; não usar offsets ajustados por quadro para esconder emendas ou mover o ator. Se a escolha de um registro comum revelar uma mudança de um pixel, ela precisa ser resolvida na anatomia e no movimento autorados, não por compensação automática na importação. Saída conserva o idle original e não uma cópia deslocada.

E/2 fonte7 pode servir como referência visual do assentamento. **Não entra como quadro compartilhado** sem um parecer explícito de compatibilidade de bacia, apoios, cabeça, braços e passagem temporal. O primeiro piloto pode precisar de quatro intermediários totalmente próprios.

## Custo, preservação e gate

- Custo incluído esperado:0; US$0. Não toca os três créditos restantes da parada ou o orçamento da picareta.
- Preservar fonte/recorte/dicionários com hashes, receita Workbench, máscaras, recibo/ID e cada PNG derivado; uma derivação rejeitada permanece com motivo registrado.
- Nenhuma exportação, nova direção, lote de seis entradas, catálogo normal ou controlador é alterado nesta primeira autoria.
- Gate seguinte pedido à coordenação: autorizar só o quadro difícil E/0 aos0,070s. Se o redesenho local ficar desproporcional ou exigir trocar o corpo inteiro, rejeitar e rever a estratégia, sem gerar variantes em massa.

Depois do primeiro quadro aprovado: sequência1× e emendas a30/60/144, em posição fracionária e pelo Main. Apenas após parecer independente favorável autorizar o piloto de controlador E/0. A cobertura restante E/1/3/4/5/7 continua pendente; E/0 não lhes empresta seu clip.
