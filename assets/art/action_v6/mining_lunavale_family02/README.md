# Família v3 — integração versionada

O perfil contém os oito corpos/relógios literais do manifesto04 e equipamentos explicitamente presentes. `authority` pina um contrato compacto com os mesmos dados e índices PNG/RGBA; uma alteração em Dictionary não substitui esse contrato. Não há preenchimento de tiers ausentes.

`configure_collection` permite revisão parcial explícita. `configure_family` exige32pares reais e um gate próprio que vincule o SHA da authority e autorize a revisão completa. `publication_gate_v3` exige também o aceite completo/publicação pronta; nenhuma dessas funções troca o pointer normal.

Equipamentos dos upgrades preservam o dataset corporal e toda a geometria local da chave; só path/id variam. A autoria/material é registrada separadamente. Cada par usa um registro `allowed_sources` de um gate real `mining_material_bytes_QA01`, mais o contrato nativo pinado. PNGs de corpos/equipamentos e JSONs compactos são dependências; pranchas/NPZ/receitas/evidence PNGs não são carregados pelo runtime.

O reader herda armazenamento, relógio, resolve e compositor existentes; sobrescreve a captura para aceitar somente pares presentes. v1/v2, Main normal e catálogo continuam intactos. O adapter Main isolado será opt-in e preservará WorkIntent/clock/Renderer; dispatch normal só entra após a matriz e QA da família.

Negativas necessárias: parcial na entrada completa, pares/chaves/IDs em colisão, tier não presente, fixture/clock/phase alterados, crop/P/S/edge/segments divergentes, PNG ou pixels resolvidos errados e fonte sem textura disponível. Os testes novos são preparados para execução pela root; este documento não declara execução de Godot.
