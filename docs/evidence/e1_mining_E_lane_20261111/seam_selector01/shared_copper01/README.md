# Mesma arte de cobre nas aproximações leste e oeste

O oeste usou as duas texturas de cobre 1×1 e 2×2 já medidas no piloto leste. A picareta inicial usou a pose com os pés apoiados. A bancada percorreu as posições com input no piso gerado e comparou a célula escolhida e o contorno da pedra com os controles arquivados.

Nas 197 posições a 60 Hz, as 57 seleções tiveram contato entre a cabeça da picareta e a pedra. As 140 posições sem seleção ficaram sem contato. Dois golpes junto à colisão do cobre 2×2, um em cada fileira, causaram dano e custaram quatro de energia por golpe. Os testes somaram 3.972 verificações. [Relatório](receipt01.json) · [Registros completos](native_shared_copper01.zip)

A varredura cobre a picareta inicial. Um segundo ensaio usou as mesmas duas texturas com os quatro níveis de picareta a oeste. Os 36 casos passaram com 24 contatos, incluindo 18 depleções. A matriz confirmou as mesmas posições dos pés, células, apoios e transações da versão anterior do piloto oeste. Os ensaios foram feitos sem janela. O aceite gráfico da composição completa continua em aberto. [Matriz oeste com arte comum](../west_contact_pilot01/continuous01/planted01/tiers01/shared01/native_west_shared_tiers01.json)

## Reprodução

Materialize as fontes de teste do [piloto oeste](../west_contact_pilot01/README.md) e do [apoio plantado](../west_contact_pilot01/continuous01/planted01/README.md) com os hashes registrados. Use a cena normal da versão com sinalização da Mina da Aurora e uma saída inédita. O comando abaixo usa as texturas de cobre do piloto leste já importadas.

```powershell
python -B docs/evidence/e1_mining_E_lane_20261111/seam_selector01/shared_copper01/run_shared_copper01.py --godot $godot --output res://test-results/cobre-compartilhado-novo
```
