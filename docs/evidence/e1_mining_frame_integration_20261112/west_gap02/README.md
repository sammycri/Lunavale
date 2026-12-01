# Folga oeste no leitor real

O perfil candidato `west_variants02.json` permite uma segunda tentativa de contato, limitada a 2 px líquidos. Esta bancada carrega o perfil pelo leitor real e usa os callbacks do controlador combinado de oito vistas. O `Main` do ensaio é cópia literal do combinado. O modo `gap` carrega o perfil anterior como controle.

| Pés por teclado | Perfil | Resultado a 60 Hz |
| --- | --- | --- |
| (1010,901611, 357,125) | 01 | Dano e custo normais, sem marca, nos quatro níveis |
| (1010,901611, 357,125) | 02 | Correção de −2 px e marca em (987, 358,5), nos quatro níveis |
| (1010,625, 357,125) | 02 | Correção de −1 px e marca em (987, 358,5), inicial |
| (1010,901611, 367,106689) | 02 | Correção de −1 px e marca em (987, 361,5), inicial |
| (1011,989990, 357,125) | 02 | O alinhamento inicial já usa −1 px. A guarda rejeita 3 px líquidos. O golpe ainda causa dano sem marca, inicial |

Todos os acertos selecionaram a célula (30, 11) da mesma reserva de cobre 2×2 no piso gerado com seed 82424. Cada sessão também executou o gesto livre a partir de (1012,125, 357,125). Ele selecionou (31, 11), preservou 2 HP e custou zero. O teste verificou os quatro comandos K2, incluindo pés, camada de apoio, palmas, duas partes da picareta, rotação e atlas do nível. Cancelamento e Continuar conservaram o resultado de HP e recompensa.

Foram 11 sessões, 22 gestos e 2.720 verificações. A primeira tentativa do perfil 02 parou antes de qualquer gesto. O leitor corrigido aceita o valor numérico vindo do JSON. Uma execução de costura aguardou a captura gráfica e foi repetida em saída própria. [Recibo](native01/receipt01.json) · [Laudos e fontes](native01/native_west_gap02.zip)

A costura continua sendo contraprova nativa de BL-007.08. A regra de 2 px evita ampliar o desencaixe da manga. A inspeção raster no ponto encontrou contato com avanço líquido de −2 px e giro adicional de +2°, com distância calculada de aproximadamente 1,04 px na segunda pega. Os giros adjacentes de +1° e +3° mantiveram a folga. Esse diagnóstico precisa de faixa e movimento antes de virar ajuste. Nenhum seletor de produção foi alterado pela bancada.

## Reprodução

Use a árvore assinada pelo manifesto do ensaio, com o controlador combinado materializado. Escolha saídas novas. Para captura gráfica, selecione um modo e um material por execução.

```powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/west_gap02'
python -B "$work/run_west_gap02.py" --godot $godot --output test-results/west_reader_starter_new --modes gap fixed adjacent archived seam --materials starter
python -B "$work/run_west_gap02.py" --godot $godot --output test-results/west_reader_upgrades_new --modes gap fixed --materials copper iron lunar
python -B "$work/run_west_gap02.py" --godot $godot --output test-results/west_reader_visual_new --modes fixed --materials lunar --gpu
```
