# BL-011.02 — rega E, dois stills próprios03

**Candidato, sem aceite, sem publicação.** O autor não executou Godot. [Handoff](handoff01.json) contém fontes congeladas e comandos para a coordenação executar headless e captura focada, após importação se necessária.

O herói usa a identidade de `motion_v3/hero/swing_v3/right/06.png`, com translação fixa `[8,-10]`, pivot `[40,60]`, canvas96×84 e densidade56→47. As mãos antigas foram removidas; braços dobrados próprios ligam duas palmas à alça superior e ao aro traseiro. O regador vem do retângulo próprio de `equipment_v3`, reconstruído numa grade fixa33×24 via amostragem nearest descrita na receita e limitado a11 tons próximos do material original. Sua imagem44×36 não é deformada; a inclinação E é um giro rígido de25° com as duas pegas no mesmo objeto. São duas poses, não uma animação completa nem outra vista.

As fontes de PixelLab Workbench são desenho manual gratuito: cinco renders, uma receita recusada antes de renderizar, zero jobs IA/zeroUSD. Os PNGs/NPZ/GIF nativos permanecem em `assets/art/action_v6/watering_east_pose01`. As três passagens estão preservadas:

- Primeiro still e ferramenta: mostraram três pixels órfãos da mão antiga e centenas de tons do atlas em resolução alta; não aceitos.
- Segundo still: retirou os três órfãos, manteve geometria do regador e restringiu os tons. A verificação encontrou a pega superior declarada dentro do furo da alça; não aceito.
- Terceiro still: mudou a pega de `[14,9]` para o pixel opaco real `[14,6]`, recalculando posição rígida e mão traseira. A ferramenta02 é literalmente a mesma, não um novo desenho. O exportador confirmou417 pixels visíveis de cabeça e101 pixels de apoio por pose iguais ao corpo original; ambas as palmas e os três pontos da ferramenta são opacos. Atlases são codificação literal das camadas NPZ, sem pintura local.

## Bico, água e chão

O compositor normal não foi modificado. `clip.contact_native` continua sendo o ponto canônico Q25 no chão; `equipment.working_edge` representa o bico **elevado**. A distância entre esses pontos é esperada e não autoriza efeito, custo ou alteração do solo. O harness desenha apenas um filete ilustrativo separado do bico ao chão na pose inclinada. O preparo não emite água. Isso evita empurrar a lata até o piso para satisfazer um contato que pertence ao fluxo de água.

O relógio420/210ms está documentado, mas ainda não foi executado por este material. A prova é limitada a12 composições estacionárias (duas alturas, três origens fracionárias, duas poses), mais os bitmaps47px na janela. Depois da captura, outra pessoa deve revisar anatomia, duas pegas, altura/dimensão da lata, inclinação e filete; só um aceite permite autorar o ciclo starter completo. Main, efeito real no solo,8vistas,4materiais, interrupções e publicação continuam abertos.

Comandos e hashes estão no handoff. Nenhum catálogo normal, Save5, configuração pessoal, alcance, relógio ou controlador foi alterado.
