# Recorte de manga no impacto oeste

A posição de borda da célula (30, 11) pedia 3 px de deslocamento líquido para encostar a cabeça da picareta no cobre 2×2. O leitor anterior mantinha o limite de 2 px para evitar abrir a emenda da manga. O novo recorte altera 12 pixels na fonte de corpo e oito pixels visíveis na composição. A ferramenta continua rígida, as palmas conservam as pegas e os pés mantêm o registro. O leitor usa o recorte somente no quadro de contato oeste que acumula 3 px. [Fonte e âncoras](../../../../assets/art/action_v6/mining_frame_family_candidate01/west_cuff03/receipt01.json)

O gesto por teclado repetiu a posição de borda nos quatro níveis. A versão anterior causou dano sem marca. Com o recorte, a cabeça encostou e o efeito saiu em (987; 358,5) nos quatro níveis. A pedra perdeu a mesma vida na mesma célula, com um único custo de 4 de energia. Os três níveis melhorados quebraram a reserva e concederam a recompensa uma vez. Os pontos vizinhos com 1 e 2 px continuaram usando o corpo original e produziram os mesmos impactos. As vinte sessões passaram em quarenta gestos e 5.010 verificações, incluindo cancelamento e Continuar.

As capturas da inicial e da lunar passaram em 124 quadros focados. Na inicial a pedra permanece visível após o golpe. A lunar a quebra no quadro de contato. [Prancha 2×](native01/oeste_costura_2x.png) · [Recibo](native01/receipt01.json) · [Laudos e originais](native01/native_west_cuff01.zip)

O ensaio continua restrito a essa reserva de cobre e às posições medidas. A matriz de aproximação, os demais tamanhos e materiais e a ativação da família completa seguem em BL-007.08.

## Reprodução

Com a textura importada e o console do Godot em $godot, execute na pasta principal. Use saídas novas.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/west_gap03'
python -B "$work/run_west_gap03.py" --godot $godot --output test-results/e1_west_cuff_native01
python -B "$work/run_west_gap03.py" --godot $godot --output test-results/e1_west_cuff_visual01 --modes seam_cuff --materials starter --gpu
python -B "$work/run_west_gap03.py" --godot $godot --output test-results/e1_west_cuff_visual02 --modes seam_cuff --materials lunar --gpu
python -B "$work/archive_west_gap03.py" test-results test-results/e1_west_cuff_archive_new
~~~
