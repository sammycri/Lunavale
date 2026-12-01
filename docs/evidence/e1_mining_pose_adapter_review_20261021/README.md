# Revisão do adaptador — achado, correção e resolvedor nativo

21/10/2026. QA produziu e executou observadores próprios, sem editar o runtime ou autorar os corpos. A tentativa01 encontrou um erro real: `stroke.revision=[]` chegava a uma comparação String/Array e interrompia a função. A coordenação corrigiu a validação de tipos antes dos operadores; a unidade própria passou de65para110 casos, mantendo os casos anteriores.

As quatro tentativas permanecem separadas:

- `attempt01`: observação interrompida pelo erro de tipo e um acesso auxiliar do harness ao retorno vazio; não há aceite.
- `attempt02`: recusas de tipos corrigidas, mas a fonte N03 ainda não estava importada no resolvedor normal. Há erros e três falhas no pacote de mundo; não é aprovação.
- `attempt03`:87 verificações passaram com cache de texturas explicitamente injetado pelo harness. Prova de composição sintética, sem certificação de importação.
- `attempt04`: após a importação nativa das fontes N03,84 verificações passaram com ArtLibrary normal, sem injeção, erros ou falhas.20 fontes acompanharam antes/depois e têm snapshots exatos. O log da importação está na raiz; não houve exportação.

O observador testa a mesma amostra ligada no desenho e no pacote de profundidade, landmarks de avanço/toque/retirada/cancelamento, palmas intocadas, origem fracionária, identidade/direção/revisão, aparência substituível e dados malformados. A profundidade frontal e o minério ao sul foram declarados **sintéticos** para exercitar a partição; isso não afirma que a pose N deve desenhar sua ferramenta à frente do corpo. Não houve Canvas, GPU, caminhada ou aprovação de animação.

QA terminou a execução04 antes de atingir capacidade do modelo. A coordenação conferiu resultados/logs e os20 snapshots de cada tomada concluída em `coordination_audit.json`, sem reexecutar ou atribuir um parecer textual posterior ao agente. Aceite técnico restrito para os próximos pilotos; família, arte, publicação normal e E1 permanecem abertas. Depois desta revisão, a [regressão integral de 51 suítes](../e1_regressions_51_20261021/README.md) foi concluída sem erros/avisos, com 192 fontes estáveis. Essa rodada complementa a revisão técnica, sem substituir a avaliação do movimento.
