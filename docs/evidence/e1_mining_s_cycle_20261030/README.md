# Mineração S: ciclo autoral manual03_01

Fonte de cinco poses para BL-007.08. **Ainda não foi executada no Godot pelo autor, aceita como ciclo ou publicada.** O contato K2 mantém literalmente os dois PNGs manual03 aprovados; o alcance R8 e os efeitos continuam experiências separadas.

K0/K1 usam corpo e mãos próprios do ciclo publicado, com padding transparente64×64→64×96, sem reescala. K2 preserva manual03 RGBAexato. K3 foi reautorada como rebote: cabeça sobe9px, torso se descomprime com continuidade até o quadril e braços completos recuam6px para palmas28,55/33,61; pernas preservam o apoio braced do contato. Não há deslocamento global por quadro, alvo ou correção da pedra. K4 é o idle sul original, com alpha e todos pixels visíveis exatos, ferramenta oculta e mão secundária inativa. O compositor nativo normaliza o RGB de2878pixels transparentes do idle; isso é declarado, sem alegar identidade de bytes invisíveis.

A ferramenta continua o próprio conjunto south-physical03, sem mudar um pixel, recorte, pegada, comprimento ou projeção. Só o namespace do dataset e as origens autorais das mãos mudam no valor de revisão. K0/K1 mantêm duas pegas acima da cabeça; K2/K3 usam duas pegas diante do corpo; a ferramenta sai no repouso. As camadas corpo/mãos/ferramenta permanecem separadas. A recomposição RGBA das cinco imagens nativas coincide com os layersNPZ na ordem publicada.

## Tempos e limite do GIF

A fixture e o jogo pretendido mantêm **150/40/40/170/75ms**, com chaves0/150/190/230/400 e duração475ms; contato no início deK2 aos190ms. É a cadência sul documentada na [referência local](../e1_stardew_mining_motion_20261021/reference_motion.md). Nenhuma arte ou código de Stardew foi copiado.

Workbench/GIF aceita passos10ms e recusou75 antes de renderizar. O preview nativo usa150/40/40/170/80=480ms, arredondando somente a última sustentação em+5ms. **Não é filme de gameplay475ms.** A fixture/harness preservam475/190. Outra recusa anterior ao render identificou `layer` dentro de um override de pose; foi removido apenas desse override. Duas recusas sem render e uma operação Workbench renderizada; zero geraçãoIA, custoUS$0. Receitas01/02/03 e recusas preservadas.

## Arquivos

- Fonte nativa: `assets/art/action_v6/mining_reach_pilot01/body/down/cycle_manual03_01/native03/{full.png,animation.gif,layers.npz,recipe.json}`. Drawing `b4ce59ef-c3d7-42e8-9858-13c1f89e229b`; download/receipts nativos ao lado.
- Exportação literal: `export01/{body_atlas.png,hands_atlas.png}`320×96 e `fixture_pending01.json`; cinco cells64×96, pivot32,60, registro0, densidade56, destino47.
- `export_receipt01.json` confere K0/K1RGBA, K2RGBA, K4alpha/RGBAvisível, equipamento oculto, recomposição dos cinco fulls e duração real do GIF. Não é aceite de anatomia ou emendas.
- Galeria opt-in: `tests/review_mining_s_authored_cycle.gd`, usando o novo helper puro `scripts/review/authored_cycle_pose.gd`. Não chama o prepare canônico para fingir outro contato. Dados extras como `equipment_view` ficam fora do sample13campos. O consumidor confere PNG/hash/tamanho reais antes de entregar `source_authority` ao helper. SóK2 declara erro de contato; as demais poses não são forçadas ao ponto de impacto.

## Próxima execução pela coordenação

Importar apenas os dois novos atlases de `export01` se o fluxo normal de importação exigir; o harness decodifica os PNGs originais e usa ImageTexture explícita para a galeria, sem alterar o catálogo. Na pasta original, executar primeiro em diretório novo:

```text
--headless --path <projeto original> --script res://tests/review_mining_s_authored_cycle.gd -- --evidence-root=res://test-results/e1_s_authored_cycle_20261030/source_headless01/native
```

GPU: retirar `--headless`, adicionar `--capture` e usar outro diretório novo, por exemplo `source_gpu01/native`. Produz `five_keys_1x.png` e `five_keys_actual47_crops2x.png`; o2× é cópia nearest dos pixels do viewport47, não outro ator em94. O harness prepara as fontes reais em três posições fracionárias e amostra a seleção pura em30/60/144. Não cria Main, Game, input, movimento, alvo, minério, FX ou save. Não é playback temporal do controlador.

Rever postura/pelve/ombros/punhos, K1→K2, K2→K3 e retorno K3→idle em1× antes de ampliar. K1 mantém preparação alta deliberada por40ms; o golpe forte rápido não foi aprovado temporalmente por contar sockets. O arco da ferramenta é rígido e não pode alongar para resgatar alvo. Depois da revisão do corpo, integrar o ciclo inteiro num ensaio Main próprio com R8/frações afetadas, não publicar graftK2. A faísca deslocada e outras vistas/família32 continuam gates da coordenação.
