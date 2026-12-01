# Revisão independente do ajuste de seleção

Favorável a recapturar com a correção de `SemanticMotion.decode_sample`. O acréscimo de1e-14 apenas na comparação de índices resolve diferenças de poucos ulps entre elapsed/duration e1−remaining/duration. A fase retornada, os inícios autorados, contato, duração e geometria permanecem iguais. Em420ms, a margem corresponde a4,2femtossegundos, muito abaixo dos checkpoints1µs anteriores.

Li a mudança e o teste. Reproduzi independentemente187comparações da fórmula em Python:14limites×antes/exato/depois×duas formas de cálculo, mais relógios subtrativos30/60/144Hz com oráculo inteiro. Zero divergências após o ajuste; a fórmula anterior reproduz cinco falhas. O recibo nativo produzido pela coordenação registra347checks/zero falhas e hashes atuais de módulo/teste correspondentes.

Isto autoriza a próxima captura, sem fechar o bloqueio QA-HOE-CLOCK-01. A recaptura precisa passar o oráculo e preservar a composição; a mudança é genérica e também exige regressão. Nenhum Godot foi executado por este revisor. Hashes, fórmula e limites em `qa_decoder_roundoff01.json`.
