# PrÃ³ximo diagnÃ³stico de custo por golpe

29/10/2026. RevisÃ£o de fonte, **sem benchmark e sem alterar a facade**. A coordenaÃ§Ã£o medirÃ¡ o percurso Main real antes de escolher uma otimizaÃ§Ã£o. Este documento nÃ£o modifica limites, tolerÃ¢ncias ou critÃ©rios de validaÃ§Ã£o.

## Custo que a fonte permite prever

`replace_deltas` chama `resolve_floor`, que chama `valid` para todos os records, e resolve novamente o piso alvo antes de codificar os deltas novos. No caminho V1, cada record validado gera dados pelo dispatcher e volta a gerar pelo codec; o alvo Ã© resolvido novamente e o encode final gera uma terceira vez. Para N records V1, o caminho chega a aproximadamente `2N+3` chamadas de geraÃ§Ã£o por atualizaÃ§Ã£o de deltas. Em V2, `Codec.decode` regenera cada record; o alvo Ã© decodificado novamente e o encode final regenera, aproximando `N+2`. Estes nÃºmeros sÃ£o contagem estrutural do caminho, nÃ£o duraÃ§Ã£o medida.

`floor_identity` nÃ£o gera pisos, mas valida estruturalmente os descritores. NÃ£o colocar geraÃ§Ã£o no getter de HP de cada frame. No rebuild World, verificar tambÃ©m se a sequÃªncia `floor` â†’ `register_floor` repete uma preparaÃ§Ã£o integral que jÃ¡ foi obtida.

## Medida mÃ­nima antes da mudanÃ§a

Medir o Main usando uma exploraÃ§Ã£o V1 e outra V2, com 1, 12 e um nÃºmero maior representativo de records; distinguir tempo de busca/seleÃ§Ã£o, validaÃ§Ã£o/registro, efeito do golpe, rehash e save. Repetir o mesmo golpe vazio para separar o caminho de render/input. Registrar p50/p95/mÃ¡ximo e fonte/hash, sem usar uma bancada pura como substituta da aÃ§Ã£o integrada.

Ã‰ suficiente a primeira mediÃ§Ã£o revelar custo inadequado no percurso real para justificar o reparo. NÃ£o Ã© necessÃ¡rio escrever uma suÃ­te gigante de performance antes de saber onde estÃ¡ o gasto. A validade de 512 records continua uma regra de formato; nÃ£o foi medida nem prometida fluidez nesse extremo.

## OpÃ§Ã£o recomendada quando o defeito for confirmado

Criar uma sessÃ£o proprietÃ¡ria do estado validado no consumidor, ou um objeto preparado equivalente, com cÃ³pias profundas privadas. A transaÃ§Ã£o de load/new-game valida o estado inteiro uma vez. O objeto conserva os pisos imutÃ¡veis jÃ¡ regenerados, seus descritores completos e rosters. As alteraÃ§Ãµes normais de HP/removidos entram por um mÃ©todo que valida **todo o conjunto de deltas do piso** antes de substituir o record, recalcula o hash V2 e invalida somente sua projeÃ§Ã£o mutÃ¡vel.

A API pÃºblica de `State.valid` permanece estrita para JSON/pack/save/inputs arbitrÃ¡rios. O objeto preparado nÃ£o aceita um record, roster ou `valid:true` fornecido pelo chamador como prova de integridade. Sua preparaÃ§Ã£o tem que passar pelos mesmos geradores/codec canÃ´nicos e o estado interno nÃ£o pode escapar por alias. `snapshot()` devolve cÃ³pia; `unpack`, novo jogo, sono, seleÃ§Ã£o de geraÃ§Ã£o e mudanÃ§a de exploraÃ§Ã£o substituem/inutilizam a sessÃ£o e seus caches de forma explÃ­cita.

Chave do cache de piso: versÃ£o + seed efetiva + dia + modo + Ã­ndice + polÃ­tica + SHA do terreno + capacidades completas + tamanhos solicitados + digest nativo. As capacidades nÃ£o utilizadas continuam na chave. Nunca chavear sÃ³ por `g2:...`, ordinal, posiÃ§Ã£o ou material. NÃ£o reutilizar uma entrada entre specs que por acaso gerem as mesmas posiÃ§Ãµes.

Primeiro ganho pequeno possÃ­vel: evitar a segunda preparaÃ§Ã£o do alvo num Ãºnico registro/build, passando adiante o resultado canÃ´nico que o prÃ³prio consumidor acaba de obter sob a mesma sessÃ£o proprietÃ¡ria. O segundo Ã© validar o novo delta contra um piso preparado, em vez de revalidar pisos nÃ£o alterados. Se `Codec.encode` sozinho ainda custar demais, uma API de encoding com layout preparado deve ser interna ao objeto validado e testada contra o codec atual; nÃ£o tornar um booleano externo uma autorizaÃ§Ã£o para pular regeneraÃ§Ã£o.

## Atalhos que nÃ£o preservam o contrato

- Cache global por namespace que ignora capacidades/polÃ­tica/digest.
- Retornar o dicionÃ¡rio cacheado diretamente e permitir que World/Game/teste o alterem.
- Ignorar a validaÃ§Ã£o porque uma chamada anterior aprovou um dicionÃ¡rio que continua publicamente mutÃ¡vel.
- Aceitar qualquer `expected_context` junto de deltas como substituto de conhecer o record/layout daquele contexto.
- Remover validaÃ§Ã£o de save/load para compensar o custo do golpe.

Um contador de revisÃ£o ajuda a invalidar caches **somente** se a sessÃ£o Ã© dona exclusiva das mutaÃ§Ãµes. Se `Game.dungeon_state` continuar um dicionÃ¡rio pÃºblico alterÃ¡vel por vÃ¡rios caminhos, um contador que esses caminhos podem contornar nÃ£o Ã© garantia suficiente. Nesse caso, preferir corrigir a propriedade do estado ou usar uma comparaÃ§Ã£o de snapshot completo como guarda temporÃ¡ria, medindo o custo de serializaÃ§Ã£o; nÃ£o apresentar essa guarda como otimizaÃ§Ã£o pronta.

## VerificaÃ§Ã£o da futura otimizaÃ§Ã£o

Comparar resultados do caminho estrito e do preparado nas mesmas fontes/casos: V1 literal, JSON V2, seed/versÃ£o/capacidade estrangeira com identidade textual igual, HP/removidos em conflito, input externo mutado apÃ³s preparaÃ§Ã£o, snapshot alterado por alias, seleÃ§Ã£o/sono/load, fonte sem cache e record nÃ£o visitado. Os resultados aceitos/rejeitados, HP, energia, recompensa e arquivos tÃªm que permanecer iguais. Acrescentar a mediÃ§Ã£o Main anterior/posterior para demonstrar que o reparo eliminou a repetiÃ§Ã£o custosa observada.
