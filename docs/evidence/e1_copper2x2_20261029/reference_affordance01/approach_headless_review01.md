# Aproximação — seis observações técnicas independentes

29/10/2026. **Diagnóstico concluído, `is_gate:false`.** O motor do coordenador executou1.733 verificações/seis condições/zero falhas; a auditoria independente deste revisor conferiu53 testemunhos sem falha. Não executei motor ou janela. Não há PNG novo nem aceite visual dessas posições próximas.

O probe usa S-direita, SE e E-inferior, cada qual com cena/progresso novos,HP2 e um único golpe2→1. As condições de centro reproduzem exatamente os metadados do primeiro efeito nas capturas originais retidas. Em cada par, o outro caso começa no mesmo centro e segura movimento normal até o primeiro desvio físico; não há escrita/recuo/correção da posição. SE conserva o deslizamento axial normal no primeiro bloqueio, em vez de inventar uma posição diagonal ideal.

Conferi a atribuição do bloqueio independentemente: os tiles do layout canônico preservado dão terreno livre nos três candidatos consultados; a interseção do corpo proposto com todas as footprints encontra somente o minério ordinal1. O último passo é o primeiro desvio da trajetória livre, e a posição final é a efetivamente produzida pelo movimento normal. A consulta de bloqueador sozinha não foi tratada como caminhada.

| Par | Movimento natural adicional | Movimento da âncora metálica no mundo | Âncora metálica→feedback: centro / próximo |
| --- | ---: | --- | ---: |
| S-direita |7.47px |0X,+7Y |16.00 /10.02px |
| SE |12.17px |+9X,+8Y |25.36 /13.52px |
| E-inferior |3.73px |+4X,0Y |11.60 /9.88px |

Os valores são âncoras transformadas do renderer e pontos de feedback gravados, **não medidas de vão visível ou de toda a máscara opaca**. Os deslocamentos inteiros da âncora são coerentes com o arredondamento normal da origem do desenho. O ponto de feedback permanece exatamente igual dentro de cada par, pois depende da mesma célula/face; clip, vistas da ferramenta, fontes e timing também permanecem literais. O evento continua na terceira pose, em0.20s paraS/SE ou0.15s paraE sob a quantização60Hz, com um único débito4 e nenhum prêmio parcial. Alvo/recursos/contexto continuam intactos.

Assim, a distância de aproximação é comprovadamente uma variável da composição: ela translada o metal enquanto o feedback continua fixo na superfície da célula. Não houve mudança de fonte, retiming, retarget da ferramenta ou regra deHP para produzir essa diferença. **Isso não prova que aproximar até colidir seja uma solução suficiente.** A separação de âncoras ainda é diferente de zero, mas tampouco uma distância não nula de âncoras prova ausência de sobreposição do metal real. A revisão gráfica dessas posições precisa examinar os pixels e as superfícies.

O campo `contact_expected` observado é o marco interno do próprio clip (`contact_native`), não a rocha. Seu pequeno `contact_error` demonstra registro interno e não pode aprovar contato com o minério.

Os centros continuam aplicando o mesmo efeito/custo e continuam permitidos pelo contrato atual. Um resultado melhor perto da colisão não permite abandonar os casos distantes, certificar a faixa entre os extremos ou encerrar a retençãoGPU01. A amostra também não cobre os demais pares, norte oculto, outros tiers ou outras taxas.

O novoBL-007.08 é uma localização coerente para decidir a região elegível anunciada, a atuação rígida e as superfícies/efeitos em conjunto. BL-012.03 permanece bloqueado por esse contrato; os avanços técnicos e o aceite estático de fonte continuam preservados. Esta observação não demonstra regressão da família publicada em seu escopo anterior, não reabre a fonteW aceita e não autoriza publicação.

Recibos, pins, contas e comparações literais: `approach_headless_review01.json`, com auditoria somente leitura em `audit_approach_headless01.py`. O corpus original e os gates anteriores não foram reescritos.
