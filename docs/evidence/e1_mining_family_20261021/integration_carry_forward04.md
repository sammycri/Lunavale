# BL-011.05 — parecer de integração para carry-forward04

21/10/2026. Revisão somente por leitura das adições da coordenação. Não executei Godot ou o verificador contra um plano final, não modifiquei scripts/fontes/perfis e não habilitei o pointer. As novas poses SE/SW ainda estão em autoria; esta nota não aprova o retake nem afirma que as48 recapturas04 existem.

Arquivos examinados neste parecer:

- `tests/test_mining_family_publication.gd`: SHA256 `854405d68c253af7df3d43e33b9d2e750fc5fd2fd012762239dfefd13115e887`.
- `verify_complete_family.py`: freeze corrigido SHA256 `76f67400a521b362e59a8f613626b47daa32a45f829b9a442d98b94487293612`; primeira versão examinada `425573fb2db8b66b794e18a26bbd368b3b4d2d2abf3a2d354cda986a68b97827`.
- `carry_forward03_basis.json`: SHA256 `9c43b2a01d1245abecff96538f49c2f384fc076402d41820e7a84bf14c7df0de`.

## Preflight de publicação: favorável com escopo definido

O argumento opcional `--candidate-profile` constrói um pointer futuro **em memória**, com schema1/enabledtrue, identidade desta família, caminho explícito e SHA dos bytes atuais do arquivo. `Catalog.read_pointer` aplica as mesmas recusas de caminho/SHA/identidade e chama `configure_family(...,true)`: pending não passa, nenhuma direção/tier parcial é instalada e a matriz inteira precisa ter status aprovados e fontes/índices válidos. `_validate_enabled` repete o gate estrutural aprovado e confere32 capturas,8direções×4tiers, com tier preservado.

Não há escrita do pointer, promoção de status, alteração de Main ou exportação nessa passagem. O teste ainda valida separadamente o pointer real e suas recusas; o log distingue a produção realmente habilitada do candidato temporário. Portanto é adequado como preflight de um **arquivo final já aprovado** antes de substituir a referência normal.

O escopo não inclui nova execução do Main, contato, animabilidade ou composição em todas as posições: as32 capturas verificam seleção/retensão, enquanto a configuração prepara as poses na origem de preflight. Arte, grade nativa de precisão, fluxo funcional04 e recapturas48 continuam gates separados. O SHA é obtido do arquivo escolhido, não de uma revisão04 esperada externamente; deve-se preservar o caminho/SHA exato do aprovado04 no registro e garantir sua correspondência ao pending04 revisado. Um arquivo antigo aprovado da mesma família poderia passar esse teste se fosse escolhido por engano. Nada no preflight identifica sozinho o número artístico da revisão ou aprova fontes.

## A partição acordada é coerente

O carry-forward03 declara seis direções: E,S,O,NO,N,NE (`right,down,left,up_left,up,up_right`). As duas revistas são SE/SO (`down_right,down_left`). A mudança proposta — corpo3 antigo passando a impacto2 e novo seguimento3 — muda a autoria dessas duas vistas, mesmo que relógio e ferramentas continuem iguais; todos os seus tiers/taxas/condições precisam de captura04.

| Evidência selecionada | Casos por taxa | Casos totais | PNGs30/60/144 | PNGs totais |
| --- | ---: | ---: | --- | ---: |
| Seis vistas03 reaproveitadas | 56 | 168 | 2520 / 4928 / 11816 | 19264 |
| SE/SW04 novas | 16 | 48 | 720 / 1408 / 3376 | 5504 |
| Matriz final | 72 | 216 | 3240 / 6336 / 15192 | 24768 |

Contagem: E/O têm12 casos por direção/taxa, incluindo `ore_minus4`; as outras seis vistas têm8, vazio/minério. Os72 planos contrafactuaisN/A continuam fora da matriz, sem inventar aproximações impossíveis. Dois ciclos por caso dão432 tokens,240 acertos no minério e192 ciclos vazios sem acerto. As contagens de45/88/211 PNGs por caso pressupõem o harness/tempos de captura congelados; devem ser conferidas por caso, e não apenas pela soma global.

O basis preserva o SHA do pending03 `79b98bfcae707c4211e68afaaeea52abbe9c9dd5e62e1b7aec8bf965af0724e9`, todos os scripts de runtime ali listados, projeto, driver/harness, dependências de câmera/render/input, manifests e cinco clips externos imutáveis. A vistaE está coberta pelo perfilE congelado e pela comparação do clip embutido no pending03; não há um sexto `body/right/clip.json` listado. SE/SW externos são deliberadamente excluídos do basis porque serão revisados.

Para preservar os relatórios03, os PNGs antigos precisam continuar byte-idênticos **nos caminhos capturados**, inclusive os SE/SW não selecionados: o verificador percorre todos os `sources_before` de cada relatório03. Arquivar uma cópia antiga e sobrescrever o caminho original não satisfaria esse contrato. Novas fontes devem usar caminhos próprios. Fontes globais,32 hashes PNG e32 hashes canônicos, regras de equipamento,5poses, relógios475/140|190 e escala/tolerância não devem ser implicitamente alterados para acomodar o retake.

## Verificador corrigido: favorável para agregar a matriz, separado do aceite artístico

O código protege pontos relevantes: confere hashes do basis e das dependências de captura, exige relatório real sem falhas/fontes estáveis, compara literalmente o clip/direção e cada view usada por suas cinco poses, confere PNGs/fontes e hashes canônicos correspondentes, recusa identidades de caso duplicadas, exige dois ciclos/tokens, hit count correto e a matriz cartesiana216/24768. Registra os caminhos originais nos casos reaproveitados e declara explicitamente que não são recapturas. Isso evita reutilizar uma vista cuja composição efetivamente mudou.

