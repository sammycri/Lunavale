# Proposta de contato corpo a corpo próprio — BL-007.09

**Substituir explicitamente a elegibilidade radial legada por interseção entre um volume de golpe autorado e um volume de corpo do inimigo. O primeiro piloto fica restrito a E/starter e slime.** Isto é uma proposta antes de código, não uma alteração silenciosa de alcance nem um aceite do combate. As demais espécies recebem dimensões candidatas abaixo; nenhuma está aprovada sem o respectivo ensaio visual.

## Evidência e limite da referência

A consulta estática privada autorizada confirma três relações conceituais: a área de ataque depende da direção, da caixa corporal de quem golpeia e da etapa da animação; essa área é encaminhada à resolução de dano; o monstro decide se recebe dano dessa área antes da transação. Isso sustenta separar o volume do ataque e o corpo atingível. Não prova os números apropriados para Lunavale, oito vistas, nosso evento único, contato de pixels ou ausência de outras regras fora dos métodos examinados. Não executamos o jogo/assembly e não copiamos implementação, CIL ou arte para esta proposta. Os hashes da consulta estão em `proposal01.json`.

Em Lunavale, o problema observado não é apenas um raio grande: `front60` sofre dano longe da lâmina e do arco, e `near_behind24` sofre dano atrás do personagem enquanto ambos aparecem à frente. A lâmina E e o ciclo próprios podem ser usados; a aprovação restrita da integração não aprovou esses contatos. O quadro imediatamente após o evento já inclui os 12 px de recuo nativo do inimigo, portanto não serve como medida do contato anterior ao recuo.

## Contrato mínimo próprio

O golpe continua durando **340 ms**, com **um evento aos 120 ms**, energia **5 no início**, direção/equipamento/dano capturados e ator bloqueado durante a ação. Pausa congela; mapa, título e morte cancelam; entrada repetida não reinicia; não há reembolso comum. A posição do inimigo e a linha de visão são reavaliadas no evento, na ordem nativa anterior à atualização de IA desse mesmo passo. Não se captura um alvo para depois persegui-lo.

No início, capturar também o identificador e a revisão de um perfil lógico de golpe, correspondentes à arma/tier e à vista autorizados. O perfil é dado explícito; o runtime de dano não lê textura, alfa, câmera, cache de desenho ou estado de uma prévia. No piloto, somente `starter/E/impact01` está autorizado. Trocar seleção, clicar atrás ou melhorar equipamento durante o gesto não troca esse perfil. Um perfil inválido deve recusar o começo antes de cobrar, com motivo observável; não pode escolher uma arma ou caixa substituta silenciosamente.

No evento, consumir o token uma vez; formar o volume a partir dos pés do ator bloqueado e da direção capturada; obter os corpos lógicos atuais dos inimigos vivos; aplicar interseção e a linha de visão nativa entre as mesmas posições de pés já usadas hoje. Não há círculo amplo como segunda autorização, exceção de proximidade atrás, busca de alvo mais próximo ou ajuste para o ocupante. Um corpo grande pode ser atingido quando parte dele realmente ocupa o volume frontal, mesmo que seu centro não esteja dentro dele. Isso é diferente de autorizar qualquer centro próximo.

A espada continua fora de `WorkIntent` e da seleção de células. Tiles servem para escala e análise, sem obrigar o inimigo a ocupar um tile inteiro ou transformar o golpe em mineração.

Resolver todos os corpos elegíveis do mesmo evento uma vez por ID, preservando o sweep múltiplo atual. Registrar o contato e a posição anterior ao recuo; só então aplicar dano, recuo nativo de 12 px, tint de ferimento, som e remoção/recompensa. IDs/namespace da mina, recibos e deduplicação de item/dinheiro/XP continuam nativos. Nenhuma recompensa por golpe parcial, nenhuma alteração no sistema de entrega de itens.

## Piloto E: números derivados da nossa arte

