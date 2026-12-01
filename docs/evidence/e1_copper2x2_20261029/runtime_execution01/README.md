# Cobre 2×2 — execução no motor

29/10/2026. Trabalho na pasta original do projeto, após o checkpoint `c68333e2`. Este dossiê registra execução; o [backlog único](../../../21_backlog_producao.md) mantém prioridades e critérios.

Estado corrente: compilação e piloto funcional aprovados; **piloto gráfico retido pela revisão artística**. Após Sammy liberar a área de trabalho, GPU01 concluiu com foco válido e gerou 1.092 PNGs originais. A integridade técnica passou; há vãos entre ferramenta e rocha e faíscas separadas do contato. A arte, os metadados e o jogo normal permanecem intactos. BL-007.08 trata a causa e bloqueia a expansão/publicação mineral em BL-012.03.

| Prova aceita | Execução e revisão | Escopo |
| --- | --- | --- |
| [Compilação exata](../runtime_QA01/compiled_geometry_gate02.json) | 153 verificações nativas e 68 independentes, zero falhas | Cinco mapeamentos, raster67/reserva64, fonte/face/base e quatro endereços da mesma entidade |
| [Main02](../runtime_QA01/main_functional_gate02.json) | 383 verificações nativas e 62 independentes, zero falhas | Dano parcial, Continue, outra célula, quebra, Save/segundo Continue, prêmio único e travessia das quatro células; família publicada ativa em cada gesto |
| [Matriz funcional](../runtime_QA01/matrix_headless_gate01.json) | 7.619 verificações nativas e 291 independentes, zero falhas | 12 aproximações caminhadas em casos novos, 36 gestos, oito direções, starter60 e relógios140/190ms |

A matriz cobre o mesmo ordinal gerado em 12 cenas/slots independentes; não é um único minério com HP aumentado. A execução sem janela contém 1.092 registros, incluindo 1.044 poses ativas. O fluxo de Save/Continue pertence ao Main02 separado, conforme o [adendo de revisão](../runtime_art_QA01/addendum02.md). A captura gráfica posterior preservou as mesmas fontes, estados funcionais, input e cronologia.

## Captura gráfica e retenção visual

GPU01 concluiu em 119,031 segundos no renderer OpenGL Compatibility/NVIDIA GeForce RTX 3060 Ti: 13.091 verificações, 12 pares, 36 gestos e zero falhas funcionais. O foco permaneceu válido antes/depois de cada captura. `rendering_device_available:false` descreve a API do backend Compatibility, não ausência de GPU.

O [gate técnico independente](../runtime_QA01/matrix_gpu_technical_gate01.json) passou 1.113 verificações: todos os 1.092 PNGs foram decodificados, seus bytes RGB comparados ao readback anterior ao encoder e as fontes protegidas permaneceram estáveis. Esse gate não aprova a apresentação.

A [revisão artística independente](../runtime_art_QA01/GPU_review01/review01.md) abriu e pinou 481 originais distintos, incluindo os 30 quadros iniciais de cada um dos 12 pares, vizinhos de efeito e checkpoints de quebra/vazio. Reteve S/diagonais/E/W superiores por vão visível. E/W inferiores encostam no contorno frontal, mas a faísca aparece separada na face superior. Nas duas aproximações N, corpo/cabeça ocultam a lâmina; não houve certificação óptica do contato escondido. Contato posterior em K3 não aprova um efeito que já ocorreu em K2. Não há publicação mineral nem conclusão de E1.

O [diagnóstico causal e probe](../approach_probe01/README.md) compara posição do ator, recuo da massa e ponto do efeito. O diagnóstico sem janela passou 1.733 verificações em seis condições reais, com slots novos e caminhada por input: S direita, SE e E inferior, cada uma a partir do centro do acesso e da primeira colisão. Após nova confirmação de Sammy, a captura diagnóstica concluiu em 32,532 segundos: 2.669 verificações, 186 PNGs e foco válido, sem falhas funcionais. O [recibo técnico independente](../reference_affordance01/approach_gpu_technical_review01.md) conferiu 200 verificações, fontes, pixels e equivalência dos estados sem falhas. Está marcado `is_gate:false`; aproximar o ator não dispensa a posição distante ainda válida. A janela encerrou e o desktop foi liberado novamente.

