# Prefixo E h3 — proposta de três poses gratuitas

**Plano para decisão; nenhuma arte nova foi feita.** Usar os extremos já aceitos: preparo0, `.20` revisão03 e `.35`. Manter h3 `pickaxe_e_descending_hypothesis03_preparation30`, PNG rígida, pegadas14/32 e14/24, escala47/56, pés e pivô. A cabeça E11 continua literal. O lote inicial proposto contém somente `.08`, `.16` e `.18`.

| Nova pose | Tempo do golpe | Leitura a desenhar | Palma próxima / mão distante, nativas |
|---|---:|---|---|
| `.08` | 33,6 ms | Manga próxima gira para trás e encurta em projeção; cotovelo ainda recolhido sob a cabeça. A mão distante sobe livre, visível abaixo/à direita do rosto. | P `(23,719;28,969)` / livre `(41;28)` |
| `.16` | 67,2 ms | O cotovelo próximo abre à esquerda/abaixo do cabelo; antebraço sobe atrás dele. Cotovelo distante aparece à direita; sua mão livre já passa atrás da cabeça. | P `(25,534;21,400)` / livre `(35,359;21,737)`, 2px para cada eixo além do grip |
| `.18` | 75,6 ms | A dobra próxima sobe e se aproxima da silhueta20; mão distante chega ao cabo, ainda livre. Manter cuff/palma reais mesmo ocultos. | P `(26,668;19,574)` / livre `(35,624;18,738)`, 1px à direita do grip |

Em `.20`/84ms a mão distante finalmente assume a pegada `(36,064;17,830)` e `secondary_active=true`. Antes disso, o campo fica falso e a mão não desaparece. A primária nunca solta. Na retirada, a mesma cronologia será percorrida ao contrário, com soltura secundária ao retornar abaixo de20; ainda precisa de revisão temporal posterior.

## Como o cotovelo chega ao ramo oposto

Não trocar o ramo no frame20. O ombro próximo retrai gradualmente de `(34;31)` para `(32;30)`. Proponho um giro do braço em profundidade: do ramo inicial, a projeção encurta durante08, o cotovelo passa por baixo do cabelo durante16/18 e chega ao extremo oposto20. Não esticar nem girar um bloco de pixels: cada manga/antebraço é desenhado para sua orientação.

| Fase | Ombro próximo | Cotovelo projetado | Comprimentos projetados braço/antebraço |
|---|---|---|---|
|0 existente|`34;31`|`28,233;27,001`|`7,018 / 8,850`|
|.08 proposta|`33,296;30,648`|`30,456;27,347`|`4,354 / 6,930`|
|.16 proposta|`32,208;30,104`|`25,429;30,061`|`6,779 / 8,662`|
|.18 proposta|`32,056;30,028`|`25,270;28,300`|`7,003 / 8,837`|
|.20 existente03|`32;30`|`25,961;26,426`|`7,018 / 8,850`|

Esses valores descrevem uma hipótese de giro com segmentos reais constantes7,018/8,850; o encurtamento é perspectiva do braço girando, não redução da fonte inteira. Em08, a manga precisa expressar esse volume compacto para não parecer membro amputado. Não identifiquei impossibilidade geométrica com a cabeça E11 fixa, mas a profundidade indicada é apenas modelo de autoria: não prova anatomia, colisão contra uma cabeça3D ou qualidade dos pixels. Se08 não explicar esse giro a47px, reteremos o piloto em vez de esconder um salto.

A abertura20→35 deve desfazer gradualmente o giro, avançando o ombro32,30 até37,5;30,5 e o cotovelo até43,689;27,191. Não cortar diretamente entre esses desenhos. Isso fica **fora das três novas poses**: primeiro aprovar o preparo; depois autorar a abertura e o primeiro contato real≈.323.35 não será emprestada a esse contato anterior.

## Camadas, sockets e prova

Reutilizar cabeça e tronco/pernas literais de02. Novas mangas/braços conectados e subconjuntos exatos de antebraço/cuff/palma ficam em RGBA64×64, pivô32/60. Cabeça oculta as mãos ao entrarem atrás do cabelo; mangas/cotovelos restantes precisam explicar a ação. Corpo, ator e ferramenta não se deslocam para abrir espaço. A ordem de20 é referência; eventuais partições por pose só recortam a mesma PNG completa e mantêm transformação única, sem apagar aço/cabo.

O piloto usará `MiningPose.bind` e `Main.semantic_action_pose` com `rigid_trajectory` h3. Só origem/rotação rígidas seguem o Stroke capturado. Cada socket será a palma real desenhada daquela pose, sem interpolação matemática para passar o renderer. Pedidos, máscaras, receitas, retornos e fontes serão preservados. Custo proposto: **Workbench gratuito, 0 incluídas/US$0; nenhum job**.

As três poses **não completam a cobertura de alinhamento**. Mesmo escolhendo o socket ideal mais próximo e ignorando raster, os anchors0/.08/.16/.18/.20/.35 deixam lacunas de2px: fases≈`.027–.0535`, `.1055–.1365` e `.2255–.3375`. Exemplos: erro nominal mínimo2,96px em04,3,19px em12 e4,23px em323. Os dados vêm do `MiningStroke` real; não de um relógio novo. A mão presa não será selecionada antes de20 só para reduzir erro. Estes intervalos exigirão poses adicionais depois do gate, e os limites exatos serão medidos com fontes reais/raster; não serão cobertos por sockets interpolados, tolerância aumentada ou congelamento de20/35.

Entrega inicial após autorização: três desenhos e suas composições estáticas nas fases exatas, comparação ordenada com0/20/35 e avaliação do giro visível. Ainda sem chamar esse conjunto de prefixo contínuo, animação funcional ou ciclo aprovado. Só depois da leitura favorável planejar as chaves que faltam e a prova temporal pelo Main em30/60/144, incluindo pausa/contato/retorno.

`stroke_samples.json` registra pontos amostrados pelo Stroke real, sem PNGs fictícias. `plan_measurements.json`/`anatomy_samples.json` guardam a hipótese anatômica e o limite de cobertura. Préflight somente headless; nenhuma GPU, autoria adicional, mudança de runtime/testes/perfil ou publicação nesta preparação.

Coordenação autorizou em21/10/2026 exatamente estas três poses gratuitas. A autoria começa nos arquivos próprios; nenhuma outra fase ou cobertura contínua está autorizada.
