# QA independente:64 paradas no jogo normal

**Favorável à integração normal64; regressão80 ainda pendente.** Não há motivo concreto encontrado para reter esta integração depois de um gate80 válido e verde. Isso não encerra outros cartões deE1.

O catálogo normal `c09948bf…` possui todos os clips/atores literais da candidata aprovada, dash/run anteriores intactos,165pins de arte válidos e referências de pareceres com hashes exatos. Bytes ativados e atuais coincidem. A preparação anterior tinha os mesmos dados de runtime; a ativação acrescentou somente data/referências de revisão.

Produção sem injeção: headless22.026/0 e GPU22.909/0,192casos distintos cada (64×30/60/144),624observações,2.022inputs e14.006updates. `Candidate.install=false`, catálogo normal obrigatório, authorflag/allowpendingfalse. Os252hashes before/after/disco coincidem; apenas o catálogo normal difere da rodada candidata. Os192casos e624eventos são idênticos aos registros candidatos. Overrides próprios/restaurados, três teardowns limpos por backend; acesso pessoal falso declarado pelo harness, sem monitor externo.

A auditoria independente executou**3.420verificações/0**,621pins. Decodificou176PNGs novos:169RGBA completos iguais aos anteriores; todos176crops de ator96×76 iguais. As7diferenças(97..103) ficam exclusivamente no retângulo210,388–750,451: o aviso tutorial ainda aparece na produção. Abri os7originais novos e o par97. Ator, câmera, poses e todos os pixels externos são exatos. O toast existente tem relógioUI4,5s separado da simulaçãoMain; não há indício de regressão de animação e não se justifica repetir toda a ótica já feita.

Limites preservados: imagens esparsas60/0,3,7, revisões temporais anteriores porfonte; arena/calibração declaradas, colisão retangular, toque/joypad sintéticos e mapaAPI. Sem certificação de dispositivos físicos, campanha ou descoberta humana. Nenhum teste de regressão80 foi inferido ou aprovado aqui.

[Decisão e limites](review01.json) · [Auditoria/pins/comparação176](audit01.json) · [Verificações](checks01.json). A hipótese incorreta inicial de igualdade binária da preparação foi preservada em attempt01; só o observador foi corrigido, sem alterar produção.
