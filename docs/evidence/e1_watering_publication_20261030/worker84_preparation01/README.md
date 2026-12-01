# Water32: worker/wrapper84 inativos para revisão

`run_water32_release_regressions_v9.py.txt` e `test-water32-v9.ps1.txt` são textos inativos. Nenhum tools/default/worker antigo foi alterado, nenhum Godot foi executado pelo autor. Copiar para tools/ só após revisão explícita da Root. O contexto de ROOT dos scripts finais é tools/; não executar os textos no diretório de preparação.

A pré-condição agora existe: gate normalWater c3c40343 aceitou integração normal288/48/99 e óptica incremental; regressão84/E1 continuam pendentes. O worker fixa esse gate, Main0355, quatro fontes/freezes e famílias instaladasSeed8/Water32. Não requer hash de um gate futuro inexistente.

## Plano84 e única compatibilidade nova

Reutiliza importv7 congelado literal, v6/base run_one/FixedReports/strictlogs/timeout. Primeiras80 descrições/ordem/mode/fixedfiles de v7 são literais. As80 não incluem os benches BodyActionPublication/SeedFamily8Normal. Append4:

1. Seedloader water01: apenasFREEZE mudou versus loader02,6768/45/seleção normal.
2. Seednormal water02: Source192/73 literal, excetoFREEZE e uma expectativa antiga de apresentação **não-Seed** water foreground→ground +mensagem.01 permanece intacto e não se afirma execução falha; ficou obsoleto pela política intencional aprovada de Main0355. Freeze02 mantém375pins anteriores exatos e adiciona3, total378.
3. Waterloader normal01:3888poses/100sample/64gears/93fontesfortes, seleção pública real/cache; ausência só em fixture privada.
4. Waternormal01:288casos/99guardas, Main normal/previewfalse/sem injeção/teardown/progresso privado/7confirmações/caches. Report `logic_result.json`; outros três usam `report01.json`.

Não alegar82arquivos/fixtures inteiramente literais. Seedcases não possuem campo passed: validator usa schema real tokens/planted/energy/coorte192. Watercases/guardas possuem passed e são exigidos. Todos reportes requerem checks positivos e failures[], snapshots não vazios iguais com Main atual; incompletos ou sem normal selection são falhas mesmo com processo0.

## Proteção e tempos

União27fixedreports mantém a transação conhecida por suíte, com backup/journal/restore inclusive timeout/falha. Nada novo escreve saída fixa. Fonte é união de paths v7 + quatro freezes + pointers/perfis45+93PNG + gate + workers/wrappers e glob dinâmica de TODOS*.gd, capturando criação/deleção. Root deve congelar todos escritoresGD antes de84. Para na primeira falha, preserva report/logs e exige restauração27/stabilityglobal no finally.

Timeout nativo por suíte é configurável, padrão600s, finito positivo, no run_one herdado. Wrapper registra UTF8 explícito e timeout600s para versão/preflight/import. Não mata o Python dono da transação com timer externo; ele próprio limita cada processoGodot e restaura o journal. Essa escolha está declarada (`OuterWorkerKillTimer=false`). O wrapper só pede importação headless padrão quando nãoPreflightOnly; nunca exporta/ativa/publica.

Wrapper fixa o SHA exato do worker, exige84/80/27 e schema09 no relatório. PreflightOnly não inicia Godot. Godot é apenas resolvido como no wrapperv8. A execução real pertence à Root após revisão, focalSeed02 e congelamento global; nenhuma bateria foi rodada aqui.

## Verificação de autoria realizada

Python syntax compile sem importar worker/main. PowerShell AST parse0erros, sem executar wrapper. Preflight1040/0 com4schemas e20recusas sintéticas em memória, explicitamente não são reportes nativos. O validator novo também aceitou os dois reportes reais já executados pela Root: Waterloader23809 e Waternormal490502. Não há resultado nativoSeed02 ou84 implícito.

As contagens/debugs das quatro freezes ativas são175/378/147/296; cabeçalhos históricos são preservados/documentados. v7/v8/defaulttest e produção permaneceram intactos. Depois deste handoff, nenhuma alteração de GD será feita sem coordenação.
