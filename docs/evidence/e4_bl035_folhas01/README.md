# BL-035 — Santuário das Folhas

O arco de Verdelume leva a uma casa de irrigação depois do reparo de Clóvis. O jogador entra e sai andando. A cisterna alimenta as duas margens. Os registros oeste e leste desviam a água entre canteiro e dreno. As linhas acesas mostram o fluxo ativo. A veneziana no terraço leste ilumina as raízes. Com água nos dois canteiros e luz, as raízes se tornam uma travessia física até a nascente.

| Momento | Captura |
| --- | --- |
| Arco e entrada em Verdelume | [Exterior](01_arco_verdelume.png) |
| Placa da cisterna e leitura de Clóvis | [Clóvis](02_clovis_na_cisterna.png) |
| Canteiros regados e passagem fechada no escuro | [Canal](03_canal_sem_luz.png) |
| Água e luz formam a ponte | [Travessia](04_ponte_de_raizes.png) |
| Oferta e inscrição no altar | [Memória](05_memoria_restaurada.png) |
| Nascente replantada e volta pela ponte | [Nascente](06_nascente_replantada.png) |
| Verdelume e o relato de Flora | [Retorno](07_retorno_verdelume.png), [Flora](08_reacao_de_flora.png) |

Clóvis interpreta a cisterna, caminha para observar as raízes e deixa as decisões com o jogador. As quatro regulagens são reversíveis e preservadas no save. Todos os registros e a saída ficam na margem sul. Replantar a nascente consome três nabos e duas flores uma única vez. O selo da Folha mantém a travessia ativa, muda o altar e o exterior do arco e abre o próximo capítulo no Diário. Flora comenta o retorno da água, inclusive por um assunto separado quando o aniversário ocupa a fala inicial.

## Validação

O [percurso gráfico](percurso_grafico.txt) usa `--e3-preview --leaves-shrine` e abre um progresso separado. O teste prepara o reparo anterior de Clóvis e a quantidade de plantas. A caminhada confirma entrada e retorno sem tecla, inscrição, comandos no chão, recarga com a ponte fechada e diante do altar, tentativa sem materiais, oferta única, reação de Flora e passagem para o capítulo das Águas. [Percurso sem janela](percurso_sem_janela.txt), [teste integrado](../../../tests/test_e3_exteriors.gd)

O [teste de geometria](../../../tests/test_leaves_shrine_geometry.gd) confere as 16 combinações, o alcance dos quatro registros e da saída e a travessia nos dois sentidos quando a ponte está aberta. O selo já existente de expedientes anteriores abre a nova sala restaurada. [Resultado](geometria.txt), [regressão de Verdelume](regressao_verdelume.txt), [regressão do viveiro](regressao_flora.txt), [regressões da Aurora E2](regressao_e2.txt) e [E3](regressao_nucleo.txt)

## Arte

O piso de pedra com musgo, a nascente e a ponte entrelaçada foram produzidos com o ImageGen integrado e registrados no Godot. Os prompts e hashes de origem ficam junto aos arquivos. [Piso e prompt](../../../assets/art/e4_leaves/leaves_paving.provenance.json), [nascente e prompt](../../../assets/art/e4_leaves/leaves_altar.provenance.json), [ponte e prompt](../../../assets/art/e4_leaves/leaves_roots.provenance.json)

