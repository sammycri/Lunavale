# Picareta própria — piloto sul

BL-011.05: candidata experimental S/starter, cinco poses e quatro projeções distintas. Não é a família completa nem altera o jogo normal.

## Identidade e fontes

`tool01/source01.png` é o atlas nativo PixelLab de200×56, desenhoa52083a8, SHA42a7a93e8987ba4b470f628074a759001ebc2ad5308aa275b1270991f1cdeeae. Usa as sete cores, duas pontas curvas estreitas e madeira da picareta inicial própria de Lunavale. Pega primária14,32; secundária14,24; cabo termina emy34. K2/K3 compartilham a mesma projeção, K4 é diferente. Receita, camadas nativas, recibo e GIF do serviço acompanham a fonte. Zero gerações incluídas/US$0; nenhuma imagem do usuário ou extração de Stardew é entrada da arte.

`build_fixture01.py` produziu somente metadados em criação exclusiva. Fixturef18c4dfdbd7d302f9507e5b08367f5b71565f57bada4d54b4e85400eacfa8734 preserva os cinco corpos, palmas, rotações, profundidades, segmentos e registro do perfil59858. Oito PNGs únicos compõem a candidata, incluindo idle. Clock475ms, impacto lógico190ms, chaves150/40/40/170/75; não herda140ms do norte. O GIF nativo480ms não define o tempo do jogo.

## Revisão

Execute `./tools/play.ps1 -MiningSouthReview` a partir da raiz. É bancada visual, sem Main ou progresso: Espaço golpeia, P pausa, setas percorrem chaves, R repete, botão de velocidade permite0,5×/0,25×. O botão da ferramenta serve apenas à comparação visual. A ampliação4× fica acima da interface para conter o arco inteiro; o ator47px usa sua escala normal.

O [parecer de fonte](../../../../docs/evidence/e1_tile_alignment_20261022/qa_S_Lunavale_tool01_source_review.md) libera composição focal. O [ciclo02](../../../../docs/evidence/e1_tile_alignment_20261022/south_lunavale_cycle02/report01.json) contém73PNG/duas repetições e amostras de chaves30/60/144. Somente60Hz teve GPU; ciclos de bancada não comprovam HP, energia, contato no cenário ou animação aprovada pelo usuário. Ciclo01 permanece retido por enquadramento da bancada.

O reader passou15verificações de limites N/S. Um erro tipado inicial96b4 foi corrigido para bc4f antes da primeira captura; isso não era defeito do jogo. O [parecer independente do ciclo02](../../../../docs/evidence/e1_tile_alignment_20261022/qa_S_Lunavale_cycle02_review.md) liberou somente Main isolado S/starter. A próxima dependência é executar e revisar esse piloto no cenário, antes de tiers e família. Todos os flags de aprovação/publicação da fixture continuam falsos.

## Piloto no cenário encerrado no escopo focal

`./tools/play.ps1 -MiningSouthPlaytest` usa save exclusivo e somenteS/starter. O [parecer Main](../../../../docs/evidence/e1_tile_alignment_20261022/qa_S_Main02_review.md) aceitou352PNG/quatro casos,3701checks/0 e3615verificações independentes/0: alvo frontal, texturas próprias,190ms/custos/HP/um efeito por golpe e retorno ao idle. Quatro recusas reais antes de construir Main e teardown limpo também conferidos. Isso não aprova família, outros tiers ou rig global nem ativa a candidata no jogo normal.
