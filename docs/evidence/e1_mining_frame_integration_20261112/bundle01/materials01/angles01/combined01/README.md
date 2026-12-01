# Candidata conjunta de mineração

Esta cena privada reúne o [impacto leste na borda sul](../../../../east01/corridor01/README.md), o [alcance sudoeste 1×1](../southwest_reach01/README.md) e a [visada contínua de recursos](../sight_corner01/continuous01/README.md). O controlador mantém a mesma seleção da célula, a mesma caminhada e o mesmo relógio do golpe. A candidata usa os scripts derivados da bancada e os atlas existentes. O [primeiro atlas nordeste preparado para integração](../northeast_windup01/wrist_integration01/README.md) ficou retido pelos resultados da caminhada ampla.

A matriz repetiu as 384 aproximações, 7.696 posições por teclado e 384 gestos livres. O leste recuperou 64 contatos e o sudoeste recuperou outros 64. A visada contínua bloqueou oito permissões que atravessavam o ferro vizinho ao cristal. Quatro delas tinham contato visual e quatro tinham vão na versão anterior. Das 4.132 posições admitidas nesta candidata, 3.852 têm contato visível.

| Vista | Vãos visíveis restantes na matriz 1×1 |
|---|---:|
| Sudeste | 84 |
| Sul | 36 |
| Oeste | 24 |
| Noroeste | 64 |
| Nordeste | 72 |
| Total | 280 |

A visada foi confirmada com 12 gestos completos bloqueados e quatro golpes efetivos no passo seguinte, em todos os níveis. Os 64 impactos leste no cobre 2×2 repetiram as marcas e os quadros registrados. O ensaio do piso misto repetiu 604 verificações, com as mesmas cinco tentativas, o mesmo HP após Continuar e os mesmos depósitos removidos ou presentes em quatro instâncias da cena.

A campanha completou 18 capítulos, 12 pisos, 69 transações de mineração com marca, três melhorias e a recarga Save5. Os 69 registros de mineração, incluindo pés, célula, marca e débito, coincidem campo a campo com a [campanha da candidata anterior](../../../../../e1_mining_progression_20261112/candidate_five_surfaces01/receipt01.json).

A prova conjunta ocorreu a 60 Hz sem janela. Os impactos sudoeste e a preparação nordeste tiveram capturas próprias nas bancadas anteriores. BL-007.08 continua aberto pelos 280 vãos, pela preparação nordeste, pelos pontos fora das faixas e pela revisão conjunta em janela e nas demais taxas. O controlador, a visada e as animações desta rodada permanecem em ensaio privado.

[Recibo da comparação](native01/receipt01.json) · [Relatórios, pinos e cenas geradas](native01/native01.zip)

## Reprodução

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined01'
python -B "$work/run_combined_mining01.py" --godot $godot --output test-results/mina_conjunta
python -B "$work/run_combined_large01.py" --godot $godot --joined-run test-results/mina_conjunta --output test-results/mina_conjunta_grande
python -B "$work/archive_combined_mining01.py" test-results/mina_conjunta test-results/mina_conjunta_grande test-results/mina_conjunta_laudo
~~~
