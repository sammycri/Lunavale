# BL-011.05 — cobre, ferro e lunar na mineração noroeste

A revisão usa a inclinação diagonal do piloto inicial e as texturas de produção próprias de cada picareta. A auditoria confere as cinco vistas da animação noroeste, as posições das mãos, as divisões de camadas e os 65 pixels nativos da cabeça no quadro de impacto. A geometria e a alfa coincidem nos quatro materiais. Cada atlas tem assinatura e paleta próprias. A faixa de alcance e a autoridade da célula permanecem as do piloto. [Piloto inicial](../README.md) · [Auditoria dos atlas](nw_tier_geometry01.json)

| Prova privada a 60 Hz | Resultado |
| --- | --- |
| Aproximações nas reservas 1×1 e 2×2 | 1.233 posições pareadas com a picareta inicial, com 288 admissões e 945 posições livres. As células, os pés, a colisão, a posição da ferramenta e a classificação de contato coincidiram. |
| Espaço nas faixas −7 e +7 px e nos controles | 72 gestos reais, 2.016 quadros e 37.242 verificações. Os 36 acertos tocaram com aço visível e uma marca, enquanto os 36 gestos livres conservaram a separação da pedra. |
| Compra e uso das melhorias | Cobre, ferro e lunar capturaram forças 2, 3 e 4. Cada acerto custou 4 de energia, esgotou o minério de HP 2, liberou a reserva e concedeu um cobre e oito XP. Gestos livres preservaram vida, energia e inventário. |
| Golpes nas duas posições críticas da faixa −7 | Os vãos de 4,47 px no 1×1 e 7,28 px no 2×2 fecharam nos três níveis, com a mesma célula, posição dos pés e marca do piloto inicial. |

O ensaio seguiu o caminho real de compra de cada melhoria em uma história isolada. Os relatórios registram o atlas capturado em cada gesto, a força efetiva, o ponto do efeito e os dados de ocupação. O recorte cobre as seis trajetórias por tamanho obtidas dos dois deslocamentos da bancada. A avaliação gráfica do ciclo e a publicação seguem pendentes. O Main, o projeto, os atlas e os ponteiros de produção mantiveram suas assinaturas. [Recibo nativo](native_northwest_tiers01.json) · [Laudos completos](native_northwest_tiers01.zip)

## Reprodução

Execute na pasta original com as texturas já importadas. Use o Godot 4.7.2 de console em $godot e um diretório de saída novo.

~~~powershell
$work = 'docs/evidence/e1_mining_published_four_20261111/northwest_shared01/branch02/tiers01'
python -B "$work/audit_nw_tiers01.py"
python -B "$work/prepare_tiers01.py"
python -B "$work/run_tiers01.py" --godot $godot --output test-results/e1_northwest_tiers_replay01
~~~
