# Percurso conjunto dos níveis de picareta

A bancada equipa uma picareta pelo método de compra do jogo, com os insumos concedidos no progresso isolado. Uma sessão usa o mesmo Main, o mesmo World e o mesmo primeiro piso gerado da Mina da Aurora. O personagem caminha por input a uma posição de gesto livre e avança até a célula admitida, antes do golpe por teclado.

Cada ordem usa oito reservas diferentes porque cobre, ferro e lunar quebram uma reserva intacta de cobre no primeiro acerto. As duas ordens trocam os tamanhos onde o piso oferece reservas compatíveis. O ensaio abrange 1×1 e 2×2, com as proporções e os materiais já assinados de cada direção. O nível inicial serve de controle nas mesmas rotas.

A preparação confere os manifestos das camadas sudoeste e sudeste antes de anexá-las ao controlador das oito vistas. No contato, a bancada exige a cabeça do nível equipado, a marca junto ao contorno do minério e uma transação com célula, HP, energia e recompensa coerentes com o golpe. No gesto livre, a cabeça deve permanecer separada do minério no instante de contato, e o jogo não cobra energia. O teste também verifica as poses intermediárias sul, o preparo nordeste e o recolhimento noroeste nas duas ordens.

As duas ordens passaram a 60 Hz. Foram 128 gestos, 10.708 verificações, 64 acertos, 64 gestos livres e 48 quebras. O golpe sul de cobre já tinha HP 2→0, custo 4, um minério, oito XP e contato. A primeira bancada omitiu esse efeito do relatório combinado dos níveis melhorados. O sucessor inclui o evento sul no mesmo instante do acerto. A rota padrão mudou a ordem das mesmas reservas para completar a sessão inicial com os inimigos ativos. [Matriz nativa](native_joint_all_tiers01.json) · [Originais](native_joint_all_tiers01.zip) · [Contraprova sul](south_event_counterexample01.json)

A [revisão em janela com o aviso](notice01/README.md) conferiu os quatro níveis e as oito direções no percurso padrão. Foram 1.984 quadros e 24 avisos das quebras. A amostra leste mostrou a barra sobre o herói. Um [ensaio focal](notice01/bars01/README.md) confirmou a correção em janela.

A [repetição das duas ordens](rates01/README.md) passou com os quatro níveis também a 30 e 144 Hz. A frequência muda no gesto e na recuperação. A caminhada por teclado até cada posição é repetida a 60 Hz. A [auditoria da integração](production_transition01.md) registra a migração para o catálogo e o controlador de produção.

## Reprodução

A partir da pasta principal do Lunavale, defina `$godot` para o executável do Godot e execute:

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/all01/tiers01'
python -B "$work/run_joint_all_tiers01.py" --godot $godot --output test-results/e1_joint_all_tiers_novo
~~~

`--materials`, `--routes` e `--direction` limitam a bancada para isolar uma contraprova. `--gpu` faz capturas em janela a 60 Hz e executa uma sessão de cada vez. O seletor da família normal não é trocado.
