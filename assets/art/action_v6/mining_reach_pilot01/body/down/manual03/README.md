# Mineração S — manual03, figura inteira para revisão

**Still pendente de revisão anatômica independente. Sem execução de motor ou publicação.**

A tentativa manual02 ficou retida porque preservava uma cabeça frontal grande sobre apoios ocultos. Esta fonte redesenha a figura como uma flexão: cabeça somente 8 pixels abaixo da referência atual, mais coroa do cabelo e franja cobrindo os olhos, pescoço/ombros curvos, tronco encurtado, pelve ligada às coxas, joelhos e duas botas novas. A paleta é subconjunto da própria fonte do jogo; não há empréstimo de arte comercial.

O primeiro render de manual03 ainda escondia as botas atrás dos antebraços. Ele foi retido na autorrevisão. O segundo abre o apoio aproximadamente 2 pixels, encaminha o antebraço esquerdo mais para dentro e expõe planos quentes dos dois calçados. Os limites desenhados das solas atingem y64; no raster nativo do Workbench, o limite inferior é exclusivo e os últimos pixels estão em **y63**, com amostras reais em [23,63] e [41,63]. Essa presença de pixels também não equivale a um aceite de anatomia ou sustentação.

As pegas foram antecipadamente trazidas de [28,64]/[33,70] para **[28,61]/[33,67]**. Isso conserva o vetor [5,6], porém perde 3 pixels de alcance nativo frente a manual02. A escolha favorece braços menos estendidos e pés legíveis. O novo contato rígido calculado é **[33.2311437435,85.5282517749]**. Não há promessa de alcançar todo minério ou região contínua; isso só pode ser julgado no piloto real após a fonte passar.

## Arquivos selecionados

- `render02/composite.png`: corpo e palmas, sem ferramenta.
- `render02/body_base.png`: corpo sozinho.
- `render02/hands_front.png`: duas pequenas palmas separadas.
- `render02/equipped_review.png`: contexto com a picareta própria, bitmap/crop/rotação originais.
- `render02/*diagnostic_6x.png`: somente ampliações nearest para inspeção; não são sprites do jogo.
- `workbench_input02.json`: receita exata do desenho selecionado, renderizado pelo PixelLab Workbench.
- `technical_measurement01.json`: pegas opacas, recomposição RGBA e igualdade com a camada nativa Workbench.
- `rig_still_pending01.json`: valor de revisão isolado; seus arrays JSON precisam de conversão explícita para vetores/retângulos antes do helper.
- `source_handoff01.json`: 11 arquivos fixados por SHA-256 para a revisão.
- `workbench_ledger01.json`: as duas decisões de desenho e o primeiro comando recusado, sem geração.

Desenho selecionado: `1e073109-f384-4e8d-96b5-9b44b2969cc6`. Primeiro desenho retido: `87a782e9-f5a8-4171-9e7c-39f941e01006`.

## Limites e próxima decisão

Primeiro julgar corpo sozinho e equipado em 1×. A base mais aberta agora alcança x20..44, e ainda precisa ser julgada dentro do apoio/collider; não há teleporte do ator nem alteração do pivot [32,60]. O revisor deve julgar se cintura, coxas e botas compõem uma pessoa sustentada e se a projeção da cabeça comunica a flexão. A autorrevisão considera a sustentação mais legível que manual02, mas não emite o aceite independente.

Somente se a fonte passar, avaliar composição rígida e raster 47/56 no motor, depois contato real. Uma pose isolada não valida antecipação, impacto, retorno, outras vistas ou tiers. Não trocar apenas K2 no ciclo anterior. Manual01 e manual02 permanecem preservadas com seus motivos de retenção.

**Custo: zero gerações de IA, US$0.** Nenhum código normal, catálogo publicado, helper, mapa, posição de ator/minério, backlog ou janela foi alterado por esta frente.
