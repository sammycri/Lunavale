# N04 — hipótese pequena antes de qualquer desenho

Proposta documental, **não autorizada como arte, perfil ou runtime**. N03/fontes47 permanecem intactos e retidos. Não executar outro lote denso a partir desta tabela. O objetivo é decidir se um corpo que atua e a projeção da ferramenta tornam o golpe legível, mantendo pés/apoio mundial, identidade, escala e contato verdadeiro.

## Quatro momentos corporais para primeiro julgamento

|Momento|Intenção do corpo|Braços/ferramenta|Limite a julgar|
|---|---|---|---|
|0 — neutro real|Quadril e caixa torácica equilibrados sobre os pés, joelhos com repouso plausível; mesma pessoa do idle.|Uma mão próxima carrega a ferramenta, outra solta. Não começar com o braço primário atravessando as costas.|Emenda sem saltar massa/roupa/cabelo.|
|1 — carregar para o lado|Apoio passa para a perna de carga sem mover a sola; quadril e ombros se opõem. Cotovelo próximo abre para o lado antes de subir.|Passagem inerte lateral em torno da fase0,10; o conjunto sai da silhueta, não só a ponta.|Elbow e punho visíveis em algum trecho, sem alongar cadeia.|
|2 — antecipação alta|Ombro elevado pela escápula e tronco atuado, cabeça acompanha o pescoço. Lean proposto3world e elevação do ombro2,5world são hipóteses de articulação, não offsets de bitmap.|Ferramenta acima/lateral da coroa por0,20..0,28; secundária livre na preparação, chega ao cabo durante a descida.|A pose desenhada precisa sustentar esse ombro sem esticar torso/pescoço ou inflar cabelo. Contagem de alcance não aprova anatomia.|
|3 — drive/impacto próximo|Joelhos/quadril/ombro descem de modo conectado, pés mantêm apoio. Torso desfaz a carga em oposição ao braço; cabeça reage ao esforço, não lidera sozinha.|Primeiro contato próximo esperado na região de0,526; ao fim vazio0,58, ombros aproximadamente1world abaixo do neutro. Retirada percorre o prefixo alcançado e termina num neutro real.|Minério próximo segue ocultável pelo corpo. É necessário ler força e relação com a rocha antes/depois, não prometer aresta sempre visível.|

As quatro primeiras fontes a considerar seriam0 / passagem0,10 / antecipação0,20..0,28 / drive perto de0,526. A posição final0,58 e o retorno estão planejados no rig, mas não devem ser preenchidos com dezenas de fontes antes do aceite desses momentos. A escolha final das quatro deve ser confirmada pela coordenação.

## HipóteseA: mesma vistaN curta, teste geométrico documental

Para não obrigar o braço distante a atravessar todo o corpo durante a carga, esta hipótese usa **mão direita na pega primária inferior, esquerda livre→secundária**. Não é uma troca de nomes nos PNGs existentes: exigiria palmas, mangas, cotovelos e core próprios. Os comprimentos das duas cadeias foram mantidos. Nenhuma posição depende do minério.

|Fase|Ponta relativa aos pés|Giro2D|Janela|
|---|---|---|---|
|0|(2,−26)|−15°|inerte|
|0,10|(14,−31)|−5°|inerte, arco lateral|
|0,20..0,28|(12,−46)|0°|inerte, antecipação alta sustentada|
|0,34|(0,−37)|5°|início ativo, raio25|
|0,46|(0,−28,5)|5°|ativo intermediário|
|0,58|(0,−20)|−5°|fim ativo, raio8|

Duração continua0,42s. A antecipação inerte aumenta de0,084s para0,1428s; a descida ativa dura0,1008s, seguida da retirada até0,42. O espaço ativo conserva a linha vertical e os girosN03, mas **o timing mudou e não foi testado noMain/solver**. A mudança de janela/metadata/retorno precisará de revisão própria antes de qualquer captura. A ponta ativa continua no semiplanoN e raio≤25; o preparo alto não faz contato/LOS/custo.

