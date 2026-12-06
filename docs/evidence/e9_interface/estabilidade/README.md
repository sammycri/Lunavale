# BL-114 | O congelamento perto do Lago Sereno

Em 6 de dezembro de 2026, a janela da campanha estava sem responder. A última gravação válida colocava o personagem no Lago Sereno, logo depois de sair do observatório de Sora. A paisagem tentava preparar a próxima área. Duas tarefas do Godot ficaram à espera uma da outra. A correção já está na campanha normal e funciona com o progresso existente.

## Como identificamos a causa

A inspeção da janela foi somente de leitura. A pilha principal parou na atualização do tempo do terreno em [painting.gd](../../../../scripts/landscape/terrain/painting.gd). A outra pilha estava preparando uma mesa para a próxima cena. Confirmamos as imagens, a chamada de desenho e as duas travas envolvidas. A lista da praça na primavera contém essas imagens em posições consecutivas. A praça é um destino provável, pois fica junto ao lago. O destino exato do jogador no quadro do incidente permanece incerto.

1. A tarefa de carregamento registrava `table.png` no cache de recursos. Ainda com a trava do cache, [o carregador](https://github.com/godotengine/godot/blob/4.7.2-stable/core/io/resource_loader.cpp#L559-L601) chamou [a textura](https://github.com/godotengine/godot/blob/4.7.2-stable/scene/resources/compressed_texture.cpp#L95-L101) para registrar o caminho com o renderizador. A fila de desenho já estava ocupada.
2. Enquanto atualizava o material do terreno, a tarefa principal executou comandos pendentes. A [fila do renderizador](https://github.com/godotengine/godot/blob/4.7.2-stable/core/templates/command_queue_mt.h#L178-L204) liberou a última referência a uma imagem interna de `embers.res`. A [liberação do recurso](https://github.com/godotengine/godot/blob/4.7.2-stable/core/io/resource.cpp#L790-L801) precisava da trava do cache. Nenhuma das duas tarefas poderia prosseguir.

O [registro sanitizado](registro/incidente.json) preserva as posições das chamadas relativas ao executável oficial 4.7.2. Duas reproduções gráficas isoladas com apenas essas duas imagens e um material pararam nas mesmas chamadas. Uma parou antes do primeiro registro de 250 ms. Na outra, o último registro indicava 1.514 pares concluídos. Sem variar o ritmo, 4 mil repetições da mesma versão passaram. Isso explica por que o percurso comum não detectava o problema de forma confiável. O teste adverso mantém o modo antigo restrito a uma opção explícita em [dupla.gd](dupla.gd).

A investigação não enviou comandos à janela pessoal e não a encerrou. A janela já não existia na verificação posterior à integração. Antes disso, o progresso e a cópia de segurança originais foram conferidos byte a byte. As cópias temporárias e o diagnóstico de memória foram descartados. Este diretório não contém gravações pessoais, identificadores de processo ou conteúdo da memória pessoal.

## Como a campanha prepara a próxima cena

- O [planejador](../../../../scripts/landscape/streaming/approach.gd) identifica a saída próxima e prepara imagens na mesma linha de execução que as desenha. A referência obtida pertence ao cache comum do Godot. A leitura em paralelo que fechava o ciclo de espera foi removida. O cálculo da distância até a saída continua igual.
- Uma leitura fria ou a preparação de um plano do terreno consome um passo. O planejador concede até dois passos por quadro e consulta o relógio antes de iniciar cada um. O intervalo de 1,2 ms evita acumular trabalho depois de uma operação lenta. É um limite verificado **entre operações**. Uma leitura ou um envio de imagem à GPU pode durar mais.
- Cada terreno tem [quatro planos](../../../../scripts/landscape/terrain/pigments.gd). A preparação monta os planos em privado e os publica juntos. Se o jogador atravessar antes do fim, a cena assume a mesma instância e finaliza o trabalho pendente. Se mudar de direção, os recursos descartados são liberados. O limite de 10 MiB inclui o tamanho previsto do terreno em preparação. Esse limite cobre a reserva de texturas da próxima área. A memória de toda a campanha inclui outras coleções e os dados temporários do Godot.
- A [volta ao título](../../../../scripts/landscape/streaming/campaign.gd) agora libera as reservas da paisagem e dos habitantes. Encontramos a reserva do chão ainda presa em 12 de 12 retornos com o comportamento anterior. A correção também permite limpar uma preparação incompleta sem aguardar uma tarefa externa.

A alternativa que isolava texturas e as publicava posteriormente apresentou 385 falhas de identidade no teste de chegada imediata. Um jogador que chegasse à divisa rapidamente podia carregar outra cópia da imagem. Também avaliamos uma tarefa para descomprimir somente os bytes do chão, seguindo a distinção do Godot entre [operações com dados e com a GPU](https://docs.godotengine.org/en/4.7/tutorials/performance/thread_safe_apis.html). Ela não apresentou vantagem de tempo consistente nas medições deste computador. A versão integrada mantém o trabalho dividido entre quadros e a propriedade das imagens com o carregador comum.

## Evidência de regressão

| Prova gráfica | Resultado |
| --- | --- |
| Par que bloqueava a fila | 50 mil repetições variando a duração da pausa, 12 mil espaçando as solicitações e mais 2 mil na árvore integrada. Todas terminaram. |
| Catálogo de imagens | 382 arquivos e 77.261.663 pixels. Mesmas assinaturas das imagens, dimensões e formatos em todas as versões. 157 listas de áreas e estações, 160 situações com mudança de destino ou limpeza, 9.442 verificações na integração. Pico de 10.484.808 bytes na reserva. |
| Chegada antecipada | 1.528 situações de leitura, cancelamento, troca de destino e cache existente. 11.489 verificações, nenhuma segunda instância inesperada. |
| Percurso a partir dos dois arquivos do incidente | Dois trajetos a partir do lago e dois a partir do observatório em perfis temporários. 5.136 quadros, 6.352 entradas geradas dentro da janela isolada e 14 travessias. Salvou e retomou o local e o horário corretos. |
| Retorno ao título | Seis preparações parciais e seis completas, 12 gravações e retomadas, 55 verificações. Sem reserva de paisagem retida. |
| [Prova curta](../../../../tests/test_e9_landscape_streaming.gd) | 285 verificações neste ensaio. Inclui terreno truncado, recuperação, troca de estação, propriedade do cache e limite por quadro. A contagem varia conforme o tempo das leituras. |
| Terreno, luz, vegetação e mobiliário da E8 | 1.049, 1.762, 40.089 e 9.490 verificações respectivamente, sem falhas. A prova do terreno comparou 217.600 posições de circulação. |

[Resultados resumidos](registro/resultado.json) · [Amostras por quadro, sinais de progresso e assinaturas de imagens](registro/amostras.json.gz).

## Tempo de travessia

Windows, RTX 3060 Ti, Godot 4.7.2 com OpenGL em modo de compatibilidade, limite de 60 quadros/s e tarefas de validação concorrentes. O ensaio [de áreas externas](../../e8_festivais/paisagem/travessias/curva.gd) alterna a ordem das medições com e sem preparação, em oito trajetos de estações diferentes. As 64 assinaturas de posições da versão corrigida coincidem com as anteriores. Os valores medem o tempo de processamento da cena e o tempo decorrido até o sinal de desenho concluído. A segunda medida inclui a cadência da janela.

| Versão | Caminhada, tempo de CPU p95 | Chegada, tempo até desenhar, mediana | Chegada, tempo até desenhar, p95 |
| --- | --- | --- | --- |
| Antes, com preparação | 4,18 ms | 27,13 ms | 35,40 ms |
| Correção, com preparação | 5,96 ms | 28,91 ms | 40,94 ms |
| Correção, preparação desligada para controle | 4,32 ms | 78,25 ms | 110,22 ms |

A preparação continua valiosa. A execução em primeiro plano custa algum tempo durante a aproximação. Travessias ainda podem exceder o intervalo de 16,7 ms de um quadro a 60 Hz. Na [prova de portas](../../e8_festivais/paisagem/casario/soleiras/tempo.gd), a versão corrigida completou 124 travessias e 8.587 quadros, sem falhas. Os tempos de CPU na chegada ficaram em 15,04 ms de mediana na entrada e 28,20 ms na saída. A comparação entre executáveis é descritiva, pois houve outras partidas de teste em paralelo. A identificação das duas travas foi específica da versão e da plataforma inspecionadas. Os testes de desempenho em outros dispositivos pertencem à integração multiplataforma.

## Como repetir em isolamento

No Windows, use Python com `pywin32`, o caminho do Godot em `GODOT_BIN` e o projeto já importado. O lançador cria uma área de trabalho privada, com áudio mudo, saves em perfil temporário e um limite externo por processo. Os testes gráficos não precisam de foco na área de trabalho do jogador. A prova curta também pode rodar sem janela.

```powershell
$d = 'docs/evidence/e9_interface/estabilidade'
$l = 'docs/evidence/e8_festivais/base/capturar_windows.py'
$out = Join-Path $env:TEMP ('lunavale-lago-' + [guid]::NewGuid())
python $l --timeout 90 $env:GODOT_BIN res://tests/test_e9_landscape_streaming.gd "$out/curta"
python $l --timeout 300 $env:GODOT_BIN "res://$d/dupla.gd" "$out/par" --jitter=1200 --rounds=50000
python $l --timeout 300 $env:GODOT_BIN "res://$d/dupla.gd" "$out/intervalo" --jitter=1200 --rounds=12000 --stagger
python $l --timeout 120 $env:GODOT_BIN "res://$d/quadros.gd" "$out/catalogo"
python $l --timeout 120 $env:GODOT_BIN "res://$d/releitura.gd" "$out/leituras"
python $l --timeout 120 $env:GODOT_BIN "res://$d/titulo.gd" "$out/titulo"
python "$d/resistencia.py" $env:GODOT_BIN "$out/voltas" --laps 100
```

A opção `--legacy` da prova do par provoca a condição antiga de propósito. Use apenas no lançador isolado e com `--timeout`. A resistência usa um progresso sintético, percorre observatório → lago → praça → lago → observatório, salva e retoma em cada volta. A janela executa a campanha a 60 Hz e recebe movimentos pelas entradas do próprio jogo. O arquivo `pulso.jsonl` acompanha voltas, região, quadros e memória. O resumo exige todas as transições na ordem, todas as gravações recuperadas, orçamento respeitado e liberação da cena ao sair. O arquivo `registro/resistencia.json` é criado somente após o sucesso da série de 100 voltas no exemplar congelado da correção. A série usa a interface da E8. A integração da interface da E9 exige uma nova prova no BL-123.

## Com a nova HUD

Depois de ativar a interface na cena normal, repetimos a rota por [20 voltas adicionais](registro/integrada.json). Foram 40 chegadas ao lago, 20 à praça e 20 ao observatório, com 31.800 entradas e 26.040 quadros. O percurso não registrou erro de preparação nem congelamento. Essa série é independente das 100 voltas de validação da correção. A travessia ainda pode ter picos de tempo. A prova identifica e exercita a causa observada na sessão do jogador.
