# Mineração — referência estática e contratos de alcance

29/10/2026. **Diagnóstico, sem patch ou aprovação visual.** A retenção artística da capturaGPU01 permanece. O gate técnico1113/0 também permanece: ele certifica a integridade da captura, não que a picareta encoste visualmente na rocha.

## O que a referência realmente demonstra

Li primeiro `e1_tile_reference_20261021/local_mechanics.md` e `e1_stardew_mining_motion_20261021/reference_motion.md`, depois os extratos privados já existentes. Faltava somente a definição exata de StandingPixel; li dois helpers adicionais da DLL autorizada com os parsers isolados existentes, total119bytesCIL. Não executei Stardew, Steam, Godot ou janela, não instalei REA/dependências e não extraí outras artes. Os extratos ficam privados em `.local-checkpoints/stardew-reference/20261029-standing-tool/`; este parecer contém medidas/paráfrases, sem implementar ou copiar o jogo de referência.

Identidade vinculada: Stardew1.6.15.24356, DLLSHA256 `7f1e5b8e58d2758b78570ba771bbeb03d33522f62188bf6c32edf0cf626deaee`, igual antes/depois. Os novos helpers são `Character.get_StandingPixel` (`0x0600050f`,92bytes) e `getStandingPosition` (`0x06000560`,27bytes). A definição estática encontrada é: **StandingPixel é o centro inteiro da bbox; getStandingPosition apenas converte esse centro paraVector2. Não é a ponta desenhada da bota.**

No Farmer normal sem montaria, a bbox mede48×32 e o tile mundial64. O ramo direcional padrão de GetToolLocation calcula um ponto48 além da borda da bbox. Logo, medido desde seu centro:

| Ramo observado | Norte/Sul | Leste/Oeste |
| --- | ---: | ---: |
| Fallback padrão |16+48=64, umtile |24+48=72,1.125tile |
| Ramo especial: clique na própria célula e ferramenta incompatível com ela |16+64=80 |24+64=88 |

São resultados dos ramos estáticos de `GetToolLocation` (`0x06000553`), não um alcance radial universal ou uma medição da picareta visível. O overload (`0x06000554`) ainda considera visibilidade do mouse/gamepad; o clique elegível passa pelo helper de diferenças por eixo em tiles com raio1. O callback da ferramenta recebe um ponto lógico e a picareta o converte em célula. Há também sondas transversais de8world perto da borda. O clump usa seu footprint inteiro. **Nem esse lookup nem o encaminhamento de ação ao clump exigem que o metal desenhado intercepte uma pequena face superior.**

A animação é outro contrato. Os dados estáticos já examinados têm cinco poses nominais475ms e callback no começo da terceira,140ms paraN/E/W ou190ms paraS, sob as condições documentadas na pesquisa anterior. `drawTool` compõe ferramenta separada, com posições/recortes/rotações por etapa; o norte deixa de desenhá-la nas etapas finais desse método e ordena antes do corpo. Isso explica por que não se deve inventar uma exigência de todo o cabeçote sempre ficar à frente da rocha. **Não demonstra que o norte atual de Lunavale está correto** e não certifica contato oculto. A referência renderiza quatro direções; nossas oito vistas próprias continuam obrigação de Lunavale.

Nenhuma sessão renderizada de mineração de Stardew foi observada nesta frente. As pranchas antigas são inspeções de peças extraídas, sem cenário/roupas/cabelo/ferramenta completos, e não equivalem a gameplay. Não uso a leitura estática para afirmar que lá não existem vãos, ou para aceitar um vão aqui.

## Por que REACH25 não é a causa demonstrada nem a solução isolada

No código atual de Lunavale existem três coisas diferentes:

1. **Efeito:** Grid escolhe a célula adjacente por passo discreto ou um clique vizinho elegível; a entidade e oHP pertencem ao ordinal compartilhado. A pedra2×2 tem quatro células, não quatro colisores de ponta.
2. **Gesto:** WorkIntent calcula work_point a25 unidades radiais, mas a família publicada fca2 desenha corpo/ferramenta com poses próprias ancoradas no ator. Seu `resolve()` não usa esse ponto para retargetar o metal. O relógio e a família ativa já foram comprovados na captura.
3. **Feedback:** para2×2, o ponto de faísca vem do centro da célula projetado pela altura e limitado à face superior. Ele não é uma medição da aresta metálica realmente desenhada.

