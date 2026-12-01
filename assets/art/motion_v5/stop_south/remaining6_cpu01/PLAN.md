# Seis entradas S — propostas CPU01

**Somente propostas para revisão individual da coordenação.** Não há GPU, Godot, controlador, pixel novo, job, cobrança ou publicação neste lote. Nenhum aceite de prefixo foi herdado de S3/S7. A cobertura continua nos dez marcos já aceitos; este lote não entra no AnimationReview10 e não conta 16/64.

Fontes literais: `Rn` é o frame n da corrida S atualmente publicada, com roupa corrigida e registro `(0,4)`; `T2/T3` são raw2/raw3 com roupa corrigida, registro `(0,0)`; `I` é o idle original, registro `(0,0)`. Todos os frames selecionados têm canvas 64, pivô `(32,60)` e metadados íntegros. Cada candidata começa no seu próprio `Rn` real; não começa em uma referência gerada, em outra pose ou num crop ajustado.

| Entrada | Sequência proposta | Holds em ms | Duração | Ponto próprio de revisão |
|---|---|---|---:|---|
| S0 | R0 → R7 → T2 → T3 → I | 35 /45 /50 /70 /40 | 0,24 s | R0→R7 é uma ponte escolhida pela pose, embora o índice volte; punho deve descer, não inverter de forma brusca |
| S1 | R1 → R2 → T2 → T3 → I | 35 /45 /50 /70 /40 | 0,24 s | Apoio direito conclui em R2; braço avançado deve relaxar em T2 |
| S2 | R2 → T2 → T3 → I | 40 /50 /70 /40 | 0,20 s | Apoio é próximo, mas ligação do punho/cabeça à T2 continua nova |
| S4 | R4 → R7 → T2 → T3 → I | 35 /45 /50 /70 /40 | 0,24 s | **Maior risco:** saída entre apoios, aterrissagem esquerda e transferência final não podem parecer duas novas passadas |
| S5 | R5 → R6 → R7 → T2 → T3 → I | 35 /35 /40 /60 /70 /40 | 0,28 s | Prefixo mais longo; R6 precisa relaxar o avanço do braço, sem prolongar outra corrida |
| S6 | R6 → R7 → T2 → T3 → I | 35 /45 /50 /70 /40 | 0,24 s | R6→R7 deve recolher o braço/baixar o pé livre de modo contínuo |

Os JSONs ficam em `candidates/sourceN.json`; os holds são finitos e os intervalos são explícitos. Não há interpolação de anatomia, loop, deslocamento mundial, offset por quadro, alinhamento por bbox ou alteração da cadência do run normal. Reutilizar um frame aceito em outro prefixo **não é** reutilizar sua compatibilidade de entrada.

## Leitura por entrada

Examinei as seis pranchas de chaves em 1× e as seis sequências CPU amostradas 30 Hz em 3×. A roupa se mantém em todas as fontes. O corpo de assentamento T2/T3 é o mesmo existente, porém cada ligação inicial foi lida novamente. O volume/olhar e a rapidez do recolhimento do punho ainda são gates de render real, caso o prefixo seja liberado.

- **S0:** R7 baixa os dois contornos inferiores das botas cerca de 1 px em relação à entrada e recolhe o braço que vinha adiantado. Na prancha isso é fechamento, não reprodução reversa de um ciclo de corrida. A mudança de punho é o ponto de atenção antes de chamar essa ponte fluida.
- **S1:** R1→R2 mantém a bota livre e conclui a descida do apoio direito em cerca de 1 px. T2 mantém esses limites inferiores e baixa o punho. Não avancei a R4, que inicia outro gesto de corrida.
- **S2:** R2 e T2 têm os mesmos limites inferiores de alpha das duas metades `(54,59)`; a diferença principal da ligação é relaxar o braço e endireitar o tronco. Não inseri R3 apenas para tomar seu aceite emprestado.
- **S4:** R4 está entre apoios. R7 baixa o contorno da bota esquerda de 55 para 58 e mantém o direito em 54, com o punho recolhendo. Depois vem a transferência final que precisa ser julgada de novo nesse contexto. Em1×/3× não vejo um novo arremesso do joelho, mas **recomendo revisão prioritária/possível retenção deste prefixo**: não se deve aprová-lo só porque o trecho posterior existe. Não usei R5/R6, que mantêm um avanço de corrida maior.
- **S5:** R5/R6 compartilham limites inferiores `(59,52)`; na prancha, R6 é uma mudança pequena do braço e não cria outro apoio. R7 começa a baixar o pé livre e recolhe o punho. O encadeamento é finito, mas a sensação de ainda correr por mais tempo tem de ser rejeitada se aparecer em movimento. Duração maior não é garantia de suavidade.
- **S6:** R7 baixa o contorno do pé livre cerca de 2 px e se aproxima da postura de frenagem, antes do assentamento. Isso parece plausível como ponte CPU, não prova sua leitura em origem fracionária ou a 30/60/144 updates.

Esses números descrevem alpha nativo, não colisão de sola, IK, qualidade artística ou prova de ausência de deslizamento. A decisão vem da leitura das poses e de um eventual piloto real autorizado, não da contagem. O fechamento do pé livre em T2/T3 e a mudança de olhos/franja continuam visíveis e não foram chamados de piscar intencional.

## Gates e integridade

`boards/sourceN_keys_1x.png` e `_3x.png` mostram as fontes. `sourceN_timeline30hz_1x.png` e `_3x.png` são holds CPU com registro aplicado uma vez, pivô/linha comuns e sem movimento do ator. Amostras posteriores ao fim usam o mesmo idle literal. Não são uma captura Main, câmera ou rasterização 47/56 e não provam entrada de input real, pausa, cancelamento ou término do controlador.

`batch.json` e `source_inventory.json` guardam os seis roteiros, os metadados e 17 fontes/proveniências congeladas. A ordem de merge do catálogo atual foi reproduzida em CPU; não foi executado `Motion.visual` na Godot neste lote. Os pacotes S3/S7, seus índices/PNGs e seus controladores aceitos não foram alterados. Nenhum manifesto, runtime ou launcher recebeu estas propostas.

Próximo gate: a coordenação pode aceitar ou reter **cada sequência CPU**. Só depois se planeja prova real dos prefixos aceitos, com uma reserva própria e sem tratar estas seis pranchas como seis controladores já validados. Não há autorização implícita de geração/pintura, nem plano automático para preencher uma sequência retida.
