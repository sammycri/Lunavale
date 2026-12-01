# Impacto de mineração a leste na borda sul

A faixa +7 do percurso deixa os pés a 3,75 px abaixo do fim da célula selecionada. Nessa posição, a regra de leste escolhe a pose alta. Em K2, a cabeça da picareta ficava baixa e à esquerda da primeira superfície visível. Os conjuntos e1-b e e1-d reproduziram os mesmos vãos nos quatro níveis. As faixas −7 e 0 continuaram com contato.

O piloto aplica uma rotação de −22° ao redor da empunhadura já registrada, somente no K2/140 ms da pose alta a leste. A seleção existente deve ter admitido a célula de uma reserva 1×1 e os pés devem estar na linha logo ao sul. A ferramenta continua rígida, com os dois recortes e a mesma origem. Os pixels de madeira cobertos pelas duas áreas da palma passaram de 10/9 para 12/13 ou de 9/11 para 10/13, de acordo com a posição subpixel. O módulo usa as texturas existentes. O observador recebe a rotação efetiva do aço e limita a marca à célula congelada.

| Superfície | Vãos reparados | Impactos com contato | Transações verificadas |
| --- | ---: | ---: | ---: |
| Cobre 1×1 | 16 | 76/76 | 4 |
| Ferro 1×1 | 20 | 76/76 | 4 |
| Cristal 1×1 | 16 | 76/76 | 4 |
| Pedra 1×1 | 12 | 76/76 | 4 |
| Cobre 2×2 | 0 | 64/64 | — |

Os 80 impactos da faixa +7 têm 76 sobreposições e quatro contatos de aresta. A bancada chegou à faixa com teclado a 60 Hz e conferiu o alvo, os passos, a posição, o primeiro bloqueio e a linha de visão contra e1-d. Os 224 impactos das outras duas faixas preservaram o ponto da marca. Os 64 acertos de cobre 2×2 repetiram os apoios e as células do arquivo joint03 no gerador V2. As 16 transações pagas debitam 4 de energia, aplicam o dano original uma vez e produzem uma marca no contato, com recompensa e experiência nos casos de quebra.

A prova compara 19 instantes do gesto por posição. K0, K1, K3 e o repouso preservam integralmente os comandos. Nas amostras 1×1 corrigidas, o centro do aço visível percorre entre 1,65 e 1,68 px de K2 a K3, ante 7,53 a 7,56 px na base. A cabeça continua encostada durante o quadro de impacto até 179 ms, e o recolhimento começa no quadro original de 180 ms. A prancha foi composta das camadas no raster de CPU com ampliação por vizinho mais próximo.

O ensaio adicional projetou 12.288 posições em quartos de pixel na faixa geométrica da borda. Houve 3.612 contatos novos, zero contatos anteriores perdidos e 492 posições sem contato. As 492 ficam no lado direito do intervalo projetado, com x local entre 12,25 e 14,25, conforme o material. Essas posições ainda precisam de verificação de colisão, percurso e alcançabilidade. O piloto está restrito à cópia privada. A [candidata conjunta](../../bundle01/materials01/angles01/combined01/README.md) repetiu as faixas e os 64 impactos do cobre 2×2. A revisão leste em janela permanece pendente.

## Integração

O módulo recebe a geometria e a célula congelada e devolve o limite visual. A chamada vem de `_freeze_mining_follow` para `"right"` depois da admissão. O leitor chama `_follow_pose("right", cell)` antes de registrar o limite e aplica o módulo somente em `frame.start_ms == 140`. O observador do efeito usa `prepared.contact_head` com a rotação efetiva. O caminho de alcance e a seleção de célula ficam no `mining_cell_selector.gd` existente. [Módulo](east_corridor01.gd.txt) · [Preparo da cópia privada](run_east_corridor01.py)

- [Recibo, pinos e resultados](receipt01.json)
- [Prancha de preparação, impacto e recolhimento](leste_impacto_retorno01.png)
- [Fonte materializada e relatórios nativos](native_east_corridor01.zip)

## Reprodução

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/east01/corridor01'
python -B "$work/audit_east_corridor01.py" --output test-results/leste_cpu_novo.json
python -B "$work/run_east_corridor01.py" --godot $godot --output test-results/leste_privado_novo
python -B "$work/archive_east_corridor01.py" test-results/leste_privado_novo test-results/leste_cpu_novo.json test-results/leste_laudo_novo
~~~

O comparador usa os relatórios e1-d e o arquivo assinado joint03. A primeira montagem da bancada tentou encontrar as reservas 2×2 na geração de 1×1 e encontrou zero percursos. A repetição seleciona o gerador V2 e verifica que a célula (17,4) pertence à reserva 2×2 ancorada em (17,3). A transação florestal usa o mesmo HP padrão da rotina de mineração quando a pedra não declara HP.

