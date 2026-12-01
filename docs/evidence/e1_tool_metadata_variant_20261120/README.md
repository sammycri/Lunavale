# Variante de regador pelos metadados

O mesmo Main de produção carregou primeiro o regador de cobre publicado e,
em outro processo, uma variante diagnóstica verde-azulada. A variante troca
oito atlas importados pelo Godot e 16 projeções da ferramenta no perfil Water32.
Corpos, relógios, pontos de encaixe, escala, regiões e fluxo são compartilhados.

O comparador conferiu os 100 quadros preparados nas oito direções. Os 564
comandos de corpo ficaram idênticos. Nos 68 quadros em que o regador é desenhado,
mudou somente o caminho da textura da ferramenta. Em cada sessão, oito regas
por teclado preservaram alvo e nível durante a troca de slot. Cada ação
molhou o tile uma vez, gerou uma marca e consumiu 3 pontos de energia.

Uma terceira abertura removeu a vista sudoeste do perfil privado. O Main
registrou `family_schema:eight_views`. O input capturou o intento de regar, e
o apresentador recusou a pose no lugar de recuperar um gesto genérico.
O ponteiro e o executável do jogo normal permaneceram iguais. Os três saves
temporários foram restaurados. [Recibo](receipt01.json) ·
[Resultados nativos](native_receipt01.json.gz)

A variante é uma prova de substituição de visual do tier cobre existente.
A [campanha de mineração](../e1_mining_progression_20261112/candidate_five_surfaces01/receipt01.json)
e o [percurso das sete ferramentas](../e1_joint_tool_route_20261112/README.md)
cobrem os controles restantes de campanha e famílias no controlador.

## Reprodução

Em uma cópia privada da cena original, o [gerador](build_variant01.py) cria os
oito PNGs e o perfil. Importe os PNGs pelo Godot na mesma localização `res://`;
instale o ponteiro privado da variante e execute
[`watering_metadata01.gd.txt`](watering_metadata01.gd.txt) como `watering_metadata01.gd` na raiz do espelho. Execute com `--headless --script`.
Repita antes da troca para obter o controle. Para a contraprova, remova
`down_left` de `actors.hero.families.watering.directions`, recalcule o hash
do perfil no ponteiro privado e use `LUNAVALE_WATER_MISSING=1`. As alterações
de fonte da variante são rastreadas no [mapa](metadata_variant_map01.json).
