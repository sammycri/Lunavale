# Bosque dos Sussurros na prévia da E3

A sala de observação de Lia abriu junto à trilha leste no décimo lote do BL-024. [Empréstimo, interior e caderno de campo](../e3_bl024_lia01/README.md)

Terceiro lote do BL-023, integrado em 23/11/2026. Na prévia `./tools/play.ps1 -E3Preview`, saia da praça pelo sul. A trilha atravessa o arco de pedra e chega à Figueira dos Sussurros. O poste de madeira indica Lunavale ao norte, Verdelume a oeste e Brejo Manso a leste. O mapa mostra o arco e as mesmas três direções.

A figueira tem copa larga, raízes expostas e um tronco oco. O contato usa formas sob o tronco e as raízes. A cobertura fica translúcida quando passa à frente do herói. O poste usa uma base de contato estreita. O terreno desenhado continua pelas três bordas onde a câmera enquadra as saídas. As colisões e os pontos de chegada usam os limites do mapa jogável. [Arte, geometria e prompt do ImageGen](../../../assets/art/e3_bosque/whispering_fig.geometry.json) · [Composição do bosque](../../../scripts/e3_whispering_woods.gd)

| Captura | Verificação |
| --- | --- |
| [Arco norte](01_arco_norte.png) | Continuidade da trilha no vão entre os apoios. |
| [Encruzilhada](02_encruzilhada.png) | Figueira, placas de madeira e encontro das três rotas. |
| [Atrás da copa](03_copa.png) | Oclusão e contato da árvore na mesma cena. |
| [Rota oeste](04_verdelume.png) | Caminho para Verdelume no limite da tela. |
| [Rota leste](05_brejo.png) | Caminho para Brejo Manso no limite da tela. |
| [Mapa](06_mapa.png) | Marco do arco, posição e destinos do cruzamento. |

O ensaio em janela abriu Nova história, atravessou o arco, recebeu a rede de Lia, percorreu as três saídas nos dois sentidos e falou com Rony no Brejo. Salvou na encruzilhada e retomou a posição com a rede na mochila. A sessão gráfica registrou 4.601 quadros simulados e 4.348 eventos de entrada. Em separado, 12 casos de rede com e sem alvo passaram na prévia E3. Lago Sereno e Verdelume passaram nos retestes. A E2 passou nas 74 verificações da rota e nas 24.778 verificações do terreno. [Teste dos exteriores com `--forest`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt)
