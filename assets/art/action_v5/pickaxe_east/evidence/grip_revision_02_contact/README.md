# Picareta E — uma pose de contato gratuita, revisão02

Candidata de autoria para revisão, **não um ciclo heavy_strike aprovado**. Nenhuma nova sonda/geração foi enviada. O job01 rejeitado, suas fontes e o contrato estático anterior continuam preservados. Ledger separado da picareta:2/6 incluídas consumidas,0reservadas, US$0; combinação de retry2+ciclo4 excederia o teto atual e ainda depende de revisão da coordenação.

`contact_clean_1x.png` e `contact_guided_1x.png` usam Main/SemanticRenderer reais, altura47px e pés fracionários. Mostram, respectivamente: corpo E/11 original, novo corpo vazio com braços autorados, composição com picareta, e a mesma composição diante da pedra aprovada em uma fixture estática. O painel4× é nearest dos mesmos pixels1×. A vista/escala/pivô e M=(25,-12) não foram ajustados à pedra. A cena não prova gameplay/input ou ciclo.

Fonte protegida literal: `hoe_east/skeleton_02/sequence/body_atlas.png`, rect(64,128,64,64), frame11. O `source_body11.png` é extração exata; `source_hands11.png` é subconjunto exato já existente, usado para identificar as duas mãos antigas. A própria camada body já continha seus70pixels de mãos; nenhum corpo foi composto com uma cabeça de outro quadro.

Autoria Workbench gratuita: body `863ead48-3f82-4fd0-8679-23323f9b627c`; foreground `09e2d91a-d704-43b2-86c8-47f1c32c1642`.187pixels mudaram somente nas regiões permitidas dos braços/mãos e no tecido que estava oculto pela mão antiga. Cabeça/rosto y0..27, corpo inferior y41..63 e todos os pixels fora das decisões permanecem idênticos.0cores novas, nenhuma escala/translação/rotação de bloco. Receitas, máscaras e patches guardados estão em `../../grip_revision_02/contact_body/`.

O novo braço próximo desce do ombro ao cotovelo e volta à palma; seu contorno cruza à frente do braço superior distante em(38,60;34,05). O braço distante parte da manga, passa pelo cotovelo e chega ao segundo cuff/punho. A camada frontal contém160pixels: braço próximo completo e antebraço/cuff/palma distante, extraídos como **subconjunto exato** do novo body; não duplica o corpo inteiro. O braço superior distante fica em profundidade0, ferramenta útil10 e camada frontal20.

Mesma ferramenta PNG40×56 da primeira vista aprovada. Novos grips fixos sobre madeira opaca(14,32)/(14,24), ponta opaca(24,9), rotação100°. Primário=(40,873;31,860), secundário=(48,752;33,249), separação8px nativos. Ambos os sockets agora coincidem com pixels reais de pele na fonte. Os segmentos da mesma vista são y0..32/frente10 e y33..55/cauda-10, cobertura completa sem sobreposição/omissão; cauda passa atrás do corpo.

No renderer real: erro primário0,527px, secundário0,491px e ponta→M0,476px, pelo arredondamento normal47/56. Valores matemáticos não substituem o parecer anatômico; o gate continua sendo a leitura1× das mãos, ligação às mangas, mandíbula e cruzamento.

`result.json` registra26fontes antes/depois idênticas; `snapshot_report.json` preserva as26cópias byte a byte. O `.gdignore` ancestral impede importar snapshots com class_name. Catálogo normal de ações, overlay de dash, runtime e modificação local de project.godot foram preservados.
