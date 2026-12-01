# Revisão de produto: minérios e mina atual

21/10/2026. **O relato é procedente e exige revisão da arte mineral.** O aceite técnico anterior demonstrou contato, leitura de arquivos e recompensas; não invalida a experiência estética relatada pelo usuário. A captura desta revisão usa o Main de `01df26c`, idêntico ao arquivo naquele commit, mais o `project.godot` local do usuário, preservado sem alterações. Não há atribuição do problema a uma versão antiga.

![Mina atual, piso1, aproximação do cobre](mine_floor01_copper_near.png)

A entrada ocorreu pelo título/prólogo, caminho até Rony, conversa normal e caminhada pelo portal liberado. Não foram injetadas flags, posições do herói ou objetos. O piso, seus15 cobres, dois baús e três inimigos são os do gerador normal; nenhum terreno, minério ou perfil foi substituído. São duas capturas reais960×540 em1×, 14 verificações focadas e4.312 eventos de teclado, com os mesmos39 hashes antes/depois. O slot é sintético e isolado nesta pasta; não se abriu save pessoal. O console está limpo, e cena/áudio foram liberados. Não é teste de descoberta humana ou da campanha.

O [relatório](result.json) conserva o percurso, perfis ativos, posições, HP intacto e hashes. `source_snapshot/` guarda os bytes observados, incluindo o `project.godot` local. Main capturado: `ebbd25161bc1563321e4720b5eced83954044a1095edfb390e61b0a5ac88ea46`. Edições paralelas posteriores do Main não pertencem a esta captura; os arquivos capturados são a autoridade da revisão.

## Diagnóstico visual

![Comparação explícita pelo renderer real](material_comparison_1x.png)

A comparação é uma bancada declarada: `Main.draw_mineral` e `Main.draw_character`, herói com altura solicitada47 e quatro perfis nativos carregados pela inicialização normal. Não representa a distribuição real dos quatro materiais no piso1. A primeira faixa reproduz a amostragem/tint do chão atual; a segunda usa fundo neutro. Não houve tint nos minerais, alteração de pixels, filtro de embelezamento ou ampliação da captura.

| Achado | Evidência e consequência |
|---|---|
| Massa excessivamente redonda e uniforme | As quatro fontes têm o mesmo alpha,962 pixels ocupados. A borda fechada e o topo amplo leem como disco/botão facetado, com pouca irregularidade geológica. Essa leitura continua no fundo neutro: não é apenas defeito do chão. |
| Identidade mineral insuficiente | A pedra tem7 cores; os demais têm10. Cobre, ferro e cristal mudam apenas93,90 e104 pixels da mesma pedra. Na representação real, a diferença cai a66,61 e73 pixels entre696 pixels visíveis. Os veios são pequenos diante da massa cinza compartilhada. Os dados quantificam o problema observado, sem transformar contagem de cores em regra estética universal. |
| Repetição exposta na primeira impressão | O piso1 gerado tem15 cobres, todos o mesmo PNG, em centros da grade32px. Colunas/aglomerados repetem a mesma silhueta regular. Não existe uma variação de forma que quebre essa leitura. |
| Apoio visual fraco | O renderer desenha apenas o PNG mineral. O herói recebe sombra elíptica própria; o minério não recebe uma sombra de contato equivalente. O asset tem uma frente mais escura, mas sua base não assenta convincentemente no piso. Não se diagnosticou um erro de pivô como causa desse aspecto. |
| Linguagem de chão/parede incompatível | `dirt.png` vem de `Miaupocalipse/.../dirt_v02.png`, conforme o manifest atual. World amostra regiões60×60 em tiles32×32, com modulação `969687` e repetição a cada224px. O chão continua terra marrom ruidosa. Paredes são retângulos cinza de32px, faixa superior7px e borda3px sobre vazio azul escuro. Não há um conjunto autoral de transições/volumes de caverna que una esses elementos. |

