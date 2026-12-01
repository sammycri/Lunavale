# Preparação autoral inerte — revisão do contrato mínimo

**Favorável, com as condições abaixo.** É menor e mais coerente que colocar vistas físicas por chave no solver: só a janela ativa tem geometria de trabalho. Não prova que as próximas poses terão esforço ou boa projeção. Nenhum código, perfil ou arte foi alterado nesta revisão.

## Regra de seleção

Uma bandeira booleana explícita no clip, por exemplo `authored_inert_preparation`, fica ausente/false no legado. Tipo inválido recusa o opt-in. A bandeira e a identidade visual são capturadas ao iniciar a ação.

Com opt-in, **`visual_phase < active_from`** conserva `tool.origin/rotation/view_id` autorais, no espaço nativo já usado pelo Renderer. Cada vista é uma PNG rígida com canvas/rect/anchors próprios e escala fixa56; corpo e palmas reais continuam sob a tolerância2px. Nada usa alvo, cursor, minério ou IK para corrigir o desenho. A ponta visual vem dessa mesma PNG/anchors e transformação, inclusive o registro aplicado uma vez.

**`visual_phase >= active_from`**, inclusive a igualdade, exige a vista canônica capturada e seus anchors; MiningPose impõe a origem/rotação rígidas do Stroke. Essa seleção usa a fase visual compartilhada, não `elapsed`, sentido do retorno ou `sample.active` como permissão de dano. Assim a retirada conserva a vista física enquanto atravessa a faixa ativa em reverso, e reapresenta a preparação autoral quando a fase cai abaixo da fronteira. O solver continua exclusivamente no tempo de avanço da janela ativa; retorno/preparo nunca fazem LOS, custo ou efeito.

## Guardas necessários

- **Emenda:** exigir uma chave exatamente em `active_from` e uma ponte autoral já na vista canônica antes dela. Na fronteira, transformação e ponta devem coincidir com `Stroke.sample`, no mesmo referencial/pivô/registro; não basta cada mão estar separadamente a≤2px. Verificar ambos os lados, raster e salto de update. Mudanças entre vistas anteriores também precisam leitura contínua de volume/pegada; o código não certifica uma projeção artística.
- **Identidade congelada:** ação trava direção, origem, duração, tier, revisão da trajetória, dataset/revisão corporal, bandeira e identidade da vista canônica. Hoje o binder compara dataset entre corpo/equipamento, mas o Stroke não captura esse dataset; isso é uma lacuna a fechar para o opt-in. Reload ou tier diferente durante a ação deve recusar, não substituir a fonte por outra compatível de tamanho.
- **Vista ativa exata:** conferir path e recorte canônicos, canvas e os três anchors, além de dataset/escala. Hoje o binder confere tamanho/anchors, mas não igualdade do path; duas PNGs com anchors iguais não são a mesma vista. Partições de profundidade só podem repartir a fonte inteira com uma transformação comum, sem mover metal para fingir visibilidade.
- **Metadados:** ferramenta/vista ausente, vetor/ângulo não finito, tipo errado, anchor fora da fonte, escala variável ou recorte inválido recusam atomicamente. Não fazer fallback legado nem renderizar metade do personagem. As validações comuns de ator/phase/feet/revisão/densidade devem acontecer antes de qualquer retorno antecipado pelo ramo inerte.
- **Ponta visual versus contato:** no ramo inerte, não devolver `Stroke.sample.tip` como se fosse a ponta desenhada. Distinguir a aresta visual derivada do Renderer de uma ponta física ativa, indisponível nessa fase. `contact_native` continua referência canônica, não prova de contato no preparo. Preview, marcas e partículas de impacto continuam derivados somente do solver/receipt ativo, nunca da ponta visual inerte.

Não é preciso adicionar chaves de geometria ao solver. O conjunto visual capturado pode conter vistas de preparo e a canônica; todas pertencem à mesma família/tier/dataset. A chegada à vista canônica ocorre antes do primeiro contato possível, sem troca silenciosa dentro da janela ativa.

## Prova pequena antes das três vistas/poses

|Caso|Resultado exigido|
|---|---|
|Bandeira ausente|Legados E/S/N idênticos em valores e desenho.|
|Preparo sobrepondo minério fora25|Ponta visual correta; nenhum solver/LOS/custo/receipt, mesmo em update grande.|
|Fronteira exata e±epsilon|Preparação do lado anterior; igualdade canônica/rigidez no lado ativo, sem corte aproximado ou salto da aresta.|
|Toque no primeiro instante ativo|Hold canônico; retirada alcança a ponte e volta pelo mesmo prefixo autoral até o neutro.|
|Toque intermediário e vazio|Mesma seleção de fontes na ida/volta por fase, sem waypoint ou relógio de retorno novo.|
|Dataset/tier/path/flag/rect/anchors inválidos|Recusa explícita e atômica, sem relaxar para o ramo inerte ou trocar ferramenta.|
|Origem fracionária e registroN0,2|Corpo/pegas/aresta usam o arredondamento real uma vez; mãos≤2px e transição conferida no Renderer/Main.|

Após esse núcleo, três vistas/poses são um estudo visual pequeno. Ainda será necessário julgar o corpo carregando peso, a projeção da mesma ferramenta e a oclusão natural da rocha; não densificar antes desse julgamento.
