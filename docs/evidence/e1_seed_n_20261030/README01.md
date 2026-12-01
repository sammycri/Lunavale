# Semear norte: duas poses próprias de fonte

Estado: aguardam execução nativa e revisão independente. Não foi iniciado ciclo, integração Main ou outra vista nesta autoria.

A mesma mão esquerda, do lado da bolsa visível no repouso norte, retira o grão e abre adiante do corpo. O braço e a palma da liberação estão no plano de trás, encobertos naturalmente pelo corpo e pela cabeça quando se sobrepõem. Não há espelhamento das poses sul/leste, rotação de corpo ou ferramenta fictícia. Cabeça/cabelo, roupa central/faixa, outra mão e apoio dos pés preservam seus pixels atuais.

O contrato é o repouso atual64×64/P32,60/REG0,2/densidade56. O ponto de chão norte é fixo Q25, compensando o registro: `[32, 28.21276595744681]`. Ele não desloca ou ajusta mão, corpo ou grão ao alvo. Os320/160ms constam somente como contrato futuro; as duas poses estáticas não são uma animação executável.

O grão usa o PNG próprio original8×8 de S, com seis pixels opacos, em camada separada. A disponibilidade controla apenas a camada de grão e a instância de liberação; o personagem sempre mostra o gesto. O futuro ciclo deve herdar os critérios S04/E01: última semente segue em voo após o consumo nativo, gesto seguinte com estoque zero não desenha grãos, e somente a muda nova da própria ação espera o término do voo. Nada disso é apresentado como transação aprovada por estes stills.

O trabalho foi desenhado manualmente no Workbench gratuito `836ed9c0-f1d3-4d85-8bc0-c9939893c6e8`. `stills01` preserva PNG, NPZ, GIF, receita e recibos de download. Os atlas em `rig_stills02` são concatenação literal dos quadros NPZ, sem pintura local ou reamostragem. Os37 testes de fonte passaram: cabeça opaca/base isolada, faixa, mão oposta, pés, palmas reais, grão original e bordas transparentes.

O primeiro empacotamento `rig_stills01` permanece parcial e retido. Seu teste exigia igualdade de todas as linhas0..29 do composto, incluindo ombro articulado na linha28 e transparência ao lado da cabeça onde pode aparecer a mão. O sucessor mantém a mesma arte e verifica cabeça-base0..29 literal e pixels opacos reais da cabeça0..27; `export01_refusal.json` registra a correção desse critério. Nenhum pixel foi modificado para satisfazê-la.

A galeria de revisão carrega e valida o esquema antes de ler a pose e mantém referências fortes de todas as texturas. Ela compara seis cartões: repouso normal, pinça com grão, liberação com grão atrás, as duas poses com estoque visual zero e um cartão separado **DIAGNÓSTICO — sem corpo/cabeça**, para inspecionar o plano oculto. Esse último não é uma imagem do jogo. Os guias Q25 são marcadores de chão do estudo, sem entidade ou tile selecionado de gameplay. As capturas incluem o viewport original47 e recortes literais ampliados4×, não um personagem renderizado noutra escala.

Root executa importação, galeria e captura. Depois vem o parecer independente das mãos, oclusão/perspectiva, identidade e encaixe no repouso. Somente esse aceite libera o ciclo. Main, Game, catálogos normais, S/E, manifesto e projeto não foram alterados.
