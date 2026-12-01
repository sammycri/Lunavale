# Promoção local da mineração V4

A simulação compara os SHA-256 do checkout original com a montagem do pacote selado, a cadeia de patches do Main e os cinco sucessores de suíte. Os destinos de importação são os 14 pares de cache associados aos PNGs da entrega. Os bytes vêm da importação padrão do espelho `e1_mining_full84_run01` e são verificados contra os hashes de origem e destino registrados pelo Godot. O `project.godot` em uso tem o mesmo hash que o espelho validado.

```powershell
python -B docs/evidence/e1_mining_promotion_20261120/promote_mining_locally01.py
```

A ativação futura exige a bateria canônica com 84 suítes e 31 relatórios fixos restaurados, os 948 impactos, o ensaio focal de 32 contatos 1×1 e 32 ciclos 2×2 com recusa de atlas inválido e a rota integrada com 249 verificações e 40 controles de toque. O comando confere os hashes dos relatórios e dos arquivos da candidata antes de permitir a troca. A transação confere os arquivos em uso antes e depois da troca.

```powershell
python -B docs/evidence/e1_mining_promotion_20261120/promote_mining_locally01.py --activate --transaction "test-results/e1_mining_local_activation01" --godot "$godot"
```

Os arquivos antigos são copiados para a pasta da transação antes da instalação. O seletor da mineração é o último arquivo gravado. Em seguida, o comando padrão confere o plano de regressão e o Godot abre a cena normal para validar a família e os atlas. O teste usa uma pasta privada de dados, confirmada pelo próprio Godot antes de carregar a cena. Falhas revertem a transação, começando pelo seletor.

Para reverter uma promoção concluída ou recuperar uma interrupção depois que o processo original parou, use a mesma pasta de transação. A restauração confere os hashes e preserva eventuais alterações externas.

```powershell
python -B docs/evidence/e1_mining_promotion_20261120/promote_mining_locally01.py --rollback --transaction "test-results/e1_mining_local_activation01"
```

A [simulação no checkout original](local_promotion_dry01.json) identificou 105 destinos, 101 a instalar e quatro já idênticos. Dois dos idênticos são a arte nordeste e seus dados de importação existentes. Validei a reversão por falha de preflight e de smoke em uma pasta temporária, a reversão manual e a preservação de edições externas. O smoke nativo também carregou os seis atlas no espelho e recusou uma pasta de dados diferente da privada.

A transação do checkout original foi concluída. O Main ativo passou no preflight do comando padrão e no carregamento nativo dos seis atlas. A [regressão de 84 suítes](canonical84_76e1_receipt01.json) ficou íntegra durante a correção do caminho usado pelo teste de combate. [Recibo final](local_publication_receipt01.json)
