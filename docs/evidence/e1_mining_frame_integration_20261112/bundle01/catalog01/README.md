# Despacho privado do pacote v4 de mineração

O [catálogo candidato](mining_family_catalog.gd.txt) conserva o ponteiro v1 e os retornos dos leitores v1 e v3. Quando o documento verificado tem `schema_version: 4 e schema: mining_frame_bundle`, o candidato o encaminha a `MiningFrameBundle.load_manifest()`. O sucesso v4 acrescenta `frame_bundle`, com as variantes compiladas e o observador de contato. A família continua em `family`. `profile_sha256` identifica o manifesto apontado.

A recusa mantém o formato anterior e prefixa o motivo do pacote com `publication_`. O fixture pendente vive sob `docs/evidence`. A prova chama a mesma função de despacho com esse documento já lido e verifica separadamente que o caminho público recusa a pasta de evidências.

O preflight canônico recusou a alteração no catálogo instalado. O catálogo instalado foi restaurado byte por byte a partir de HEAD, com SHA-256 `f1010994cbea9155a5677306ba112537084c413ed40ac9fea5f8b364f78fba97`. O despacho v4 foi arquivado com SHA-256 `087fe90a456b7d7588039eb3d1f8ee00126ac1d12da3a29b1ce1f64b3f5390a3` e é materializado em `res://tests/mining_frame_catalog_candidate01.gd` para a integração privada.

O [recibo](report01.json) registra 117 verificações. V1 e v3 capturaram as oito direções nos quatro níveis no candidato. O catálogo instalado carregou v3 e também passou as 32 capturas. O candidato recusou o manifesto v4 pendente, cada extensão ausente, referências de evidência pelo caminho produtivo, schema incorreto e divergência de identidade. A prova foi sem janela e o ponteiro permaneceu na família v3.

Na pasta do projeto, execute com `$godot` apontando para o Godot de console.

~~~powershell
$proof = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/catalog01'
python -B "$proof/run_frame_catalog01.py" --godot $godot --output test-results/e1_frame_catalog_repro
~~~

Para preparar o arquivo que o Main privado usa, execute o mesmo script com `--prepare-only`. Ele confere os dois hashes e recusa sobrescrever uma cópia privada divergente.