O [recorte nativo da aproximação](mine_copper_detail_1x.png), a [chegada](mine_floor01_arrival.png) e as [medidas das fontes](source_analysis.json) permitem conferir esses pontos sem ampliar a arte. A câmera e os offsets estão no relatório. O enquadramento mostra ainda o lembrete inicial de Célia enquanto o herói já está na mina; é uma observação adicional de apresentação/tutorial, não um defeito mineral corrigido aqui.

## Escala e contrato físico observados

O sistema usa47/56 unidade por pixel de fonte. Os PNGs40×40 são desenhados em33,57×33,57, arredondados para34×34; o bbox alpha original36×34 ocupa cerca de30×29 pixels na imagem final. O pivô atual é(20,37), com base inferior e face superior explicitamente distintas. O plano de trabalho está12 unidades acima da base, e a ordenação usa um deslocamento de base, não o teto. Os quatro materiais usam seus PNGs nativos reais, sem a coloração do fallback antigo.

![Base, face e pivô atuais; overlay de diagnóstico](material_geometry_1x.png)

A inspeção confirma que o encanamento atual está ativo e que o overlay corresponde ao perfil. Não se repetiu a certificação física completa nem se concluiu que todo contato seja perfeito. A forma artística nova precisa de **novo alpha, pivô, base e face autorados**, sem encaixá-la à força na máscara antiga. O `ResourceGeometry`, o leitor do catálogo e a publicação no Main continuam sob a coordenação.

## Piloto E1 proposto

Produzir **um único afloramento de cobre intacto**, angular, de massa conectada e assimétrica, com veio/cunhas de cobre reconhecíveis em1×, planos superior/frontal coerentes com a câmera, contraste controlado e sombra/apoio discretos. Manter densidade de pixels compatível com o herói e canvas nativo40×40. Evitar a borda circular uniforme e o minério como pequenos pontos numa pedra cinza. O ponto de partida é um desenho novo, sem usar o PNG atual como composição a preservar.

O [contrato concreto](pilot_contract.json) define asset, envelope físico, metadados, provas e custo. O [pedido preparado](proposed_pixen_request.json) é **somente rascunho, ainda não enviado**. Proposta de autorização: **uma geração incluída, US$0**, em `create_image_pixen`, cujo contrato de ferramenta declara custo1 e aceita40×40. O kit tem25 orçadas,12 consumidas e13 livres; uma tentativa confirmada deixaria12 livres. Conferir saldo incluído e registrar pedido/recibo/ID antes de aguardar. Nova tentativa ou modelo Pro exigem outra decisão; não há reenvio automático nem uso de crédito pago. Nenhum ledger foi alterado por esta revisão.

Antes de derivar qualquer família, a coordenação deve revisar o piloto ao lado do atual em1×, num piso1 real e com o herói47, e obter parecer independente de arte e contato. Os outros três materiais precisam de **silhueta e composição próprias**, mantendo a linguagem artística; não repetir uma única pedra trocando apenas a cor/veio. Não foram geradas, substituídas ou publicadas artes nesta tarefa.

## Dependências e limite da etapa

**E1 / BL-012.03:** padrão visual de um minério intacto, sua base/face/pivô, leitura em47px e composição de revisão no chão real existente. Isso é a entrada para decidir a família mineral.

**E2 / BL-019 e expansão E4:** reconstrução autoral do piso/parede/limites do primeiro andar, composição de salas, variação de distribuição/ambientação e apresentação de desgaste, quebra, detritos e drops. O render atual não escolhe outra imagem pela quantidade de HP; ele é removido ao esgotar. Esse diagnóstico por código não substitui uma captura de golpe/quebra, que não foi feita aqui. Mudar só o cobre não resolverá o cenário inteiro; não se construiu E2 nesta revisão.

Somente esta pasta recebeu arquivos desta frente. Não houve alteração de projeto/runtime/backlog/catálogo/fontes, exportação, geração de arte ou repetição das46 suítes. O primeiro script de medição esbarrou no encoding padrão Windows; a leitura foi corrigida para UTF-8 apenas no script de evidência, sem mudar fontes. O resultado técnico da captura não equivale a aceite de produto do novo piloto, que ainda não existe.
