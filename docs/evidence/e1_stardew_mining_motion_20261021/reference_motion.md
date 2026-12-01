# Referência local: mineração, poses e cadência

21/10/2026. Pedido de Sammy: reproduzir a leitura da mineração de Stardew na arte própria de Lunavale. **A sequência encontrada não é um ciclo uniforme de0,42s: são cinco poses, com475ms nominais nas condições abaixo.** Esta passagem é análise estática e inspeção privada, sem executar jogo, Steam, save ou Godot. Não certifica animação vista em gameplay.

## Fontes e reprodução

Instalação autorizada1.6.15.24356; assembly MVID `aa1f513a-94f0-4ef6-a35f-2d5b4a3721bf`. Hashes atuais conferidos contra a identidade/recibos da leitura:

| Fonte original | SHA256 |
| --- | --- |
| `Stardew Valley.dll` | `7f1e5b8e58d2758b78570ba771bbeb03d33522f62188bf6c32edf0cf626deaee` |
| `Content/Characters/Farmer/farmer_base.xnb` | `4c8ff7379273b54ffc1a26b18a784ab4083623568db58c3faa9a6aff04bdff38` |
| `Content/TileSheets/tools.xnb` | `59587878285ed8722a32f51e1570c486cc26ca8ecd857745b38837688033962b` |

Instrumentos existentes: Python3.12/dnfile0.18.0/dncil1.0.2 isolados, XNB1.3.0. O Node efetivamente usado nesta passagem foi o do PATH, **22.12.0**, não o Node24 citado na pesquisa anterior. Não precisei executar REA novamente nem instalar dependências. Decodifiquei somente os dois XNB essenciais acima; três fontes originais permaneceram idênticas. Nenhum sprite/código extraído entrou em assets ou Git.

Receita e resultados ficam exclusivamente em `.local-checkpoints/stardew-reference/mining-motion-20261021/`: `inspect_motion.py`, `derive_schedule.py`, `decode_essential.cjs`, `schedule_nominal.json`, inspeções de pixels/camadas e `analysis_receipt.json`. Este último tem SHA256 `aad967526fca153e644a952b4d52b353dfc905b8528793c1dff9240e7ae08a6e`, indexa94 arquivos privados e23 métodos selecionados/23.085bytes CIL. Não houve decompilação integral do assembly. Os scripts recusam sobrescrever extrações existentes.

A leitura complementa [mecânicas locais](../e1_tile_reference_20261021/local_mechanics.md) e [observação visual](../e1_tile_reference_20261021/visual_observation_addendum.md), sem transformar os limites anteriores em alegação de vídeo assistido.

## Ordem e tempos observados nos dados

`Tool.endUsing`, token `0x060015ba`, escolhe quatro casos. A fábrica `FarmerSprite.getAnimationFromIndex`, `0x060009ea`, constrói a sequência efetiva. Sua CIL tem SHA256 `5d5b0e0a98d409ca92a4e58151a1eca7034fd36c83c18f485dc61765a273697d`. A chamada inicial menciona8 quadros/60ms; **não se deve multiplicar esses argumentos**: os casos personalizados retornam os cinco registros seguintes.

| Vista / direção da API | Animação lógica | Quadros corporais, na ordem | Durações nominais, ms | Efeito da ferramenta |
| --- | --- | --- | --- | --- |
| Norte /0 |176|36→37→38→63→62|100 /40 /40 /220 /75|Início de38, aos140ms|
| Leste /1 |168|48→49→50→51→52|100 /40 /40 /220 /75|Início de50, aos140ms|
| Sul /2 |160|66→67→68→69→70|150 /40 /40 /170 /75|Início de68, aos190ms|
| Oeste /3 |184|48→49→50→51→52, flip da referência|100 /40 /40 /220 /75|Início de50, aos140ms|

Condições da tabela: stamina positiva, `AnimationSpeedModifier=1`, `toolPower=0`, `intervalModifier=1`. A quarta duração contém também `30×toolPower` antes do modificador. Há tratamento de exaustão/velocidade;475ms não é garantia para todo equipamento/estado. O construtor `AnimationFrame`, `0x06003ce8`, confirma callback **no início** da terceira pose; o rastro visual começa na segunda e `canMoveNow` fica no fim da quinta. `Farmer.useTool`, `0x06000937`, encaminha a resolução do efeito à ferramenta atual.

