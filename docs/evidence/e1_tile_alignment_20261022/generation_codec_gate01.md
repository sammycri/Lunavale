# Codec e despacho puros: execução incremental

22/10/2026. Posterior ao fechamento de Full05; os arquivos novos não estão cobertos retroativamente por aquela regressão.

Root copiou os três drafts congelados para os destinos finais e leu o algoritmo/testes antes de executar Godot. Dispatcher escolhe V1 congelado ou V2 explicitamente, sem fallback. O codec guarda vetores como pares JSON e sementes como strings, regenera pela versão/especificação e compara o layout inteiro antes de devolver os tipos nativos e associar os deltas. É um codec regenerativo, não um importador de mapas arbitrários.

A [execução03](generation_codec_native03/report.json) passou **33.733 verificações, 26 casos, zero falhas**. Inclui os18layouts/IDs/deltas do corpusV1 preservado, seis configuraçõesV2 e dois extremos int64V1;35adulterações re-hashadas e uma recusa por checksum incorreto são contadas separadamente. Seeds, áreas, ordem dos objetos, políticas e HP/removidos incompatíveis são recusados sem piso parcial. Os13arquivos observados ficaram iguais antes/depois; Game/World/Persistence/Main/gerador ativo e pointer normal não foram alterados.

A execução01 já passava, mas somava35recusas re-hashadas e uma de checksum como36re-hashadas. Root corrigiu somente os nomes/contadores do relatório no teste; módulos, fixtures, assertivas e regras não mudaram. A tentativa de editar antes da02 parou numa guarda auxiliar de texto excessiva antes de gravar; a02 reexecutou literalmente o teste antigo e ficou preservada como duplicata, não como novo aceite. [Recibos01/02 e teste original](generation_codec_native01/), [console03](generation_codec_native03/native.txt), [draft inicial e escopo](generation_draft01/handoff.md).

[Revisão independente do incremento puro aprovada](qa_generation_codec01.md):33verificações agrupadas/0erros,13hashes atuais iguais à execução03,18layoutsV1 e554vínculos de entidades conferidos. Não há consumidor normal, Save5, migração/load real, distribuição/artes aprovadas, piso integrado ou conclusão de BL-012.03/E1. Runner normal70 e os savesV4 continuam intactos. A próxima integração deve fornecer o contexto efetivo de seed/dia e comprovar ida e volta de arquivo sem limpar ou remapear deltas.

## Fontes executadas na03

- `scripts/generation/dungeon_generator_dispatch.gd`: `0eebb1fe33074d0b83ebe7bacf16bd4d7852d1e7dabbc6afdaabde70eeef771c`
- `scripts/generation/dungeon_layout_codec.gd`: `25aa93b1795fecf73fa4a5827f40383b68c811e33fb2a84d79b2f1088331ba0e`
- `tests/test_dungeon_layout_codec.gd`: `556e5f8d7fbb7f08c97ceae676cbbe60b063b84638e798347b7e6ea74001ddaf`


O codec valida um envelope autocontido. Não recebe um contexto externo esperado, e os IDs ordinais dos deltas não carregam a seed/configuração. Antes de qualquer associação em Game ou de fornecer mapas de deltas a encode, o futuro consumidor deve comparar a especificação completa fixada (seed efetiva/dia/versão/política/capacidades/tamanhos/digest) com o record da exploração; apenas identity ou ordinal não basta. Aceitar um envelope estrangeiro internamente coerente não é uma prova de migração ou de pertencimento ao progresso atual.
