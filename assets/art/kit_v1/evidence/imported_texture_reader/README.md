# Leitura do catálogo em desenvolvimento e template

20/10/2026. Correção autorizada após a liberação do lock de QA E. Somente o bloco privado de imagem de `ProductionKitCatalog` foi alterado; Main, renderer, sampler, PNGs, metadata, manifest e presets não foram editados por esta frente. Não houve exportação nem geração de arte. O aceite histórico BL-012 e seus bytes capturados permanecem preservados.

O agregado continua exigindo as quatro aprovações do catálogo/metadata e devolve quatro definições ou nenhuma. Não instala perfis. Os caminhos e hashes dos JSONs continuam sob `FileAccess`; a compilação física continua no consumidor.

| Seleção pelo motor | Exigência de imagem |
|---|---|
| `OS.has_feature("template") == false` | PNG original existe, SHA256 coincide e a decodificação tem o canvas declarado |
| `OS.has_feature("template") == true` | Caminho lógico original resolve por `ResourceLoader`, recurso é `Texture2D` e `get_size()` coincide |

O campo `source_sha256` mantém formato e valor como proveniência nos dois contextos. Não há fallback entre modos; não é calculado hash de CTEX nem há readback da GPU. O recurso usa seu caminho lógico `.png`, sem construir manualmente o caminho importado. As validações comuns também recusam referência inválida, hash malformado e canvas nulo, não inteiro, infinito, NaN ou não positivo.

## Verificações executadas

Godot 4.7.2, executável editor em headless, sem alterar suas features. Os relatórios completos e os consoles estão neste diretório, com SHA256 no [índice](index.json).

| Rodada | Resultado e alcance |
|---|---|
| `check_mineral_catalog.gd` | 22 PASS; referências, fontes e compilação das quatro definições aprovadas |
| `tests/test_imported_texture_reader.gd` | 60 PASS; código real do leitor, quatro PNGs e quatro imports reais, recusas e atomicidade |
| `tests/test_native_kit_startup.gd` | 28 PASS, 4 eventos; Main normal instala o lote antes de criar o mundo, Nova história/prólogo por input, slot isolado e liberação de cena/áudio |
| `tests/test_native_material_flow.gd` | 814 PASS, 6.632 eventos, 16 minérios; quatro materiais reais e 12 pisos gerados, sem clones, fontes estáveis |

O novo teste chama o ramo de desenvolvimento pelo leitor privado real. Também chama diretamente o helper real de recurso importado; não substitui o leitor por protótipo e não simula a feature `template`. Um `ImageTexture` em cache, sem PNG original no disco, demonstra que esse helper aceita um recurso real sem bytes de fonte; o desenvolvimento recusa a mesma referência. Um `Resource` que não é textura é recusado por tipo. Canvas incorreto e recurso ausente são recusados. Uma falha de hash inserida somente no cache em memória de ferro faz o agregado recusar todas as definições; `reload()` restaura os dados do disco. Nenhum arquivo de produção é mutado pelo teste.

Leitor, startup e materiais terminaram com hashes antes/depois iguais. Todos observaram Main `bcdcd8c2e6a1c34717749cd3b9d19a507c52e629da1dc9707cf6ab699101228c`, igual à fonte corrente na conclusão. A comunicação entre frentes sugeriu inicialmente uma alteração de Main durante a rodada; a comparação dos bytes mostrou que a versão corrigida já estava no baseline. A rodada não foi descartada com base apenas na ordem das mensagens. A coordenação confirmou o uso dos hashes como autoridade e dispensou uma repetição desnecessária dos materiais.

O catálogo anterior tem SHA `9889942bbcb5cca57107b40c379159e67de8c79865f3bd73d203ab0efd0ced96` e está no [snapshot histórico integrado](../integrated_handoff/source_snapshot/scripts/production_kit_catalog.gd). O catálogo corrigido tem SHA `00849ff61977a027d61cdb04a54d514938c5823cbc41e3f1237924e365dacd81`; este diretório preserva os bytes dele e do teste em `source_snapshot/`. O [protótipo anterior](../../proposals/imported_texture_reader_contract.md) continua identificado como proposta histórica.

## Tentativa preservada e limites

O console `attempts/01_nan_comparison_console.txt` preserva uma falha do novo harness: comparar dicionários contendo NaN por igualdade tratava `NaN != NaN` como mutação. O leitor já recusava esse canvas corretamente. A asserção foi corrigida para comparar a serialização dos bytes antes/depois; não houve ajuste de runtime para obter PASS. A rodada final passou sem falhas ou avisos.

**Não foi executado um template, exportação ou PCK.** A fixture em cache e os imports locais exercitam as APIs reais, mas não demonstram remapeamento dentro de um pacote, disponibilidade dos JSONs exportados, identidade de pixels após compressão, filtragem, desempenho ou funcionamento em Desktop/Web/Android/iOS. Os JSONs de manifest e geometria ainda precisam de inclusão explícita na futura etapa de empacotamento. Essa etapa continua dependente de autorização, sem presets alterados agora.

A documentação oficial explica que originais podem ser convertidos/omitidos do pacote e recomenda `ResourceLoader` para recursos importados; `template` identifica o executável de exportação, inclusive debug. Referências: [FileAccess](https://docs.godotengine.org/en/stable/classes/class_fileaccess.html), [ResourceLoader](https://docs.godotengine.org/en/stable/classes/class_resourceloader.html), [feature tags](https://docs.godotengine.org/en/stable/tutorials/export/feature_tags.html), [Texture2D.get_size](https://docs.godotengine.org/en/stable/classes/class_texture2d.html#class-texture2d-method-get-size).
