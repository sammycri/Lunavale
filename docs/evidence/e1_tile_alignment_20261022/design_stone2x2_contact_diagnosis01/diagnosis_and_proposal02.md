# Contato E/W — diagnóstico da fonte2×2 e proposta reutilizável

Leitura de22/10/2026. Nenhum draw, edição de arte, execução Godot ou mudança no
ator/tempo/alvo foi feito nesta passagem. Duas inspeções Workbench somente de
leitura retornaram recortes6× dos originais1×1;0geraçõesAI/US$0. Todos os
fontes e pareceres históricos continuam preservados.

## Conclusão

Há dois fatores. A coroa da pedra2×2 recua perto dos centros superiores e faz
o efeito descer pelo clamp. Além disso, o K2 oeste já passa no ar na pedra1×1;
QA reabriu o contatoE/W dos outros três materiais pequenos, onde também achou
lacunasE. **Corrigir somente a coroa2×2 esconderia parte de um defeito geral.**
Não se deve aprovar uma nova pose apenas pela aresta matemática, nem aceitar
K3maisbaixo como prova de que o impacto140ms ocorreu no material.

A minha primeira impressão de uma lacunaE na pequena era excessiva: a leitura
do PNG mostra metal[813,672] adjacente a pedra[813,673], sem pixel vazio entre
eles. A observaçãoW é distinta: metal[817,670] versus pedra[817,674],4pixels
entre centros; incluindo o contorno da ferramenta, a menor distânciaChebyshev
é3pixels. Essa precisão não reescreve a captura ou o parecer anterior.

## Evidência medida e limites

Foram lidas as12pranchas `stone2x2_fulltarget60_03`, seus180quadros únicos,
e as duas inspeções literais1×1 emK2/f21. Não houve reprodução de vídeo. O
script `measure_readonly.py` lê os PNGs originais e classifica as três cores
frias reais do metal, seu contorno e a paleta da pedra, que são disjuntas.
Não cria um compositor, não grava PNG nem simula contato de dano.

| OriginalGPU emK2 | Menor distância entre metal e pedra, centros dos pixels |
| --- | --- |
| Pedra1×1 E |1px, adjacente |
| Pedra1×1 W |4px |
| Pedra2×2 E superior |√13≈3,606px |
| Pedra2×2 W superior |√72≈8,485px |
| Pedra2×2 E inferior |1px, adjacente |
| Pedra2×2 W inferior |1px, adjacente |

Essas distâncias não são tolerâncias novas. As inspeções visuais confirmam as
lacunas; o quadroK2 continua sendo o de140ms, amostrado aos150ms/60Hz, e K3
continua separado. QA informou, em sua revisão independente dos outros materiais,
gapsE copper√5/iron2/crystal√34 e W4/3/√17. Esta passagem não duplica a autoria
nem emite aceite sobre as amostras de QA ainda em fechamento.

O raster da2×2 é[799,666,67,67], reserva[800,672,64,64], apoio nativo40,45.
Na face autorada, os centros superiores projetados20,8955;11,8955 e
59,1045;11,8955 estão fora. O clamp desce o efeito cerca de2,2164 e4,0062
unidades, respectivamente. Nas colunas nativas15–18 o alfa começa em17/16/14/11;
nas59–63, em15/16/17/20/22. A coroa realmente cede junto dos dois ombros.

A arestaE atualK2 fica, em relação ao centro da célula, em−4,2372;−13,5395;
a oeste em+2,0179;−17. As cores visíveis do metalE terminam emworldy672 e asW
em670, enquanto a reserva começa em672. O contorno não muda essa diferença
para uma prova de contato. Um redesenho dentro da reserva não pode prometer
resolver uma ferramenta que passa acima de seu limite, sobretudoW. As máscaras
reais do cabeçote e a rasterização devem decidir, não o bbox ou uma extensão
invisível do collider.

## Revisão do primeiro rascunho

`measurements01.json` preserva o primeiro ensaio aritméticoE P36,41/S44,39 e
E3 P36,43/S44,41. **Esse rascunho não é uma solução aprovada**: não foi pintado
nem visto contra copper/iron/crystal e pode continuar alto no cristal. O mesmo
arquivo preserva os valores antigos para rastrear a investigação.

A proposta02 usa como primeiro ensaio **corpos e palmas já existentes**. Isso
permite uma composiçãoGPU estática de todos os materiais antes de desenhar uma
nova pose. Não é publicação de um ciclo com quadros duplicados.

## K2 candidato para o preflight estático