O [estudo somente numérico](proposal_n04_rig_study.json) percorreu11601amostras, sem instalar perfil ou chamar contato. Nenhuma cadeia saiu de seus comprimentos na segunda hipótese de arco. Folgas mínimas nativas: esquerda0,615 de extensão no fim vazio e1,146 de dobra; direita1,030 de extensão no preparo e4,624 de dobra. **A esquerda perto do fim é estreita**, e o alcance livre esquerdo perto da chegada é rápido: o maior passo de cotovelo é0,041world por0,00005fase, cerca de1954world/s naquele trecho se tomado como velocidade instantânea. Não considero isso atuação natural aprovada. A primeira tentativa de linha direta ficou preservada com665falhas reais de dobra; não foram relaxados comprimentos. Houve uma única continuação de arco autoral para evitar atravessar a articulação, não uma busca de alvos.

Com as proporções atuais, mãos literalmente acima da coroa são incompatíveis com ombros neutros: ombro≈−22,66world, coroa≈−45,3; braços totais≈12,89/13,32world. A hipótese propõe **metal acima/lateral e mão perto da têmpora**, não palmas falsas sobre o cabelo. Se o corpo real não sustentar isso com esforço claro, descartarA antes de densificar. O mesmo caboN continua tendo folga pequena no piso no fim vazio; nada foi encurtado.

## HipóteseB: projeção autoral da mesma ferramenta durante a carga

Se a vistaN foreshortened continuar parecendo curta mesmo com corpo atuado, a alternativa é uma projeção própria de preparo: haste mais vertical na câmera, aproximando o comprimento projetado da vistaE, seguida da vistaN curta ao lançar para longe. **Não escalar/alongar o PNGN e não girar a arteE para fingir uma vista.** A massa, madeira/metal e comprimento físico devem corresponder à mesma peça sob rotação3D.

Valores de contrato para discussão, não para renderizar: canvas de preparo40×48, escala nativa56, primária(18,35), secundária(18,28), aresta(17,10), vetor primária→aresta≈25,02native. Em uma pose com pega primária mundial(12,−28), giro0, a aresta ficaria aproximadamente(11,16;−48,98), acima/lateral da cabeça enquanto a mão continua perto do ombro. Na vistaN ativa já existente a distância primária→aresta é11,05native. Esse contraste precisa de uma **ponte de projeção autorada** e anchors compatíveis, não uma troca brusca de bitmap no limite ativo.

Isso exige aprovação arquitetural: hojeMiningStroke/MiningPose capturam uma geometria única por golpe. Um contrato futuro teria de identificar vistas imutáveis por chave, conservar a relação entre ponta, primária e secundária em cada projeção, validar ligações e manter a vistaN/caixa ativa estável durante toda a janela de contato. Nenhuma troca silenciosa na janela ativa, interpolação livre de escala ou extensão invisível. Primeiro uma pequena prova de projeção/anchors e3–4poses; não implementar agora.

## Decisão recomendada

Antes de outra receita completa, decidir se a hipóteseA merece apenas os quatro momentos de corpo, com foco no apoio e gesto inteiro. Minha preferência artística é testar a antecipação com uma projeção de preparo adequada à rotação3D(B), pois a vistaN curta limita a leitura além dos sockets; isso custa uma pequena decisão de contrato e prova isolada antes de arte corporal. Em qualquer opção, o mineral pode ficar momentaneamente atrás do corpo na aproximação natural. Se a ideia exigir vê-lo o tempo inteiro ou mover ator/alvo para cada golpe, a ideia está errada para este sistema.

Nenhuma nova fonte/job/custo, perfil, catálogo ou runtime foi criado a partir desta proposta. Os arquivos.py/.json aqui são apenas hipóteses de cálculo, não um `candidate_profile.gd` utilizável no jogo.
