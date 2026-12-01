# Três intermediárias E h3 — fonte e leitura restrita

Foram autoradas somente as poses `.08`, `.16` e `.18` autorizadas pela coordenação. Cabeça/rosto/cabelo, tronco e pernas usam os PNGs literais da revisão02; o movimento de ombro é desenho local das mangas, não deslocamento do corpo. Canvas64×64, pivô32/60 e escala47/56 permanecem iguais. A primária acompanha h3; a outra mão é real e livre nas três novas fontes.

Em08, a manga próxima tem volume recolhido e antebraço/cuff até a palma à esquerda do pescoço. O encurtamento em projeção foi redesenhado com a paleta existente: não houve escala de um bloco do braço. A manga distante segue do peito ao cotovelo à direita/baixo e volta para a mão livre sob a mandíbula. Esse cuff/antebraço conecta a mão visível ao corpo; ela não é pele solta no rosto. O cabelo literal oculta naturalmente sua parte superior.

Em16, o cotovelo próximo abre à esquerda/abaixo do cabelo e o antebraço sobe atrás dele. A manga distante levanta o cotovelo para a direita da cabeça enquanto a palma livre passa atrás do cabelo. Em18, a dobra próxima sobe em direção à20rev03, e a outra palma aproxima-se da haste. A palma livre18 fica1pixel nativo à direita do grip ideal; isso não muda a posição real da ferramenta e não ativa a segunda pegada. `secondary_active` só fica verdadeiro em20.

| Fase | Fonte dos braços | Subconjunto literal de antebraços/cuffs/palmas | Pixels braços / subconjunto |
|---|---|---|---:|
|.08|`601a0acf-7d2c-4a17-a758-b217dd396139`|`c3e0ffb1-a1c1-442e-92c6-ebf8f27db34f`|168 /112|
|.16|`57443d20-6628-4ecd-a62e-7d7c2eaef2be`|`70ccded2-312f-4400-8ea0-24a9fca8193c`|214 /146|
|.18|`c0c48ff4-d34c-4a34-b93a-0eb4cbcafab9`|`5338809f-6e96-4d98-b40b-04697901eae4`|223 /141|

As três fontes coincidem com todas as decisões guardadas de pixel; cada subconjunto coincide exatamente com sua fonte. Paleta somente E11, sem nova cor. As duas posições de palma em cada fonte contêm pele real; `source_audit.json` registra RGBA e hashes. Pedidos/recibos foram salvos antes da recuperação; Workbench gratuito,0incluídas/US$0. O job concorrente de paradaS tem orçamento separado e não foi atribuído a esta autoria.

O conjunto foi composto pelo `Main.semantic_action_pose`/`MiningPose.bind`, com `rigid_trajectory` h3. A ponte só determina origem/rotação da mesma ferramenta; não moveu sockets, corpo ou alvo. Erros de primária nas novas fases:0,443/0,459/0,717px; ponta dinâmica0,364/0,229/0,392px. A secundária está livre: seus desvios ao grip de9,833/2,150/0,638px não são falhas de uma pegada ativa. Nos extremos20/35, a segunda pegada ativa tem erro0,289/0,634px.

Minha leitura das imagens exatas é favorável para submeter os três desenhos à revisão: cuff/manga explicam a mão próxima08; a mão livre não desaparece;16/18 mostram a dobra progressiva à esquerda. Isso não prova o giro entre frames, a recuperação nem a ação completa. O filme usa holds deliberados de0,5s, não a cadência h3 do golpe. A abertura20→35 aparece como salto de apresentação e continua sem poses suficientes, inclusive para o primeiro contato≈.323.

Permanecem abertas as lacunas nominais2px `.027–.0535`, `.1055–.1365`, `.2255–.3375`, antes mesmo da avaliação completa do raster. Não interpolar sockets, esticar PNGs, aumentar tolerância ou emprestar os extremos para preenchê-las. Novas poses e intervalos só depois de revisão e próximo escopo da coordenação. Sem ciclo, input, dano/LOS, outra direção/tier ou publicação aprovados aqui.
