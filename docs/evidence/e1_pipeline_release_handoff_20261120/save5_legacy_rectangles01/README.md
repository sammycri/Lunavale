# Compatibilidade do Save5 V2 com cobre retangular

O Main normal de `055227c7` (`cd3206d3`) criou o
[Save5 de teste](save5_copper_rectangles01.json) pelo botão Salvar. O gerador V2
recebeu as capacidades de cobre, ferro, cristal e pedra em 1×1, 2×1 e 1×2.
Cada repetição abriu os mesmos bytes pelo botão Continuar, selecionou uma
célula por caminhada e teclado, golpeou, salvou e abriu Continuar novamente.
Os dois runtimes usaram `game_state.gd` de SHA-256 idêntico.

| Reserva | Célula atingida | Main normal | Main selado `fbb2ba4` |
| --- | --- | --- | --- |
| Cobre 2×1 | (30,11) | 2→1 HP, 4 de energia, uma marca. Continuar recupera 1 HP. | 2→2 HP, 0 de energia, zero marcas. Continuar recupera 2 HP. |
| Cobre 1×2 | (17,4) | 2→1 HP, 4 de energia, uma marca. Continuar recupera 1 HP. | 2→2 HP, 0 de energia, zero marcas. Continuar recupera 2 HP. |

As duas células de cada reserva conservaram ID, ocupação, colisão e bloqueio
da navegação. O retículo e o gesto livre partiram do mesmo apoio nos dois
runtimes. A candidata ativou o marcador visual com
`missing_publication_surface:copper/2x1` ou `copper/1x2`.
O `mining_preview` terminou antes de admitir a reserva congelada.
[Comparação nativa e pinos](native_comparison01.json)

## Correção observada

O Main `13b15d81` repetiu o ensaio com o mesmo Save5. Nas duas reservas,
admitiu a célula, aplicou 2→1 HP, cobrou 4 pontos de energia e preservou 1 HP
depois de Salvar e Continuar. A marca única ficou no centro da célula
`(976,368)` para 2×1 e `(560,144)` para 1×2. ID, ocupação, colisão,
namespace e apoio coincidiram com o controle normal. O estado de imagem
continuou a informar que a superfície autoral da reserva estava ausente.
[Recibo da correção](native_retest_fixed01.json)

## Domínio da pedra

O V2 aceita a configuração de capacidades de pedra. Em 12 pisos do seed
82424, o elenco registrou 87 cobres, 117 ferros, 42 cristais e zero pedras.
O gerador copia as espécies do elenco V1 e seu validador rejeitou trocar
uma espécie de minério gerado por pedra. O Save5 representa o elenco
verificado e os deltas do jogador. A pedra retangular estudada como arte
em arena pertence a outro contrato. O V2 exige slot isolado no runtime
atual; a jornada pessoal usa V1.

## Reprodução

Use duas cópias privadas importadas, com os Main identificados acima.
Materialize [`save5_rect_compat01.gd.txt`](save5_rect_compat01.gd.txt)
como `tests/save5_rect_compat01.gd`. O runner usa `real_input_driver.gd`
e `scene_shutdown.gd` de `tests/`.

Execute o primeiro modo com a saída de fixture inédita. Execute o segundo
modo nas duas cópias com os mesmos bytes de entrada.

~~~powershell
& $godot --headless --path $baseline --script res://tests/save5_rect_compat01.gd -- write $fixture
& $godot --headless --path $baseline --script res://tests/save5_rect_compat01.gd -- replay $fixture
& $godot --headless --path $candidate --script res://tests/save5_rect_compat01.gd -- replay $fixture
~~~

O [runner da correção](save5_rect_compat02.gd.txt) acrescenta as coordenadas
da marca e verifica se ela fica no centro da célula escolhida. Materialize-o
em `tests/save5_rect_compat02.gd` na cópia de `13b15d81` e repita `replay`
com a mesma fixture.

O processo imprime a linha `SAVE5_RECT`. `performed` registra a execução
e a limpeza do ensaio. Cada `transacted` e `reload` mostra a compatibilidade
da respectiva reserva. Os slots são temporários.
