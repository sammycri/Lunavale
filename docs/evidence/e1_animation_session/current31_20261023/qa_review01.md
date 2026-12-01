# Sessão atual31 — QA independente dos smokes

23/10/2026. **Sessão31 aceita para a revisão isolada**, sob fonte `17b95810c49b668aeff004db229e1a687250668af11085fe78b16c96915d3f77`. Este aceite cobre arranque, carregamento dos dados pinados, restauração normal/candidato e liberação; não publica os candidatos no jogo normal.

A auditoria independente fechou **226 verificações, sem falhas**. Li os JSONs `animation_review_current31_headless02` e `animation_review_current31_windows01`, os três consoles parse02/headless02/Windows01 e a fonte congelada. Os dois resultados têm startup/passed verdadeiros,31 estados distintos exatamente iguais às definições e cobertura `31/64`; os consoles não contêm ERROR/WARNING. A coordenação informou exit0 para os três processos.

São **48 fontes por backend**, idênticas entre headless e Windows e aos bytes atuais:8 candidatas de dash,3 fixtures de enxada,31 candidatas de parada,5 PNGs da nova W3 e1 gate focal W3. O gate `75cc0c58…`, a candidata `243e5a5e…`, os cinco PNGs e os quatro catálogos normais permanecem pinados. As30 definições/candidatas/clips anteriores conservam os valores do baseline; a única nova entrada é W3. O smoke revalida esses hashes após alternar os catálogos.

Nova história e Abrir a porta usam os quatro eventos de input registrados, sem falhas. A alternância normal/candidato usa `_install` diretamente, verificando a ausência/presença dos31 estados e a restauração semântica; **não houve tecla F8 pressionada pelo smoke**. O guard de F8 em repouso foi apenas revisto na fonte. Também não há reprodução das31 sequências de parada ou nova aprovação artística nesta coleta de arranque.

Os slots são distintos: headless `verify_40748_299207` e Windows `verify_40376_792874`, ambos dentro de `user://playtests/e1_animation_review_20261020/`. Os recibos declaram `personal_save_accessed=false`; isso combina caminho isolado e código, não rastreamento de chamadas ao filesystem. Ambos registram `released=true`, listas retained/retained_before_free vazias e2 recursos acompanhados. A espera **após** liberar foi357ms/350ms; esses valores não medem a duração total do teardown.

A tentativa headless01 com recusa `Entrada de corrida fora do gate: run_stop_w3` e o gate de fonte01 continuam preservados como históricos retidos. O reparo02 aceita o valor numérico integral3 sem depender da identidade de tipo de elementos em arrays. Somente os smokes novos sustentam este aceite da sessão. O aceite focal artístico/controlador de Run3 é anterior e separado.

Limites: não há timeline de foco ou PNGs artísticos neste smoke; não foi playtest humano, tecla F8 real ou descoberta de dungeon. Run0, outras entradas W e a família completa não são liberados por essa integração. O catálogo normal e a publicação permanecem intactos. A coordenação pode registrar a sessão revisável com31/64, sem alegar conclusão deE1.
