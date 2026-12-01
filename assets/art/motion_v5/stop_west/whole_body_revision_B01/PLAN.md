# W0 — ponte B deve receber o giro antes do idle

23/10/2026. Root autorizou autoriaB apósQA estáticoA04. **Sem timing, controlador ou cobertura.** B parte das decisões própriasA04 e do destino idle, sem copiar pixels do idle, transformar bitmap ou maquiarA.

| Região | Mudança de desenho prevista |
|---|---|
| Cabeça, y4..24 | Conservar a massa/tufos deA04; abrir franja e bochecha com pequenos clusters frontais. Acrescentar uma linha de coroa, dentro da máscara, para mediar a diferença de postura até o idle. Não mover ou ampliar oPNG inteiro |
| Gola/peito, x24..33/y25..39 | Abrir a frente da gola e do tórax, com camisa clara separada do couro e jaqueta. A alça muda a diagonal ao longo da frente, sem engrossar uma faixa vertical. O plano frontal deve aparecer antes do idle |
| Ombro/braço, x33..39/y26..48 | Tampa arredondada pequena; cotovelo na região36,35; antebraço retorna ao cuff/mão na região35,42..47. A manga3/4 acompanha o peito, sem reintroduzir a cunha/capa deA03. Cuff e palma mudam como cadeia inteira |
| Cintura/pelve, y40..47 | Abrir a cintura e o plano frontal das coxas junto do torso, separando as pernas pela roupa/oclusão. Não deixar o idle introduzir uma abertura dominante do quadril ou trocar o apoio |
| Botas | A distante gira a projeção ao redor do apoio existente; a próxima mantém as cinco solas literais. Sem levantar para nova passada, deslocar ator, câmera ou chão |

O corpo deve chegar perto do plano do idle e deixar ao endpoint somente assentamento curto. A manutenção do registro(0,1), comparado ao idle(0,0), deixa uma diferença nativa curta de postura; não será “corrigida” por offset. As coordenadas são guias autorais, sem certificação de juntas ou peso3D. B pode ser retida se ainda concentrar mudança no idle ou alterar identidade.

## Adendo explícito de paleta

W0/A04 revelam predominantemente o lado turquesa da jaqueta; o idle próprio mostra planos frontais mais oliva. **Não aplicar tint/global recolor.** Os novos tons serão usados só nas superfícies frontais desenhadas da gola/peito e tampa do ombro. O lado escuro da manga, pele, cabelo e botas continuam com cores já própriasW0. Isso precisa ler como revelação de outra face do mesmo tecido; se parecer troca de roupa, reterB.

O serviço recebe`body_palette_exact:false`, pois a paleta de uma única fonteW0 não contém alguns tons próprios do idle. Isso é uma limitação de expressão desse guard do serviço, **não liberação de paleta arbitrária**. O guard independente exige paletaRGBA opaca na união exata das fontes própriasW0/A04/idle, pinadas porSHA. Todo tom ausente emW0 só pode aparecer em duasROIs planejadas: frente da gola/peito[24,26,33,39] e cap do ombro[33,26,39,33], inclusivas. Nenhum tom novo entra em cabelo/pele/pernas/chão ou no complemento protegido. Receitas/preflight registram cada coordenada de cor nova.

## Export e gate

Mesmo canvas64²/pivô32,60/registro(0,1)/altura-base56, máscara1130/2966 e solas(27..31,58). Duas camadas complementares`body_core`/`near_arm`, nomes com prefixoBody. O complemento é copiado da fonteW0 literal; core remove os pontos do grupo de braço autorado, sem dupla manga ou classificação por cor/bbox.

View`west-b`, estática100ms apenas transporte. Root executa no máximo dois rendersB nativos gratuitos; este preparo não usa serviço nem escrevePNG. Julgar B isolada eW0→A04→B→idle em1×/ampliado, primeiro fonte e depois decisão temporal própria. Não aprovar pela contagem de mudanças, não alterar idle/run/dash e não iniciar controlador neste lote.
