# Aproximação física — hipótese isolada

O R8 permite impacto antes de haver contato visível no canto SE. R2 melhora os contatos medidos, mas o movimento atual rejeita por inteiro o último subpasso bloqueado e pode deixar uma folga maior que2px. Encurtar o alcance sozinho pode tornar uma pedra inacessível.

A hipótese `partial_step_motion01` mantém os subpassos4px e o deslizamento por eixo. Quando o destino de um eixo é bloqueado, encontra por oito bissecções o prefixo ainda transitável. Usa apenas a consulta genérica de colisão: não conhece minério, ferramenta, imagem ou seleção. Não muda a reserva em tiles nem autoriza dano.

O ensaio sintético preservou literalmente o resultado dos deslocamentos livres e aproximou todas as paredes até menos de4/256px em três origens, três taxas, três velocidades e32 ângulos. Resultado/pins em `pure_source_review01.json`. Isso não valida a hipótese no mundo real: arcos, árvores, água, interiores, minas, portais, partida em colisão e movimentação de NPCs ainda exigem controle. Nenhum World/Main de produção foi alterado.

Próximo ensaio: World derivado apenas em revisão, aproximações reais com R2 e a pose SE02, alvo escolhido pela mesma célula e regras atuais. Comparar contato, acessibilidade, movimento livre e limites antes de considerar mudança normal. Não alongar a picareta nem usar alpha da arte como condição de dano.
