# Captura visual congelada: crítica do contrato mínimo

**Favorável**, preservando a distinção do parecer N: a preparação autoral é visual e inerte; a fase ativa/igualdade usa a mesma vista e rig físicos capturados. Não acrescentei código, API, arte, perfil ou ciclo. Esta revisão leu o Main, sampler, binder, Renderer, Stroke e `pickaxe_north/inert_preparation_contract/review.md` atuais.

## Três pontos que precisam constar da implementação

1. **Congelar também a seleção da rota.** Hoje `Main.draw_character` chama `SemanticMotion.is_selected` no catálogo vivo antes de chegar a `semantic_action_pose`. Se um reload remover o clip, congelar apenas a segunda função ainda permite cair no rig legado. A captura ativa deve ser a autoridade para seleção e sample/equipment do herói naquela ação, inclusive em `semantic_mining_layers`. Captura habilitada mas inválida recusa; nunca tenta novamente no catálogo vivo. Famílias/NPCs fora dessa ação continuam no caminho atual.
2. **Não confundir pending consumido com ação encerrada.** O primeiro toque consome `pending_tool_action`; no vazio ele também é limpo em `active_to`. A retirada continua depois disso, por `visual_time`. A captura precisa sobreviver aos dois casos, a recusa de recompensa/energia e a pausa. Limpar somente no término real ou em `cancel_tool_action` e os fluxos que já o chamam. Uma tentativa de começar outra ação enquanto ocupado não pode apagar a captura existente.
3. **Capturar antes do commit e possuir os dados.** Construir/validar depois de capturar Stroke, antes de alterar sequence/timers/intent do Main. Falha deixa todo o estado anterior intacto. Duplicar profundamente clip e as vistas referenciadas do tier; os helpers de raw snapshot não podem chamar `_clip`, `has_clip`, `_load` ou `equipment` vivos durante resolve. Não expor dicionários/arrays internos por retorno mutável. Isso fecha o caso de reload e de edição do próprio objeto devolvido ao consumidor.

## Menor superfície de mudança

- **SemanticMotion:** extrair a decodificação já existente de `sample` e `equipment` para dois helpers que recebem raw clip/raw view. As entradas normais continuam chamando os mesmos helpers com o catálogo atual, preservando clamp, seleção semiaberta e resultado legado. A captura duplica os raw uma vez; não reimplementa outro sampler. Guardas estritos da nova bandeira e metadados ficam no opt-in, sem corrigir coerções do legado incidentalmente.
- **Um helper pequeno de captura** (RefCounted é adequado): possui clip/vistas/contexto duplicados, valida identidade e ponte uma vez, e resolve a fase visual. Campos mínimos: actor/family/direction/tier, origem, dataset/revisão corporal, revisão/duração/limites do Stroke, flag e identidade completa da vista canônica. `authored_inert_preparation` ausente/false mantém o legado; tipo não booleano recusa a captura.
- **Main:** uma referência separada do Stroke, captura transacional, roteamento congelado nos dois caminhos de desenho e limpeza no fim/cancelamento. O relógio continua `MiningStroke.visual_time`; não adicionar tempo de retorno ou interpolação de sockets.

Não vejo necessidade de alterar Renderer ou solver. Também é possível preservar MiningPose: usar `MiningPose.bind` com a **vista canônica capturada** para executar as validações comuns já existentes; no ramo inerte, descartar a pose rígida calculada e devolver a amostra autoral com sua vista capturada. Isso não faz contato/LOS/custo e não muda a transformação autoral. Nesse ramo, não propagar o `working_tip` canônico como se fosse a aresta visível. O Renderer continua derivando a ponta visual da PNG real e conferindo as palmas. Se for extraído um validador comum em vez disso, ele deve preservar exatamente as mesmas recusas de actor/phase/origin/direction/revision/density antes do branch.

## Emenda e identidade sem relaxamentos

