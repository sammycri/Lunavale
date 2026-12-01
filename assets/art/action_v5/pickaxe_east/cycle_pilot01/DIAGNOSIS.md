# Piloto E h3 retido por atuação corporal

Coordenação e autoria retêm o ciclo completo. **Não publicar, não expandir direções/tiers e não produzir outro lote a partir destas 39 células.** O ganho é uma integração demonstrada e fontes preservadas; o resultado visual ainda não passa como picaretada com peso.

## Evidência real

`../evidence/cycle_pilot01/input_gpu01/review.mp4`: 96 quadros, 960×540, 30 fps, 3,2 s. SHA-256 `f8f2c589e5fa635c4c5bcd555e04c3321a97367197a19586d21cb3c4ea795f26`. `natural_empty_strip_1x.png` contém os mesmos pixels do viewport, com diagnóstico 3× em arquivo separado; `actor_4x.mp4` amplia o recorte por nearest. `entry_return_4x.png` compara as entradas/saídas.

A câmera e `Main._draw` são nativos. Não há override de desenho, fase manual, cache de PNG injetado, alvo atribuído ao gesto ou reposicionamento do ator depois do spawn remoto declarado de cada caso. Teclado seleciona a picareta, caminha até a base física, aciona Espaço duas vezes com idle entre elas e executa um terceiro golpe vazio após outro spawn remoto e caminhada real. O perfil E h3 e os quatro perfis minerais de calibração estão apenas em memória, explicitamente opt-in. O chão atual da fazenda aparece como contexto e não recebe aceite global.

O input de 60 Hz produz 30 fps de evidência. As atualizações e a rota estão no `result.json`; não chamar este filme de teste a 30/144 Hz. A etapa futura de taxas adicionais não está feita. O diagnóstico de rodapé sofreu codificação de acentos na cópia do observador; isso não altera o jogo, a fonte corporal ou os campos medidos e não justifica regravar uma tomada histórica.

## Leitura artística e quadros

| Quadros do viewport | Observação | Consequência |
|---|---|---|
|0→1 e64→65|O idle normal troca diretamente para a base E11. Inclinação da cabeça, jaqueta e desenho das botas/joelhos mudam juntos, apesar da posição mundial constante.|Há salto de apoio/silhueta. É preciso partir do idle real e atuar joelhos/quadril em poses próprias; conservar as pernas E11 literalmente não resolveu esta emenda.|
|2–4 e66–68|Braços e cabo giram; cabeça/tronco/pernas permanecem praticamente iguais. A preparação lê como erguer/manusear uma ferramenta ao lado do rosto.|Falta carregar peso, antecipar com o corpo e soltar uma descida convincente. O arco visível na altura do ombro é curto para a leitura de golpe pesado.|
|5–7 e37–39|O primeiro acerto natural é real, na fase0,320153; corpo selecionado26. A ponta fica na face e há sustentação até o fim da janela física.|A sustentação é geometricamente correta, porém o corpo quase vertical e estático não vende impacto. O encaixe das duas pegadas não basta.|
|8–13 e40–45|A retirada percorre o prefixo já alcançado; cabo e mãos voltam, sem nova mineração na recuperação.|A retirada é legível como caminho inverso, mas continua sem um tronco que descarregue o esforço. Não herdar aceite de atuação por haver reversão correta.|
|69–74|O vazio avança além da pose de contato próximo e volta. A cabeça da ferramenta é mais legível do que no piloto N, mas o corpo acompanha pouco.|Não basta preservar a rotação e revelar o metal: é necessário movimento próprio de quadril, peito, ombros e cabeça.|
|77→78 e13→14|A retirada acaba e reaparece o idle original.|Outra troca abrupta da base; a volta deve recompor apoio/roupa/cabeça antes de chegar ao idle exato.|

No vazio, a maior fase presente nos PNGs de 30 fps é0,476190, quadro71; a atualização física atravessa o extremo0,50 entre amostras de vídeo. Não congelar o relógio para inventar uma captura desse extremo. A cobertura0..0,50 foi verificada separadamente; este filme não contém um PNG exatamente em0,50.

## O que passou, em escopos distintos

- **Autoria de fonte:**31 novos desenhos de braços, 75 novos PNGs de camadas; 39 células corporais compostas/91 PNGs únicos de corpo, com sete poses anteriores e um reaproveitamento literal pré-empunhadura. Todos os 31 braços e subconjuntos foram recuperados do Workbench e conferidos pixel a pixel.0 gerações incluídas e US$0 neste ciclo.
- **Main e fontes reais:**16.460 observações de fase/limites±epsilon/quatro extremos de arredondamento passaram, incluindo 39 células e palmas desenhadas. Erro máximo de pegada P1,97002; S ativa1,93049; ponta rígida0,70540 pixel. Isso é medição, não prova temporal ou artística.
- **Intervalos contínuos:**`continuous_interval_certificate.json` é uma prova separada de 94 subintervalos fechados, por extremos de seno/cosseno e limites conservadores floor/ceil. Não extrapola uma grade finita. Limites P≤1,98458 e S≤1,99415 pixel, abaixo de2. A margem visual de atuação continua ausente.
- **Input e integração:**2.267 verificações GPU sem falhas; dois callbacks reais/duas reduções de HP, um vazio sem efeito, ator imóvel durante cada golpe e retorno/limpeza normais em idle. Câmera, fila ator/minério e `semantic_mining_layers` são os do Main nativo.92 fontes PNG importadas nativas da fixture, sem substituição da ArtLibrary.
- **Preservação:**931 hashes iguais antes/depois, 931 snapshots conferidos byte a byte e teardown limpo. Não houve acesso ao save pessoal. `project.godot` mantém a modificação local do usuário; manifest normal e catálogo de produção permanecem intactos.

As tentativas geométricas recusadas permanecem em `interval_refinement01/initial_dense_rejection.json` e `second_dense_rejection.json`, com o fixture inicial. Os inícios finais de célula estão no `fixture.json`; cada intervalo é fechado à esquerda/aberto à direita, exceto o extremo final0,50 incluído. O certificado usa enclosures fechados, mais fortes que essa regra de seleção, com guarda de0,01 pixel na transformação e0,0001 na mão, domínio declarado|x/y|≤8192.

Por leitura do código atual: exteriores1600×1088, interiores1024×704 e dungeons40×26 tiles de32=1280×832. `_ground_walkable` mantém o ator nas bordas; os mapas atuais cabem nesse domínio. Alterar dimensões ou levar coordenadas além dele exige renovar a prova antes de futura publicação.

## Próxima decisão

`keypose_revision_proposal/PROPOSAL.md` propõe quatro keyposes para **atuar primeiro e validar rig/alcance depois**, mantendo a PNG própria da picareta e a escala. É apenas documento: não altera h3, runtime, cronograma, sprites ou autorização de geração. Uma nova curva invalida a herança destes intervalos; não preencher outro ciclo antes de ver peso e emendas em poucas poses.
