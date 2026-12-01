# Piloto leste de espada — inventário e proposta, BL-011.02

Somente planejamento. Nenhuma arte, execução do jogo, alteração de código ou publicação foi feita. O contrato continua sendo o corte nativo existente, sem criar um sistema de combate novo.

O ataque dura **340 ms**, aplica seu evento único aos **120 ms** e cobra **5 de energia no início**. `attack()` captura tier, dano e direção; `sword_pending` é consumido antes do efeito. O contato usa os inimigos atuais, a posição atual do herói, distância menor que75, setor frontal ou proximidade menor que30 e linha de visão. Alcance, dano, recuo, recompensas, pausa, cancelamento e recuperação permanecem como estão. O plano não transforma a ponta da lâmina em condição de dano.

Hoje a espada leste usa os nove quadros genéricos `swing_v3/right`: fonte64×84 com pivô32,70, enquanto o repouso real é64×64/P32,60. Não existe uma família semântica `sword` selecionada no manifesto normal. A arma já é separada, mas os quatro recortes antigos são imagens grandes com pegas e tamanhos diferentes, reduzidas para32px; todos os quadros leste atuais mandam desenhá-la atrás do corpo. São referências próprias a revisar, não um piloto visual aprovado.

Proponho um corte com **uma mão direita realmente fechada na empunhadura curta**, perto da guarda; a esquerda contrabalança, sem fingir uma segunda pega. Corpo canônico64×64/P32,60/REG0,0, densidade56 e apresentação47px. Arma em camada separada, com projeções próprias quando necessárias e uma transformação rígida. O cabo deve terminar junto à mão;2–3 pixels nativos além da pega é apenas um alvo inicial para revisão. Os quatro materiais compartilharão corpo, relógio e geometria aprovada, por metadados, depois do aceite starter.

| Marco proposto | Tempo | Atuação |
|---|---:|---|
| K0 | 0 ms | Repouso leste literal; início nativo continua cobrando energia. |
| K1 | 40 ms | Preparar o corte: ombro/quadril giram pouco, punho junto à guarda, joelhos cedem e pés mantêm apoio. |
| K2 | 120 ms | Corte atravessa o plano à frente do tronco para leste, alinhado ao único evento nativo. |
| K3 | 170 ms | Acompanhar e retirar a lâmina; cotovelo dobra e tronco dissipa o peso. |
| K4 | 300 ms | Mesmo repouso normal; recuperação continua bloqueada até340ms. |

Esses marcos são uma proposta de fonte. A fase mantém a função nativa por trechos: contato120ms corresponde a0,5; não usar simplesmente tempo/340.

A **primeira amostra a autorar após revisão do Root** será somente K1 e K2 leste/starter, acompanhados do repouso existente. Aceite em47px e ampliações literais2×/4×: anatomia e roupa próprias, punho/guarda legíveis, pega sobre pixels reais, cabo curto, arma substituível sem redesenhar corpo e ausência de salto de registro. Diagnósticos sem corpo ficam separados. Não esticar a espada para acompanhar o raio lógico75 nem ajustar o raio à arte. O ciclo, os materiais e a integração só entram depois desse pequeno gate.

O [inventário completo](inventory01.json) registra25 fontes, seus hashes, os nove descritores atuais, os quatro equipamentos e as lacunas. Não foi necessário consultar Stardew Valley para esta etapa: não há uma questão concreta de referência que os contratos e as fontes próprias deixem em aberto.
