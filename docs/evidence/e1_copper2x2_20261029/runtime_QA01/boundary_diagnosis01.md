# Cobre2×2 — diagnóstico independente da primeira execução

29/10/2026. `geometry01` continua registrada como **149checks, cinco mapeamentos, uma falha, exit1**. A variante take02 compilou sem alteração, mas uma checagem de pertencimento à face falhou. Não aprovo essa execução nem a converto retroativamente em sucesso.

O probe novo, explicitamente `is_gate:false`, registra os vinte pontos e polígonos literais do motor. Só a consulta geométrica distante na origem100,50, célula101,51, recebeu `is_point_in_polygon=false`. As quatro células do minério realmente gerado na origem29,11 passaram na checagem original. O ponto distante `[3245.94189453125,1627.8470458984375]` fica a0.0000629977888755 unidadeworld da aresta8, abaixo da meia diagonal de quantização float32 XY de0.0001364787583923. Reprojetá-lo à mesma aresta pelo motor devolve exatamente o mesmoVector2.

Recalculei as distâncias em scalar64 a partir dos polígonos literais, sem reconstruir apenas o desenho ideal. O relatório `boundary_probe_audit01.json` contém65 verificações independentes aprovadas, incluindo pins e console limpo. A hipótese de borda é confirmada; não há nessa falha evidência de face sem apoio, minério deslocado ou necessidade de modificar a arte.

É legítimo testar o conjunto **fechado** face+borda com o predicado: pertencimento nativo verdadeiro **ou**, no ramo de borda, reprojeção nativa exatamente idêntica ao ponto e distância scalar64 à aresta mais próxima limitada simultaneamente pela meia diagonal deULP XY e peloEPS já existente0.0001. A reprojeção idêntica é exigência do ramo alternativo, não dos pontos já reconhecidos como interiores. Coordenadas/polígonos precisam ser finitos.

Essa correção deve ocorrer apenas no oráculo do teste, conservando feedback, PNG, variante, face, sort, ator, trajetória e limites de gameplay. Uma nova execução precisa incluir pontos exteriores de controle e preservar a fonte9ecab8ed… e a falha histórica. Pontos claramente exteriores não podem passar com uma tolerância escolhida só para tornar o relatório verde. O código do oráculo novo ainda exige revisão e execução próprias.

O diagnóstico não aprova contato visível, esforço anatômico, faísca, oclusão, colisão, Save5 no Main, pisoV2 ou publicação normal. `static_preflight01.json` e `protocol01.md` explicam a reserva64×64, o desenho67×67 e a distinção entre apoio visual e colisão lógica.
