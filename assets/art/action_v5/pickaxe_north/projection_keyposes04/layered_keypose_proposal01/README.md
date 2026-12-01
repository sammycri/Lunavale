# Proposta de três keyposes N por autoria em layers

**Proposta para revisão, sem novos pixels de jogo, job ou custo.** A retenção do N04 está em `../body_probe01/coordination_review.md`; os brutos e seu índice permanecem intactos. Não proponho aproveitar as mãos incorretas da ponte nem expandir aquele lote.

![Esquema anatômico e envelopes de redesenho](anatomical_proposal.png)

O desenho é um diagrama técnico, não um sprite candidato, uma composição Main ou uma promessa de visibilidade. As quatro referências em `literal_references/` são cópias exatas do idle N e das três ferramentas aceitas como insumos estáticos. SHA256, geometria e juntas constam em `anatomical_plan.json`.

## Três momentos que valem desenhar, depois de autorização

| Pose | Atuação corporal proposta | Mãos e ferramenta |
|---|---|---|
| A — carga alta | Ombro direito elevado; quadril carrega à direita, joelhos articulados sobre as mesmas solas. Caixa torácica abre e pescoço/cabelo acompanham o esforço. | Longa literal, P mundial(12,−28), rotação0. Direita na pega(46,298;24,638)nativa. Esquerda livre(20,32), com palma visível ao lado do peito. |
| B — ponte **inerte** | Ombro esquerdo sobe para receber a mão, ombros mudam de inclinação, quadril começa a descer. O cotovelo aparece lateralmente; não há volume indeterminado acima da cabeça. | Intermediária literal a−10°, P(38,27), S(39,913;20,570)nativos. Duas palmas completas em suas camadas. É estudo de projeção/repega, **não** pose canônica na fronteira ativa. |
| C — drive | Quadril cai3px nativos em relação ao idle, joelhos dobram, peito inclina para frente/esquerda em relação à pelve. Ombros descem, cinto/camisa comprimem; cabeça vem junto do pescoço. | Curta N03 literal, transformação de referência da fase.45. P(33,320;41,761), S(36,202;37,675)nativos. Não é garantia de atingir essa fase depois de toque precoce. |

A→C muda ombro direito y27→33, cabeça central y14→18 e joelhos y50→52, enquanto o quadril continua apoiado pelas mesmas botas. O impulso vem da relação pernas→pelve→caixa torácica→ombros; cabeça acompanha essa cadeia. Essa é a diferença concreta para os corpos antigos que só inclinavam o cabelo com cintura/pernas congeladas. O contorno dos braços e do torso será realmente reconstruído, não arrastado inteiro nem definido apenas por sockets.

Os dois ramos geométricos de cotovelo estão preservados no JSON; o desenho usa o ramo lateral como hipótese. Margens nominais de extensão: B/esquerda≈0,97px nativo e C/esquerda≈1,20px; são estreitas e exigem inspeção do desenho, não relaxamento de braço. Os números só mostram que os endpoints propostos cabem nos comprimentos nominais. Não aprovam volumes, ombro, cotovelo, perspectiva ou continuidade. As posições de pega entre vistas ainda precisam de julgamento de repega/material3D.

## Autoria exata, sem outra geração

Usaria `pixelart_workbench draw` gratuito, três poses independentes, com vistas de exportação para **base corporal**, **braço direito completo**, **braço esquerdo completo** e **composição**. Não foi enviada receita de desenho nem criado ID. A consulta de documentação foi somente leitura.

Cada braço terá uma cadeia de pixels íntegra: encaixe de manga no ombro, volume do cotovelo, antebraço, cuff, punho e palma com polegar. As palmas serão pequenas massas de pele3×4px aproximadamente, ajustadas ao desenho real, com contorno/luz da referência; não dois pontos pintados no grip. O centro da pega só poderá ser medido **na palma produzida**, com pixels e fonte individual preservados. Se não corresponder, reportaremos a discrepância; não relabelaremos o socket para ocultá-la.

O core será opaco sob os braços, restaurando camisa/pescoço quando o braço antigo for retirado. Cabeça/nuca manterão coroa, tufos e mecha curva quebrada do idle ao articular com o pescoço; não serão a massa redonda substituta do N03 nem um recorte inteiro deslocado como solução. A máscara proposta libera cabeça/pescoço, ombros/torso, pelve/joelhos e canos das botas. **Só as duas faixas de sola y56..57 ficam exatas**. A antiga proteção integral de y44..63 é removida da proposta; ela impedia a atuação de pernas. Polígonos de envelopes e faixas protegidas estão no JSON. Antes da execução, as máscaras finais precisam seguir a segmentação real, não aplicar cegamente caixas largas.

## Profundidade e prova de palmas

Ordem N proposta: ferramenta literal atrás; braços/palmas completos que passam à frente do personagem no mundo; core com torso/cabeça por cima; somente os trechos realmente laterais de braço/mão voltam à frente quando a profundidade permitir. Nada de pele sobre cabelo/costas para fingir contato, recortar janela no core ou deslocar o ator. Cada braço oculto continuará existindo como PNG/layer integral para inspeção de palma e cuff. Uma prancha isolada mostrará as duas cadeias completas e outra a oclusão composta real.

A ferramenta longa tem canvas próprio: sua aresta pode ficar acima do canvas corporal64×64 sem ser cortada por ele. A ponte média cruza a faixa da cabeça e pode ficar momentaneamente oculta; a drive curta tem risco de metal/contato continuar escondido. Isso permanece um **gate artístico**, mesmo com palmas corretas. Três estáticas podem provar anatomia/identidade/atuação de origem; não demonstram um golpe pesado, mudança de vista contínua ou duração da oclusão. Se a preparação não ler como carga ou a ferramenta desaparecer nos três momentos, o estudo deve ser retido antes de qualquer lote.

## Limite arquitetural e entrega posterior proposta

B usa a vista média só na preparação inerte. Ela não pode entrar na janela física N03 nem substituir sua geometria por esse diagrama. A chegada à vista curta canônica, a repetição exata do prefixo na retirada e o adaptador inerte seguem sem implementação/aceite. Uma quarta ponte canônica pode ser necessária depois; esta proposta **não a autoriza** nem esconde a lacuna.

Se a coordenação autorizar estas três autorias: guardar receitas/IDs/PNGs/layers; conferir palmas no source e solas exatas; revisar composição1×/4× com as ferramentas literais antes de Main-holds. Só então escolher o próximo gate. Não há plano de ciclo amplo nesta entrega. **0 gerações incluídas, US$0, 0 jobs; sem runtime, CoreAPI, GPU ou alteração do projeto.**
