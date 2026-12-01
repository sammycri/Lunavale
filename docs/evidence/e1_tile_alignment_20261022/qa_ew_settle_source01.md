# QA independente — novos corpos K3 E/W 01

**Favorável à partição de mãos e montagem experimental com a picareta.** Os dois corpos novos são legíveis em 1× e 6×. Li também os comparativos literais do autor e uma prancha analítica própria com K2 proposto (o antigo K3), novo assentamento K3 e K4 preservado. Não executei Godot nem alterei assets, perfil, runtime ou testes.

Em E, a cabeça mantém volume, cabelo, face e perspectiva; o colar continua ligado ao pescoço e aos ombros. As mangas e os antebraços chegam aos cuffs/palmas sem corte preto ou pele inventada na junção. A mão mais distante permanece distinguível da bota elevada. A cintura reduz o espaço do tronco de forma pequena e coerente com o assentamento; os pés não deslizam.

Em W, pescoço, ombro e antebraços conservam a cadeia visual até as duas mãos. A bolsa acompanha o tronco, com a parte inferior naturalmente sobreposta pela perna; não há o fragmento alto tipo gancho encontrado no reparo anterior de SW. Os cuffs continuam separados da pele e a mão próxima da perna não parece amputada. O pequeno assentamento é distinto de K2 em ambas as fontes. A imagem de K4 permite reconhecer o retorno à postura ereta, mas três poses estáticas **não demonstram um retorno fluido** no ciclo real.

A auditoria `qa_ew_settle_source01_audit.json` passou **2.859 verificações, zero falhas**. Reconstruí os quatro arrays NPZ a partir das seleções, deslocamentos e 17 junções explícitas por vista; o composto RGBA é idêntico ao PNG retornado. Conferi cada alteração declarada e as 44 fontes do perfil a071, que permanece intacto. Os números abaixo são prova de procedência, não o critério de anatomia:

| Fonte | Cabeça literal +1y | Antebraços literais +2y | Palmas observadas | Pixels opacos |
|---|---:|---:|---|---:|
| E | 462 px | 125 px | P36,42 `#fac891`; S44,42 `#ffa36c` | 885 |
| W | 452 px | 109 px | P28,43 `#fdb77d`; S20,43 `#ffa36c` | 899 |

Todo RGBA de y54..63 é literal da fonte original, incluindo os pés. As palmas são pixels de pele da fonte movidos com seus antebraços, não sockets colocados sobre roupa. A paleta é a original; nenhuma ferramenta aparece pintada no corpo. Em W, o único pixel órfão histórico (58,35) continua ausente como nas camadas já aprovadas. Os arrays autorais são `upper`, `legs`, `joins`, `forearms`; ainda não equivalem à futura partição de oclusão `body_base`/`hands_front`.

Pode seguir a partição complementar e a montagem experimental, mantendo esses dois PNGs imutáveis. A próxima revisão precisa confrontar a união exata das camadas com estas fontes, selecionar somente mãos/cuffs/contornos pertinentes na frente do cabo e verificar as duas pegas reais, a cauda curta e o cabeçote fora do rosto. O novo perfil, precisão, ciclo completo e contato com os quatro minerais normais, quatro minerais novos e pedra 2×2 continuam pendentes. Não foram aprovados Main, publicação, taxas/tiers, oclusão mundial, desempenho ou E1. SHAs e referências estão no JSON irmão.
