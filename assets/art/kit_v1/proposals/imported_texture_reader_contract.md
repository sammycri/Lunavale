# Proposta restrita: leitura mineral no editor e em template

20/10/2026. **Preparação somente:** catálogo e Main não foram alterados. Não houve exportação. A integração aguarda a liberação do lock da captura E; o estado de BL-012 permanece aprovado para o kit já demonstrado.

O leitor atual do agregado exige os bytes do PNG original. A Godot pode converter recursos na exportação e omitir esses originais do PCK; a documentação recomenda `ResourceLoader` para recursos importados. Dados não importados continuam com `FileAccess` e inclusão explícita no pacote. [FileAccess](https://docs.godotengine.org/en/stable/classes/class_fileaccess.html), [ResourceLoader](https://docs.godotengine.org/en/stable/classes/class_resourceloader.html).

Proposta para o bloco privado de verificação de imagem em `mineral_profiles_result()`:

| Contexto determinado pelo motor | Verificação exigida | Integridade que o resultado pode afirmar |
|---|---|---|
| `OS.has_feature("template") == false` | PNG original existe; SHA256 dos bytes coincide; decodificação PNG e canvas original coincidem | Fonte original e canvas verificados |
| `OS.has_feature("template") == true` | `ResourceLoader.exists(path,"Texture2D")`; `ResourceLoader.load(path,"Texture2D")` retorna `Texture2D`; `get_size()` coincide com canvas nativo | Recurso importado disponível, tipo/canvas compatíveis; SHA da fonte continua proveniência |

`template` identifica o executável de exportação, incluindo versões debug. Não selecionar o ramo por desktop/mobile/Web, `debug`, `editor_hint`, ausência de arquivo ou falha de leitura. [Feature tags](https://docs.godotengine.org/en/stable/tutorials/export/feature_tags.html).

O mesmo caminho lógico `res://…png` é passado ao `ResourceLoader`, que resolve o recurso importado. Não construir um caminho `.ctex`, não ler/hashar CTEX como se fosse PNG e não chamar `Texture2D.get_image()` para essa validação: o tamanho já é fornecido por `get_size()`. [ResourceLoader.load](https://docs.godotengine.org/en/stable/classes/class_resourceloader.html#class-resourceloader-method-load), [Texture2D.get_size](https://docs.godotengine.org/en/stable/classes/class_texture2d.html#class-texture2d-method-get-size).

O campo `source_sha256` mantém formato e valor nos dois modos. Em template ele não será declarado como hash verificado dos pixels executados. A existência e o tamanho de uma textura importada não comprovam identidade de pixels, compressão, importação nearest ou desempenho; a etapa de empacotamento validará o artefato real quando autorizada.

O carregamento/hash dos JSONs, a exigência de quatro aprovações, a compilação física e a publicação atômica permanecem iguais. Ausência de PNG em desenvolvimento continua erro mesmo com textura importada disponível; ausência/tipo/canvas inválido em template continua erro mesmo se houver PNG. Nenhum modo recupera o outro como fallback. Manifest e `geometry/*_01.json` precisam ser incluídos explicitamente como dados na etapa futura de empacotamento; esta proposta não altera presets nem inicia essa etapa.

Erros adicionais propostos: `missing_imported_texture`, `invalid_imported_texture`, `imported_canvas_mismatch`. Erros de fonte original continuam `missing_image`, `image_hash_mismatch`, `image_canvas_mismatch`; revisão e erros de JSON permanecem sob o catálogo existente. A decisão deve permanecer privada; não adicionar uma opção de produto que enfraqueça a verificação.

`test_imported_texture_reader_proposal.gd` contém um protótipo local ao teste e backends instrumentados. Exercita ausência de PNG no modo template, caminhos lógicos intactos, recusas sem fallback e os quatro recursos importados reais do projeto. O modo template é simulado somente nesse protótipo, sem tentar mudar a feature imutável do motor. Isso prepara o contrato e evidencia a falha de suposição; não testa o catálogo de produção corrigido nem certifica PCK/plataformas.

Execução local: **71 verificações, zero falhas/avisos**, Godot 4.7.2 em headless. Os hashes de catálogo, Main e manifest foram iguais antes/depois. O relatório fica em `test-results/imported_texture_reader_proposal.json`. Comando a partir da raiz: `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script assets/art/kit_v1/proposals/test_imported_texture_reader_proposal.gd`.

Após o lock, a alteração sugerida é somente o ramo privado de imagem no agregador, mantendo o retorno atômico atual. O protótipo do teste não deve virar uma infraestrutura de backends em produção. Retestar o leitor real de desenvolvimento e a inicialização normal; execução em template/PCK permanece na etapa futura autorizada.