| Vista | Fonte corporal literal | Palmas reais propostas | Ferramenta curta, origem/rotação |
| --- | --- | --- | --- |
| E |AntigoK3, camadas crop192,0,64,64 |P36,40/S44,40 |Ecanônica,36,40/90° |
| W |AntigoK3 literal |P28,41/S20,41 |Nlong,28,41/−105,9454° atualK3 |

Na fonteE3, P36,40 é pele#fac891 e S44,40 é pele#ffa36c, ambas visíveis; a
linha entre as palmas é horizontal e mede8pixels. A projeçãoE mantém exatamente
os grips14,32/14,24: rotacionados90° dão8,0, sem alongar ou esticar a peça.
Essa orientação é escolhida pela empunhadura realmente pintada e reduz o
mergulho do antigoK3E, cuja rotação104,036° entrega a aresta ideal em
feetY−3,962. Com as mesmas palmas reais,90° entrega feetY−8,393. É uma hipótese
autoral universal, **não** resultado já observado naGPU ou aceite da anatomia.

W reutiliza o corpo, palmas e rig antigosK3 literais. A aresta ideal fica em
feetY−10,182, em vez dos−17,625 do K2 antigo. Isso conserva a empunhadura já
pintada e a flexão/apoio existentes; a mudança é de papel da pose para contato.
Não se aplica um offset global ao ator ou ao PNG.

O antigoK3 de ambas as vistas tem contato em todos os materiais segundo a
reaberturaQA; a varianteE90° ainda precisa do ensaio estático real. A alternativa
de simplesmente promover também a antiga rotaçãoE104,036° deve ser comparada
como controle: ela desce muito, e a faísca pode encontrar outra parte do cabeçote.
SeE90° não atingir algum material, não aceitá-la por números ou aproximar o minério.

`gesture_proposal02.json` contém camadas, sockets, ferramenta, testemunhas de
pele, hashes e matriz estática. Esses corpos são fontes atuais, não destinos
de palmas inventados em pixels de roupa. As novas fontes de assentamento
somente serão autoradas depois do preflight favorável.

## Matriz que deve decidir antes de um draw

Root prepara uma composiçãoGPU opt-in do K2 candidato com cada um dos quatro
1×1 e as duas células E/W de2×2:12casos mínimos. Usar os pés, câmera, fonte,
tile e escala já capturados; nenhum actorwrite depois da aproximação, fitting,
offset global do objeto, novo shaft, retiming ou relaxamento dos2px de pega.
A diferença da orientação da ferramentaE precisa ser realmente rasterizada.

Em cada caso, ler a forma inteira do metal e seu contorno, a palma primária e
secundária, a cauda curta, o contato com a superfície e o ponto real da faísca.
Comparar com o K3 atual como controle; não transferir seu aceite ao candidato.
Essas estáticas não aprovam o arcoK1→K2 nem fim/idle. Uma revisão posterior do
volume2×2 só faz sentido após o gesto universal estar resolvido.

## NovoK3 somente após o preflight

O contato proposto usa atuação do antigoK3, por isso um K3novo precisa ser
autorado, sem ficar com duas poses corporais iguais. Proposta gratuita original:
partir do mesmo corpo; cabeça/cabelo/rosto movidos rigidamente1pixel para baixo,
ombros e tronco assentando1pixel, antebraços/cuffs/palmas2pixels para baixo,
com reconstrução explícita de pescoço, ombros e cintura na paleta própria.
Quadril/joelhos conservam o apoio convincente do antigoK3, e a posição/forma
dos pés expostos permanece; nenhuma translação do sprite inteiro. Braços que
passarem à frente da parte alta da bota exigem oclusão autorada legível, sem
ocultar a cadeia ou inventar uma palma invisível.

Destinos indicativos: E P36,42/S44,42 com90°; W P28,43/S20,43 com a rotação
antigaK3. Precisam ser confirmados **sobre os novos pixels reais**, seguidos de
partições complementares sem perda/recolor. O contato140ms, cinco poses,
100/40/40/220/75, duração475ms, pivô32,60 e escala47/56 ficam intactos.
0/1/4, outras seis vistas e todas as fontes/projeções/tiers de equipamento
continuam literais. O ciclo final inteiro, materiais, tiers, taxas e limites
de raster precisam de gates novos; nada é publicado por esta proposta.

## Referência e dependências

Foi relida a análise local `e1_stardew_mining_motion_20261021/reference_motion.md`:
contato no início da terceira pose, atuação de cabeça/tronco/joelhos e ferramenta
separada. A referência não fornece um socket universal ou autoriza copiar seus
pixels/rotações para a nossa projeção. Nenhum bitmap/código externo foi usado.
`stone2×1`/`stone1×2` continuam receitas sem operação, e os outros grandes
permanecem bloqueados. Minérios, gesto, tile e feedback têm gates próprios.