O update `0x060009e4` compara timer com intervalo, avança no máximo uma etapa por chamada e zera o timer. Logo, atualização/quantização podem alongar a duração exibida; esta pesquisa não mediu esse atraso numa sessão. **475ms é a soma dos dados, não um cronômetro de vídeo.** A sequência não retira pelo prefixo reverso do nosso rig: há pose posterior ao impacto, sustentação e chave final próprias.

## Corpo, mãos e ferramenta

Inspecionei o atlas288×672 e recortes literais de16×32, usando o stride96 confirmado por `FarmerSprite.UpdateSourceRect`, `0x060009e3`. A camada de braços vem de outro retângulo,96px à direita neste caso; construtor `0x06003ce6` e renderer `0x060009b7` confirmam essa separação. Os contatos desenhados existem na camada, não são apenas sockets. As pranchas privadas sobrepõem base/braços; **não** recompõem roupas, cabelo, ferramenta, iluminação ou cenário do jogo.

Observação visual: braços carregam junto/acima da cabeça e avançam; cabeça, pescoço, tronco, joelhos e abertura das pernas também mudam. O pós-golpe é diferente do preparo. A base muda sua silhueta inferior — no quadro lateral51 termina quatro pixels nativos acima do limite inferior da base idle6 — sem offset global declarado nesses registros. Isso é medida da camada base, não prova de salto, força ou apoio físico com todas as roupas. Não inferir pivô mundial pelo bbox nem congelar literalmente as duas botas de Lunavale para imitar uma atuação que redesenha pernas.

`Game1.drawTool`, `0x06000c3b`, desenha textura/retângulo da ferramenta atual separado do corpo. Para `toolPower=0`, o trecho não-pesca/não-rega utiliza:

| Vista | Rotações nas cinco etapas | Origem de desenho no recorte16×32 |
| --- | --- | --- |
| E |−15°,15°,45°,105°,105°|(0,16), depois(0,32) nas outras quatro|
| O |15°,−15°,−45°,−105°,−105° com flip|(0,16)|
| N |0°,0°,0°; sem desenho nas etapas3/4 deste método|(0,16)|
| S |0°,−7,5°,0°,0°,0°|(0,16)|

A posição também muda por etapa e as vistas verticais trocam recorte. Essas origens são argumentos do renderer, **não palmas medidas** nem um pivô universal para copiar. O desenho ao norte tem ordenação anterior ao corpo e saídas sem desenho no trecho final; não é evidência de que todo o cabeçote permanece sempre visível. Identidade/projeção e braços precisam ser julgados na composição. A referência usa quatro direções e espelha o lateral; Lunavale deve preservar **oito vistas próprias**, com sua assimetria e ferramenta substituível.

## Piloto proposto, ainda sem execução

Recomendo **uma vista E**, com nossa picareta de cauda curta já aprovada, P/S/aresta e densidade preservados. É a vista com arco mais inequívoco na referência e já possui ferramenta/corpos de estudo; não exige abrir uma fonte S agora.

Propor cinco keyposes originais: carga corporal100ms; avanço40ms; contato40ms começando aos140ms; assentamento/peso220ms; recuperação75ms até idle. São metas derivadas da referência para um piloto opt-in de475ms, **ainda não mudança do runtime**. Braços, ombros, quadril e joelhos devem atuar juntos; mãos reais conduzem a ferramenta separada, com cauda terminando perto da primária. O efeito continua pela célula capturada de Lunavale, sem alinhar ator/ponta a cada minério.

Primeiro gate: cinco estáticas na mesma câmera, identidade, palmas/apoio e arco legíveis; nenhum lote de39/47 poses para provar apenas sockets. Após esse gate, duas ações completas por input — vazio e aproximação natural à pedra — para julgar antecipação, contato, sustentação, retorno e emenda. A troca de material conserva corpo e anchors. Curva, duração/cancelamento, transição entre chaves e contato precisam de contrato próprio antes da integração; não adaptar silenciosamente esses tempos à janela0,42 existente. Só após aceite temporal expandir para as outras sete vistas. Nenhuma autoria, geração, job pago/incluído, alteração de código/catálogo ou execução de motor foi feita por esta proposta.
## Insumos próprios verificados para o piloto E

