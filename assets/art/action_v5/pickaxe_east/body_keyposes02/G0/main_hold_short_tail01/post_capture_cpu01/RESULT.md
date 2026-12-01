# G0 .433 com cauda curta — auditoria posterior à captura

**Parecer próprio favorável ao endpoint estático, pronto para revisão independente e decisão final da coordenação.** Não foi identificada necessidade de corrigir arte, fixture ou captura. Esta pasta contém apenas auditoria e mídias derivadas **depois** da tomada; o README, ledger e os 17 arquivos de preparação originais permanecem literais.

A coordenação executou os wrappers preparados, em ordem e sem alteração de guardas:

| Gate | Resultado gravado |
|---|---|
| import01 | saída 0, zero issues, 93 fontes estáveis, 7 recursos nativos |
| headless01 | 880 verificações, 378 fontes Main / 128 wrapper estáveis |
| gpu01 | 1775 verificações, 45 quadros, 378 fontes Main / 128 wrapper estáveis |

A auditoria CPU posterior concluiu **222 verificações sem falha**. Os 15 quadros de cada contexto são idênticos em RGBA na imagem inteira; os três stills correspondem exatamente aos recortes dos quadros 0/15/30. Os snapshots e fontes atuais coincidem com os hashes gravados, inclusive metadata/.ctex dos sete recursos. Foram preservados os 811 arquivos existentes do hold, os 17 da preparação e as 156 fontes protegidas que abrangem os pacotes de 30/85/5/13/4 arquivos. Não houve recaptura, Godot, importação ou nova arte nesta etapa CPU.

## Leitura dos três contextos

Em 1×, o apoio e a identidade permanecem legíveis; os punhos/cuffs se conectam às mangas e sustentam duas pegas distintas. O recorte 8× permite conferir que a palma próxima compacta mantém pele e cuff próprios, e que a palma distante termina no cabo. A sobra curta fica próxima da mão, sem atravessar a cabeça ou formar uma haste longa atrás do personagem. A ferramenta continua separada, com metal reconhecível à direita e o mesmo volume rígido nos três contextos.

No contexto com minério à frente, o core permanece no plano dos pés, e ferramenta/subconjunto frontal seguem a partição nativa do Main. Atrás, a ordenação retorna ao plano normal; não há pixels de mão/ferramenta recolocados na imagem derivada. Essa leitura é de uma pose fixa. Metal no mesmo lugar por 15 quadros não prova peso, golpe, extração ou transição.

O começo foi a chamada transacional real `begin_free_tool_action(3)`, não um teste de teclado. O relógio original permaneceu em 0; somente o campo phase do snapshot foi selecionado como `.433`. O holder real resolveu `canonical_stroke`, P `(29,39)`, S `(36,37)` e origem nativa fixa `(28.765583038330078,38.648582458496094)`. Erros observados: primária `1.0504834651947021` px e secundária `1.4656486511230469` px, abaixo da guarda inalterada de 2 px.

O Stroke capturado e o equipamento resolvido apontam para `equipment/pickaxe_short_tail01/east.png`, SHA `744523ff5662e4f86061f6d92c19c74649e1ea528d3c28f460d4c19de66db215`. O PNG longo aparece apenas em `profile_tool_path`, como proveniência do perfil literal. Não foi usado como fallback visual. Pés, palmas, origem, altura, anchors e keys não variam por contexto.

O split dianteiro foi produzido pelo preview geométrico nativo que Main cria no começo da ação. Esse preview não é receipt de dano nem certificação de colisão da pose selecionada; nenhum contato sintético foi injetado, o pending permaneceu intacto e todos os minérios continuaram com HP 4. O teardown liberou a cena/áudio e o slot de save isolado; saves pessoais não foram acessados.

## Mídias e proveniência

- `G0_Main_contexts_1x.png`: três recortes 112×112 dos PNGs preservados, sem escala, com rótulos externos.
- `G0_Main_contexts_4x.png`: a prancha anterior ampliada apenas por nearest-neighbor.
- `G0_Main_hands_8x.png`: retângulo fixo de tela `(466,280,44,34)` ampliado 8× em cada contexto, sem registro/alinhamento por quadro.
- `review.mp4`: os 45 PNGs originais completos em 960×540, 30 fps, 1,5 s, codificados por CPU. É um preview YUV420 com compressão; os PNGs são a referência exata de pixels. São três holds estáticos de 0,5 s, não animação.
- `audit.json`, `capture_preservation.json` e `media_provenance.json`: verificações, hashes, comandos e fontes exatas. Todos estes arquivos são adicionais pós-captura e não foram fonte da tomada.

O índice final novo inclui a preparação, os artefatos de import/captura e estes adicionais, sem alterar o índice de preparação. Parecer independente e aceite final permanecem pendentes. Não se aprova intervalo, cronologia, curva, retirada, ciclo, outro tier/direção, publicação ou uso normal. O plano de 18 fontes continua apenas proposta.
