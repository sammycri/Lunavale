# N03 — quatro materiais, aproximação por input

21/10/2026. **Favorável no recorte headless N03: 794 verificações, zero achados, 36 fixtures/144 gestos.** Nova execução real, não reaproveitamento de resultado N02. As 36 aproximações naturais e as 72 tentativas no meio/limite interior acertaram; as 36 tentativas fora não produziram efeito/custo. Não houve GPU desta frente.

O perfil opt-in é `pickaxe_north/rig_candidate03/candidate_profile.gd`, que lê seu próprio `trajectory.json`: prefixo0,42 s, ativo0,20..0,50, mesmos tips N02, novos ângulos −15/20/20/5/5/−5°. Os quatro perfis reais são pedra01/family02, cobre03b, ferro03b e cristal03b04b, instalados atomicamente antes de Main/World com a fixture explícita. Os quatro documentos/fontes são os mesmos da execução anterior e permaneceram intactos.

## Caminhada e efeito observados

Um spawn remoto declarado por material/taxa/lane em `(800+lane,800,25)`, minério em `(800,700)`. Nas lanes X800/797,5/802,5, Up caminha até a base impedir mais deslocamento por16updates. Down recua; um passo Up real fornece a direção antes dos demais golpes. São3.294updates de deslocamento,864eventos e17.076updates totais em30/60/144. O readback verifica continuidade da rota, X da lane, dt nominal e ausência de atribuição de ator/facing/energia durante o percurso.

HP4 é calibração de contato:4→3→2→1→1, sem depleção. Cada acerto registra um callback único, intenção consumida antes do efeito,1HP e4energia. O erro não tem efeito/custo; os gestos encerram e o ator fica parado ao golpear. A energia retorna ao cap por88,311s de updates normais distribuídos, sem restaurá-la ou alterar a recuperação. Não há prova de loot ou progressão econômica.

Os primeiros toques naturais estão em **0,1664920718..0,1872071511 s**, fases **0,3964096949..0,4457313120**, com raio projetado **11,07522565..13,87011729 px**. O caso mais próximo de r8 continua pedra/144Hz/lane+2,5, origem real `(802,5;704,5842)`: fase0,4457313120, raio11,07522565,3,075px acima de r8. Nenhuma aproximação natural desta matriz exigiu alterar base, alcance, cabeça, caminho ou reposicionar o ator. Isso não elimina a exigência de completar o gesto vazio até r8.

A faixa analítica em passos0,25px apenas nomeia objetivos de caminhada. As origens não são atribuídas ao ator. O recuo nominal mais o passo Up deixam o “limite” realmente alcançado0,694..3,900px para dentro da borda distante amostrada, conforme material/taxa/lane; não é prova da última origem contínua válida. `cases.csv` conserva objetivo, origem e margem de cada tentativa. O prefixo sintético `family_e_` dos IDs foi preservado do harness; heading Up/vista6 e o perfil N03 determinam a direção, não esse nome de fixture.

## O que os novos ângulos mudam nesta prova

`MiningStroke.sample` usa a rotação para reconstruir grips e transformação visual em torno da ponta. O SAT atual consulta o retângulo translacional alinhado aos eixos2×3, pelos `head_from/head_to`; esse volume **não gira com o ângulo da PNG**. Como N03 conserva tips e timings N02, os contatos numéricos coincidem. `comparison_to_n02.json` confere as144tentativas separadamente capturadas, as posições, custos/HP e, nos108acertos, tempo e centro de contato. Essa equivalência é esperada pelo contrato atual; não é prova de que a nova pose corporal, cauda, lâmina inteira ou oclusão funcionem.

## Fontes e limites

`attempt01/result.json`, `engine.log` e29snapshots preservam esta execução. `audit.json` confere as29fontes antes/depois/snapshot/disco ao fechar a leitura: perfil N03 e JSON dinâmico, ferramenta N original, quatro perfis/fontes, runtime, input e `project.godot` local intacto. Logs Godot sem erro/aviso. `harness_derivation.json` identifica as cópias; apenas BASE, caminho rig_guide02→rig_candidate03 e comentário da auditoria foram trocados. Casos, asserts, tolerâncias e código de input permaneceram iguais. Harness/dossiê N02 não foram editados. O índice é de conclusão, não um baseline global anterior inexistente.

Ambiente seco, um minério por vez, sem obstáculos externos. Não certifica LOS multiobjeto, dungeons, corpo/mãos, percepção humana, temporal/renderização, importação da arte nova, outras direções ou gerador. Não aprova a estática N03 ou uma família de ações por contagem. Save isolado, cena/áudio liberados, sem acesso ao progresso pessoal ou exportação. O perfil normal de mineração continua inalterado; N03 permanece hipótese opt-in.
