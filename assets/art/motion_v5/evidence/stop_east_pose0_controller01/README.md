# E/0 — piloto separado do controlador

21/10/2026. **Parecer autoral e independente favorável ao controlador restrito, aguardando aceite da coordenação.** A soltura real E/run.source0 seleciona a sequência revisada, assenta sem nova passada e termina no idle. Não há publicação da família parcial, cobertura de outra origem ou encerramento da BL-011.03.

O controlador recebeu parecer independente em `stop_east/pose0/controller_01/independent_review.md`, com auditoria própria. A sequência estacionária recebeu parecer independente em `stop_east/pose0/sequence_01/independent_temporal_review.md`. Este piloto acrescenta entrada, deslocamento real anterior e ciclo de vida; não usa a bancada como substituto desses testes. Não houve geração, edição de pixels, alteração de Main, catálogos, testes normais ou `project.godot`.

## Execução e fontes

Harness próprio: `assets/art/motion_v5/stop_east/pose0/controller_01/controller.gd`, derivado do piloto E/2 com receita em `derivation.json`. Instala `run_stop0/right` somente em memória e ativa `motion_transition_preview`. Exige origem0 exata depois de ter observado outra pose da corrida; portanto a soltura não ocorre apenas no começo da primeira passada. Todas as sete outras origens E e sete outras direções ficam sem esta candidata.

Pré-verificação headless:319 verificações sem falhas. A primeira captura gráfica válida passou **660 verificações**, sem erros/avisos Godot e com foco ativo nos341quadros.96eventos reais de teclado,878updates, taxas30/60/144. O jogador é colocado uma vez por taxa em `(550,25;350,25)` na bancada seca quadriculada32px; depois, Shift+direita produz todo deslocamento até as solturas. Título, prólogo, pausa e retomada usam os eventos normais da interface, em save isolado removido no término. Não houve acesso ao progresso pessoal.

As31fontes medidas têm hashes iguais antes/depois, no disco atual durante a auditoria e nos snapshots integrais. Não se afirma que esse conjunto cobre todo arquivo carregado do repositório. Main capturado: `b273b40bdb85d0b9983783f343f3b6d8698df7b4b7cb4feb8f392e2a345aff33`. Overlay de dash e alteração local do usuário em `project.godot` permanecem intactos. O `.gdignore` impede importação das cópias de scripts no snapshot.

## Leitura e comportamento

O filme `review.mp4` tem341quadros/30fps/960×540, sendo117/113/111quadros nas três taxas. As transições e os movimentos de câmera permanecem no filme; limites entre taxas e o tempo de parede usado pelos botões são cortes declarados. Os42PNGs de `seams/` registram observações pontuais sem adicionar updates à simulação. SHA256 do filme: `d3f48464b922d932917d2baf3e6af5fc8896424eeeeaaa3504f5251fe1c1180d`.

Conferi as sequências e os pares renderizados em1×. A perna recolhe, apoia na composição02 e mantém a sola enquanto os braços baixam. A passagem post→E2/7 apruma o corpo sem lançar outra passada; esta compatibilidade específica já recebeu revisão temporal. A câmera continua suavizando, mas o ator não desliza no mundo em nenhum update do assentamento. Não identifiquei mudança de identidade ou volume que bloqueie o piloto.

| Caso em30/60/144 | Evidência |
|---|---|
|Soltura após corrida fonte0|Entrada fase0, bitmap/recorte/pivô/registro originais e posição mundial exata|
|Assentamento finito|Duração0,18s e retorno ao idle original, sem deslocamento adicional|
|Pausa e retomada|Pose, relógio e posição congelados; retomada conclui|
|Novo movimento|Estado walk e transição limpa no primeiro update|
|Dash|Estado dash e transição limpa no primeiro update|
|Mudança de mapa pela API|Estado antigo apagado imediatamente|
|Origem/direção sem cobertura|Sem empréstimo da candidata E/0|

Os15pares saída→entrada têm zero pixels diferentes nos recortes nativos derivados da posição e origem de câmera registradas. A auditoria exige pelo menos300pixels da paleta do corpo por recorte, evitando comparar uma região vazia. Os screenshots completos permanecem preservados; não são declarados idênticos, pois a câmera muda. `audit.json` lista coordenadas, ocupação e as duas projeções de cada par.

O filme30fps amostra as seis poses da candidata em30/144Hz; em60Hz amostra0..4 e depois o idle normal, pois a pose5 tem duração menor que um quadro do filme. Ela existe nos updates do controlador e usa exatamente o idle original; não atribuo sua presença ao filme dessa taxa. O update único de walk em144Hz também está no PNG pontual e no estado registrado, não na amostragem30fps. Cadência:1tick por PNG em30Hz,2em60Hz e4ou5em144Hz.

A transferência final chama `set_region` explicitamente para testar limpeza de estado; não demonstra navegação pela saída do mapa nem enquadramento após a transferência. Não testei uma nova colisão com obstáculo, outras poses, direções, dispositivos ou desempenho. Não há aceite de mineração/BL-007.04 neste material. `audit_evidence.py`, `audit.json`, `snapshot_report.json`, `result.json` e os arquivos brutos mantêm as provas verificáveis; nenhuma recaptura deve ser atribuída às mudanças posteriores do protótipo de mineração.
