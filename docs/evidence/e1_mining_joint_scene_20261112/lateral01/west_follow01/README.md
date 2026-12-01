# Continuação oeste de um pixel no impacto

O percurso padrão das oito vistas encontrou um golpe oeste de cobre comum 2×2 com a célula (30,11) admitida e o aço ainda a 1 px da crista. Os pés estavam em (1010,902; 367,1067), acima da faixa de controle oeste anterior. O golpe retirou o último HP, cobrou quatro de energia e entregou um cobre e oito XP. A marca não apareceu porque o aço estava fora do contorno da rocha.

O sucessor usa a pose oeste assinada e consulta a testemunha óptica já usada pelo efeito, com cache separado. Dentro do quadro de impacto, considera a extensão só para cobre comum 2×2 em uma célula já admitida. Conserva a pose quando o aço já toca a pedra. No caso de vão, tenta 1 px à esquerda na ferramenta e nas duas palmas juntas. Usa a nova pose apenas quando ela fecha a testemunha. O corpo base e o apoio ficam na posição original. A seleção, os pés, a colisão e a transação continuam determinados pelo jogo. O estado de apresentação mantém um resultado de avaliação por posição e registro de recurso.

## Contraprova da rota integrada

O [ensaio padrão de oito vistas](native_joint_west_same_stance01.json) repetiu a posição dos pés e os 16 gestos. Os 15 primeiros casos ficaram literalmente iguais. No acerto oeste, mudaram apenas o resultado óptico e a marca. O aço em (987,361) encontrou a borda da rocha em (986,361) e o efeito saiu de (987; 361,5). HP, energia, cobre, XP, pés e célula foram os mesmos do controle.

O primeiro lote focal de regressão encontrou erros de desenho nos níveis aprimorados quando o controlador noroeste repassava as outras vistas sem o argumento de cor. Os laudos lógicos passaram, mas o executor rejeitou corretamente as mensagens de erro. O adaptador de desenho foi corrigido na integração acima deste piloto. A segunda bancada fixou a cadeia rematerializada completa e passou as três rotas assinadas de cada nível. Os 36 casos e 27.132 verificações ficaram livres dos erros de desenho. Cada caso reproduziu literalmente o controle oeste, incluindo o quadro de impacto, o apoio, as células e a recompensa. [Recibo](native_joint_west_follow01.json) · [Relatórios](native_joint_west_follow01.zip) · [Contraprovas](native_joint_west_same_stance01.zip)

## Materialização e reprodução

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/lateral01/west_follow01'
python -B "$work/prepare_west_follow01.py" --parent res://tests/review_main_mining_joint_all01.gd --parent-sha256 e583a1e91175229d480c557fe7dd9c65d408143e7361b7e93faed6da6f2f38c3
python -B "$work/run_west_follow02.py" --godot $godot --output test-results/e1_joint_west_follow_replay01 --scope tiers --jobs 2
~~~

O corpo do adaptador está em `controller_body01.gd.txt`. O gerador aceita outro pai privado com o SHA assinado e um novo nome em `--name`. Sobre a cadeia atual, a classe `review_main_mining_joint_west_follow01.gd` tem SHA `2c5c4f726736b3a66382a59820b5dcd38c51946d2954e536df9f7022c9bc97b5`. A versão permanece privada.
