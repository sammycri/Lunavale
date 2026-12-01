# Nordeste livre e admitido

Piloto privado da picareta inicial sobre o cobre comum 1×1 e 2×2. A pose de chegada do balanço livre baixa o aço e as mãos juntos em até 2 px, sem deslocamento lateral. O ajuste começa durante o avanço, chega ao máximo no contato e retorna antes do fim do recolhimento. Os pés e a forma da picareta ficam fixos. A direção, o alcance real e a seleção por célula permanecem iguais.

A decisão de apresentar o balanço livre consulta somente a admissão original. O gesto continua disponível em qualquer posição livre. O contato óptico fica restrito à apresentação. O golpe 1×1 admitido usa a pose original, e o 2×2 mantém o avanço, a atenuação e o plano de desenho validados no piloto anterior.

A replay offline comparou 81 deslocamentos sobre 145 posições livres únicas e encontrou nove posições com contato aparente no piloto anterior. Baixar 2 px eliminou as nove sem criar novo toque na amostra. O [recibo offline](free_sensitivity01.json) guarda a análise.

A prova nativa executou 60 ações e 11.377 verificações. Os 40 acertos tiveram uma marca e os 20 balanços livres mantiveram custo zero. Nas cinco rotas a 30, 60 e 144 Hz, as 23 leituras de contato antecipado passaram a apresentar vão e todas as amostras admitidas mantiveram contato. Os três novos balanços de limite foram executados a 60 Hz em posições alcançadas por input e comparados com os pontos já registrados.

| Balanço livre real | Célula | Vão anterior projetado | Vão em K2 |
| --- | --- | --- | --- |
| Entrada 1×1 | (31, 6) | 0 px | 1 px |
| Saída 1×1 após deslizamento | (32, 5) | 0 px | 1 px |
| Entrada sul 2×2 | (30, 13) | 0 px | 2 px |

Os três mantiveram HP 2, custo zero e nenhuma marca. Os dois golpes admitidos no fim do deslizamento sul também foram repetidos, preservando a mesma célula, dano, custo, ponto de efeito e uma marca.

Os resultados são da bancada nativa headless, com posições geradas medidas e picareta inicial. A leitura dos comandos confirma os pés e o aço rígido. A aparência entre quadros, outros materiais e posições fora da amostra seguem pendentes de revisão. O Main, o projeto, a arte de cobre comum e as fontes de produção permaneceram com as assinaturas originais. Nenhuma alteração foi publicada.

## Reprodução

Na raiz original, materialize os dois modelos temporários com `build_ne_free04.py --materialize`, em `../` relativo a este documento. O controlador pai de cobre comum é preparado por `build_ne_lean01.py --materialize`. Rode `run_ne_free04.py --godot <executável de console> --output test-results/<pasta nova>` para a matriz e repita com `--late-only` em outro diretório para os dois golpes no fim do deslizamento. O arquivo compara as execuções aos resultados anteriores de `depth02` e `depth03`. O código temporário fica apenas em `tests/` e pode ser removido após verificar os hashes do manifesto.

O [recibo nativo](native_ne_free04.json) e o [arquivo nativo](native_ne_free04.zip) preservam resultados, efeitos e leituras antes e depois.
