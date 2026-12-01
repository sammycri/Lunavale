# Execução de E1 — checkpoint de 29/10/2026

Meta ativa: concluir pelo menos E1, com a área de trabalho liberada por Sammy durante sua ausência. Este registro reúne evidências; prioridades e critérios permanecem no [backlog único](../../21_backlog_producao.md). E1 continua aberta e E2 não foi iniciada.

- Mineração: GPU do cobre2×2 revelou vãos e efeitos deslocados; piloto retido. BL-007.08 bloqueia a expansão mineral de BL-012.03. O [experimento frontal](../e1_copper2x2_20261029/front_feedback_experiment01/root_review01/optical01.md) resolveu somente o ponto de feedback nas duas posições E inferior, em subclass opt-in. Poses S ainda em autoria; ensaios AI inadequados foram preservados e retidos.
- Locomoção: dez entradas NE/NW receberam revisão independente após controle real em30/60/144Hz. A sessão autoral chegou a42/64, preservando as32 definições anteriores. [Smokes42](../e1_nw_remaining6_20261029/authoring_session42_integration01/root_smoke01.json) passaram em headless/Windows, com progresso separado, restauração e teardown corretos. Não há publicação de paradas parciais no catálogo normal.
- W7/W1 receberam [aceite temporal próprio](../e1_w_remaining6_20261029/independent_visual_QA01/review01.json); os outros quatro prefixos W e SE3 estão em pilotos/revisão. Enxada W continua uma frente própria, partindo da preparação04 e do relógio420/210, sem usar o ritmo da mineração.

## Evidência recuperável

O [manifesto das partes](archives01/native_runs01.parts.json) e o [recibo por membro](archives01/native_runs01.tar.xz.receipt.json) preservam4.401 arquivos de execuções concluídas:272.029.608 bytes originais, incluindo a tentativa NW5 sem foco e os três preloads frontais com erro. Todos os membros foram recuperados do arquivo e comparados byte a byte; os originais continuam locais. Nenhuma edição de pixels ou aprovação é inferida desse arquivamento.

Arquivo original:126.659.680 bytes, SHA256 `710d40ef0f8e27affd7793bdc8bf0293c7c7138a2fa5c8902188152398eaa385`. As duas partes versionáveis ficam abaixo de100MiB cada. Para reconstruir o mesmo arquivo local, executar `python docs/evidence/e1_progress_20261029/restore_archive01.py`; o comando confere as partes, não sobrescreve um alvo existente diferente e não extrai arquivos sobre resultados históricos. Os caminhos internos do TAR são relativos a `test-results/`.

Esta coleta é fechada nos caminhos enumerados em `archive_sources01.py`. Novas execuções dos outros prefixos W, SE3, da pose corporal S e da enxada W exigem seus próprios registros; não foram incluídas retroativamente neste arquivo.
