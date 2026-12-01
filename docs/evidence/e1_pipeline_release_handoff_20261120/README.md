# Montagem da candidata a partir do Git

O [manifesto da candidata](candidate_sources_manifest01.json) fixa a revisão inicial do jogo, 48 fontes de base e os SHA-256 antes e depois de 69 arquivos de entrega. O pacote inclui os leitores, os metadados, as imagens e os dados de importação da família. O atlas `impact_recovery.png` do punho nordeste integra o pacote porque o carregador assinado precisa dele e ele ainda estava apenas na cópia de trabalho original.

A [montagem privada](stage_from_handoff01.py) extrai o projeto da revisão fixada, confere os arquivos e aplica os bytes do pacote dentro de `test-results`. Em seguida, executa a importação padrão e abre o Main pelo seletor de mineração da própria cópia. Com esse percurso, uma nova montagem parte do Git e do pacote assinado.

```powershell
python docs/evidence/e1_pipeline_release_handoff_20261120/stage_from_handoff01.py --godot $godot
```

O teste escreve a verificação em `test-results/e1_pipeline_release_clean01/handoff_receipt01.json`. O pacote final foi remontado em outra cópia extraída do Git e passou pela importação completa e pelo carregador. [Recibo da cópia limpa](clean_import_receipt01.json) A opção `--reuse-import` repete o teste do seletor em um espelho importado. A opção `--reuse-baseline` aplica o pacote sobre uma extração completa que ainda esteja na revisão inicial.

O contrato do lote reúne `lv47-pixel-camera1`, viewport de 960×540, escala 47/56 e metadados de apoio e reserva das artes. A política V4 do espelho e as oito fontes do kit são consumidas conforme a implantação do piso. [Espaço visual](../../24_espaco_visual.md) · [Manifesto do kit](../e1_kit_adoption_20261120/adoption_manifest.json) · [Candidata revisada](../e1_mining_release_verification_20261120/README.md)

## Validação do pacote selado

A versão selada troca a miniatura legada pelo marcador de indisponibilidade se um atlas ativo for recusado. A seleção íntegra continua usando a arte assinada para cada reserva. O aviso da quebra procura espaço fora da silhueta e mantém seu estado durante a pausa e a prévia do mapa.

A rota das sete ferramentas passou novamente a 30, 60 e 144 Hz. Ela testa ações e cancelamentos, corrida nas oito direções, saída física da mina e limpeza de efeitos. O teste de toque a 60 Hz passou 40 verificações com dois dedos, pausa e Continuar. A equipe técnica repetiu o handoff e comparou oito recomposições RGB com os quadros da validação original. [Percurso selado](sealed_route_receipt01.json) · [Aviso nas duas resoluções](sealed_notice_receipt01.json) · [Reprodução independente](../e1_pipeline_handoff_20261120/independent_handoff_receipt01.json)

A matriz do pacote `fbb2ba4` passou nas oito direções com quatro níveis de picareta. Os 948 golpes contra cobre 2×2 mantiveram dano, quatro pontos de energia e uma marca na célula indicada a 30, 60 e 144 Hz. Os 32 golpes 1×1 a 60 Hz e os 32 ciclos 2×2 de 29 quadros reproduziram os registros anteriores integralmente. A prova executa a cena principal com o carregador padrão. Os controles de formato e Save5 foram reproduzidos no mesmo pacote pelo ensaio de handoff. A primeira seleção V4 oferece quatro materiais 1×1 e cobre 2×2. As pedras 2×1 e 1×2 permanecem no ensaio de geometria. [Recibo da matriz](sealed_mining_matrix_receipt01.json) · [Reprodutor](run_sealed_mining_matrix01.py)

Os arquivos deste pacote são destinados à cópia privada. A publicação no jogo normal tem regressão própria. O teste de descoberta da entrada por uma pessoa foi adiado pelo responsável pelo produto.
