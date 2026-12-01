# BL-007.08 — superfícies 1×1 de pedra, ferro e cristal

A bancada privada testa a compatibilidade do contato visual do aço com três superfícies de arte previamente assinadas. As três definições foram copiadas com revisão pendente e `fixture:true`. As imagens de 40 × 40 px, seus hashes e os dois registros de cobre são idênticos aos originais. Os cinco registros passaram no leitor de teste, na compilação de geometria e na validação das máscaras. O leitor de publicação recusou o pacote pendente.

## Resultado por entrada do jogador

| Recurso 1×1 | N | E | W | Marcas efetivas | Condição |
| --- | ---: | ---: | ---: | ---: | --- |
| Cobre | 6 | 15 | 12 | 33/33 | Controle, os mesmos pontos de contato |
| Ferro | 12 | 8 | 11 | 31/31 | 17 golpes com picareta de cobre e 14 com ferro |
| Cristal | 2 | 2 | 1 | 5/5 | 1 golpe com picareta de cobre e 4 com ferro |
| Pedra | 1 | 2 | 1 | 4/4 | Picareta inicial, quatro depósitos naturais do Bosque |

A repetição completou os 18 capítulos, os 12 pisos e três compras com entrada de teclado, incluindo os mesmos 69 golpes da campanha candidata anterior. A comparação encontrou os mesmos IDs e células, pés dentro de 0,01 px, relógio, callback, força, HP, custo de 4 pontos, recompensa e XP. Os 36 impactos em ferro/cristal que antes apareciam como superfícies ausentes agora geraram marca, com sobreposição de pixels em todos. O save privado foi restaurado. O recibo registra posição, direção, material da ferramenta e célula por golpe.

O ensaio de pedra entrou no Bosque após o título normal, com chegada controlada e depósitos gerados pelo mapa. A caminhada, a mira e Espaço passaram pelo controlador. Cada golpe consumiu 4 pontos, removeu a pedra e concedeu duas pedras e 8 XP. Uma segunda sessão alcançou o depósito natural `forest:1:16` com as oito direções. O observador do Main encontrou contato no quadro de impacto nas oito posturas, com cancelamento antes de debitar, causar dano ou conceder recursos.

As duas sondagens suplementares em piso natural, com chegada controlada e picareta inicial, registraram K2 positivo a leste em ferro no piso 5 e cristal no piso 8. As outras sete aproximações ficaram sem entrada válida nessas duas sondagens. Isso não é medição de vão. A campanha fornece a prova N/E/W em seus percursos. Ainda faltam S/SE/SW/NE/NW de ferro/cristal, os quatro níveis para cada material, faixas contínuas, gesto livre e revisão em janela. Esta prova não fecha BL-007.08 nem altera BL-012.03.

## Escopo e reprodução

A execução foi sem janela, a 60 Hz, com cena principal e controlador candidato em projeto separado. A família de animação reproduz a campanha candidata de `01e4dbc9`. A cópia congelou `scripts/mining_frame_family.gd` e `scripts/mining_frame_northeast_reach.gd` nos hashes daquele teste. O leitor, o contato, o controlador de mineração e as fontes assinadas não foram editados. Os cinco perfis foram carregados pelo mesmo instalador candidato. O manifesto desta pasta aponta para as três definições testadas, byte por byte, em caminhos canônicos.

Durante a execução, a fonte de leitura de `run_candidate_campaign01.py` mudou de `638f66a5…` para `6d9e87a6…` no projeto principal. O Godot não executa esse gerador. Os bytes históricos de `01e4dbc9` foram repostos somente na cópia antes da verificação final. A checagem de pinos de runtime e arte coincidiu antes e depois. O ZIP retém as duas tentativas descartadas de pedra. A primeira herdava a trava de caminhada exclusiva da mina. A segunda recusou o gerador com hash diferente antes de abrir a cena.

Para carregar os mesmos registros na próxima campanha candidata, use o argumento `--surface-manifest docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/fixture_surfaces01.json` em `docs/evidence/e1_mining_progression_20261112/run_candidate_campaign01.py`, com uma saída nova em `test-results`. O ZIP inclui as fontes privadas executadas, os logs completos e o recibo por golpe. Ele deve ser conferido em cópia isolada para preservar os pinos.

- [Manifesto pendente](fixture_surfaces01.json), SHA-256 `2dae0090fe384ae8d6bc630e5f737013b67c2b3a834953dca4037e3cbd969333`
- [Recibo por golpe](receipt01.json) e [pinos das três fontes](source_receipt01.json)
- [Prova nativa](native01.zip), 360546 bytes, SHA-256 `69bf026653075b29c80e37501210e811b4b3bcd2492561726b08425a9cc8d6e7`

## Cobre 1×1 e 2×2 no mesmo Save5

Um piso V2 privado gerou os dois tamanhos com a arte autoral. Dois golpes da picareta inicial nas células (30,12) e (29,12) atingiram a mesma reserva 2×2, com 2→1 HP, Salvar/Continuar e 1→0 HP. A quebra liberou as quatro células. O personagem caminhou por elas antes e depois de carregar, e os dois gestos no vazio ficaram sem custo ou marca. No mesmo piso, a picareta deixou o cobre 1×1 com 1 HP. O quarto controlador carregou esse HP parcial e a reserva 2×2 removida, com o mesmo layout, inventário e XP. Foram 574 verificações e três marcas testemunhadas pelo aço. A primeira extensão parou na checagem de tipo da variável do teste, antes de abrir o piso. [Recibo](mixed_floor01/receipt01.json) · [Relatórios e fontes](mixed_floor01/native01.zip)

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01'
python -B "$work/run_mixed_floor_save01.py" --godot $godot --output test-results/piso_misto_novo
python -B "$work/archive_mixed_floor_save01.py" test-results/piso_misto_novo test-results/piso_misto_laudo
~~~

