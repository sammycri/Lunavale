# Noroeste no cobre 2×2, faixa lateral −10,5

Piloto privado de BL-007.08 para a aresta inferior esquerda do cobre autoral 2×2. Nas duas sementes, 13 apoios por rota e por nível chegavam à mesma célula admitida com vão de até 8,06 px entre aço visível e superfície. A extensão registra as duas mangas no cabo rígido no impacto a 140 ms e recolhe de 180 a 246 ms. Os quatro níveis mantêm os materiais originais, a preparação K0/K1, os pés, a cronologia do golpe, a célula e o alcance lógico.

## Prova

- As sementes 82424 e 84418 geraram cobre V2 a partir das rotas arquivadas. O jogo recebeu setas até o colisor, mostrou a célula e congelou a mesma mira e o mesmo recurso ao receber Espaço. A prova corrigiu 52 apoios por semente, cobrindo inicial, cobre, ferro e lunar. A marca coincidiu com uma aresta visível de aço dentro da célula congelada em todos os 104.
- Os 104 golpes pagos custaram 4 de energia cada, aplicaram dano uma vez e emitiram uma marca na coordenada conferida. Houve 78 quebras com a recompensa e os 8 XP previstos. A análise preservou integralmente os registros de 520 marcas anteriores e 56 lacunas fora desta faixa, além dos 16 controles W03 de cobre 2×2. Os controles incluem as extensões já aceitas na faixa −3,25 e em 0.
- Na análise de pixels, a madeira continuou em pelo menos dois pixels de cada palma e o erro de registro foi de até 1,780 px. O início do retorno coincide com o impacto e o fim volta ao quadro assinado. A passagem mais longa entre amostras consecutivas de 1 ms do retorno foi de 2,302 px. Não houve segundo toque nas amostragens de 30, 60 e 144 Hz da análise de poses. As amostras de preparação em 0, 100, 117 e 139 ms ficaram sem contato. A distância de ponta entre 139 e 140 ms diminuiu em pelo menos 4,747 px em cada apoio.
- Em 32 dos 104 casos, o ponto de referência da ponta fica na célula vizinha enquanto a aresta efetiva do aço cruza a célula congelada. A posição da marca provém da interseção com a aresta renderizada, limitada à célula admitida. `receipt01.json` conta a diferença e o ZIP guarda as duas coordenadas.
- As faixas opostas mantêm 24 lacunas em +3,25 e 32 em +10,5. As células indicadas, pés, distância e eventuais contatos na vizinha estão no recibo. A prova nativa usou o executor headless. A prancha foi composta em CPU a 2×.

## Integração e reprodução

`northwest_large_extreme01.gd.txt` contém o módulo de apresentação. A ordem privada é W03 e tratamento assinado já existente, extensão moderada e, por último, este piloto. `supports` exige a superfície de cobre assinada e a célula inferior esquerda. O apoio fica no retângulo local (12,74,17,17), com diferença y−x entre 60 e 64. Com a célula congelada, o módulo confere a falta de testemunha anterior dentro dela, escolhe um dos três registros pelo deslocamento do gesto original e valida a nova aresta. Os registros adicionais (x,y,ângulo) são (6,−5,+4°) para 56 golpes, (6,−3,0°) para 24 e (4,−5,−4°) para 24. Os quadros do retorno usam a mesma suavização e recuperam os atlas anteriores onde os registros coincidem. `atlas01.json` fixa SHA-256 dos dois PNGs e dos pixels canônicos. O atlas usa recortes de 78×70 px, em texturas de 546×70 e 780×280 px.

Com uma cópia nova de ensaio em `D:/Lunavale_QA` ou em `test-results`, execute na raiz do projeto. `$godot` aponta para o executável console do Godot. O runner mantém os pinos de entrada e produz as duas varreduras e a regressão W03. A comparação usa o baseline de `large_corridor01`.

```powershell
$work = "docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_extreme01"
$private = "D:/Lunavale_QA/nw_large_extreme_replay"
python -B "$work/build_nw_extreme_arms01.py"
python -B "$work/audit_nw_extreme01.py" test-results/nw_extreme_cpu03.json
python -B "$work/run_nw_large_extreme01.py" --godot $godot --archive-project test-results/mining_seed_sweep_private03 --output $private
python -B "$work/archive_nw_large_extreme01.py" $private test-results/nw_extreme_cpu03.json $work
```

`native_nw_large_extreme01.zip` guarda relatórios, pinos, atlas, rotas e as fontes materializadas do ensaio. O ponteiro e as fontes do jogo normal permanecem no pacote aceito.
