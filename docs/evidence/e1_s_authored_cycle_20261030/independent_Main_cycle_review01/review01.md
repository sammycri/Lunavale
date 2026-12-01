# S5 no Main — ciclo starter, parecer independente

**Favorável ao ciclo sul experimental completo, nas três posições observadas. Pode seguir ao ensaio combinado ciclo + novo ponto de FX.** Não encontrei defeito anatômico conclusivo, ferramenta desprendida ou resíduo no repouso que exija reautorar estas fontes antes dessa combinação. Não autoriza publicação normal, família de oito vistas/quatro tiers ou fechamento da E1.

Abri 15 PNGs nativos integrais significativos: frames **12,13,15,25,31,44,45,47,57,63,76,77,79,89,95**. Abri também todos os **96 recortes reais**, em ordem de captura, nas três pranchas de 32 quadros em nearest2×. Cada recorte usa caixa fixa96×112 ancorada pelos pés/câmera do próprio relatório; nenhuma imagem foi retocada, ajustada a alvo ou usada como arte nova. `crop_recipes01.json` registra os recortes. Todos os 96 PNGs originais foram decodificados integralmente e conferidos pelos hashes de arquivo e RGBA.

## Leitura da sequência no cenário

K0/K1 mantêm as duas pegas levantadas e a picareta própria reconhecível. A descida K1→K2 é rápida e discreta, com inclinação forte do tronco. Em tamanho real, ela se lê como o peso de um golpe sul, com cabeça projetada à frente e vista por cima, sem trocar para uma vista de costas. Não identifiquei separação de cabeça/nuca, antebraço interrompido ou mão flutuando.

No contato, os apoios e a pelve permanecem conectados, ainda que as mãos encubram parte da região das pernas na projeção topdown. Em K3, o rebote eleva cabeça e pegas mantendo cabo e metal rígidos. A base de apoio continua legível; não há um novo par de pés, deslocamento do personagem para alcançar a pedra ou alteração da pedra entre as poses. Esse resultado aparece tanto no gesto negado quanto nos dois permitidos, pelas rotas de desenho normal e partição do mundo.

K3 é mantido até a recuperação K4, e a volta ao rosto/repouso encerra o gesto. A mudança de silhueta é perceptível, porém nas sequências não vejo inversão de pose ou ferramenta presa na mão após a recuperação. K4 e o idle posterior ficam visualmente coerentes. **Não interpreto os9px de cabeça/6px de palmas como interpolação por170ms:** são diferenças entre chaves, e a nova pose permanece sustentada. A linguagem é de animação pixel art por poses discretas.

A inspeção percorreu a sequência inteira capturada a cada passo de simulação60Hz. Isso é mais amplo que uma galeria de cinco chaves, mas **não é assistir a um filme a60FPS medidos**, nem avaliar conforto de uma pessoa jogando. A produção das capturas espera renderizações entre passos e altera a cadência de parede. Os ensaios30/144Hz são funcionais, sem captura ótica nessas taxas.

## Alcance, ação e interrupções

Headless02 completou **9 casos, 366 observações, 3.134 checks/0**: três posições ×30/60/144 passos de gesto por segundo. GPU02 completou **3 casos60Hz, 96 PNGs, 1.317 checks/0**. A navegação de chegada permanece60Hz em todos os casos; os pés de cada posição são idênticos entre as três taxas. As três linhas60Hz dos contexts headless e GPU são literalmente iguais.

- Centro distante: R8 inelegível, gesto inteiro continua, HP2→2, custo0, sem mark/contato. Isso mantém o uso livre da ferramenta, sem permitir dano por pixels ou proximidade visual.
- Primeiro ponto amostrado elegível: um tick real de caminhada leva a `(976.6426,340.0042)`. HP2→1, um débito4, um mark, sem item/XP. É uma amostra com folga~6.996px, não a fronteira exata8px nem aprovação de toda a faixa.
- Primeira colisão natural: `(976.6426,345.6042)`, mesmo resultado permitido, sem mover o suporte para favorecer a arte.

Todos os casos visitam K0/K1/K2/K3/K4 em ordem, consomem um token nativo e terminam no primeiro passo que alcança475ms:15/29/69 passos a30/60/144. Fonte e família nativa concordam em cada amostra ativa; contato permanece190ms, intenção/tier/facing capturados permanecem iguais, K4 não contém comandos de equipamento e o idle posterior limpa família/intenção/ferramenta.

A pausa foi acionada por Escape e retomada pelo botão Continuar, antes do contato no caso60Hz elegível. O relógio, intenção, pending, pés, HP e energia ficaram congelados. A troca de mapa e retorno ao título foram testados pelas APIs públicas antes do contato, com cancelamento e ledger preservado: no último caso144Hz do headless e60Hz da GPU. São controles representativos, não todas as interrupções em todas as fases/taxas, e os painéis de pausa/título não estão entre os96PNGs.

## FX legado e próximo gate

Os dois casos permitidos deste lote ainda criam o mark normal em **`(970.8923,365.2115)`**, deslocado da ponta. O efeito se apaga normalmente e não duplica; a posição continua **retida**. Não reabri esse mesmo defeito como reprovação da autoria corporal, porque o protótipo de FX possui um parecer próprio favorável, ainda separado. O lote S5 não instalou esse protótipo nem demonstra automaticamente que a combinação funciona.

Próximo: integrar somente no ensaio opt-in o ciclo S starter completo e o novo ponto de efeito, preparando a pose no instante real do hit. Revalidar contato, negação e lifecycle da combinação e as frações de alcance pertinentes; preservar o teste sem witness para provar o ramo de apresentação recusada sem cancelar dano. Não publicar graftK2 ou assumir os quatro materiais mecânicos a partir destas fontes starter.

## Proveniência e preservação

Auditoria independente: **2.276 verificações, zero falhas, 224 arquivos fixados**. As116fontes dos dois runs são iguais antes/depois e ao disco, incluindo Main, Game, renderer, R8, projeto, fixture, helper e perfil/pointer de mineração. Os dois registros/consoles passam a política estrita sem warnings/erros. Foram restaurados os overrides de progresso exclusivo e liberados os recursos de todos os **12Main** (9+3), sem retenção final. Não é uma auditoria nova dos bytes do save pessoal inteiro.

A tentativa main_headless01 e seu erro `Array`→`Array[int]` continuam preservados. Reconstituí a diferença contra a cópia congelada: somente a criação da lista de taxas mudou para array tipado vazio + appends; não há mudança de domínio, casos, arte ou mecânica. O cache de fontes lê/verifica os três PNGs uma vez por Main e prepara poses sem reabrir imagens a cada quadro. É um resolver DEV de fontes PNG, sem benchmark ou aceite de PCK/exportação.

Nenhum motor/janela foi executado pelo revisor; só arquivos novos deste dossiê foram escritos. A aprovação de fonte anterior e o parecer FX estão fixados por hash. O parecer aqui permanece limitado ao ciclo S starter em três posições; cenários/arte da mina, interface diagnóstica sobreposta, oclusão geral, outras vistas/tiers e publicação continuam com gates próprios.
