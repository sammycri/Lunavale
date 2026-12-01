# Integração da barra e do aviso de mineração

A proposta reaproveita `CombatFeedbackLayout` e mantém a rota da espada com sua instância atual. A picareta tem uma instância própria para funcionar sem perfil de picareta e sem instância da espada. A barra acompanha o inimigo durante a aproximação e a recuperação. A preparação bloqueia a silhueta atual e as marcas de contato. O texto de recompensa usa a mesma partícula nativa criada na quebra, reserva uma faixa de mundo ou ocupa um cartão na área segura da HUD. As barras e os números já colocados entram primeiro no cálculo do aviso.

O [patch reversível](production01.patch.txt) foi preparado sobre `scripts/main.gd` de SHA-256 `74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26`. Em uma cópia isolada com os atributos do repositório, a aplicação criou o módulo e alterou o Main para `a1103581`. A reversão restaurou os bytes originais e removeu o módulo. [Registro da aplicação e reversão](native01/roundtrip01.json)

## Pontos de integração

- `_ready` instala a camada de cartões.
- `resolve_resource_hit` marca a partícula de minério criada na quebra, usando o identificador, a posição e os limites do quadro atual.
- O avanço já existente da partícula segura apenas o relógio de um aviso aguardando espaço na fila.
- `_draw` prepara o layout das barras, desenha os inimigos e usa os bloqueios resultantes para posicionar os avisos.
- `mining_feedback_pose(motion)` é o ponto de ligação opcional. O retorno é `{"valid": true, "commands": pose.commands, "texture": resolver}`, com o resolvedor da mesma arte desenhada. Sem pose preparada, a seleção da picareta usa a silhueta comum. Durante um gesto legado, usa uma área conservadora que também cobre a ferramenta.

## Prova

O teste headless abriu o `main.tscn` real com os controladores original e preparado, em progresso privado. Fixou a posição relativa entre o herói e um slime real gerado no primeiro piso e selecionou as ferramentas com eventos de teclado. Com a instância de espada desativada na bancada e sem gesto de picareta preparado, a posição anterior sobrepunha a silhueta. A barra mudou 49 px, ficou abaixo do slime e permaneceu inteira na área segura. Depois, Espaço acionou a pose publicada, com quatro comandos e três retângulos opacos, e a barra permaneceu livre.

A bancada chamou as mesmas duas transações nativas de cobre em ambos os controladores. O primeiro golpe deixou 1 HP sem criar aviso. A quebra entregou +1 cobre, 8 XP e a mesma partícula de 1,2 s. Os dois golpes consumiram 8 de energia e mantiveram as duas marcas. O cartão da candidata mostrou o texto original e o identificador da recompensa. As 22 verificações passaram e a sessão privada foi removida. [Laudo](native01/report01.json) · [Execução](native01/run_record01.json)

A prova de produção cobre o comportamento lógico. As capturas anteriores com a pilha privada de oito vistas validam o posicionamento no leste, enquanto a captura do patch exato e a regressão da cena de produção aguardam integração. [Captura leste anterior](../visual01/barra_leste_2x.png)

## Reprodução

Execute na raiz original com o console do Godot em `$godot`.

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/all01/tiers01/notice01/bars01/production01'
python -B "$work/prepare_mining_feedback_production01.py" --prepare-replay
git apply --check "$work/production01.patch.txt"
python -B tools/run_scoped_candidate.py --godot $godot --script res://tests/test_mining_feedback_production01.gd --mode headless --output res://test-results/e1_mining_feedback_replay01
~~~

O gerador monta a cópia de teste do controlador com o mesmo código da proposta, trocando apenas o caminho do módulo para `tests`. O Main normal continua com o hash original.

## Regressão de toque, espada e troca durante o golpe

O mesmo patch passou em 960×540 e 640×360, com margens assimétricas e o controle Usar ativo. O Main normal e o preparado receberam os mesmos eventos de toque, cliques emulados e trocas de slot por teclado. As posições da barra e da cifra de espada coincidiram. Cada toque emitiu um pressionamento e uma soltura.

A troca de espada para picareta durante a preparação preservou o contato da espada no quadro 8, com 14 de dano e custo de 5 de energia. A troca de picareta para espada preservou os dois contatos de mineração no quadro 9. O minério passou de 2 para 1 e depois 0 HP. Cada contato custou 4 de energia, e a quebra entregou um cobre e 8 XP. Nos dois tamanhos, o aviso ficou na faixa de mundo durante os 71 quadros de vida, inclusive 18 quadros com a cifra de espada ainda ativa. Todas as caixas ficaram livres dos controles reais de toque. Foram 2.114 verificações, com os resultados nativos idênticos ao controle. [Recibo](switch_replay01.json) · [Laudos e logs](switch_replay01.zip)

A contraprova em 640×360 com margens verticais de 28 e 24 px deixou a área segura com 308 px de altura. A câmera existente exige 320 px e deixa de acompanhar o herói nas duas versões. O laudo registra essa limitação. Na prova compacta válida, margens de 16 e 12 px deixaram 332 px de altura e a câmera seguiu normalmente.

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/all01/tiers01/notice01/bars01/production01'
python -B "$work/prepare_mining_feedback_production01.py" --prepare-replay
python -B tools/run_scoped_candidate.py --godot $godot --script res://tests/test_mining_feedback_switch01.gd --mode headless --output res://test-results/e1_mining_feedback_switch_regular_replay01
python -B tools/run_scoped_candidate.py --godot $godot --script res://tests/test_mining_feedback_switch01.gd --mode headless --output res://test-results/e1_mining_feedback_switch_compact_replay01 -- --compact
~~~
