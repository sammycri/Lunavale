# Complemento: a aterrissagem precisa aparecer no raster

30/10/2026. A [revisão independente](../independent_landing_review01/review01.json),512 verificações sem falhas, aprovou o contrato puro e identificou um limite do desenho existente: as gotas cardinais não incluem `t=1`. No exemplo E K6, o endpoint seguro está em x257, mas a última gota fica em x255,3076, antes do bloco que começa em256. Um endpoint correto no relatório não resolve essa imagem.

A coordenação autoriza o adaptador privado do Main a desenhar **um pixel de aterrissagem da água**, além do padrão de gotas preservado, enquanto o fluxo está ativo em `[210,290)`ms. Esse pixel usa o destino seguro já decidido e a mesma cor/tint e oclusão frontal/distante do fluxo. Ele representa a água tocando o chão, inclusive num gesto livre; não é feedback de sucesso, não modifica solo e não chama o evento nativo. O solo e sua marca continuam dependendo exclusivamente da transação existente.

O bico do regador permanece no `working_edge` original. Só o segmento bico→aterrissagem é interpolado; nunca transladar a pose inteira, a ferramenta ou o conjunto de gotas. Um destino inalterado conserva corpo, equipamento e o padrão de gotas aprovado; o pixel adicional é uma mudança visual explícita do Main.

Usar um retângulo preenchido de1×1px no referencial de raster do cenário, com a margem segura e a câmera considerados. O teste deve verificar o pixel realmente desenhado dentro do bloco, além dos valores lógicos. Posições dianteiras devem demonstrar a aterrissagem; N/NE/NW podem ter oclusão legítima registrada e precisam do solo molhado revelado por um passo real. Não mover a água para a frente do corpo para aprovar uma prova oculta.

Acrescentar controles nas duas bordas do fluxo: antes210ms e após/igual290ms não há gota de impacto; dentro da janela há no máximo uma por desenho. Pausa conserva a mesma fase, cancelamento/mapa/título encerram a apresentação e não repetem custo/efeito. As93PNG, o perfil644c e o Source02 aprovado ficam intactos. Publicação continua bloqueada pelo gate Main completo.
