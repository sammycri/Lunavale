# ContactFXWitness: protótipo de apresentação

Quatro arquivos novos, pinados em `handoff01.json`. Nenhuma fonte ou classe anterior foi alterada. Não houve execução do motor pelo autor.

A máscara de cabeçote é fixa por fonte/vista, exclui madeira/cabo e usa a afim FG real. A superfície é o PNG registrado da variante, sem o polígono de face. Pixels opacos são quadrados unitários fechados: mesmo pixel produz overlap; vizinho axial produz edge no centro da aresta; diagonal produz vertex no canto. A escolha prioriza overlap, depois edge, depois vertex; entre candidatos da mesma classe, prefere o mais próximo do landmark sem mover nada. Ausência de contato resulta em PresentationRefused/INF, jamais nearest-alpha ou fallback em ponto distante.

O resolver do helper retorna `Image` CPU imutável. A subclasse carrega cada PNG uma vez; as texturas normais continuam sendo resolvidas/desenhadas pelo renderer existente. As máscaras cacheadas independem da origem inteira. Não há leitura de viewport/GPU no witness e nem reconstrução afim de milhares de pixels em cada hit.

A única substituição de efeito está em `resolve_resource_hit`: calcular a apresentação, chamar super exatamente uma vez com o mesmo resource/strength/cost e apenas outro impact_point (ou INF), registrar antes/depois. S03 prepara a pose novamente no evento; E resolve a família nativa naquele instante. R8, intenção, dano, custo, HP e relógio não são substituídos.

Executar primeiro o teste puro: overlap/edge/vertex/gap1, translação/cache, fonte/hash/variante/transform inválidos, sombra explícita, mão posterior opaca, cabeçote transparente e imutabilidade. Depois o Main headless percorre quatro chegadas reais; os pontos esperados são apenas oráculos da prova anterior, nunca atribuições ao ator ou seleção de witness. Quatro slots, quatro golpes naturais2→1/custo4. Finalmente `--capture` produz12PNGs antes/no/depois, com foco e integridade. Uma falha visual retém o protótipo mesmo com PASS funcional.

Limites: S03 é um contato estático, K1/K3/ciclo não aceitos. Sem afirmação de faixa contínua, tiers extras, oclusão geral de NPCs, política universal de sombras ou publicação normal. A transparência só posiciona/recusa FX; nunca valida um hit lógico.
