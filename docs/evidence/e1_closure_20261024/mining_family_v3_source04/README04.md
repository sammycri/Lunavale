# Fonte04 — negativos FULL32 sem rejeição incidental

O teste03 (`8e242c9c…`) continua intacto e foi preservado byte a byte neste dossier. Root executou o perfil17:4386/0, report50d783…. Reader169909bb… não foi modificado.

Novo `tests/test_mining_family_v3_full_negatives.gd` exige primeiro um perfil32real pinado e aceito. Só depois cria JSONs TEST_ONLY em test-results: authority e reviewgate compatíveis para cada mutação, de forma que o erro pretendido alcance sua guarda própria. Trinta e quatro casos exigem reason_code exato, incluindo mapas/chaves/tiers faltantes, material/fixture/hash/source, rect/P/S/edge/segments/clock, aliases/pixels duplicados e os contratos/gates reais. Dois casos comprovam gates de revisão/publicação; os TEST_ONLY ficam sempre sem complete-family/publication_ready. Esses arquivos nunca são perfis ou aceites artísticos reais.

## Montagem próxima com24upgrades reais

1. Aguardar o bytesgate real das15fontes restantes. Unir seus15registros aos9reais638359 em `materials_all24.json`, sem starter na lista. Cada par direction×copper/iron/lunar deve existir exatamente uma vez; native_contract deve apontar ao contrato da própria direção/fixture atual. O builder gera85bindings no parcial17 e160no full32, sem copiar PNG/corpo.
2. Rodar o builder metadata existente com output novo: `--output=res://assets/art/action_v6/mining_lunavale_family02/full_candidate01 --materials=res://<materials_all24.json>`. A authority conterá32pares reais; o perfil ainda semgate será recusado pelo reader completo, corretamente.
3. QA de dados/fonte deve emitir o gate compacto real `mining_family_review_gate_v3`, family_id `Lunavale_family_review03`, authority_sha256 do candidato e available_pairs exatamente os32 da authority. `approved_for_full_family_review:true` libera testes/revisão; `approved_complete_family` e `publication_ready` continuam falsos antes da família/matriz.
4. Repetir montagem em output NOVO `full_review01`, mesmo arquivo24 e `--family-gate=res://<gate-real>`. Dados da authority não incluem esse gate nem o output: seus bytes/SHA devem ser exatamente iguais aos do candidato. Perfil novo incorpora o pin real do gate.
5. Root executa primeiro `tests/test_mining_family_v3.gd -- --profile=<perfil32real> --profile-sha=<SHA> --require-complete --evidence-root=res://test-results/mining_v3_full_CPU01` para a matriz positiva30/60/144 e oráculo independente.
6. Root executa depois `tests/test_mining_family_v3_full_negatives.gd -- --profile=<mesmo perfil32real> --profile-sha=<mesmo SHA> --evidence-root=res://test-results/mining_v3_full_negatives01`. Os reason_codes observados serão registrados por caso; resultado ainda não existe.
7. Board/runtimeflowMain que a root está implementando seguem seu próprio QA/captura, com o mesmo v3/WorkIntent/Renderer. O teste de negativos não cria outra bancada nem publica normal. Gate final completo e dispatch/pointer são passos posteriores, depois dos resultados reais.

Nenhum motor, janela, serviço, reader, ponteiro normal ou PNG foi executado/modificado pelo autor neste corte.