Unidade lógica: tile de **32 px**, herói de referência **47 px**, fontes próprias com densidade **56** e pivô **(32,60)**. Na pose E de corte aceita, a palma está em `(45,35)`, a pega da arma em `(8,12)` e a ponta metálica em `(34,30)`. O começo de aço visível escolhido para a análise é `(15,16)` da fonte própria; não é a guarda dourada. A transformação sem arredondamento coloca essa base em aproximadamente `(16,786; −17,625)` e a ponta em `(32,732; −5,875)`, relativos aos pés. São medidas da arte própria congelada, não da referência comercial.

Proponho uma **cápsula com A=(17,−18), B=(33,−6), raio=3 px** no instante de impacto. Comprimento do eixo 20 px; espessura total 6 px; caixa ampla `[14,36] × [−21,−3]`. A ponta fica a cerca de um tile à frente, sem alongar a espada. O raio é um candidato explícito para espessura da lâmina, arredondamento e pequena tolerância de leitura, a validar junto ao rastro; não uma tolerância a aumentar após observar um alvo que falhou. O runtime usaria esses números autorados, sem medir aço/alfa em cada golpe.

Interseção fechada com fronteira documentada: distância quadrática entre o eixo da cápsula e o retângulo do corpo menor ou igual a 9. Testar tangência e ambos os lados de ±1/64 px; não adicionar epsilon expansivo nem `grow()` escondido. A caixa ampla serve apenas para reduzir candidatos; ela não autoriza dano sozinha. A matemática deve ser independente da taxa de atualização e da origem fracionária.

Com o corpo candidato do slime abaixo, os centros frontais ficam atingíveis até aproximadamente **46 px** em condições alinhadas: 36 px da borda da cápsula mais 10 px da meia largura do corpo. Isso não é um novo raio universal. Deslocamento lateral, altura do corpo, espécie e parede mudam a interseção. O teste `front60` passa deliberadamente a falhar; `near_behind24` também. Essa é uma mudança pública e registrada do contrato de combate, dependente de aprovação antes de implementar, não uma correção visual disfarçada.

## Corpos atingíveis candidatos

Caixas relativas aos pés/registro atuais, em coordenadas do mundo 2D. Diferem do collider de navegação **18×10**; não modificar colisão de chão, velocidade, IA, registro do sprite ou escala. Não representam um novo simulador 3D. Não variar a caixa pela oscilação de folhas, asas, braços ou frames de respiração.

| Espécie lógica | Visual atual | Retângulo candidato `(x,y,w,h)` | Justificativa e limite |
| --- | --- | --- | --- |
| slime | Altura 36; largura de frames aproximadamente 22–36 | `(-10,-18,20,16)` | Massa do corpo baixo; folhas decorativas fora. Piloto obrigatório antes de aceitar os números. |
| bat | Altura 36; asas de aproximadamente 25–46 de largura | `(-7,-23,14,16)` | Tronco/cabeça central; não tornar a envergadura inteira atingível por conveniência. Exige ensaio em todos os frames de voo; sem seguir o alfa. |
| machine → crystal_crab | Altura 36; largura aproximada 39–45 | `(-12,-23,24,18)` | Carapaça central, sem usar toda a extensão das pernas. A espécie lógica continua `machine`. |
| guardian | Altura 72; largura aproximada 61–69 | `(-18,-44,36,40)` | Corpo maior, sem transformar braços ou aura em alvo. Dimensão de 1,125×1,25 tile; revisão óptica específica, não multiplicar a caixa do slime automaticamente. |

