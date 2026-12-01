# Comparação curta R0/R1/R2/R4 — diagnóstico, sem mudança de contrato

Usei os **seis endpoints existentes** S_right/SE_corner/E_bottom×centro/primeira colisão e todos os passos já registrados das três aproximações60Hz. Não movi o ator nem reexecutei/corrigi a física. A regra comparada permanece puramente distância do retângulo18×10 do corpo à **célula inteira32×32 selecionada**, com o mesmo domínio vizinho, ocupação e reserva2×2. Alpha da arte aparece somente na medição de apresentação, nunca para autorizar dano.

Projetei os K2 rígidos existentes S03, SE02 e E publicado nos pés dessas amostras, sem retarget por asset ou alongamento. A origem da ferramenta usa os valores F32 do contrato. O modelo foi conferido contra quatro witnesses nativos S/E e os três gaps nativos SE já executados. As projeções intermediárias são cálculo sobre posições reais registradas, **não novas capturasGPU**. Dados completos, endpoints, traces e pins estão em `comparison01.json`.

| Raio | Primeiro elegível S_right | Primeiro elegível SE_corner | Primeiro elegível E_bottom |
|---|---|---|---|
|R0|não alcança antes de colidir|não alcança|não alcança|
|R1|não alcança|sobreposição6pixels|não alcança|
|R2|sobreposição8pixels|toque por **aresta**, área0|sobreposição54pixels|
|R4|sobreposição5pixels|**vão2px**|sobreposição47pixels|
|R8, comparação atual|toque por vértice, área0|**vão5px**, capturado|sobreposição35pixels|

As distâncias mínimas do corpo à célula na colisão registrada são1.395752px(S),0.224182px(SE) e1.434875px(E). Por isso R0/R1 deixam situações cardinais inalcançáveis nesta própria amostra. R2 fecha o vão nas primeiras amostras elegíveis desses três traces, mas o contato SE é uma aresta, não área; isso não prova uma faixa contínua ou folga robusta. R4 atende melhor a tolerância do subpasso, mas permite SE ainda no ar. Não existe justificativa aqui para escolher um raio só porque três casos passam.

`world.move_actor` usa `MOVEMENT_STEP=4`. A parada no último subpasso completo deixa afastamento dependente da fase de aproximação e do delta de movimento; outras fases podem parar mais longe que os1.4px observados em60Hz. R2 sozinho pode deixar de alcançar uma célula mesmo encostando no bloqueio lógico. R4 não prova cobertura de qualquer canto/combinação diagonal; o bound geométrico conservador pode envolver4√2. A comparação acima preservou integralmente o colisor atual, inclusive a parte vazia do canto arredondado da arte.

**Hipótese futura escolhida pela coordenação, ainda não validada:** testar aproximação genérica com resolução do último passo parcial até a colisão (por exemplo, bissecção), combinada com R2. Isso deve manter as mesmas reservas/colliders/silhuetas, seleção e hit por célula inteira; não é separar ocupação e base física, aumentarQ25, empurrar o ator ao usar ferramenta ou escolher ponto no alpha do minério. Exige um diagnóstico próprio de movimento, várias fases/subpassos/deltas, cantos e colisões sucessivas antes de qualquer integração. Não implementei essa hipótese.

Não alongar SE+2px para fazer R4 passar, nem alterar sprites por pedra. Tampouco transformar a medição de alpha/witness em nova hitbox fina. Até a próxima prova, alcance e contato permanecem experimentais, o gate SE está retido e nenhuma publicação é autorizada. A produção independente dos materiais da rega E pode continuar.
