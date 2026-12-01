# Checkpoint privado do feedback de combate 02

O [manifesto](manifest01.json) lista os arquivos a incluir, seus hashes SHA-256 e os pins fora do Git. O [pacote de recuperação](receipts01.zip) preserva relatórios e logs integrais dos dois ensaios privados e da base de espada, os nove recibos históricos exigidos pelas bancadas e 29 PNG originais selecionados. Os três relatórios gráficos mantêm o índice de todos os 968 originais com seus hashes. As demais imagens permanecem nos diretórios de execução locais. A comparação óptica integral usa esses diretórios ou uma nova captura completa.

## Retomar a partir de um checkout

1. Use o SHA de Main do manifesto após a restauração da transação ativa. O checkpoint foi montado a partir do arquivo canônico do commit e preservou a transação da vara em andamento.
2. Na raiz do projeto, execute `python docs/evidence/e1_combat_feedback_layout_20261111/prepare_checkpoint01.py verify` para conferir os arquivos. O comando `restore` recupera os recibos ignorados em `test-results` depois de validar o pacote. Arquivos existentes com conteúdo diferente interrompem a recuperação antes da escrita.
3. O [handoff 01](../handoff01.json) preserva a tentativa que eliminou a sobreposição, mas produziu o salto lateral. O [handoff 02](../handoff02.json) é o roteiro de repetição do sucessor. A [revisão visual](../visual_review02.md) registra os dois resultados. A barra ainda se desloca 13,88 px no eixo vertical entre K3 e K4 no leste.

## Próximos percursos privados

| Percurso | Preparação e entrada | Resultado a verificar |
| --- | --- | --- |
| Dois inimigos atingidos e um fora da lâmina | Posicionar slime e morcego em lados distintos do segmento real, com um terceiro alvo fora. Aproximar pelo controle, golpear e manter o cenário até o fim das partículas. | Um acerto por identidade admitida, nenhum no terceiro, números junto de seus alvos e barras separadas. Repetir o ataque dentro dos 1,2 s para detectar troca de identidade ou colisão entre números de duas batidas. |
| Golpe letal ao lado de inimigo vivo | Usar HP baixo em um alvo, posicionar outro ao lado e entrar com a arma pelo mesmo percurso. | Confirmar recompensa e remoção únicas. A barra do morto some, sua cifra segue visível no último ponto já registrado e a do sobrevivente continua com o seu alvo. |
| Canto inferior e borda superior | Fixar a câmera nos limites reais do mapa, aproximar-se de um alvo cortado parcialmente embaixo e de outro cortado no alto, com insets assimétricos. Repetir com o alvo totalmente fora. | A barra e a cifra visíveis ocupam área segura, com proximidade registrada. A barra de inimigo fora da área não se prende à borda. Registrar quando o espaço inteiro está obstruído e quando a busca de posição volta à faixa centrada. |
| Toque simultâneo com HUD | Habilitar o modo de toque por configuração, aplicar insets assimétricos e usar joystick e botão Usar com dois eventos de toque. Aproximar um inimigo do botão e repetir perto do joystick. | Confirmar um único gesto e acerto, zero interseção com os retângulos de controle visíveis, soltura de ambos os toques e ausência de input residual na pausa. Registrar área segura real do viewport e distinguir simulação de dispositivo físico. |
| Pausa e mudança de área durante número ativo | Pausar por um comando real após o contato, retomar e sair por um limite de mapa. | O tempo da partícula congela na pausa, retoma uma vez e termina na região de origem. O próximo mapa recebe layout limpo. |

Para o percurso leste, medir o deslocamento dos quadros K3 e K4 em relação ao pé do inimigo e guardar a imagem junto do mesmo relatório. Isso mantém visível a transição vertical remanescente ao comparar versões futuras.
