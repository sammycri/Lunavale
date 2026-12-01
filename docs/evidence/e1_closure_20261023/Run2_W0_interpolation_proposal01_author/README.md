# Proposta isolada Run2/left → Run3 → W0 → AI1 → AI4 → idle

23/10/2026. **Autoria de candidata, sem QA independente ou controlador executado.** Não acrescenta cobertura, não entra na sessão31 e não publica no catálogo normal. O aceite Run3/left não autoriza esta entrada Run2.

## Prefixo próprio antes do terminal

Li as pranchas existentes `diagnostic01/source2_keys_3x.png`, `source2_neighbors_3x.png` e `source2_selection_comparison_3x.png`, além do candidato histórico source2. Run2 mantém o torso inclinado e o braço traseiro recuado; Run3 baixa os braços e recolhe a perna livre antes do apoio compacto W0. R3 é o vizinho seguinte real do ciclo normal. Excluo R1 anterior, que prolonga extensão, e R4 posterior, que reabre contrabraços/perna e renova impulso. Não proponho uma troca direta R2→W0 que remova essa recepção.

A alfa opaca inferior registrada de R2 está em x29…30/y58, de R3 em x30…34/y58 e de W0 em x27…31/y59. São pixels, não carga física, juntas ou garantia de frenagem. A extensão do joelho/torso concentra-se em R2→R3; a QA independente pode reter se isso parecer telescopagem ou corte de atuação. Não alterei arte, registro ou duração para fingir uma pose receptora ausente. Run1 permanece fora desta proposta; não foi produzida candidata extra.

Os metadados normais de Run2/Run3/W0/idle são literais. Run2 e Run3 usam registro(0,2); W0 original usa(0,1); AI1/AI4 e idle usam(0,0). Canvas64²/pivô32,60 sem fitting. Não substituo W0 pelo condicionamento AI registrado nem infiro igualdade GPU a partir da equivalência nativa. Defaults de mão permanecem `hand_authored=false`; nenhum osso/palma ou overlay de ferramenta é certificado.

## Hipótese temporal autoral, ainda sem aceite

| Início | Pose | Hold |
| --- | --- | --- |
|0ms|Run2 literal|30ms|
|30ms|Run3 literal|40ms|
|70ms|W0 original reg1|35ms|
|105ms|AI1 bruto reg0|40ms|
|145ms|AI4 bruto reg0|30ms|
|175ms|Idle literal reg0|60ms|
|235ms|Fim da transição|—|

A hipótese235ms acrescenta a pose inicial Run2 de30ms à composição terminal205ms investigada em outra entrada. Isso não transfere a aprovação temporal de Run3: esta recuperação completa precisa de QA própria. Mantive30ms históricos de Run2, sem prolongar holds para mascarar joelho/braço/cabeça. Na grade ideal iniciada em fasezero, seis poses aparecem em30/60/144Hz; a gravação real de30Hz pode ter deslocamento temporal e precisa conferir a primeira pose curta pelas seams e amostras reais. Não afirmo cobertura de todas as fronteiras pela gravação.

## Harness novo e gate independente obrigatório

`tests/review_west_interpolation_run2.gd` é wrapper novo do probe congelado, separado deRun3. Só aceita `left`, candidata deste diretório, SHA explícito e gate independente de fonte/prefixo com `source_frame:2`, `approved_for_isolated_controller_playtest:true`, caminhos/hashes exatos de candidata e wrapper. O gate terminal estático `c87317f0…` permite somente planejamento e não autoriza controlador; o gate focal Run3 `75cc0c58…` não é usado como gate de execução aqui. Sem gate fonte2, o wrapper deve recusar antes deMain/save.

O wrapper exige6frames/235ms e compara entradaRun2, interiorRun3, W0 e idle ao catálogo normal completo. Verifica os6PNGs pinados, reutiliza seleção exata/input real/30,60,144Hz/posição fixa/pausa/movimento/dash/API-mapa/teardown do probe. As outras7entradas e7vistas não podem tomar esta candidata, inclusiveRun3 apesar de aparecer no interior. Limites herdados continuam: mundo de teste sem obstáculos, sem hash de readback pré-encoder, pausa com ator coberto por menu, mapa porAPI e captura ilustrativa30Hz. Nenhum humano reproduziu esta candidata.

Preflight do autor:37 verificações sem falhas, sem motor/serviço/PNG novo. Não é QA independente. A coordenação deve enviar a candidata e wrapper congelados para outro agente antes de qualquer execução positiva. O agente autor não pode emitir seu próprio gate. Sessão31, candidata/harnessRun3, probe base e catálogos normais conservam seus hashes.