- [Importação: registro](import01/record01.json) e [console literal](import01/import.txt): retorno 0, sem erros/avisos, sete arquivos críticos preservados.
- [Teste executado e tentativa reprovada](../../e1_copper_large_20261029/geometry_pilot01/README.md): os cinco mapeamentos foram executados e a variante exata compilou. Uma checagem de ponto dentro da face falhou na consulta geométrica distante, não no minério gerado.
- [Diagnóstico independente](../runtime_QA01/boundary_probe_audit01.json): o ponto é estável sob reprojeção à aresta e sua distância fica abaixo da precisão representacional medida. Os quatro pontos do minério gerado passaram na classificação nativa. Isso identifica um problema no oráculo de borda; não autoriza deslocar a face, a ferramenta ou o minério.

O [diagnóstico nativo](boundary_probe01/native/report.json) não é um gate de aceitação. O sucessor mantém as 149 verificações anteriores, corrigindo somente o oráculo de face fechada: o ramo de borda exige reprojeção nativa idêntica e distância escalar abaixo de `min(EPS existente, meia ULP XY)`. Apenas um dos 20 pontos usou esse ramo; quatro controles comprovadamente exteriores foram recusados. Nenhuma face, trajetória, textura ou função de jogo mudou para satisfazer o teste.

O Main e a navegação foram posteriormente aceitos nos escopos da tabela; ainda não há aceite de contato visual ou publicação desta arte. O Save5 e a mineração normais mantêm os gates anteriores. A [primeira tentativa reprovada](geometry01/native/report.json), seus fontes e o diagnóstico permanecem preservados.

## Recuperação das execuções

O [arquivo literal das sete execuções](archives01/native_runs01.zip) e seu [recibo por membro](archives01/native_runs01.zip.receipt.json) conservam 24 arquivos, 10.605.609 bytes originais, incluindo os dois saves reais e o relatório completo de 9,4MB da matriz. Cada membro foi descompactado e comparado com a origem; os arquivos originais continuam locais. Não houve edição de imagens. Hash do ZIP: `0891aa3a264c3107ebe69f3513abb7cc333d1f72ca242ef281b32081b29a829e`.

Os caminhos internos são relativos a `res://test-results/e1_copper2x2_20261029`. Para reproduzir a matriz a partir de outro checkout, restaurar esses arquivos nesse diretório, especialmente `main02/native/report01.json`, testemunho protegido pelo harness, e importar os assets antes de rodar. Os scripts aceitos e suas versões históricas estão no projeto e nos handoffs. A opção `--capture` é separada; GPU01 a executou com janela e preservou a execução sem janela anterior.

O [arquivo literal de GPU01](archives02/matrix_gpu01.tar.xz) e seu [recibo por membro](archives02/matrix_gpu01.tar.xz.receipt.json) conservam 1.095 arquivos, incluindo os 1.092 PNGs, relatório, console e registro de execução. São 190.337.752 bytes originais e 91.946.752 bytes no arquivo; cada membro foi recuperado e comparado byte a byte. SHA256: `b52221da38e75fd0a3029badb44d323517f13c1643fdcfab479222c017dd6b64`. Os originais continuam no diretório local de resultados. A falha visual foi preservada, sem edição de pixels.

O [arquivo dos dois diagnósticos](archives03/approach_diagnostic01.zip) e seu [recibo](archives03/approach_diagnostic01.zip.receipt.json) conservam outros 192 arquivos, incluindo os 186 PNGs, ambos os relatórios completos e consoles/registros. Todos os membros foram comparados byte a byte; originais mantidos. SHA256: `47ff20b549f8e39367b8c2691c7ab00bc8991e6d9c388b82ffebba00a0054a04`. Diagnóstico não é gate de publicação.

Uma [contraprova adicional](capture_guard_headless01/record01.json) executou `--capture` junto de `--headless`: recusa esperada com retorno2, sem diretório nativo ou PNG criado. Seu [console](capture_guard_headless01/capture_guard.txt) contém o erro deliberado dessa entrada inválida. O campo de sucesso de execução positiva permanece falso nesse registro; `expected_refusal_observed:true` descreve a contraprova. Isso não é captura nem amplia o aceite visual.
