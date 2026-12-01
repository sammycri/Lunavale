# Sudeste com o cobre comum

Estado **privado, incompatibilidade óptica aberta no 2×2**. O gesto SE starter já aceito e a ponta fixa do seletor ficaram congelados. A matriz comparou o mesmo minério gerado por tamanho e as mesmas rotas reais de entrada, mudando só a camada de apresentação do cobre. Main, projeto, poses, artes comuns e regras de produção não foram editados nesta frente.

## Banco nativo

- Godot 4.7.2 headless, sem importar arte. Main de entrada `74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26`, projeto de entrada `5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06`. A matriz conferiu as assinaturas de entrada e saída e restaurou o estado privado em cada execução.
- Cobre antigo versus os mesmos PNGs privados da matriz E/O. Cada tamanho teve balanço livre no centro da célula de aproximação, primeiro passo com célula válida e primeiro passo bloqueado pelo minério, a 30, 60 e 144 Hz. A última rota mediu até 0,2 s de deslizamento adicional na pose K2 projetada.
- 36 ações nativas, 3.360 verificações. No cobre comum, os 12 golpes admitidos tiveram contato fechado de metal, um único efeito, energia −4 e HP 2→1. Os seis balanços livres mantiveram energia e HP e não emitiram efeito. As coordenadas dos pés, contorno e célula foram iguais no par antigo/comum.
- **1×1 comum** preservou as classes em todos os 9 K2, 45 amostras de aproximação e 15 amostras de deslizamento. As aproximações incluem 18 leituras repetidas de contato sem admissão, também presentes no original; há mais uma no último passo da rota de 144 Hz. Os três balanços livres testados permaneceram com 1 px de vão.
- **2×2 comum** preservou os seis K2 admitidos e os 47 passos de deslizamento medidos. Nos três balanços livres, o vão original de 5 px virou sobreposição. A aproximação registra 21 leituras repetidas dessa antecipação em quatro posições únicas. A ponta do metal na pose K2 parece tocar a crista antes que a célula inteira seja admitida. O efeito continua ausente nesses balanços.
- As leituras intermediárias são projeções de uma pose estática sobre posições amostradas da caminhada. Elas não representam novos golpes, a animação inteira ou visibilidade geral. A leitura por ordem de desenho mede a cobertura potencial se a pedra fosse desenhada depois do ator sem divisão. As marcas de contato admitidas foram validadas pelo observador nativo, com a ordenação de camadas do piloto.

Exemplo a 60 Hz para o 2×2 em `(29, 11)`.

| Posição | Pés | Célula | Vão antigo/comum | Marca antiga/comum |
| --- | --- | --- | --- | --- |
| Centro | (913.2852, 338.8561) | (29, 10) | 5 / 0 px | nenhuma |
| Primeiro alcance | (917.245, 342.8160) | (29, 11) | 0 / 0 px | (945.5, 359.0) / (944.5, 357.5) |
| Primeira colisão | (922.5248, 346.9975) | (29, 11) | 0 / 0 px | (949.5, 361.5) nas duas |

No centro, o metal comum toca a arte pelo pixel nativo do minério `(17, 10)`, que vai a `(941, 354)` no mundo. A célula `(29, 10)` fica fora da reserva do minério. O contato no primeiro alcance já usa `(20, 13)`, em `(944, 357)`; são separações de apenas três pixels no mundo.

## Tentativa de correção

A análise offline reproduziu as classes nativas para 156 registros únicos por papel e testou 1.275 ângulos/deslocamentos constantes de K2. A busca manteve pés, corpo, mãos, arte comum e seleção congelados. A faixa foi ±0,25 rad em passos de 0,01, e ±2 px inteiros por eixo. Entre 140 transformações com erros das duas mãos de até 2 px, 11 recuperaram todos os K2 comuns, mas todas introduziram pelo menos uma incompatibilidade em outra posição da arte comum. A mais bem classificada dentro dessa tolerância, 1,98 rad sem translação, resolve os balanços centrais e introduz 10 regressões no conjunto. A melhor irrestrita, 2,09 rad com deslocamento (−1, −1) px, supera a tolerância de empunhadura e introduz duas regressões. Nenhuma foi materializada.

A próxima tentativa deve comparar um arco SE contínuo desenhado de novo, com metal, empunhadura e mãos sincronizados, contra essas mesmas aproximações antes da primeira batida. Se a crista continuar antecipando visualmente o impacto, a compatibilidade depende de uma solução de profundidade específica para o trecho da descida. A seleção por célula deve continuar determinando dano e energia. A frente fica restrita a starter e um minério por tamanho até passar por mais posições e materiais.

## Reprodução

A partir da raiz, gere a assinatura dos scripts com `python -B docs/evidence/e1_mining_SE_bevel_20261111/common_art01/build_se_common_native01.py`. Materialize os dois modelos em `tests/` usando exatamente os nomes e hashes de `se_common_native_sources01.json`. Para cada combinação de `LUNAVALE_MINING_REVIEW_SE_ART=original|common` e `LUNAVALE_MINING_REVIEW_FOOTPRINT=1x1|2x2`, execute `tools/run_scoped_candidate.py` com `--script res://tests/test_mining_se_common01.gd --mode headless --timeout 180`. Use diretórios `<raiz de resultados>/<arte>_<tamanho>`. Passe a raiz dos resultados e o caminho do arquivo de saída sem extensão a `archive_se_common01.py`; passe a raiz dos resultados e o caminho JSON a `scan_se_pose01.py`.

`native_se_common01.json` contém pares, assinaturas e coordenadas, `native_se_common01.zip` contém os quatro relatórios originais e os registros das execuções, e `pose_sensitivity01.json` guarda a busca offline com posições de controle.