A primeira leitura encontrou três lacunas concretas; a coordenação as corrigiu antes deste freeze. Conferi a nova implementação por leitura:

1. **Partição e origem agora são obrigatórias.** Caminhos são normalizados por `path(...).resolve()`. O conjunto do basis precisa ser exatamente as seis vistas esperadas; cada review seleciona exatamente essas seis quando a origem é o pending03 pinado, ou exatamente SE/SW quando a origem é o candidato04. Outra origem é recusada. A conclusão exige168 casos carregados e48 novos, além da matriz global completa.
2. **Manifestos, Main e auditorias agora são vinculados.** Cada conjunto exige `pixel_audit` e `boundary_audit` com o SHA do mesmo manifesto, zero falhas e contagens correspondentes; digests pré-encoder conferidos precisam cobrir todos os frames. O SHA do relatório original é conferido. Metadata de cada caso é igual à original de Main e todos os campos originais de cada row são confrontados; o verificador reconfere os bytes/SHA dos PNGs e pranchas depois da auditoria. Registra os hashes dos dois audits no resultado. A seleção não pode se limitar a metadados inventados ou a uma contagem que não corresponda às rows de Main.
3. **As recusas não dependem mais de assert.** `require` lança `ValueError` e também protege paths/cobertura/arquivos de saída. `python -O` deixa de remover as validações. Não executei modo otimizado: essa conclusão é leitura da implementação sem assert.

QA também reforçou seu leitor independente: `qa_audit_manifest.py`, SHA256 `f6cd50ed0dab48a4ce71dac94ec4a9aa5791e662770eeddb1e4a322807cef487`, confere todos os campos nativos contra a timeline, detecta duplicação de rows e recalcula cada crop diretamente do PNG, além de PNG→digest pré-encoder e pixels das pranchas. `qa_boundary_audit.py`, SHA256 `56a6a22043691e2f047430f6aba68cf1c87d00fa2202fee0f728fec3cc1b13ee`, usa apenas inteiros/índices/taxa e constantes de475/140|190: exige todos os ticks de ação por ciclo, chaves, pending, HP/energia/tier e estado idle. O plano final deve escolher auditorias emitidas com esses contratos reforçados, não presumir que uma auditoria histórica anterior já executou verificações adicionadas depois.

Ainda são gates externos explícitos: configuração completa04, fontes importadas, grade de precisão, fluxo funcional/static04 e aceite artístico independente. O agregador não possui entradas obrigatórias para todos esses resultados e não declara aprovadas as imagens; o dossiê de promoção deve ligá-los ao SHA exato do pending04. A contagem45/88/211 e a regularidade dos quadros devem aparecer nas auditorias dos casos, junto à matriz e às rows reais; a soma24768 sozinha não é a prova. Esses limites não são regressões da estratégia de reuso, mas a separação necessária entre cobertura/integridade e aprovação do conteúdo.

As igualdades atuais abrangem views **usadas** pelo clip. Views extras não usadas também precisam passar a configuração/QA integral04, embora não alterem os pixels de um caso carregado. O verificador também não é um leitor completo do schema de publicação: o gate `Family.configure_family`/preflight deve continuar validando cardinalidade, statuses, fontes, regiões e metadata global.

## Ordem correta da prova e da promoção

Primeiro preservar03/basis; montar o pending04 real; validar runtime/estrutura, fontes e precisão04; capturar e auditar SE/SW48; concluir revisão artística das duas vistas; selecionar e vincular os168 casos antigos literalmente equivalentes; exigir matriz216, proveniência e todos os gates. O resultado composto deve informar19264 PNGs antigos e5504 novos, com seus caminhos/hashes originais; não copiar ou renomear os primeiros como se fossem capturados04.

As comparações literais de clips/views incluem `review_status`. Portanto o agregador deve apontar ao **pending04 revisado**, quando capturas03/04 também são pending. A promoção posterior para aprovado deve preservar esse arquivo e provar uma cópia com somente os73 status necessários alterados (família+8clips+64views), mantendo arte/transformações/relógios/índices. O perfil aprovado tem outro SHA. O preflight verifica esse SHA final em memória; a referência normal só é substituída integralmente depois de concluídos os aceites.

O agregador atual também confere os bytes presentes do pointer antigo via `sources_before` dos relatórios de captura. A verificação deve ser congelada **antes** da ativação; rodá-la depois do pointer habilitado falhará nessa dependência, sem que isso altere os PNGs históricos. Não deve existir uma exceção silenciosa para contornar a diferença: a promoção do pointer precisa ter registro próprio e manter o vínculo ao perfil revisado.

## Resultados disponíveis e estado final deste parecer

A coordenação concluiu a regressão pré-publicação/import com66 suítes e zero issues, pointer desabilitado; o registro `full_prepublication01_gate.json` tem SHA256 `2103cf79210fb4de15e0991f936d3478ef54743b0befed29863c0829648c44de` e vincula os66 logs. Isso valida a compatibilidade dos contratos de runtime/testes até esse freeze, sem aprovar o retake04 ou afirmar que a publicação está ativa. A coordenação também informou a recusa esperada de pending03 no preflight (exit1,24checks/1falha esperada) e check-only do playtest com exit0; não executei essas chamadas.

No estado examinado não há aprovado04/publicação. Este parecer é favorável ao preflight isolado, à estratégia168+48 e ao verificador corrigido, mantendo os gates externos e a escolha das auditorias reforçadas explicitados acima. As artes,48 recapturas e aceites finais permanecem pendentes. Nenhum aceite visual, plataforma/PCK, campanha ou conclusão deE1 foi emitido por esta leitura.
