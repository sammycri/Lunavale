# O que saiu da água

## Coleção de dezesseis espécies

![Seis peixes do Lago Sereno, seis do Brejo Manso e quatro do Poço da Aurora.](colecao-16.png)

Os oito retratos originais conservam a textura, o ID e o recorte. A expansão acrescenta oito desenhos em células de 48 × 32 px. A Pirapitinga-do-ipê tem corpo alto e cauda bifurcada. A Traíra-do-sereno tem mandíbula comprida e marcas que se confundem com as estacas. No Brejo, a borda serrilhada e as nervuras identificam o Peixe-folha. A Piaba-de-âmbar tem corpo fino e uma mancha escura à frente da cauda. No poço, os bigodes claros do Bagre-de-calcita, as placas do Cascudo-de-mica, a curva escura do Mussum-de-obsidiana e o brilho opalino do tetra se distinguem mesmo no tamanho de retirada. [Oito novos retratos](../../../assets/art/e7_aurora_fishing/peixes_da_aurora.png) · [Fonte das ilustrações](../../../assets/art/e7_aurora_fishing/draw_fish.py)

O [teste do cais](../../../tests/test_e7_lake_pier.gd) passou em 54 verificações. Ele identifica os dezesseis recortes pela textura e pela região, posiciona a personagem no píer e exerce a captura, a retirada, a troca de região e o recolhimento antecipado. O mesmo retrato alimenta a ilustração que sobe da água e a ficha do caderno.

## Primeira revisão da pescaria

No primeiro dia de pescaria de Rosa, um Sunfish mostrou corpo e tamanho ao fim da captura. Na primeira pescaria de Lunavale, a espécie aparecia escrita na água e no aviso, mas era preciso imaginar o animal. A revisão conserva o recolhimento único quando a boia afunda. Depois do acerto, o peixe sai da água em um arco curto, chega ao lado da personagem e some. O movimento do jogador continua livre, e o caderno conserva a figura junto à descrição do habitat e ao número de encontros. [Observação em Stardew Valley](../e7_comparativo_20_dias/stardew/diario.md#dia-2--de-uma-carta-a-uma-pescaria-completa)

| Retirada no Lago Sereno | Consulta logo depois na Mochila |
| --- | --- |
| ![Lambari-de-cobre saindo à direita da personagem](retirada.png) | ![Caderno com as figuras do lambari e da carpa, e a legenda de navegação livre](caderno.png) |

Na manhã arquivada do dia 18, a personagem caminhou até o píer, lançou, esperou a mordida e recolheu. Um lambari apareceu junto à vara. O aviso confirmou duas unidades de peixe. Ao abrir as coleções, o lambari tinha dois encontros e a carpa um. **Voltar à mochila** devolveu a navegação ao inventário e foi possível sair a pé e salvar a manhã seguinte. Para distinguir a ficha da espécie do alimento armazenado, o inventário continua agrupando o pescado para as receitas e o caderno reúne os encontros por espécie.

## Prancha de campo

![Acima, quatro peixes do Lago. Abaixo, quatro do Brejo.](../../../assets/art/e3_lago_sereno/peixes_do_vale.png)

Na primeira linha estão o lambari-de-cobre, a carpa-espelho, o peixe-lanterna lunar e o acará-de-vidro. Na segunda estão o bagre-de-barro, o cascudo-dos-juncos, a enguia-fita azul e o douradinho-da-chuva. A arte original foi gerada para os nomes e hábitos já existentes no vale. Cada figura foi enquadrada mantendo a proporção, com transparência e um campo de 48 × 32 pixels. O jogo reutiliza a mesma prancha na retirada e no caderno. Os exemplares desconhecidos continuam reservados à descoberta.

A regressão do cais passou em 30 verificações, incluindo oito recortes distintos, recolhimento antecipado, captura válida, encerramento da ilustração e mudança de lugar. A matriz de pesca percorreu Lago e Brejo de dia e à noite, com tempo limpo e chuva. A sessão de pesca passou em 11.051 verificações de tempo e entrada. A suíte de transações passou em 253 casos, incluindo crédito de captura com mochila cheia, recarga e reivindicação única quando se libera espaço. [Teste do cais](../../../tests/test_e7_lake_pier.gd) · [Transações](../../../tests/test_resource_transactions.gd) · [Percurso gráfico do dia 18](../../../tests/play_e7_twenty_days.gd)

