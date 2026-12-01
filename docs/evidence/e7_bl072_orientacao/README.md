# Planta das minas e Diário da primeira colheita

O mapa subterrâneo mostra o piso atual da Aurora ou do Abismo. O marcador amarelo usa a célula do personagem. As setas usam a posição das passagens do piso carregado. A seta verde indica a escadaria para Pedra Clara. A descida fechada tem um traço sobre a seta e a condição de abertura aparece no cabeçalho. O mapa pode ser aberto pelo comando de mapa, pelo Diário ou pela Pausa.

Em janelas menores, a planta se ajusta aos limites da área transitável. A explicação da descida fica acima da planta, junto do título. A confirmação para voltar à superfície continua na escadaria física.

No capítulo **Terra que espera**, o Diário orienta o passo atual conforme a enxada, as sementes e os nabos plantados. As pistas cobrem preparo, rega, troca de dia, colheita, reposição e conversa com Célia. O aviso de rega aparece na própria página, deixando os controles e o rodapé livres. [Roteiro da abertura](../../../tests/test_e2_opening_story.gd)

## Capturas e retestes

- [Aurora após seguir Rony](aurora.png) e [retorno com confirmação](../../../tests/test_e3_exteriors.gd).
- [Descida fechada em 640 × 360 lógicos](aurora-compacta.png) e [teste por toque](../../../tests/test_e2_vale_interface.gd).
- [Planta das Cisternas Silenciosas](abismo.png), gerada no primeiro piso da expedição usada no reteste.
- [Diário após a primeira rega](diario.png), com objetivo, orientação atual e aviso na página.

Os ensaios usam perfis descartáveis. A abertura da E2 sai da fazenda, realiza a primeira colheita e leva o jogador de volta a Pedra Clara após recarregar no segundo piso. O percurso também passou na cena de distribuição em 12.586 quadros de simulação e 12.088 eventos de entrada. Os percursos de Rony e do Abismo usam os pontos de partida documentados nos testes para isolar as passagens. A descoberta humana continua nos cartões da rodada final. [Resultados](validacao.txt) · [Roteiro de observação](../e7_rodada_final/README.md)
