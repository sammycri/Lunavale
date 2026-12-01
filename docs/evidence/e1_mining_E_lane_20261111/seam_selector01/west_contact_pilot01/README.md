# Piloto oeste de contorno e registro no impacto

A [recomposição](../art_contact_envelope01.py) leu 794 passos do motor. Reproduziu a distância exata entre aço e minério nos 782 passos arquivados e nos 12 pares. No oeste, o primeiro par pequeno e o primeiro passo admitido `west_single_1x1_60_y+5` usam a mesma máscara desenhada com o mesmo minério. A posição contínua da ponta é 448,254 no primeiro e 447,955 no segundo. A máscara idêntica vê os mesmos texels em ambos. Um corte no minério que apague o pré-toque desse par também apaga o primeiro toque admitido. [Máscaras e contraprovas](../art_contact_envelope01.json)

O piloto recua a face direita das duas pedras em poucos texels e recontorna a nova borda com o tom original `#292d2c`. No 2×2 também fecha uma lacuna no plano inferior esquerdo. Os PNGs conservam seus tamanhos, veios de cobre, base e âncoras. A largura opaca da pedra pequena diminui de 32 para 31 texels. O 2×2 mantém a área delimitadora original. As variantes são marcadas como fixtures pendentes. [Prancha em 1× e 3×](preview01.png) · [Texels, variantes e hashes](west_contact_pilot01.json)

O [protótipo de registro](../render_lattice_policy01.gd.txt) recebe a célula calculada pelo perfil existente. No K2 oeste, quando a ponta arredondada cai em outra coluna, ele move os comandos de corpo, palmas e ferramenta juntos em 1 px na horizontal. A posição real dos pés, o alcance da célula inteira e as fases permanecem intactos. O único passo dos 197 recortes oeste que pede translação é o `1×1/y+5` no passo 15. O erro da palma principal fica em 0,2881 px e o da secundária em 0,2105 px antes e depois. A distância visual da ponta ao ponto contínuo nesse quadro vai de 0,421 para 0,604 px. K1 e K3 usam as poses anteriores. A entrada e a saída desse quadro ainda precisam de captura em movimento para verificar continuidade de apoio, fluência e oclusão.

O piloto muda seis classificações entre 794 observações. Resolve os três pré-toques do par pequeno oeste, o pré-toque do passo 14 em `1×1/y+5`, o do passo 15 em `2×2 inferior/y−5` e o vão leste `2×2 inferior/y+15,75` no passo 15. O replay mantém contato em todos os passos já admitidos com toque e termina com zero vãos e zero pré-toques nos 197 pontos oeste. No leste, os 11 desencontros do pequeno, nove pré-toques e dois vãos do 2×2 nos holdouts, um pré-toque de controle e o último par do 2×2 continuam abertos. A troca de contorno sozinha também é insuficiente no leste porque as máscaras dos pares de −10,25 e −9,75 podem ser iguais em lados opostos da seleção. [Resultados por posição](west_contact_pilot01.json)

## Reteste no motor

Execute `python -B docs/evidence/e1_mining_E_lane_20261111/seam_selector01/build_west_lattice_native01.py` e materialize os quatro nomes em `tests/` conforme o [manifesto](../west_lattice_native_sources01.json). Use `tools/run_scoped_candidate.py` em modo headless e saída nova para cada execução, com `-- --only-60`. Importe os dois PNGs privados quando o checkout precisar. O controlador e o scanner já pinam os PNGs, o perfil, o recibo e os arquivos de posição originais. As bancadas base devem estar materializadas como no reteste anterior de cobre bilateral.

| Teste | `VIEW` | `WEST_ROW` | `FOOTPRINT` |
| --- | --- | --- | --- |
| `test_mining_west_lattice_scan01.gd` | `left` | `single` | `1x1` |
| `test_mining_west_lattice_scan01.gd` | `left` | `top` | `2x2` |
| `test_mining_west_lattice_scan01.gd` | `left` | `bottom` | `2x2` |
| `test_mining_west_lattice_paired01.gd` | `left` | `single` | `1x1` |
| `test_mining_west_lattice_paired01.gd` | `left` | `top` | `2x2` |

As variáveis têm o prefixo `LUNAVALE_MINING_REVIEW_`. O scanner verifica a mesma célula, admissão e posição a cada passo, mede a translação prevista e repete os golpes por Espaço junto às duas colisões do cobre 2×2. O pareado confere que os seis recortes mantêm as transformações arquivadas, medindo o contato com os novos PNGs. A comparação de arte e o cálculo da posição foram executados offline. Os dois testes nativos e o movimento completo estão pendentes.

A prova nativa passou nas três varreduras e nas duas aproximações pareadas, com 197 posições a 60 Hz e dois golpes reais junto à colisão. Cada golpe baixou o HP de 2 para 1, custou 4 de energia e produziu um efeito. O primeiro ensaio pareado comparou inteiros de célula com números decodificados do JSON. O sucessor compara os mesmos componentes como inteiros e preserva os controles de pés, pose, ocupação e contato. A revisão agora precisa examinar o ciclo em movimento e a borda leste. [Recibo](native_west_contact01.json) · [Originais](native_west_contact01.zip)
