# Copas da Fazenda do Recomeço

Em tempo seco, o caminho a oeste passa sob a borda de um carvalho. O segundo carvalho, a sudeste, ficava translúcido no mesmo passo. Seu retângulo alcançava o corpo, mas nenhum pixel da folhagem estava sobre a personagem. Na revisão, só o primeiro carvalho clareia. O pé dos troncos conserva a mesma colisão até o corte. [Caminhada antes](antes/seco-fronteira.png) · [Mesmo passo, depois](depois/seco-fronteira.png)

## Prova em movimento

O roteiro parte da cena de distribuição e põe a personagem no caminho do episódio original, em (346,30, 879,94). A entrada normal para oeste dá o passo até (344,43, 879,94). A leitura independente do PNG mapeia os centros dos pixels no espaço da cena e conta amostras com alfa acima de 0,10 no retângulo de apresentação de 26 × 47. A verificação compara esse resultado com o alfa usado pelo desenho da árvore. Ela volta ao carvalho pela copa e sai pelo mesmo canto vazio. [Roteiro reproduzível](../../../tests/test_e7_tree_occlusion.gd)

| Situação | Amostras sobre o corpo | Alfa anterior | Alfa revisado |
| --- | ---: | ---: | ---: |
| Copa esquerda durante a caminhada | 839 | 0,28 | 0,28 |
| Canto vazio da copa direita durante o mesmo passo | 0 | 0,28 | 1,00 |
| Aproximação por baixo da copa direita | 934 | 0,28 | 0,28 |
| Retorno ao canto antes vazio | 0 | 0,28 | 1,00 |
| Copa direita inclinada pelo vento, com efeitos ativos | 9 | 0,28 | 0,28 |
| Mesma posição e fase, com redução de efeitos | 0 | 0,28 | 1,00 |
| Toco após o corte e término da queda | 0 | 0,28 | 1,00 |
| Bolota plantada no solo cru, sem copa | 0 | 0,28 | 1,00 |
| Mesmo ponto atrás da árvore após nove dias | 1.222 | 0,28 | 0,28 |

Com o vento, a mesma posição fica sob nove amostras ou fora da cobertura, conforme a inclinação. Três golpes de machado pelo atalho e pelo clique do jogo liberaram o pé do tronco. A bolota plantada por essas entradas criou uma muda com sua colisão ao pé. Nove descansos trouxeram a copa na mesma célula. O teste observa visibilidade da personagem pelo retângulo corporal de apresentação. A colisão ao pé é conferida à parte. [Inclinação ativa](depois/vento-copa.png) · [Redução de efeitos antes](antes/vento-reduzido.png) · [Redução de efeitos depois](depois/vento-reduzido.png) · [Toco](depois/toco.png) · [Muda](depois/muda-sem-copa.png) · [Copa madura](depois/copa-plantada-madura.png)

Godot 4.7.2, perfis separados, áudio silenciado e Xvfb privado em 960 × 540. A revisão passou os nove casos de alfa em modo sem janela e gráfico no projeto isolado. O mesmo roteiro passou no jogo integrado em Windows sem janela. O código anterior falhou precisamente nas cinco situações que pediam alfa 1,00. Os quadros mantêm a mesma câmera nas comparações de antes e depois.

## Custo por atualização

No Linux desta máquina, medimos a atualização da transparência enquanto a personagem atravessava 24 posições horizontais e nove verticais em torno de um tronco. Para cada região, um lote de aquecimento precedeu cinco lotes de 90 chamadas. A tabela indica a mediana desses cinco lotes. A medição usou a cena de distribuição sem renderização, com outras sessões privadas em execução.

| Região | Objetos da região | Versão anterior | Máscara de copa integrada |
| --- | ---: | ---: | ---: |
| Clareira da fazenda | 31 | 0,379 ms | 0,314 ms |
| Bosque | 99 | 1,275 ms | 0,341 ms |

A arte compartilha uma máscara de transparência por textura. Cada árvore conserva os limites de sua copa. A detecção por pixel roda quando a profundidade e esses limites colocam a personagem perto da folhagem.

Para repetir sem janela no WSL a partir da pasta do projeto, com Godot no PATH, use um perfil descartável.

```sh
profile=$(mktemp -d)
XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" \
  XDG_CACHE_HOME="$profile/cache" LUNAVALE_E7_OCCLUSION_PROFILE="$profile/data" \
  godot --headless --audio-driver Dummy --script res://tests/test_e7_tree_occlusion.gd
```
