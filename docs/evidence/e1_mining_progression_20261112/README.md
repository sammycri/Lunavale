# Progressão de mineração pela campanha

A bancada abriu Nova história e o prólogo na cena normal, com um slot descartável e o perfil publicado `Lunavale_family_review03`. Completou as 18 missões, caminhou até depósitos de cobre, ferro e cristal nos 12 pisos e cruzou 11 descidas por teclado. As aproximações percorreram colisões reais com WASD. A tecla 4 selecionou a picareta e Espaço executou o golpe. As oito direções apareceram no conjunto da campanha.

Foram 69 golpes, 54 depósitos quebrados e 432 XP de mineração. O teste conferiu o indicador, a intenção capturada e a célula resolvida em cada golpe. A picareta debitou 4 de energia e alterou o HP uma vez por golpe, gerou uma marca e retornou ao repouso. Cada quebra concedeu uma unidade do minério e 8 XP. O percurso inteiro registrou 12.704 eventos de teclado. [Recibo com os resultados por piso](receipt01.json) · [Laudos originais](e1_mining_progression_native01.zip)

| Nível | Compra em Bento | Golpes no percurso |
| --- | --- | ---: |
| Inicial | Disponível ao começar | 28 |
| Cobre | 5 cobres, 4 madeiras e 100 ouros | 22 |
| Ferro | 6 ferros, 6 madeiras e 200 ouros | 18 |
| Lunar | 8 cristais, 2 engrenagens e 300 ouros | 1 |

As melhorias foram compradas pelo teclado no comércio. As compras usaram o inventário obtido por mineração, recompensas da campanha e receitas normais. A picareta lunar foi testada em um depósito ainda vivo do primeiro piso depois de concluir a história.

## Persistência e projeção do impacto

Escape abriu a pausa. O botão Salvar escreveu o arquivo Save5 do slot privado. Menu principal salvou outra vez e abriu o título. Continuar preservou equipamento lunar, 432 XP, quantidades da mochila e todo o estado registrado dos pisos. Os hashes de inventário e estado dos pisos coincidiram após normalizar números inteiros representados como float pelo JSON. A [primeira rodada](retained_attempt01.json) foi retida porque a comparação direta de tipos falhou, embora o estado carregado já contivesse as 54 remoções e o XP ganho. A repetição produziu as mesmas compras, descidas, visitas e golpes, e conferiu também o arquivo salvo. [Arquivo integral da primeira tentativa](e1_progression_trial02_retained.zip)

Nos 69 golpes, o perfil publicado projetou a marca uma célula acima da selecionada. O código normal usa o centro da face elevada do sprite para posicionar esse efeito. O dano sempre atingiu o depósito da célula indicada. A posição da marca mede a diferença de projeção e deixa em aberto a distância visual entre o aço e o contorno, que exige captura. A apresentação permanece no escopo de BL-007.08.

## Reprodução

O script gera a bancada em uma cópia do projeto com `tests/test_campaign_wayfinding84_bridge01.gd`, `tests/work_contact_approach.gd` e `tests/real_input_driver.gd`. Os recursos importados precisam estar disponíveis nessa cópia. Use um destino novo em `test-results` dentro dela.

~~~powershell
$work = 'docs/evidence/e1_mining_progression_20261112'
$run = "$project/test-results/mining_progression_repro"
python -B "$work/run_mining_progression01.py" --godot $godot --project $project --output $run
python -B "$work/archive_mining_progression01.py" $run --receipt test-results/mining_progression_repro.json --archive test-results/mining_progression_repro.zip
~~~

A prova usa o gerador normal, o seed desta campanha e 60 Hz, sem janela. Parte da locomoção fora da mineração e dos diálogos usa a automação da campanha-base. Os percursos até os depósitos, as descidas entre pisos, a seleção da picareta, os golpes, as compras e o fluxo Salvar/Continuar foram por teclado. Os resultados abrangem os acessos percorridos. Captura gráfica, descoberta humana da entrada e a família de mineração ainda em ensaio têm validação própria.

## Campanha com a picareta revisada

Uma segunda execução usou uma cena de ensaio que carrega a família revisada e as superfícies autorais de cobre pela rotina de instalação. Repetiu os 18 capítulos, os 12 pisos, as três melhorias e Salvar/Continuar. Nos 69 golpes, células, depósitos, dano e recompensa coincidiram com o jogo normal. Os 33 golpes em cobre 1×1 produziram a marca encontrada pelo observador do aço. Os 36 golpes em ferro e cristal resolveram a transação sem marca porque essas superfícies ainda não estavam cadastradas no candidato. A rodada serve como diagnóstico do kit e usa a geração normal de depósitos 1×1. [Recibo e casos](candidate01/receipt01.json) · [Relatórios e configuração](candidate01/native_candidate_campaign01.zip)

Para repetir o diagnóstico, importe os atlas no Godot e use saídas novas na pasta principal do projeto.

~~~powershell
python -B "$work/run_candidate_campaign01.py" --godot $godot --output test-results/campanha_candidata_nova
python -B "$work/archive_candidate_campaign01.py" test-results/campanha_candidata_nova test-results/campanha_candidata_laudo
~~~

A opção `--directional-finish` inclui a preparação noroeste e os apoios adicionais nordeste. Para uma bancada com outras superfícies pendentes já assinadas, use `--surface-manifest` com o arquivo de variantes do ensaio dentro do projeto. O carregador verifica as definições e as texturas antes da campanha.

A execução conjunta com as cinco superfícies carregadas produziu 69 marcas nos 69 golpes dos 12 pisos. O percurso usou os depósitos 1×1 de cobre, ferro e cristal do gerador normal. A comparação independente encontrou as mesmas transações, compras e persistência do jogo normal. As distâncias e os eventos de caminhada variaram. O arquivo inicial de preparação ainda tinha o hash do pacote de cobre anterior à troca de superfícies. O relatório do motor congelou o hash do pacote efetivamente usado, igual antes e depois. O arquivo arquivado preserva os dois registros e o gerador agora grava os pinos finais da preparação. [Recibo conjunto](candidate_five_surfaces01/receipt01.json) · [Relatórios e pinos](candidate_five_surfaces01/native_candidate_campaign01.zip)
