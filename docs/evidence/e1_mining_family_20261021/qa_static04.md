# QA independente — montagem04

Gate favorável para capturar as48 combinações SE/SW corrigidas. A publicação permanece retida até a leitura de contato, seguimento, recuperação e repetição no Main real.

Examinei as80 composições alteradas de SE/SW: quatro tiers×cinco chaves×alturas de referência56/47, usando recortes literais ampliados para inspeção. As pegas visíveis permanecem no cabo curto, o cabeçote fica fora do rosto e não atravessa as botas. A promoção do corpo antigoK3 para contatoK2 dá uma postura baixa legível; a novaK3 assenta a cabeça e o tronco mais um pouco, mantendo o apoio. A recuperaçãoK4 de SW preserva a correção anterior que retirou a lâmina da face. A mão distante pequena de SW ainda se liga ao cuff e ao cabo; não certifiquei uma palma invisível dentro da bota.

Uma estática sem minério não prova contato no mundo. As capturas precisam confirmar que K2 agora chega à pedra aos190ms nominais, sem reposicionar ator/alvo, e que a novaK3 não cria arrasto ou salto no caminho de volta. Também não inferi fluidez em tempo real por poses alinhadas.

`qa_contact04_partition_audit.json` documenta a auditoria independente dos9.941 pixels opacos das dez poses. Conferi o `sequence_source.png` contra as cinco fontes próprias de cada vista: raw00/raw01/raw03/candidata/raw04. A partição layers02 não tem sobreposição, perda, acréscimo, recolor ou alpha parcial. As camadas e rigs das chaves0/1/4 são iguais aos03; K2 reutiliza literalmente a camada e o rig da antigaK3. As fontes congeladas e a história03 mantiveram os hashes antes/depois. Os relatórios de partição03 não foram sobrescritos.

O perfil examinado é `assets/art/action_v6/mining_family01/profile_pending04.json`, SHA-256 `f4c43043b473227fa3836b96bb88d5ef1d10e819b7298b4654bac6baeae15978`. A auditoria independente System.Drawing dos32 PNGs, `qa_source_pixels_profile_pending04.json`, passou sem falhas: bytesoriginais e RGBA8 canônico correspondem aos índices, zerando RGB apenas em alpha0, sem motor/importação/exportação por este QA.

`qa_static04_carry_forward.json` confirma que os24 PNGs completos das seis vistas E/W/S/N/NE/NW são byte idênticos aos static03 já examinados; não chamei isso de nova leitura ou recaptura. A possibilidade de reaproveitar as168 capturas03 dessas vistas ainda exige a prova completa de dependências e rastreio final04. A nova captura das duas diagonais continua necessária apesar dos resultados favoráveis de precisão e fluxo relatados pela coordenação.
