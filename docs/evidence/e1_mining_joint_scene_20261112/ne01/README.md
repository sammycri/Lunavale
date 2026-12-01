# Nordeste e norte no mesmo controlador

O adaptador acrescenta o contato e a preparação nordeste assinados sobre o controlador composto do norte. Usa a mesma tabela de cobre comum e os pontos metálicos do pai. Os ganchos de seleção, preparação, oclusão, efeito e desenho só tratam a direção nordeste e encaminham as demais ao pai. Os nomes auxiliares de desenho do nordeste são específicos da camada.

A prova headless percorreu NE 1×1, norte 2×2 e NE 2×2 com um único Main e um único World. Foram 6 ações, 888 eventos de entrada e 734 verificações. Os três balanços livres preservaram HP e energia. K0/K1 do nordeste mantiveram 38/39 pixels de cabeça visíveis e separados da pedra. O controle norte manteve 11 px de vão nas duas poses. Os três golpes aceitos consumiram 4 de energia, passaram HP 2→1 e deixaram uma marca cada. A troca de direção passou pelo retorno a repouso. [Recibo](native_ne_north_joint01.json) · [Laudo nativo](native_ne_north_joint01.zip)

A prova composta cobre a picareta inicial e as três rotas medidas. A validação anterior do nordeste com os três upgrades continua separada. Esta passagem não abriu janela, não alterou as fontes do norte nem publicou.

A variante que usa o minério id8 de 1×1, rota 1 e par 10, repetiu as seis ações com 734 verificações. No balanço livre, o contorno indicou (34, 15), com HP 2 e custo zero. O golpe seguinte admitiu (35, 13), custou 4, reduziu HP a 1 e marcou (1127.5, 436.5). O norte e o NE 2×2 rodaram na sequência no mesmo controlador. [Recibo id8](native_ne_north_joint_id8.json) · [Laudo id8](native_ne_north_joint_id8.zip)

## Montagem

O [manifesto](sources01.json) assina as duas camadas e a bancada. O topo é `review_main_mining_joint_ne_windup01.gd`, que herda `review_main_mining_joint_ne_contact01.gd`. A camada de contato recebe o pai externo.

O pai deve continuar expondo o registro `common_surfaces`, a configuração `configure_common_copper()`, as definições de cabeça e o ponto `METAL_LANDMARKS.up_right`, além dos ganchos de seleção e efeito já usados no norte. Ao rebasear sobre o lateral, preserve os encaminhamentos fora do nordeste e use o topo NE como pai do próximo adaptador. Mantenha também a rota de desenho NE em todos os quadros ativos. A prova gráfica isolada anterior encontrou quadros sem personagem quando só a preparação tinha desenho explícito.

Com as dependências assinadas do norte em `tests/`, a partir da raiz original.

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/ne01'
python -B "$work/build_joint_ne01.py" --materialize
python -B tools/run_scoped_candidate.py --godot $godot --script res://tests/test_mining_joint_ne_north01.gd --mode headless --output res://test-results/ne_joint_novo
~~~

Para gerar uma variante com outro pai compatível, informe `--parent tests/<pai>.gd --parent-sha256 <sha>` e um `--output-dir` novo dentro de `ne01/`. O manifesto novo inclui o pai direto. O manifesto de uma cadeia maior deve incluir as dependências adicionais desse pai. O gerador verifica modelos já presentes por hash.
