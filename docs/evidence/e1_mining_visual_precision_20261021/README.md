# Precisão da captura visual — revisão independente

Resultado: **attempt03 passou1866 verificações,112 combinações**, com14 fontes iguais antes/snapshot/depois e zero erro/aviso. O helper foi liberado pelo autor após seu unit próprio1257; não executei esse unit nem transformei sua contagem em resultado desta suíte. A integração existente Main foi executada em seguida, em `../e1_mining_visual_integration_20261021/attempt04/`:73 verificações,19 fontes estáveis, teardown limpo, sem erros/avisos.

Fontes próprias: `tests/test_mining_visual_precision.gd` e `tests/mining_visual_precision_fixture.json`. A fixture possui dois endpoints constantes, N normalizado e E(30,37), decodificados pelo JSON real. As referências de origem e hashes estão na proveniência do JSON. Os PNGs de jogo não são carregados: o resolvedor fornece texturas opacas sintéticas64×64/40×40/40×56. As camadas e sockets são valores de teste, sem aprovação de anatomia.

A suíte verifica oito origens explícitas, incluindo limiares já observados, com sete desvios dentro do guard radial0,01. Confere a origem nativa fixa antes do deslocamento, a compensação aplicada uma vez nos dois ramos, comandos efetivos iguais na ponte e na retirada, ponta física mundial e entradas preservadas. Não compara a N normalizada com o raster histórico como se fossem a mesma autoria.

Casos negativos cobrem um ULP da origem canônica mesmo quando o comando arredondado coincide, deslocamento além do guard e uma preparação fixa que passa sem compensação e se torna inválida ao aplicar a compensação realmente usada por resolve. A captura deve falhar atomicamente, poder repetir após correção inicial e permanecer imutável depois de configurada.

Limites: testes de valores, sem Canvas/GPU, Main/input, colisão, LOS, contato ou ciclo completo. Os conjuntos reais E403/N438 pertencem ao diagnóstico de autoria separado e não são reclassificados por esta suíte. Nenhuma publicação de catálogo ou mudança de cobertura de paradas faz parte desta frente.

Tentativas preservadas: attempt01 falhou no coletor Python antes de iniciar Godot, ao incluir indevidamente o destino JSON como fonte; attempt02 executou, mas a constante do frame adversarial arredondou abaixo do limiar pretendido, gerando quatro expectativas encadeadas inválidas. Seus diagnósticos estão em `INVALID.md` e `INVALID_WITNESS.md`. Somente o coletor próprio e a coordenada fixa desse preparo sintético foram corrigidos. Origem canônica, perfis, expectativas, runtime e guardas não foram alterados para obter verde.

O parecer independente e os hashes de referência estão em `independent_review.md`; `index.json` fecha os arquivos deste dossiê, sem abranger nem modificar o índice histórico da integração. As duas fontes próprias de teste ficam congeladas para a próxima regressão ampla coordenada pelo root; este resultado não afirma que ela já terminou.
