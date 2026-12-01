# BL-007.04 — parecer artístico de trajetória, sem desenho/geração

**Viável como hipótese de um único golpe perto→longe, com rotação e corpo próprios. Não recomendo dano na retirada depois de0,5.** O contato E de alcance25 continua válido como extremo final; não resolve sozinho a aproximação natural demonstrada pelo QA. Números16/8 não estão aprovados para produção.

Com o rig revisão02 e ângulo100° fixos, trazer a ponta E de25 para16 leva P de(40,873;31,860) para(30,150;31,860): o punho volta para trás do ombro34. Não é uma recuperação anatômica aceitável. Mover o ator, esticar a ferramenta ou aumentar uma caixa de dano apenas esconderia a falha.

## Hipótese concreta E para o próximo guia

Manter PNG, pivô(32,60), escala47/56 e grips fixos(14,32)/(14,24). Abertura da janela ofensiva com mãos elevadas à frente e ferramenta mais vertical; terminar na pose máxima já autorada:

| Extremo | Ponta lógica relativa aos pés | Rotação | Punho primário nativo | Punho secundário nativo |
|---|---|---|---|---|
|Próximo, proposta|(16,-13)|150°|(48,224;19,592)|(52,224;26,520)|
|Máximo, existente|(25,-12)|100°|(40,873;31,860)|(48,752;33,249)|

O primeiro extremo fica1px lógico acima do último: a ponta avança9px e desce1px **durante o ataque**. As mãos descem com a rotação da haste, sem arrastá-la horizontalmente até o corpo. Um arco de preparação antes dessa janela dá peso ao gesto; após o máximo vem extração sem dano. Fases exatas e extremos não são aceitos por este cálculo.

Para o próximo extremo, ombros(37,5;30,5)/(38,5;31,5), com bacia/pés fixos, permitem os mesmos comprimentos de braço/antebraço15,87/15,35 da revisão02. O avanço local dos ombros é3,5px nativos: precisa ser **pose corporal desenhada**, com cabeça/mandíbula aberta e cotovelos legíveis, não translação do ator ou registro do bitmap. `calculations.json` demonstra soluções de cotovelo sem alongamento em9amostras intermediárias. Isso prova comprimento geométrico; não aprova pixels, anatomia, oclusão ou cadência. O guia real deve corresponder ao corpo real, aprendendo com a sonda rejeitada.

## Contato e limite da proposta

Só a ponta/aresta opaca visível percorre a trajetória autorada, contínua entre amostras. O primeiro cruzamento real com uma face compatível produz um único efeito; o resto da janela não atinge outro minério. A recuperação não pode causar um acerto que o golpe perdeu. Uma interseção precoce exige leitura de impacto/extração a partir daquela fase, para a lâmina não continuar atravessando o minério. Não selecionar alvo pela proximidade nem mudar o arco em função dele.

E/W16 é uma hipótese a validar, não um compromisso. W precisa de sua própria vista/poses. **N/S/diagonais8 ainda não têm vista/rig aprovados**; perto em N a ponta pode cair projetada atrás do tronco, tornando contato e cabeça ilegíveis. Primeiro verificar cada vista em guia rígida e oclusão, depois escolher sua faixa real. Se8 não couber anatomicamente, rever a vista/empunhadura dessa direção e a trajetória; não deslocar M, inventar membros ou usar colisão invisível para forçar um número.

Próximo gate sugerido, ainda sem execução: guia rígida E com os dois extremos e intermediários, seguida de prova estática do extremo próximo. Não desenhei, gerei ou alterei runtime/catálogos nesta análise. A candidata de contato revisão02 e a parada E/0 corrigida permanecem congeladas.