O opt-in deve recusar: ausência de chave **exatamente** em `active_from`; agenda inválida/sem ordem; ausência de predecessor; ponte anterior diferente da chave canônica em qualquer campo que desenhe ou afete a pega. Comparar layers/path/rect/depth, sockets/secondary_active, tool origin/rotation/view/visible/depth, além de canvas/pivô/registro de clip. `start_phase` e comentários não precisam ser iguais. A ponte é uma repetição autoral da pose de fronteira; não um último frame apenas a≤2px dela.

Essa igualdade raw, sozinha, ainda não compara a pose com a transformação que o binder produzirá. Na captura, preparar a ponte autoral e a chave canônica bound no **mesmo feet/registro capturado**, e exigir os mesmos comandos efetivos/recortes/origem/ângulo/profundidade. Isso captura o risco concreto de arredondamento na meia unidade, inclusive N(0,2), sem hashing por frame. A validação só certifica a emenda daquela origem; não substitui a prova dos intervalos do clip inteiro.

`MiningPose` atual confere dataset corpo↔equipment e anchors/canvas↔Stroke, mas não compara o path da vista ao path do Stroke. O snapshot precisa completar essa checagem uma vez e manter path/rect/dataset/revisão/escala/anchors/partições canônicos. Stroke hoje não guarda rect/dataset; portanto capturar a identidade completa da vista canônica e cruzar os campos que Stroke já possui, sem fingir que ele já certifica um recorte que não armazena. Todo sample ativo resolve a mesma identidade canônica congelada. As vistas inertes também ficam congeladas e precisam validar fonte/recorte/anchors/partições; não fazer fallback para outra vista quando faltar uma.

Uma cópia de metadados garante **reload do catálogo**, não edição arbitrária dos pixels de um Resource já carregado. Para este contrato mínimo, manter fontes imutáveis durante a ação e a resolução normal de texturas é coerente com o runtime atual. Se a promessa incluir hot reload do bitmap, seria preciso pin de referências de textura na captura; não esconder essa diferença com checksums por frame nem ampliar esse escopo agora.

## Menor conjunto de provas úteis

| Grupo | Erro que deve ser demonstrado/refutado |
|---|---|
|Legado sem flag e flag false|Valores/seleção/desenho anteriores idênticos; nenhum snapshot muda a rota antiga.|
|Isolamento|Após iniciar, mutar/recarregar/remover catálogo, views e tier; também mutar o sample/equipment devolvido. A ação existente conserva os dados e a rota, inclusive depois de consumir pending. A próxima ação captura a versão nova.|
|Início atômico|Flag de tipo errado, vista ausente, identidade/path/rect/anchor/partição inválidos ou ponte incompatível recusam antes de sequence/timer/pending mudarem. Sem fallback legado.|
|Fronteira|`active_from−epsilon`, igualdade e `+epsilon`, ida e retirada, update que atravessa a fronteira, feet fracionários/meia unidade e registroN(0,2). Emenda com mesmos comandos/raster, sem usar tolerância2px como permissão de salto.|
|Guardas comuns|Phase não finita/fora do domínio visual, actor/family/direction/tier/revisão/origem errados recusam igualmente no ramo inerte e no canônico. Não mascarar erro com clamp antes da checagem.|
|Sem física no preparo|PNG autoral sobre minério/fora25 não cria LOS/hit/custo/receipt, mesmo com delta grande. Aresta visual correta e ponta física não alegada no ramo inerte.|
|Retirada e efeitos|Toque no primeiro instante, toque intermediário, vazio e recusa de elegibilidade: seleção por visual_phase correta, captura viva até o fim, um efeito no máximo e nenhum efeito na retirada.|
|Limpeza|Pausa+reload+resume conserva; fim/cancelamento/troca de mapa/título/interrupção limpam; ação seguinte de outro tier/família não herda captura.|

O gate seguinte é uma prova pequena deste contrato, com fixtures próprias. Nenhuma aprovação de animação, densificação de corpos, perfil novo ou publicação decorre desta revisão.
