# SE02 em Main: ensaio de contato estático

Fonte candidata de ensaio, sem execução por este agente. O aceite623534ff… permite um still em Main, sem aprovar ciclo. Esta classe aplica a pose SE02 apenas no K2 real do starter; K0/K1/K3/K4, outras vistas, ações e tiers continuam no `super` normal. O graft é diagnóstico e não um ciclo aprovado.

`mining_se02_still_source.gd` verifica a fixture21886b76…, helper82fc…, parecer623534ff… e cada PNG/pin do pacote. Decodifica e mantém três texturas/imagensCPU uma vez por Main. `review_main_se02_contact_still01.gd` herda R8 e substitui apenas as duas apresentações: `draw_semantic_action` e `semantic_mining_layers`. Ambas preparam o helper SE fresco no K2 e usam os mesmos resolve/draw/world_partition normais. Não existe override de hit, FX, alcance, relógio, intenção, colisão ou posicionamento. O renderer canônico continua recusando a fonte com `noncanonical_contact`, e o teste exige essa recusa.

## Matriz real e captura

`test_se02_contact_main_still01.gd` gera o cobre take02 originalHP2 no pisoV2 de referência, mantendo todos os atores e recursos. Navega por InputEvents a60Hz até: centroSE original, primeira amostra R8 elegível caminhando emSE, primeira colisão física original. Confere os endpoints históricos do centro/colisão e conserva a mesma posição entre os deltas de gesto30/60/144. Tecla4 real precede Space; não há deslocamento de herói/minério, HP artificial, ajuste da ferramenta ou alvo substituto.

São nove casos funcionais; `--only-60` limita explicitamente a três. Em cada gesto, antesK1, contatoK2 e depoisK3 são registrados nos passos reais do driver. Captura grava somente os três casos60Hz: **nove PNGs originais960×540**, mantendo inclusive posições com resultado visual ruim. Uma posição negadaR8 custa0 e não causa dano; cada posição elegível causa exatamente umHP2→1 e custo4, um token e nenhuma recompensa. O teste não exige que o contato visual exista para passar. Esses deltas são simulação fixa, não FPS de apresentação nem filme em tempo real.

## Observação, sem autoridade

No K2, o observador prepara novamente a fonte e lê o metal da ferramentaSE literal, a máscara opaca do cobre e a visibilidade diante de camadas posteriores do próprio ator. O head region nativo `(88,10,13,9)` contém a projeção aprovada de contato, com paleta metálica real. A distância mínima entre células fechadas de pixels é calculada e a dupla mais próxima é rotulada como medição, não ponto de contato inventado. O witness pode recusar contato; isso fica no relatório, sem refazer pose nem eliminar a posição.

A partição realmente aplicada pelo Main é registrada separadamente da partição que a fonte admitiria se o alvo estivesse vinculado. Quando a cena desenha o minério opaco depois de um herói sem partição, conta-se a cobertura correspondente. O witness de fonte não certifica visibilidade final da cena nem oclusão por outrosNPCs/objetos. Câmera e transformação do canvas acompanham cada observação, e as imagens originais continuam sendo a evidência visual necessária.

O ponto esperado/desenhado da fonte, referência canônica normal, pegas, superfície, partição, R8 e `contact_marks` normais aparecem lado a lado nos dados. A referência normal é explicitamente marcada como **não desenhada no K2**, pois o K2 mostrado usa o helperSE. O efeito normal pode continuar longe: não existe substituição de sua posição neste ensaio. O observador não é conectado à resolução de dano/FX e só lê dados.

## Execução pela coordenação

Usar a pasta ORIGINAL e diretórios de saída novos:

1. Completo: `--headless --path ORIGINAL --script res://tests/test_se02_contact_main_still01.gd -- --evidence-root=res://test-results/e1_mining_se_contact_20261030/Main_still_headless01/native`
2. Após funcional: `--path ORIGINAL --script res://tests/test_se02_contact_main_still01.gd -- --capture --only-60 --evidence-root=res://test-results/e1_mining_se_contact_20261030/Main_still_gpu01/native`

O namespace de progresso é exclusivo, o override é restaurado e Main/áudio usam o shutdown aceito. Scripts/cenas/recursos da cadeia e fontes originais/fixture/profile são pinados antes/depois. Todo o resultado continua diagnóstico: R8 é hipótese, a amostra elegível pode ter vão na pedra arredondada e a troca K1/K2/K3 não ganha aceite por este teste. Não há ciclo, tiers, ajuste de FX, alteração normal, publicação ou fechamento deE1 nesta entrega.
