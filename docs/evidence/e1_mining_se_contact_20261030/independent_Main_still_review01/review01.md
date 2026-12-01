# SE02 no Main — contato favorável somente junto à colisão

**Reter o gate de contato/alcance; não liberar ciclo ou publicação.** A pose K2 é legível no cenário e toca a pedra na posição de primeira colisão. Na primeira posição permitida pelo experimento R8, a picareta ainda atinge o ar: há um vão real de5pixels entre as células fechadas do metal e da rocha. Isso não deve ser corrigido movendo minério/herói, esticando arma ou inventando faísca para cobrir o espaço.

Abri os nove PNGs originais960×540: K1 normal, K2 SE02 e K3 normal nas três posições. Li também nove recortes literais nearest3× de contexto e os três detalhes K2 nearest8×. São stills47px de três instantes do controlador, não um ciclo autorado nem filme em tempo real. A troca de corpo/apoio entre K1/K2/K3 continua um enxerto diagnóstico; este parecer não a chama fluida.

| Posição SE alcançada por input | Distância bodyrect→célula selecionada | R8 | Vão mínimo metal/host, células fechadas | Sobreposição positiva |
|---|---:|---|---:|---:|
| Centro original |9.948964px|nega|8.602325px|0pixels|
| Primeira amostra elegível |6.304679px|permite|**5.000000px**|0pixels|
| Primeira colisão física |0.224182px|permite|0px|12pixels|

Recalculei independentemente o metal a partir do PNG próprio, região/paleta e transform do comando realmente preparado, varrendo uma caixa de mundo fixa ampla. Recalculei a máscara opaca da rocha pelo PNG80×80 desenhado em67×67, sem usar a distância ou o witness nativo para gerar o resultado. Os48pixels de metal e2.125da rocha reproduzem os resultados observados. Os vãos são distâncias entre **quadrados fechados de pixels**, sem dilatação ou tolerância que transforme vão em toque. Em contraste, o raio R8 pertence à célula inteira e não consulta o alpha da rocha.

A confirmação pela GPU é direta: no centro e na primeira elegível, todos os48pixels projetados exibem a cor de metal esperada, considerando o overlay de5% da mina. Na colisão,46exibem metal; dois recebem a linha de FX normal. Recompus essas duas cores a partir da posição/life/linha registrada, com diferença0/1LSB; não são pixels ausentes da ferramenta. Dos12pixels de sobreposição geométrica,11mostram metal diretamente e um tem esse FX conhecido por cima. A cor é usada só para verificar a máscara contra a imagem: a tolerância1LSB **não** altera o cálculo de vão/contato.

A primeira auditoria interna exigia48cores de metal intactas também na colisão e marcou uma falha. `attempt01/` e `technical01.json` preservam esse critério excessivo. `technical02.json` discrimina corretamente a sobreposição de FX documentada, sem mudar imagem, fonte ou observação:421checks/0falhas,183pins. Essa correção do auditor não muda a retenção visual pelo vão5px.

## Interpretação espacial e limites

A célula selecionada é o canto superior esquerdo da reserva2×2; parte desse canto é visualmente vazia porque a pedra tem contorno arredondado. O R8 permite o efeito antes de o metal alcançar esse contorno. Centro negado com vão amplo é coerente; primeira elegível com dano/custo e golpe no ar não fecha o contrato visual. Na colisão há área sobreposta, **não apenas vértice tangente**. Esse resultado pontual não demonstra contato em toda posição entre a borda R8 e a colisão, em outros cantos/formatos, materiais ou alturas.

O renderer canônico normal ainda recusa essa fonte de contato no chão, como declarado. K2 usa o helper explícito, preparado fresco e com ferramenta rígida; a referência canônica normal do relatório não é a imagem desenhada nesse instante. Não há retarget por pedra, ajuste de alcance, movimento do ator ou substituição de alvo nesta leitura. A partição realmente aplicada é vazia no centro negado e divide corpo/ferramenta nas duas posições elegíveis; a partição hipotética de fonte não foi confundida com o desenho real. Nenhum dos48pixels foi ocultado por camadas posteriores do próprio ator; a GPU confirma as posições com a ressalva de FX acima. Isso não é uma prova geral de oclusão por todos osNPCs/objetos do mundo.

Os FX normais continuam em `(947.9375,362.75)` nos casos elegíveis. Não foram corrigidos nem homologados; a faísca não pode autorizar um contato que falta no primeiro caso elegível. O diagnóstico não consulta o alpha para permitir HP/energia e não recomenda introduzir isso como hitbox fina.

## Execução e integridade

Headless:1.570checks,9casos,27observações. GPU:589checks,3casos,9originais. Zero falhas/avisos nos registros estritos; arte/alcance/ciclo/FX permanecem explicitamente não aprovados nesses relatórios. Cada taxa preserva a mesma posição alcançada por navegação60Hz; o gesto usa30/60/144. Cada centro negado mantémHP2/custo0; cada permitido fazHP2→1/custo4, um débito/token e nenhuma recompensa. Não infleiHP para prolongar a observação.

Os165pins de fonte de cada execução são iguais antes/depois e ao disco atual; os cinco pins do handoff conferem. Os PNGs têm dimensão, SHA de arquivo e SHA de pixels exatos. Override privado restaurado e seis teardowns liberados nas duas rodadas. Não executei Godot/janela nem alterei código, arte, normal ou backlog.

Próximo trabalho autorizado pela coordenação: comparar regras espaciais **puramente bodyrect→célula**, preservando a colisão atual e as fontes, para saber se R0/R1/R2 permitiriam um primeiro golpe com contato nos acessos S/E/SE já registrados. É investigação, não autorização de trocar alcance ou collider. O ciclo SE completo continua dependente de um contrato espacial coerente e de sua autoria/revisão próprias.
