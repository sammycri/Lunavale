# BL-007.08 — sudeste no cobre 2×2 em duas sementes adicionais

A bancada repetiu 568 posições por teclado nas sementes de mundo 82424 e 84418, no piso 1, com o [cálculo de marca limitado à célula](../../../bundle01/materials01/angles01/seed_sweep01/cell_mark01/README.md). Todos os 56 vãos iniciais estavam na célula superior esquerda da reserva `ore:1:1:false:1`. Nenhum desses 56 tinha testemunho restrito à célula. As posturas nas duas sementes são equivalentes após a translação de 608 px no X e 224 px no Y.

## Ajuste com a manga assinada

Na faixa −3,25, passo 11, a picareta e as palmas avançam (+4,+6) em K2 com a manga esquerda já assinada. O teste exige o gume e a marca dentro da célula capturada. A preparação conserva a meia extensão do alcance esquerdo anterior, e a recolha conserva (+4,+1) no começo de K3. A candidata só tenta esse alcance depois dos ajustes anteriores, para a assinatura de cobre 2×2 e na célula superior esquerda.

As oito ações completadas por teclado produziram uma marca interna, com um evento e 4 de energia. Nas duas sementes, as marcas são (777,5; 495) na célula (24,15) e (169,5; 271) na célula (5,8). Os 120 estados raster das correções mantiveram a ligação mínima de 2 px entre cada palma e o corpo. A ferramenta ficou sem sobreposição visível antes de 190 ms.

## Posturas retidas

A sonda testou deslocamentos inteiros de −1 a +12 em ambos os eixos, até √145 px de extensão, com corpo original e as duas mangas assinadas. As tentativas exigiram testemunho no quadrado selecionado. A tabela resume os seis apoios que permanecem com vão em cada semente, nos quatro níveis. O campo «palmas» mostra a melhor ligação encontrada em uma tentativa que chega à pedra. Zero indica ausência de sobreposição raster para aquela palma.

| Faixa e passo | Pés em 82424 (célula 24,15) | Pés em 84418 (célula 5,8) | Vão em K2 | Deslocamento de referência e palmas |
| --- | --- | --- | --- | --- |
| −3,25 / 9 | (742,630; 470,380) | (134,629; 246,379) | 9,85 px | (+4,+9), 0/0 px |
| −3,25 / 10 | (743,949; 471,699) | (135,949; 247,699) | 8,06 px | (+4,+7), 0/1 px |
| 0 / 12 | (738,589; 471,089) | (130,589; 247,089) | 12,04 px | (+8,+9), ao menos uma palma sem ligação |
| 0 / 13 | (739,909; 472,409) | (131,909; 248,409) | 9,22 px | (+6,+7), ao menos uma palma sem ligação |
| 0 / 14 | (741,229; 473,729) | (133,229; 249,729) | 7,81 px | (+5,+6), 1/5 px com a manga esquerda |
| +3,25 / 14 | (738,979; 475,979) | (130,979; 251,979) | 7,81 px | (+6,+5), ao menos uma palma sem ligação |

As 48 posições retidas exigem revisão da pose para alcançar a pedra com a empunhadura preservada. O centro passo 14 já aponta uma emenda curta para a palma menor. Os casos de maior distância pedem alcance e recorte próprios. O recibo guarda a origem, célula, gume, comandos completos de K2 e a tentativa que chega à pedra com a melhor ligação. [Recibo](receipt01.json)

## Controles

As duas sementes preservaram os 512 contatos anteriores. Nas três taxas de 30, 60 e 144 Hz, a comparação preservou os 2.688 registros sudeste 1×1 do piloto de 144 Hz. Os oito replays do cobre 2×2 anterior preservaram os 1.080 registros e oito transações. O módulo candidato substitui só o leitor sudeste da cópia. A marca limitada à célula é a mesma de `cell_mark01`. O projeto compartilhado permaneceu intacto. [Relatórios brutos](native01.zip)

## Reprodução

Na raiz, com Godot de console e texturas já importadas:

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_large01'
python -B "$work/run_seed_se_large01.py" --godot $godot --output test-results/e1_se_seed_large_scout01
python -B "$work/run_seed_se_large01.py" --godot $godot --output test-results/e1_se_seed_large_pilot01 --candidate "$work/candidate06.gd.txt"
~~~

O executor utiliza os planos assinados no projeto privado de `cell_mark01`. Os controles anteriores podem ser repetidos com os executores da [matriz de taxas](../rates01/README.md) e das [duas faces 2×2](../../large02/README.md), sempre em cópia. O comparador `archive_seed_se_large01.py` recebe as saídas da sonda, do piloto e dos controles.
