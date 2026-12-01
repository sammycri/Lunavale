# Uma keypose E de preparo tardio, somente proposta

Proponho **L_late_inert_approach**, ordenada depois de B e antes de C1, sem fase ou cadência adotada. A primária conduz a ferramenta enquanto a secundária está livre, visível e aproximando-se da madeira. Não houve autoria de pixels de jogo, PixelLab, job, Godot, GPU, API ou alteração de pacote anterior. `anatomical_diagram.png` é diagnóstico com fontes literais e linhas/máscaras sobrepostas; não é corpo novo, composição de profundidade ou captura do Main.

## Transform e mão livre

| Elemento | Hipótese inicial avaliada | L proposta |
| --- | --- | --- |
| Primária nativa | (35, 29) | **(37, 34)** |
| Rotação da mesma ferramenta E | 30° | **60°** |
| Posição geométrica do grip S | (39; 22,0718) | (43,9282; 30) |
| Palma secundária livre proposta | (39, 35) | **(45, 35)** |

Não adotaria a hipótese inicial na base C1: P fica na mandíbula/pescoço e o cabo atravessa a cabeça quando exposto. A ferramenta transformada apresenta 100 centros de pixels opacos arredondados sobre a região opaca y0..29 dessa base. Ocultar o cabo atrás da cabeça não resolveria uma primária supostamente visível nessa posição. Além disso, o S geométrico estaria em y22,07; a mão livre y35 não seria aquela pegada.

Em L, P desce abaixo da mandíbula, o metal abre à direita e a secundária aparece abaixo/lateralmente ao cabo, sem se prender a ele. O mesmo diagnóstico de centros não encontra sobreposição com a região opaca da cabeça y0..29. É uma triagem espacial, **não validação do raster Godot ou da oclusão**. A mão livre tem centro a 4,866 px nativos do eixo do cabo e a 5,114 px do grip S. O desenho futuro deve deixar um pequeno intervalo visível entre dedos e madeira; se o volume real da palma fechar esse intervalo a 47 px, a pose precisa ser retida ou revisada, sem certificar uma pega precoce.

Ferramenta E literal: canvas 40 × 56; P(14,32), S(14,24), working_edge(24,9). Sem outra vista, escala ou anchors. Corpo 64 × 64, pivô(32,60), registro(0,0), densidade 47/56. A ponta de L fica em aproximadamente (25,1102; −24,2048) mundo e seu Q de chão supera o raio 25: **preparo exclusivamente inerte**, não novo alcance ativo. O cabeçote chega a x64,615 no referencial corporal; a fonte da ferramenta continua separada e não deve ser cortada no canvas do corpo.

## Corpo, anatomia e máscaras propostas

O **body_base.png final de C1** é uma base viável para este único marco tardio: já apresenta inclinação, compressão dos joelhos, apoio, rosto e mandíbula restaurados aceitos em estática e holds. Preservá-lo inteiro evita reabrir identidade/solas por um detalhe de pega. Isso usa um estado corporal já carregado, não demonstra uma nova atuação nem resolve o avanço corporal B→L. C2 final e seus holds confirmam que esse núcleo pode sustentar outra cadeia própria, mas não transferem aceite às novas mangas ou mãos.

Desenhar braços completos, em vez de deslocar punhos existentes:

- Próximo: ombro nominal(29,33) → cotovelo(30,5;39) → P(37,34). Manga desce, antebraço retorna para cima/direita; cuff e palma abaixo da mandíbula. Comprimentos projetados indicativos de 6,18/8,20 px.
- Distante: ombro nominal(36,33) → cotovelo(42,38) → palma livre(45,35). Cotovelo desce/abre, antebraço retorna para o cabo; a palma não abraça a haste. Comprimentos projetados indicativos de 7,81/4,24 px, com antebraço encurtado pela projeção. Esse encurtamento exige revisão artística para não virar punho sem antebraço.

As cadeias são guias desenhados, não ossos medidos ou IK certificado. Há sobreposição prevista da raiz do braço distante com a primária; a cadeia distante fica atrás da próxima e precisa existir inteira na camada isolada. A cabeça fica protegida: nenhum pixel novo de pele sobre cabelo/rosto ou janela no núcleo. As máscaras de permissão estão em `proposal.json`: próximo x26..41/y30..42; distante x34..49/y31..42, com polígonos específicos. O núcleo é fonte literal sem edição; braços podem naturalmente cobrir camisa/ombro. Palmas/cuffs em frente da madeira somente como subconjunto exato da camada própria; não duplicar pescoço/rosto. Máscaras reais só poderão ser segmentadas após autoria autorizada.

## Lacunas preservadas

De L até C1, a primária ainda precisa ir (−7,+3) px; a palma livre vai aproximadamente (−7,273; −0,071) px até a pega real de C1, enquanto o grip S da ferramenta vai (−6,201;+4,929) e gira mais 15°. Isso permite a madeira descer ao encontro da mão, mas **uma estática não prova a aproximação, o fechamento dos dedos ou a troca de `secondary_active`**. Não interpolar o placeholder S=P de B nem prender a secundária à madeira durante o preparo. A fase final, a quantidade de intervalos e a retirada continuam pendentes.

O `rhythm_study01/PROPOSAL.md` foi lido como histórico: sua C2 descrita como inexistente já tem fonte e hold posteriores. Foram revisadas as fontes finais C1/C2/D2 e as pranchas Main; nenhum dado posterior foi reclassificado por esse texto antigo. `preservation_audit.json` registra os 17 arquivos lidos antes/depois. Pedido concreto para o próximo gate, se aprovado: **uma única pose L gratuita**, com esta base e dois braços próprios, seguida de estática e camadas; nenhum ciclo ou lote.
