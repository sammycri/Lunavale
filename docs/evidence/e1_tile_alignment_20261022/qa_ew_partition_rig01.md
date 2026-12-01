# QA independente — partições e rig documental E/W 01

**Favorável ao perfil pendente e à composição experimental no renderer.** A autorização `approved_partition_and_experimental_rig=true` do JSON irmão cobre as fontes complementares e o rig documental de palmas observadas. Não significa que uma montagem com ferramenta, precisão no renderer, ciclo Main ou publicação já tenham sido aprovados.

Vi os quatro PNGs nativos e duas pranchas analíticas 6× com base, frente e união. A frente contém as palmas/cuffs e seus trechos distais de antebraço pertinentes, mantendo face, cabelo, tronco, bolsa e pés na base. Em cada vista, a seleção frontal é **byte a byte igual à antiga seleção frontal aprovada deslocada +2y**, acompanhando os antebraços reais. Não foi incluída face ou roupa adicional para esconder o cabo. A união recompõe a anatomia anteriormente aceita, sem corte ou fragmento solto.

| Vista | Base | Frente | Fonte total | Palmas reais K3 |
|---|---:|---:|---:|---|
| E | 760 | 125 | 885 | P36,42 `#fac891`; S44,42 `#ffa36c` |
| W | 790 | 109 | 899 | P28,43 `#fdb77d`; S20,43 `#ffa36c` |

A auditoria independente `qa_ew_partition_rig01_audit02.json` passou **120 verificações, zero falhas**: todos os RGBA recompostos, máscaras, quatro NPZ de camada única, hashes dos arquivos retornados, palmas, fases e profundidades conferidos; zero perda, sobreposição ou recoloração. As 44 fontes do perfil a071 e os PNGs corporais permanecem intactos. As snapshots dos ledgers distinguem a entrega corporal anterior (9 operações) da entrega cumulativa de partições (13 operações), todas gratuitas, zero IA/US$0.

O K2 proposto usa o corpo antigo K3. Em E, palmas P36,40/S44,40 e ângulo90° são os da comparação estática já aceita, incluindo a atualização explícita da palma secundária que era44,42 no rig antigo104°. Em W, K2 mantém o rig antigo literal. K3 usa as novas palmas observadas, E90°/W−1,8490959858 rad, e a origem da ferramenta na palma primária. As camadas ficam em0/20 e a ferramenta em10, conservando a segmentação própria da picareta curta. Pivô32,60, canvas64, escala56 e registro0,0 permanecem. Frames0/1/4, limites de fase e demais campos do clip devem continuar literais no builder.

O primeiro auditor externo exigiu equivocadamente que o socket secundário E também fosse literal do antigo104°. Preservei sua retenção. O sibling02 reconhece a mudança44,42→44,40 já explicitamente aceita no preflight E90; não houve mudança de asset/rig para satisfazer o auditor. O encaixe geométrico secundário nativo calculado é0 em E e cerca de0,71989 px em W em todos os tiers, apenas diagnóstico de rig rígido: não é a precisão arredondada do renderer em47/56 nem uma garantia de pegas em todas as frações.

O handoff ainda não contém PNG de corpo+picareta montados; não alego ter visto essa composição nova. O próximo gate é gerar o perfil completo pendente e revisar as montagens reais no renderer, inclusive faces, mãos, cabo/cauda, oclusão sobre as botas e retorno K3→K4. Depois vêm precisão e ciclo Main nas fontes normais e opt-in, taxas, tiers e planos aplicáveis. As retenções anteriores de contato E/W continuam abertas até essas provas. Não executei Godot e não alterei arte, runtime, testes, perfil, catálogo ou histórico.
