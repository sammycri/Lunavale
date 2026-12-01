# BL-011.05 — cinco chaves leste para o piloto

21/10/2026. Brief de atuação e proposta de skeleton; **não é arte produzida, clip integrado ou aceite anatômico**. Estado e dependências permanecem no [backlog único](../../21_backlog_producao.md). O próximo gate é examinar os pixels gerados das cinco chaves em 1×; este documento não abre outro lote.

Li a [pesquisa primária](../e1_stardew_mining_motion_20261021/reference_motion.md), o idle e a ferramenta curta de Lunavale, a inspeção 8× existente do idle e a prancha privada `four_directions_base_arms_4x.png` da instalação autorizada. A prancha privada tem SHA256 `1660bcd1fbb2463915e1588eaaf3118602cf9b17c78bbd742a51681905cf28df` (o valor autoritativo recalculado está no JSON). Não se publicam aqui recortes/pixels/código de Stardew; a análise abaixo é de movimento e os corpos a produzir serão próprios.

## O gesto e sua leitura

A sequência E da referência tem cinco estágios distintos: 48/49/50/51/52. O quarto muda o apoio e levanta/dobra uma perna; não é o mesmo tronco com mãos deslocadas. A quinta não é o prefixo reverso da primeira. O herói de Lunavale mantém pivô/câmera/identidade, mas cabeça, ombros, quadril, joelhos e apoios precisam ser redesenhados. **Não congelar ambas as botas nem deformar blocos do bitmap de G0 para preencher essas chaves.**

| Chave | Janela nominal | Corpo e apoio a comunicar | Mãos e ferramenta própria |
| --- | --- | --- | --- |
| E0 carga |0–100ms|Cabeça/peito recolhem um pouco para trás; ombros sobem, quadril assenta e joelhos absorvem. Bota próxima suporta o peso; a distante ajusta o apoio. A silhueta já deve mostrar antecipação, não idle.|Duas mãos altas à frente e acima da face, sem tapar olho/nariz. Guia P42,23/S39,929;15,273, ferramenta −15°. O braço próximo dobra por fora da face; o distante pode passar atrás do cabelo, com oclusão intencional da palma distante: sua posição é projetada, não um pixel visível certificado. Não desenhar uma segunda mão sobre a face para torná-la visível.|
| E1 avanço |100–140ms|O peito e a cabeça começam a avançar; ombro distante sobe e abre. Quadril acompanha, ainda com flexão. Não copiar E0 e só girar punhos.|P44,26/S46,071;18,273, ferramenta 15°. Palmas passam pela frente do contorno, não pelo rosto. Movimento curto e rápido de 40 ms; nada de pausa adicional.|
| E2 contato |140–180ms|Torso inclina e desce, ombros descarregam, quadril avança; joelhos/apoio absorvem. Cabeça acompanha coluna, sem crescer/encolher.|P33,40/S40,727;37,929, ferramenta 75°. Mãos ficam claramente abaixo da mandíbula, conectadas a braços. Cotovelo próximo abre para trás/esquerda e o distante para frente/direita, sem encontrar a palma oposta. Aresta guia em57,804;43,706. O único efeito lógico ocorre no começo desta chave, aos 140 ms.|
| E3 assentamento |180–400ms|É o extremo de atuação: cabeça e peito mais à frente/baixo, quadril contrabalança. Perna próxima plantada; joelho distante sobe para frente e sua bota levanta. Isso distingue o pós-golpe do contato.|P36,39/S43,727;41,071, ferramenta 105°. Os cotovelos mantêm a separação das palmas opostas estabelecida em E2. A cabeça da picareta segue para frente/baixo enquanto o peso do corpo assenta; não é um segundo golpe, nem cobra outro contato.|
| E4 recuperação |400–475ms|O joelho levantado retorna; cabeça, ombros, quadril e pernas chegam perto do idle real. A mão próxima termina a apenas≈2px da palma idle; a distante retorna à posição de repouso. Não sustentar a pose E3 até o fim.|P30,44, ferramenta 105° baixa; secundária solta e fica em36,5;36. `secondary_active=false`: é mão livre, não uma segunda pega inventada. Corpo aproxima o repouso para evitar salto de pose ao encerrar; a troca final deve ser julgada no ciclo, não só em screenshot.|

Esses ângulos são **uma hipótese de montagem para a PNG própria**, cujo eixo P→aresta é(10,−23). Não são cópia dos argumentos do renderer de Stardew: recortes e origens daquela ferramenta são diferentes. Mantêm-se a ordem/atuação/cadência medida; o contato75° permite baixar nossas mãos para fora da face e apresentar a cabeça na frente do ator. A aprovação depende da composição real, não da igualdade numérica entre dois rigs diferentes.

Uma pose dura40ms, mas nenhum evento pode se perder quando um update atravessar essa fronteira. O efeito único continua na célula capturada por WorkIntent; não mover o ator, o minério ou a ponta para garantir um acerto. Não instalar os 475 ms em produção silenciosamente: a ação normal atual continua 0,42 s/contato 0,21 s até o piloto opt-in próprio ser integrado/revisto.

## Guia nativo e fonte do primeiro quadro

