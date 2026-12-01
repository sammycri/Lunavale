# Semear E — duas poses próprias02

Piloto de fonte: pinçar junto à bolsa/cintura e estender a mão à frente, abrindo a palma de perfil. Não é mineração, ferramenta, tier, ciclo ou integração emMain. Usa o idleE atual literal para cabeça/rosto/alça/pescoço, pernas/pés e corpo distante; o braço próximo, punho e as duas mãos de gesto são autorados especificamente para a vistaE. Não espelha a vistaS.

Canvas64×64, pivô32,60, registro0, densidade47/56 desde o início. Cabeça/rosto nas linhas0–28, apoio nas linhas50–63 e núcleo do pescoço/alça são RGBA visíveis exatos. A mão distante permanece literal na camada inferior e pode ser ocultada naturalmente pelo braço próximo. O preenchimento sob o braço cobre apenas os pixels anteriormente ocultos pela manga/mão abaixada. Não há deslocamento ou ajuste por alvo. Essas proteções evitam mudança de registro; o retorno animado completo só poderá ser aprovado no gate de ciclo posterior.

Fonte manual gratuitaPixelLab: primeira versão `83534f52-bcf5-4211-9660-ecd1aaedd69d`; revisão02 `ca16d076-dd02-4fb4-b89d-f66a610ef74e`. A revisão remove apenas um pixel do contorno da manga em32,32 para revelar o pixel literal do colarinho abaixo. A primeira versão é preservada. Nenhum job pago, geraçãoAI ou pinturaPillow. O empacotador só concatena os arraysRGBA literais doNPZ.29 verificações locais do autor passaram; não é aprovação independente.

O grão2×3 é a fonte mundial própria já aceita emS, compartilhada literalmente e separada do corpo. O primeiro quadro o mostra junto à pinça; o segundo usa soquete47,41 na borda da palma. Q25E é61.787234…,60 em coordenada nativa. Não se reutiliza ícone de inventário.

## Galeria isolada

`tests/review_seed_east_stills.gd` mostra as duas poses1× acima comgrão e abaixo semgrão, além de detalhe3× dos pixels realmente capturados da pose de soltar. São booleanos de fonte declarados, não teste de estoque real. O guia mão→Q25 é diagnóstico, não voo temporal nem plantio. Canvas/câmera fixos, nearest, viewport original960×540, foco sticky e hashes antes/depois. Semgear fictício ou alteração de sampler/Core. O harness não instanciaMain nem manipulaGame, input ou save.

Coordenação importa os novosPNG e executa:

```
--path . --headless --script res://tests/review_seed_east_stills.gd -- --evidence-root=res://test-results/e1_seed_e_stills_20261030/headless01/native
--path . --script res://tests/review_seed_east_stills.gd -- --capture --evidence-root=res://test-results/e1_seed_e_stills_20261030/gpu01/native
```

Não executei engine nem compilei o script. As fontesS aprovadas,Main, manifesto,Core e configuração permanecem intocados.

## Dependências obrigatórias

Somente após aceite nativo/independente destas duas poses: cicloE próprio320/160 com as poses aceitas literais e bookendsidle. Depois integração realInput e três rates. A integração deve herdar as correçõesS04: presença da espécie congelada no começo bem-sucedido, última semente mantém voo após consumo160ms, estoque0 semVFX, e nova muda só se revela com o fim do próprio voo; cancelamentos/pause/slots/espécie não vazam contexto. Nada disso é reivindicado como implementado neste piloto de fonte.
