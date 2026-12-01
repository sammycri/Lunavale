# Minérios reais do kit — integração independente

QA, 20/10/2026. Revisão favorável da prancha `assets/art/kit_v1/evidence/mineral_variants_1x.png` e dos PNGs nativos cobre/ferro/cristal. A massa, perspectiva e paleta permanecem coerentes com a pedra e o herói; veios laranja, manchas claras de ferro e veio vertical do cristal são legíveis no contexto mostrado. A sombra da prancha é explicitamente sintética e não aprova iluminação global, composição dos mapas ou a imagem da picareta legada.

`test_native_material_flow.gd` reutiliza o percurso físico validado e lê os quatro documentos reais através de `ProductionKitCatalog.mineral_result`, sem clones de metadados. Confere ID, SHA do PNG, canvas 40×40, alpha byte a byte, pivô/base/face, revisão efetiva e fonte usada pelo perfil físico/desenho. Mineração por entrada normal precisa preservar ID/kind/posição e conceder somente a recompensa daquele material, com XP uma vez.

## Candidatos reais

`material_flow_final.*`: **814 verificações**, 6.632 eventos, 10.222 atualizações, **16 minérios** minerados — quatro materiais na arena e 12 depósitos originais em 12 pisos gerados. Zero falhas/avisos; hashes de runtime/catálogo/metadados/imagens/harness iguais antes/depois. Há ainda 24 contatos de arena, oito direções em 30/60/144 atualizações. As posições iniciais são fixtures; todo deslocamento posterior usa eventos normais e o preview da origem real antecede Espaço. Inimigos e portais ficam fora do ensaio; energia é restaurada antes dos golpes. Não é campanha conquistada, sobrevivência, aprovação humana, teste de desempenho ou homologação móvel.

O escopo principal do relatório e os registros de fonte/recompensa identificam os quatro arquivos reais. As 12 observações de piso ainda continham uma frase antiga herdada do harness-base sobre clones; esse é um **defeito de texto do relatório**, preservado sem reescrever resultados. O hook foi corrigido na fonte para a próxima rodada. Os metadados/revisões registrados em `actual_material_source` e `actual_material_reward` e os hashes demonstram quais documentos foram usados.

A tentativa anterior (`e1_native_resources/materials_attempt01_*`) não conta como PASS: o teste exigia por engano um prefixo de revisão que a pedra histórica não possui e consultava navegação de mina vazia numa arena da fazenda. Corrigidos apenas esses critérios/escopo do teste.

O resultado acima foi obtido com os documentos candidatos. Arte preservou uma cópia exata em `assets/art/kit_v1/evidence/material_candidates_before_approval/` antes de atualizar o estado de revisão e hashes. Os PNGs e a geometria não mudaram.

## Publicação aprovada

Após Main receber inicialização estrita pelo agregador de produção, duas provas complementares passaram:

- `startup_normal.*`: **28 verificações**, quatro eventos, zero falhas/avisos e fontes estáveis. O processo foi explicitamente iniciado com perfil legado e o teste **não chamou `configure_profiles`**. `mineral_profile_fixture` ficou falso. Main instalou os quatro perfis reais aprovados antes do World; título/prólogo abriram por entrada normal, a chegada na fazenda permaneceu livre e as quatro texturas estavam pré-carregadas. Hashes incluem Main, ArtLibrary, Geometry, catálogo, metadados e PNGs.
- `material_flow_published.*`: novamente **814 verificações**, 6.632 eventos, 16 minérios, 12 pisos e zero falhas/avisos, com fontes estáveis. Esta é a fixture explícita de contato: instala os mesmos quatro documentos reais antes do World e usa `mineral_profile_fixture=true`; não é apresentada como prova de inicialização normal. O texto de cada piso foi corrigido e identifica materiais reais, sem clones.

Os hashes da rodada mineral cobrem seus módulos de contato/estado, fontes e harness. Ela não valida modificações de `semantic_renderer` ou um novo gesto corporal de picareta. A imagem do material e a revisão parcial de locomoção têm pareceres separados; não se declara E1 concluída.

Regressores contra o novo startup: WorkContact **620**, ToolsInput **202** e Motion **933** verificações sem falhas/avisos. VisualSpace acusou uma única expectativa antiga de sort `(801,497)`; o teste foi atualizado para usar o sort autoral nativo na densidade global, mantendo as travessias/contatos e exigindo perfil nativo aprovado. O reteste passou **2.889 verificações**, zero falhas/avisos. A suíte completa é coordenada pelo agente principal e não é afirmada verde por este pacote.