Adendo de 21/10/2026, somente leitura de fontes e pareceres. Os aceites abaixo pertencem a Lunavale; nenhuma imagem ou código da referência foi incorporado. A [coordenação da cauda curta](../e1_pickaxe_short_tail_coordination_20261021.md) e o [parecer independente do endpoint G0](../../../assets/art/action_v5/pickaxe_east/body_keyposes02/G0/main_hold_short_tail01/independent_endpoint_review01/README.md) aceitam proporção e composição estática. A [revisão de locomoção](../e1_locomotion_review/visual_review.md) aceita o idle no percurso examinado. Seus índices históricos não certificam o runtime atual.

| Insumo literal | Caminho a partir da raiz do projeto | SHA256 atual |
|---|---|---|
| Picareta E, cauda curta | `assets/art/action_v5/equipment/pickaxe_short_tail01/east.png` | `744523ff5662e4f86061f6d92c19c74649e1ea528d3c28f460d4c19de66db215` |
| Proveniência e anchors da ferramenta | `assets/art/action_v5/equipment/pickaxe_short_tail01/provenance.json` | `d4c5d43608a1d4bc5d5693bfaaa548e2673a1f5df1420035651aa5462a7ac681` |
| Metadata do hold G0 com a fonte curta | `assets/art/action_v5/pickaxe_east/body_keyposes02/G0/main_hold_short_tail01/fixture.json` | `add4a311ae7a57a0ccf06e623eff6804fd1f268d0755f2fb35705f12f07262dc` |
| Idle E do herói | `assets/art/motion_v3/hero/idle/right/00.png` | `be16708b3e2651f8417653013f6437106308036ee3a0a73b6fb11bfe48c01528` |
| Metadata do idle | `assets/art/motion_v3/catalog.json` | `a17c16e7d5d81d1758e6d2824e34e33aaa4d525645db8813e913526e7bad064e` |
| Escala lógica | `scripts/visual_space.gd` | `3a36eae0fda44c7cd63145a4b9ac64619f308661dbd712530448510d4cf5bed2` |

**Ferramenta substituível:** canvas/recorte40×56, `scale_height=56`; primária P(14,32), secundária S(14,24), aresta(24,9), em pixels nativos. A sobra após P termina em5px; cabeçote, P→aresta e trecho entre pegas permanecem literais. A cópia importável tem os mesmos bytes do original aprovado `assets/art/action_v5/pickaxe_tail_revision01/east/revision_original.png`. P é a âncora de empunhadura da ferramenta, distinta do pivô corporal. A partição estática existente conserva os recortes(0,0,40,33)/(0,33,40,23), com offsets de profundidade0/−20; não autoriza outra ordem de camadas nem um collider de ponta novo. O catálogo normal não foi publicado por esse aceite.

**Identidade e repouso:** idle64×64, pivô(32,60), registro(0,0), escala47/56 do perfil `lv47-pixel-camera1`. A leitura estática dos overlays não encontra substituição de `idle.right`; o SHA da PNG coincide com os hashes antes/depois da captura de locomoção revista. Isso vincula esta fonte ao parecer histórico, sem revalidar toda a execução atual. Seu campo `hand=(41,42)` tem `hand_authored=false`: é socket provisório, não uma palma certificada para mineração.

**Referência G0 restrita:** o hold usa o mesmo pivô/registro corporal, palmas reais P(29,39)/S(36,37), origem nativa da ferramenta(28.765583,38.648582) e rotação75°. São coordenadas do endpoint estático em fase.433, não anchors da PNG ou receita para todas as chaves. O corpo G0 estático não é uma pose nova de mineração e não prova atuação, preparação, impacto ou recuperação. O `review_status` histórico da fixture permanece preservado; o aceite posterior está nos pareceres vinculados, sem promoção ao catálogo.

O próximo gate continua sendo **as cinco chaves próprias já propostas acima**, com peso, palmas reais, apoio e arco examinados em1×. Sua autoria respeita as dependências BL-007.04/07; o estado atual está exclusivamente no backlog de produção. Este inventário não abre outro lote ou backlog, não aprova reutilizar G0 como ciclo e não inicia arte, motor ou integração.
