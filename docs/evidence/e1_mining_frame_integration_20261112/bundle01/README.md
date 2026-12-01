# Montagem atômica da família de mineração

`scripts/mining_frame_bundle.gd` monta os dados da família v4 e devolve a família, as variantes compiladas de minério e o observador de contato de uma vez. Uma recusa devolve família e observador nulos e a coleção de variantes vazia. O catálogo e o Main podem instalar o resultado em conjunto depois da seleção do manifesto.

## Formato

O ponteiro v1 pode referenciar um manifesto com `schema: mining_frame_bundle` e `schema_version` 4. O manifesto contém `family_id`, `review_status`, `profile`, `heads`, `directions` e `surfaces`. Cada referência carrega `path e sha256` e o manifesto de direções exige exatamente leste, oeste, noroeste e nordeste. O perfil-base contém sul, sudoeste, sudeste e norte. O ID do pacote coincide com o ID do perfil-base. As cabeças estáticas vinculam-se ao SHA do perfil-base.

O pacote de superfícies usa `schema: mining_frame_surfaces`, versão 1. Em `entries`, cada chave de material e reserva aponta para a definição assinada da rocha e declara o hash canônico dos pixels e a política de exclusão de sombras. Cobre 1×1 e 2×2 são exigidos pela família atual. O cobre 2×2 conserva o ID e a fonte da receita oeste. O leitor valida os bytes, os pixels importados, a geometria compilada e a presença de pixels de superfície após as exclusões.

`load_manifest(raw, resolver)` exige estado aprovado no manifesto, no perfil-base, nas quatro extensões e no pacote de superfícies. As definições de rocha aprovadas passam pelo gate de geometria e precisam vir de arquivos de arte. O adaptador fornece aos decodificadores de direção uma cópia com a marca interna de autoria que eles esperam, após conferir a aprovação da extensão assinada. `load_fixture(raw, resolver)` é o ponto separado de ensaio. Ele exige estado pendente e superfícies marcadas como fixtures e aceita referências de evidência assinadas. O fixture atual tem as duas rochas pendentes e é recusado pelo caminho produtivo.

## Validação

O leitor confere os índices de textura e a coerência entre partes, valida as 40 definições de cabeça e resolve os 64 ramos de ação. Contando as três faixas de leste, são 80 reconstruções no tempo do contato. As máscaras precisam corresponder ao comando efetivamente resolvido e apresentar pixels de metal no recorte.

O [recibo](report01.json) registra a montagem com os dados assinados e as recusas de extensão ausente, referência corrompida, estados pendentes, texturas incompatíveis e máscaras vazias. O teste também reabre a família v3 pelo ponteiro instalado e reproduz o contato oeste de cobre 2×2 no ponto arquivado (987,0, 361,5).

O ensaio foi sem janela. A publicação e a integração do catálogo e do Main pertencem à etapa seguinte. O compilador de geometria atual precisa dos PNGs originais das superfícies. O futuro empacotamento precisa conservar esses bytes ou fornecer um caminho de compilação baseado na imagem importada e verificada.

## Reprodução

Na pasta do projeto, execute com `$godot` apontando para o Godot de console e as texturas assinadas já importadas.

~~~powershell
python -B tools/run_scoped_candidate.py --godot $godot --script res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/test_frame_bundle01.gd --mode headless --timeout 100 --output res://test-results/e1_frame_bundle_repro
~~~
