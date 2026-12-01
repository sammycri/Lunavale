# BL-034 | Abismo das Memórias na prévia da expansão

O caderno junto à entrada de Pedra Clara fica disponível após o epílogo. Cada expedição tem 24 pisos. Falhas de Cobre, Cisternas Silenciosas e Câmara das Raízes variam a forma das salas, o material do chão, os inimigos mais comuns, os minérios e o conteúdo dos baús. O combate usa os golpes telegrafados da Aurora, com seis guardiões ao longo da descida. Cada piso tem escadaria norte e confirmação para voltar. O último piso tem uma inscrição junto ao local onde terminaria a descida.

## Continuidade e recompensas

Dormir e carregar preservam a expedição, o último piso alcançado, os minérios danificados, os adversários derrotados, os baús abertos e o saque que ficou no chão. O caderno permite confirmar uma nova expedição, com outra semente e retorno ao primeiro piso. Os saques da expedição encerrada passam para Recompensas guardadas. Os registros da Aurora continuam vinculados à sua própria exploração.

O gerador V3 entra pela prévia `./tools/play.ps1 -E3Preview` e a cena normal mantém o gerador legado. Uma expedição legada que já estiver aberta pode ser retomada. A troca explícita libera a V3.

## Verificação

- **Geração.** Foram testadas 2.048 sementes distintas em todos os 24 pisos, totalizando 49.152 plantas. Cada bioma teve 16.384 casos. As rotas medidas ficaram entre 14 e 71 células. A amostra conferiu acesso às escadas e pontos de interação, distribuição por bioma, ausência de sobreposições e tetos de dificuldade. [Auditoria do gerador](gerador_49152.txt)
- **Controles e combate.** A rota começou com o epílogo preparado para isolar a expedição. O teste verificou o aviso antes do epílogo, a entrada a pé, o mapa, a mineração com picareta, o saque do baú, os golpes do guardião e a retomada após dormir. O teste cancelou um reinício e depois confirmou um novo percurso. A descida longa saiu do piso 1, enfrentou os seis guardiões e voltou a Pedra Clara pelo piso 24. A descida longa começou com equipamento e provisões de pós-jogo. [Rota curta](rota_e_controles.txt) · [Descida completa](descida_24.txt) · [Saída do último piso](retorno_piso_24.txt)
- **Save5.** Passaram 48 verificações do Abismo, incluindo baú e minério parcialmente danificado, coleta, escrita interrompida, reinício no mesmo dia e recusa de prêmio adulterado. Os retestes também cobriram os formatos V1 e V2, a migração V4, a incursão E2, o epílogo e a entrada física após Célia. [Estado versionado](estado_versionado.txt) · [Regressões](regressoes.txt)
- **Apresentação.** O Godot Compatibility renderizou a cena da prévia com atores, minérios e HUD. As capturas usaram seleção diagnóstica dos pisos. Os nomes dos três biomas couberam no HUD a 18 px. [Cisternas](01_cisternas.png) · [Raízes](02_raizes.png) · [Falhas](03_falhas.png) · [Inscrição do último piso](24_marco.png) · [Validação gráfica](renderizacao.txt)
- **Desempenho.** Na amostra desktop sem janela, o preparo do piso 24 caiu de 177,9 ms para 97,0 ms após remover uma validação duplicada na abertura do piso. A gravação e a leitura ainda ficaram em cerca de 240 a 260 ms no mesmo caso. [Medições](perfil_desktop.txt)

O BL-034 permanece em execução para a avaliação humana de variedade e escolhas em expedições de sementes diferentes.
