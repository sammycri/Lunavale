# Rechecagem da captura 02 em 144 Hz

21/10/2026. BL-011.05. Verificação independente por `/root/mining_motion_design`, somente por leitura dos arquivos. O [parecer artístico da captura 01](qa_capture01_144.md) continua aplicável às fontes finais de 144 Hz: **os 633 PNGs originais, seus índices, timestamps e poses são idênticos**.

| Caso | Pares de PNGs recalculados | Hashes iguais | Metadados iguais | Pranchas iguais |
| --- | --- | --- | --- | --- |
| `empty_144hz` | 211 | 211 | 211 | 4 |
| `ore_144hz` | 211 | 211 | 211 | 4 |
| `ore_144hz_offset_minus4` | 211 | 211 | 211 | 4 |
| Total | **633** | **633** | **633** | **12** |

Os SHA256 foram recalculados diretamente de cada PNG de viewport nas pastas originais `capture01` e `capture02`, e conferidos com os respectivos manifests. Não se usou apenas o [comparativo da coordenação](capture_review02/capture01_comparison.json). As 12 pranchas também foram comparadas byte a byte por seus hashes.

Cada caso contém exatamente os índices 0–210, sem lacuna ou duplicação; seus instantes correspondem a `índice/144`, com tolerância de 1 ps para a representação numérica. Foram comparados, sem diferença, `sequence_index`, `global_frame_index`, `rate`, `simulation_seconds`, `action_update_seconds`, `key_index`, `cycle`, `stage`, `state`, pés no mundo/tela, transformação da câmera e flag de partição do mundo. Portanto, a correção dos limites de tempo não alterou a seleção nem a apresentação de nenhum quadro de 144 Hz.

Digest SHA256 dos 633 registros compactos `{case,index,sha256,time,cycle,key}`, serializados em JSON com chaves ordenadas: `2585c714120e2a27eae3ec398244a98ed1a3bf025bfd6222395fa8eed75d76ab`.

Também foram recalculados os hashes atuais das sete fontes de arte/dados registradas: picareta curta, atlas de corpo, atlas de mãos, perfil do piloto, geometria/manifesto e PNG da pedra. Todas correspondem aos hashes antes/depois de ambas as capturas. O [timeline da captura 02](capture_review02/timeline.json) registra 4907 verificações, 1032 quadros, 18 contatos e zero falhas; este revisor não executou esse teste.

Mantém-se a conclusão visual anterior: nenhum bloqueador concreto observado nas poses, pegas visíveis, profundidade, apoio ou término sem wrap. Mantêm-se também suas ressalvas: E3 sustenta um hold longo e as mudanças E1→E2/E3→E4 são marcadas. **Não foi assistido playback ou vídeo**, nem se declara nova avaliação subjetiva de fluidez. A aplicabilidade do parecer anterior foi estabelecida pela identidade integral dos quadros e do tempo. Os 24 quadros alterados em 30/60 Hz pertencem à revisão independente de outra frente.

Nenhuma geração, edição de PNG, alteração ou execução do motor foi realizada nesta rechecagem.
