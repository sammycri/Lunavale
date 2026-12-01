# Diagnóstico K2 nordeste 1×1 na candidata conjunta

A análise usa os relatórios nativos de `e1-combined-mining-a` arquivados na [candidata de leste, sudoeste e visada](../../combined01/README.md). A sonda offline recompõe os pixels assinados da cabeça no K2/140 ms, a máscara do minério e a ocultação do corpo em escala nativa. As 72 contagens de metal visível e as 72 distâncias coincidem exatamente com o Godot. Os casos são 18 posturas em quatro níveis, todos na camada −10, em duas faixas. A ferramenta está visível e separada do minério em cada caso.

| Material | Faixa −7 | Faixa 0 | Maior distância |
| --- | ---: | ---: | ---: |
| Pedra | 4 | 12 | 4,243 px |
| Cobre | 4 | 12 | 5,000 px |
| Ferro | 12 | 16 | 7,071 px |
| Cristal | 0 | 12 | 5,000 px |

O maior vão aparece no primeiro ponto admitido do ferro da célula (15,14) no piso 5, pés (457,70984; 492,54016). O pixel mais próximo da cabeça é (479,470) e o da superfície é (485,464). O jogador alcançou a célula normalmente. A sonda mantém essa célula como limite e exige sobreposição ou borda em um ponto dentro dela.

A busca de rotação isolada encontrou contato para quatro posturas. O ajuste de ferramenta sobre o corpo existente deixou oito posturas sem opção com duas pegas registradas. Quando o tronco superior acompanha o pivô rígido e o movimento diminui até a sola, surgem opções para as dezoito. Os mesmos ajustes foram conferidos nos quatro materiais da picareta, com 72/72 marcas simuladas dentro da célula e pelo menos três pixels de pele por pega. O pior ferro pede deslocamento de (+5,−6) px, sem giro, e mantém 8 e 12 pixels de pega no raster.

O deslocamento do pior ferro é de 7,81 px. O maior aumento previsto de trajeto de K1 a K2 é 1,24 px nas opções de cobre. Se K3 continuar com a pose de origem, o trajeto de recuperação aumenta até 6,39 px no ferro. Um piloto de impacto precisa registrar o tronco e desenhar esse recolhimento. O diagnóstico isolou K2 e não alterou a preparação, mira, relógio, recursos ou tamanho. A verificação dos ajustes foi offline e nenhuma opção foi aplicada ao jogo.

## Reprodução

Rode da raiz do projeto com NumPy e Pillow disponíveis. O primeiro comando lê o ZIP assinado da candidata conjunta e exige que o raster reproduza os 72 resultados nativos.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_diagnosis01'
python -B "$work/diagnose_ne_k2_01.py" --output test-results/ne_k2_reproduction
python -B "$work/verify_ne_k2_options01.py" --results test-results/ne_k2_reproduction
~~~

- [Células, pés, vãos e busca](ne_k2_diagnosis01.json)
- [Ajustes simulados e deltas de recuperação nos quatro níveis](ne_k2_variants01.json)