[skeleton_request_proposal.json](skeleton_request_proposal.json) contém os 18 labels do primeiro quadro, cinco skeletons nativos 64×64 e seus normalizados por 64, duração/janela, pegas, giro e campo `request_without_first_frame_base64` pronto para a coordenação montar. Não contém nenhuma imagem nem job submetido. Canvas/pivô/registro: 64×64/(32,60)/(0,0), perfil 47/56. Ferramenta literal: 40×56, P14,32/S14,24/aresta24,9; as duas pegas dos quatro primeiros guias ficam a 8 px entre si.

A fonte literal é `assets/art/motion_v3/hero/idle/right/00.png`, SHA256 `be16708b3e2651f8417653013f6437106308036ee3a0a73b6fb11bfe48c01528`, bbox alpha(20,4)–(45,60). A leitura do PNG corrigiu partes do `first_frame_keypoints` antigo:

- A palma distante visível está em≈36,5;36 (pele nas colunas36–37/linhas34–38). O antigo 35;39,5 cai abaixo dessa mão, no casaco/contorno.
- A bota distante é a saliência direita em x35–38/y48–51; o guia usa 36,5;50,5. O antigo 28;53 pertence à região do cano da bota próxima, não identifica a bota distante.
- A ponta visível do nariz é 40;21;38;24 é região baixa da face. O olho próximo usa 36;21. A orelha próxima usa ≈ 28,5;21,5; o antigo 28;24 estava na gola/contorno.
- `LEFT EYE` e `LEFT EAR` são landmarks **ocluídos/projetados**, não um segundo olho/orelha certificados por pixels. Pescoço, ombros, cotovelos, quadril e joelhos sob roupa/oclusão também são guias de atuação estimados. O JSON distingue esses campos e registra testemunhas RGBA apenas de pontos efetivamente visíveis.

Revisão 2 após preflight com coordenação/QA: os ramos dos cotovelos de E2/E3 foram invertidos, mantendo palmas e ferramenta. A distância de cada cotovelo à palma oposta passa de ≈ 1 px para 14,27/14,05px em E2 e 16,00/10,30px em E3. Isso remove o cruzamento previsível do guia; a revisão dos pixels gerados ainda decide a anatomia. E0 permite a palma distante oclusa atrás do cabelo.

Os cotovelos E0–E3 foram bloqueados com dois segmentos de 7,5/8 px como guia de dobra e ramo visual; isso não certifica comprimento/anatomia do bitmap nem exige igualdade de comprimentos projetados em todas as poses. A recuperação usa cotovelos próximos do idle, com foreshortening próprio. A matemática só evita pedir duas pegas incompatíveis na ferramenta rígida; **as mãos verdadeiras, mangas, dedos e membros devem existir no PNG retornado**.

## Camadas, preservação e primeiro gate

Pedir os corpos com mãos vazias: nenhuma picareta, rastro ou faísca desenhada no body. Recuperar e preservar os originais completos. A ferramenta pode ultrapassar o canvas corporal 64; não recortar seu cabeçote nem deslocar o registro do corpo para fazê-la caber. Só depois de inspecionar cada fonte medir as palmas reais, extrair as máscaras frontais das mãos e decidir a ordem corpo/ferramenta/dedos por pose. A partição estática de G0 não é ordem universal para o novo golpe.

Para o primeiro gate, comparar idle e E0…E4 em 1×, na escala/câmera existentes, e conferir: cabeça/cabelo/roupa/bolsa reconhecíveis; braços ligados aos ombros; duas pegas reais separadas nos quatro primeiros quadros, aceitando a palma distante oclusa em E0, e soltura explícita no quinto; nenhuma mão sobre olho/boca; perna levantada com apoio coerente; carga e pós-golpe distintos; ausência de deformação de bitmap, terceira mão ou ferramenta embutida. E4 precisa aproximar o idle de verdade. Se algo falhar, identificar a fonte/defeito e revisar pontualmente antes de expandir intervalos ou gerar mais vistas.

## Caminho de produção e orçamento

O caminho anterior foi PixelLab `animate_with_skeleton_v3`: `body_keyposes02/request.json` leva o idle literal em `first_frame_base64`, os 18 `first_frame_keypoints` e uma lista de skeletons normalizados. O job antigo retornou três corpos por 2 gerações incluídas, recuperadas pelo ID original; o ledger histórico está em 4/6, não é um novo saldo nem autorização automática para repetir um ciclo. O Workbench foi usado depois para revisões/camadas gratuitas, com pedidos e recibos preservados; suas receitas de máscara para C1/G0 não congelam a atuação deste novo brief.

Para este piloto, a coordenação confirmou **novo teto 6 incluídas/US$0**. Primeiro pedido proposto: um job, cinco frames64×64, hipótese de custo ≤ 3 incluídas a confirmar no serviço antes da submissão. Guardar pedido, recibo, ID e originais; não usar fallback pago nem retry cego se o job demorar. Uma eventual edição gratuita deve permanecer atribuída à fonte/defeito real e ser revista; não transforma automaticamente os cinco guias em arte aprovada.

Execução deste brief: **zero geração, zero Workbench, zero arte nova, zero Godot/importação/GPU**. Cinco fontes observadas ficaram byte-idênticas antes/depois, com hashes no JSON. Apenas este brief e a proposta de dados foram criados.