Essas medidas são uma primeira autoria de design proporcional ao catálogo atual, **não encaixes certificados de silhueta**. Primeiro aprovar uma caixa de slime sobre os seis frames próprios e a escala 36. Depois fazer o mesmo para as outras três espécies, antes de usá-las no runtime. Não preencher corpo desconhecido com um raio genérico: excluir a entidade sem perfil e registrar a espécie ausente. O gesto válido continua livre e pago; não reembolsar nem cancelar a ação inteira porque um inimigo não tem metadados. Isso difere do perfil de ataque inválido, recusado antes do começo. As artes atuais dos inimigos ainda possuem limitações de direções/animação, cujo refino permanece na etapa própria.

## Feedback correspondente ao contato

O arco dourado atual de raio 48 não pode permanecer como promessa de alcance do novo piloto. Substituí-lo explicitamente, somente no piloto, por um rastro curto autorado na passagem da nossa lâmina, dentro da leitura da cápsula aprovada. Não aumentar a lâmina, esticar o bitmap, mover o corpo, avançar o inimigo ou reposicionar o contato para tocar uma imagem. Antecipação e gesto livre continuam existindo sem inimigo.

Num acerto, guardar um ponto geométrico dentro da interseção real entre cápsula e corpo **antes do recuo**. O pequeno flash de impacto e seu som partem dessa amostra; nunca da posição posterior já afastada. Dano e flash devem concordar no mesmo ID/evento. O rastro de movimento pode aparecer no erro; o flash de acerto, o tint e o som de hit só aparecem quando houve dano confirmado. Uma parede mantém o gesto e produz erro, sem flash no monstro através dela. Oclusão é tratada pela ordem normal das camadas, não por mover o efeito sobre cabelo ou à frente de qualquer objeto.

O efeito não autoriza dano: o contato é a interseção lógica e LOS. Alfa pode ser observado offline na revisão artística, nunca consultado na elegibilidade. Sem certificação visual, registrar o defeito; não converter dano efetuado em prova de que a lâmina tocou.

## Sequência mínima de aprovação

1. **Aprovar contrato/dados E+slime antes de código.** Rever cápsula, corpo e rastro na arte própria em 47 px e nas seis poses do slime em 36 px. Uma vista/arma/espécie; sem gerar família nova. Se a leitura falhar, redesenhar os dados/feedback de forma declarada e congelar um sucessor antes de novos alvos.
2. **Um piloto Main privado E/starter.** Reaproveitar o piloto 06 e as nove guardas. Matriz de dez contextos × 30/60/144 = 30 ações: frente 12/24/36, limite 46−1/64, limite 46+1/64, frente 60, atrás 24/45, fora 80 e parede 24. Etiquetar como arena controlada. Asserções antigas de dano radial são substituídas por oráculos independentes de interseção; as de custo, clocks, captura, pausa, cancelamento, Save5 e recibos permanecem. Não aprovar outras direções por herança.
3. **Testar evento e leitura antes do recuo.** Registrar corpos/volume/LOS/interseção, pés, ID, HP, energia e ponto do flash antes do deslocamento; depois registrar os 12 px nativos realmente aplicados. Guard de IA mantém navegação real e espera o primeiro movimento real; um spawn declarado em 50 px é candidato para entrar na borda de 46 durante a antecipação, sem conduzir/mover a entidade por tick. A transição outside→inside precisa ser observada, não presumida. Capturas contínuas 60 Hz em frente 24, limite e erro atrás 24; demais limites podem usar imagens pontuais sem repetir campanhas redundantes.
4. **Só então ampliar.** Aceitar separadamente os outros corpos e cada vista/arma com seu volume próprio. Não girar automaticamente a cápsula E para N/diagonais porque perspectiva e pegas são outras. Tiers capturam seu perfil geométrico no início; nenhuma expansão das espadas enquanto BL-007.09 estiver bloqueante. Oito vistas/coerência final continuam gates próprios.

Este trabalho corrige o contrato do contato existente em E1. Não cria combos, parry, novas defesas, ataques de inimigos, telegráficos, dano elemental, drop no chão ou revisão de IA; esses sistemas continuam com seus itens do backlog/E4. Nada nesta proposta foi executado em engine ou publicado.
