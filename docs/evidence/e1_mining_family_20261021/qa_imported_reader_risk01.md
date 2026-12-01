# QA de compatibilidade do leitor — fontes PNG e texturas importadas

21/10/2026. **Há uma recusa previsível na família atual quando a textura existe como recurso importado, mas o PNG bruto não está disponível por FileAccess.** Esse é um fato do fluxo de código. Não executei motor, PCK, template ou exportação e não afirmo ter reproduzido falha em um pacote do jogo.

## Fatos locais conferidos

Em `scripts/review/mining_family.gd`, SHA256 `f3c5759b216057068771dec8725af4d6eae3508ec8a386a3fb9f324ee7df1f94`, `_read_profile` percorre todos os caminhos exigidos pelo perfil. Para cada PNG exige `FileAccess.file_exists` e o hash dos bytes originais. Se faltar, retorna `missing_source:<path>` **antes** de `_load_region` chamar o resolver. Não existe seleção por `OS.has_feature("template")` nessa passagem. Assim, mesmo um resolver capaz de devolver uma Texture2D válida pelo caminho lógico não seria consultado nessa condição.

`scripts/art_library.gd` carrega `motion_texture` por `load(path)`, isto é, pelo sistema de recursos; sua capacidade de resolver uma textura não elimina a exigência anterior da família. O catálogo de mineração devolve erro, e Main conserva a recusa ao iniciar picareta quando uma publicação selecionada está inválida. Não há fallback silencioso para outro gesto nesse caso.

O código existente de minerais em `scripts/production_kit_catalog.gd`, SHA256 `00849ff61977a027d61cdb04a54d514938c5823cbc41e3f1237924e365dacd81`, já separa os caminhos: no desenvolvimento exige PNG bruto/hash/canvas; no template usa `ResourceLoader.exists/load` pelo caminho lógico, tipo Texture2D e tamanho. Seu hash de PNG fica como proveniência no ramo importado, sem alegar comparação de bytes CTEX ou identidade dos pixels.

Conferi esse catálogo contra `docs/evidence/e1_imported_reader_review/catalog_snapshot.gd`: hashes iguais. `tests/test_imported_texture_reader.gd` e seu snapshot também coincidem, SHA256 `0a3d4bcec39ae39d0d20e997c5b51f30f1ebb7cced8ebb65e446a2704d76ad56`. O relatório preservado `assets/art/kit_v1/evidence/imported_texture_reader/reader_result.json` registra 60 verificações, zero falhas, hashes estáveis e `template_feature=false`. Há uma textura em cache sem PNG original aceita pelo helper importado e recusada no ramo de desenvolvimento. Isso exercita APIs reais, mas **é um fixture em cache no editor, não remapeamento de PCK ou execução de template**.

## Inferência e escopo do bloqueio

Se um pacote disponibilizar os PNGs somente como recursos importados/remapeados e não como bytes originais, a família atual será recusada antes do resolver. Não é preciso concluir que todo pacote atual necessariamente omite os PNGs; essa configuração não foi exportada ou inspecionada aqui. O bloqueio conhecido é a dependência indevida de bytes brutos em um caminho destinado a texturas importadas. Os testes e capturas de desenvolvimento com PNGs presentes não o excluem.

## Contrato recomendado, ainda não implementado por QA

- Manter a higiene de desenvolvimento estrita: fonte PNG existente, hash de seus bytes e canvas exatos. Uma textura em cache não deve mascarar original ausente ou adulterado nesse ramo.
- No caminho importado, manter referência lógica, tipo Texture2D e canvas; validar um índice separado de **pixels RGBA8 importados**, com dimensões e hashes nativos por fonte. A família inteira deve recusar índice ausente/incompleto, recurso incorreto, canvas ou pixels divergentes, sem instalar subconjunto de direções/tiers.
- Conservar o SHA do PNG como proveniência distinta. Não comparar esse SHA com bytes CTEX, PNG reencodificado ou readback da GPU e chamar o resultado de equivalência.
- Construir e conferir snapshots nativos das texturas importadas pelo motor, sem executar exportação. Testar helpers reais com recurso em cache sem original, imagem/tipo/tamanho/pixels incorretos, índice incompleto, recusa atômica e ausência de mutação. Não adicionar override de template em produção só para fazer um teste parecer pacote.

Há um cuidado concreto para esse índice: o `.png.import` corrente de `body/up/layers/body_base.png` declara `compress/mode=0`, `mipmaps/generate=false`, `process/fix_alpha_border=true` e `process/premult_alpha=false`. O tratamento de borda pode alterar RGB de pixels transparentes; esse é um risco a medir, **não uma diferença que este QA tenha medido no import**. Definir explicitamente se o índice representa os bytes RGBA8 efetivamente importados ou uma canonicalização documentada de pixels com alpha zero. Não supor que RGBA decodificado do PNG seja automaticamente igual ao recurso importado, nem normalizar sem registrar a regra.

Essas verificações nativas podem remover a dependência conhecida e preservar o limite pedido pelo usuário de não compilar/exportar agora. A certificação de inclusão/remapeamento, compressão/pixels e comportamento em PCK ou plataformas finais continua pertencendo à etapa de exportação futura. Nenhuma análise de carregamento aprova arte, contato, ciclo ou publicação da família.

## Resolução nativa conferida por leitura

O helper atualizado tem SHA256 `3f4135d5468b29dc4bd977f80ffe91afb715e8ab91a83f60e2e17549ee60997a`; o teste separado, `0640447800b77ad71accd8ee174930be730fbf7b1209a42b6a65bd3d6ad13b92`. A configuração exige os índices completos de SHA bruto e pixels. O chamador produtivo deriva modo somente de `OS.has_feature("template")`; um argumento de modo existe apenas na função isolada para testar a decisão. PNG presente sempre exige SHA bruto, inclusive no ramo template. Fonte ausente no desenvolvimento continua recusada antes do resolver. Fonte ausente no template usa a textura importada e compara pixels; bounds e preparo completos continuam posteriores à validação.

A canonicalização duplica a Image, descomprime quando necessário, converte a RGBA8 e zera somente os três canais RGB de pixels com alpha zero. Não muda alpha, pixels visíveis/parciais ou a imagem original. O teste inclui um oráculo literal independente de 16 bytes, alterações de RGB/alpha, import nativo CompressedTexture2D em cache sem PNG e recusa atômica de índice incompleto/incorreto.

Li `test_mining_family_source_integrity_02/report.json`: 50 verificações, zero falhas, hashes estáveis, `actual_template_feature=false`, `template_branch_simulated=true`. O resultado registra explicitamente recurso nativo/cache e simulação isolada; não é execução de PCK. A revisão de código não encontrou outro bloqueador concreto nessa seleção.

Além disso, este QA decodificou os **32 PNGs** do perfil 03 com outro decoder (System.Drawing), montou RGBA8 e calculou SHA256 por .NET, usando a mesma regra explícita de alpha zero: todos os valores coincidem com `source_pixel_hashes`, sem mutar PNGs/perfil. O utilitário e o relatório são `qa_verify_source_pixels.ps1` e `qa_source_pixels_profile_pending03.json`. Essa verificação independente sustenta o índice contra a arte própria; a configuração nativa que passou pelos 32 imports e a prova de precisão da coordenação complementam a leitura. A dependência conhecida de PNG bruto ausente está resolvida no fluxo de código, sem alegar certificação de pacote ou plataformas.