Mesmo como aritmética lógica, passo de grid e raio25 não são equivalentes: de centro a centro, cardinal32; diagonal32√2≈45.25. O ponto radial diagonal25 avança≈17.68 por eixo. Substituir25 por32 ainda deixaria13.25 unidades até o centro diagonal. E, com a família atual ativa, essa troca **não deslocaria por si só sua arte**. Não é uma correção visual comprovada.

Medi somente as posições já gravadas do primeiro gesto de cada casoGPU, sem mover ator ou alvo. A distância ator→centro da célula selecionada foi29.15–30.79 nos cardinais e42.01–44.07 nas diagonais; work_point25→centro da célula ficou4.24–5.86 e17.02–19.07, respectivamente. Esses números e as doze linhas literais estão no `diagnosis01.json`. **São distâncias de pontos lógicos, não medidas do vão entre metal e rocha.** A correlação das diagonais com gaps visuais não transforma REACH em causa do desenho que o ignora.

O ator chegou por input real a uma posição natural próxima do centro exterior, sob o controlador do teste; isso valida os acessos funcionalmente, mas não define toda a região de interação do produto. A regra atual aceita a célula adjacente em outras posições contínuas também. Testar só uma posição mais próxima e abandonar o caso atual não resolveria essa affordance ainda permitida.

## Alternativas legítimas para a coordenação

| Decisão de produto | Consequência e próximo gate |
| --- | --- |
| Conservar toda a célula adjacente como alcance válido, inclusive nos pontos contínuos atualmente aceitos | O gesto/apoio e sua linguagem visual precisam sustentar essa permissão emN/S/E/W/diagonais. Comparar aresta metálica autorada, posição real e superfícies do alvo; se a família precisa de reautoria, preparar candidata própria e revalidar os impactos em outras pedras/tamanhos/tiers. Não afirmar que uma troca deREACH resolve. |
| Definir explicitamente um alcance de efeito mais próximo da borda corporal/célula, mantendo uso livre da ferramenta | É uma mudança global de gameplay/UX, não uma edição para passar o teste. Definir marcador e feedback coerentes, manter gesto vazio possível, preservar seleção por célula inteira/ordinal e testar posições dentro/fora da região por input real. Precisa decisão registrada antes de substituir os critérios existentes. Não introduzir um pequeno ponto visual como autorização oculta. |
| Reconhecer superfícies visuais distintas do minério e separar face superior, parede frontal e oclusões | Pode resolver metal que toca a frente enquanto a faísca aparece no topo, se as superfícies forem realmente autoradas no material visível e o efeito ficar coerente com o gesto. Não resolve automaticamente os vãos deS/diagonais. Não expandir uma face invisível, colar faísca à ponta sem superfície ou trazer todo metal ao primeiro plano. |

As alternativas podem se complementar, mas não devem ser misturadas implicitamente num teste. A frente de integração está medindo a aresta real das nossas poses e seus deslocamentos; esse é o dado que falta para escolher entre gesto, alcance e superfícies. A referência estática não escolhe por nós.

## Próxima sequência recomendada e limites

Preservar o corpus retido. Escolher um caso cardinal com vão e um com contato frontal/faísca deslocada, além de uma diagonal, para confrontar três referências independentes: seleção lógica, geometria literal da pose e superfície visível da rocha. Formular um único contrato global, incluindo vazio e posições naturais de centro/borda dentro do alcance anunciado. Só então produzir uma candidata isolada e repetir os mesmos casos, antes de ampliar a família.

Não deslocar ator/alvo por fixture, não redimensionar a rocha ou alongar cabo para caber no caso, não ampliar tolerância, não escolher um frame posterior mais favorável como novo contato silencioso e não trocar a faísca de lugar só para esconder o problema. Se o contrato de gameplay mudar, registrar e validar a mudança em vez de reinterpretar retroativamente o verde funcional.

O norte oculto continua **não certificado** pelo parecer visual. A referência autoriza estudar uma oclusão intencional coerente, não dispensar sua leitura nem desenhar uma picareta artificialmente sobre tudo.

Nenhum runtime, arte, teste, catálogo, documento histórico ou gate foi alterado. As fontes/pins e o recibo privado da inspeção limitada constam do JSON irmão. Este parecer não aprova patch, contato, família mineral, publicação normal ou conclusãoE1.
