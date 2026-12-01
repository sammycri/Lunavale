# Rega N — sucessor02 de esquema, sem mudança visual

O primeiro headless alcançou o decoder normal e falhou por `clip.revision` ausente. A tentativa de acessar `sample.tool` após a amostra vazia gerou o segundo erro. O coordenador encerrou somente esses processos; não houve GPU nem reprovação visual. Log, record, fixture e harness01 permanecem literais.

A nova fixture `rig_stills02/fixture.json` acrescenta somente `revision:2`, como na famíliaE aceita. Ao remover essa chave, todo o JSON é igual ao01, incluindo PNGs, palmas, bico, P32,60/REG0,2, camadas, duas poses, relógio e fluxo. Não há geração, pintura, alteração do rig ou correção geométrica.

`review_watering_north_stills02.gd` verifica primeiro a presença/tipo dos campos usados diretamente pelo decoder de corpo e equipamento — inclusive frames, layers, sockets e tool — antes de qualquer decode. Uma fonte malformada grava `setup_abort02.json` e encerra com código2, sem seguir para acesso ao tool ou captura. Também verifica o resultado do decoder antes de usá-lo. Os12controles de composição, igualdade com idle, pegas e oclusão originais permanecem.

`source01_to02_harness.diff.txt` e `schema_repair02.json` explicitam as mudanças. O freeze02 conserva os65pins históricos exatos e adiciona apenas este sucessor e a proveniência da falha. Main5321, Gamec7, Renderercdce, catálogoa859 e toda a fonteE×4 continuam intactos. Nenhum Godot foi executado pelo autor.

O coordenador pode executar headless02 e, depois, GPU02 em pastas inéditas, seguindo `handoff02.json`. Os sete PNGs do rig são os mesmos já importados. Somente o gate das duas poses pode liberar o ciclo norte.
