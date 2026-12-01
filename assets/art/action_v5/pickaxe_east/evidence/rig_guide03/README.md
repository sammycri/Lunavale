# Guia rígida E03 — preparo de uma mão e oclusão

21/10/2026. **Guia visual para autorar poses reais; não é uma animação corporal aprovada.** A coordenação viu as amostras0/0,16/0,35 e considerou a oclusão coerente como insumo: a cauda fica acima dos pés e o metal emerge legível à direita. O corpo E/11 é referência fixa; seus braços antigos não representam os novos punhos. Nenhuma arte foi desenhada/gerada e nenhuma publicação ou alteração de fonte normal foi feita nesta bancada.

`review_attempt01.mp4`:180quadros/30fps/6s/960×540. A coluna esquerda completa o arco no vazio; a central congela no contato próximo e retira; a direita mostra o mesmo caso com rig diagnóstico, sem fingir palmas reais. `key_phases_1x.png` reúne0/0,08/0,16/0,18/0,20/0,30/0,35/0,50 nos pixels originais. `temporal_1x.png` mostra preparo, hold e retirada em ordem; todos os PNGs brutos permanecem disponíveis localmente.

## Fontes e composição

Perfil compartilhado usado somente para leitura: `pickaxe_e_descending_hypothesis03_preparation30`, duração0,42s, preparo30→90°, ativo0,20..0,50. O contacto latched0,135726607382298s e a posição relativa do minério vieram explicitamente do near60Hz em pilot05. A nova bancada não recalcula input, interseção ou dano; prova apenas a composição visual do caminho já revisado. O relógio do filme é30Hz; cada bloco1,5s inclui espera declarada0,25s e percurso0,42s, com repetição para leitura.

A ferramenta é a PNG original40×56, sem mudar escala, comprimento, grips ou pivô. As partições são recortes inteiros, completos e sem sobreposição, sempre com **um único transform rígido**:

| Fase visual | Parte à frente do corpo/face mineral | Parte atrás do corpo |
|---|---|---|
|Antes0,20|Nenhuma|Fonte inteira|
|0,20..0,30|Linhas fonte0..13|14..55|
|0,30..0,35|0..23|24..55|
|Desde0,35|0..32|33..55|

As divisões acompanham a emergência do aço e depois da haste, evitando desenhar a madeira sobre o cabelo enquanto a primária ainda está atrás da cabeça. No retorno, a mesma fase seleciona as mesmas partições em reverso. As partes traseiras e o corpo são desenhados no plano do ator; o minério vem depois pelo seu apoio4px mais baixo; somente as partes frontais declaradas vêm à frente da face. Não há um overlay de ferramenta desenhado depois de todo o mundo/UI. A coordenação ainda precisa rever as partições com as poses corporais reais.

A coluna diagnóstica usa recortes **de referência** de cabeça`(0,0,64,28)`, torso`(24,28,14,17)` e pernas`(0,45,64,19)`, omitindo os braços antigos para ler o rig. Os pixels restantes são cópias exatas da mesma fonte, na mesma transformação; isso não é uma nova arte corporal. As duas composições à esquerda preservam o corpo inteiro para testar sua silhueta real. As linhas/círculos coloridos são articulações de guia e existem somente no diagnóstico; não são mãos desenhadas nem prova de pegada na composição final.

## Leitura e limites

O metal começa em grande parte oculto, emerge no primeiro levantamento e fica identificável à direita do cabelo. A cauda deixa a região do chão e permanece acima da linha fixa. A retirada inverte o caminho completo, incluindo preparo, e conserva a rigidez da vista; no near, o hold usa a fase atingida, não um salto para M25. Não identifiquei ferramenta sendo apagada ou metal sobreposto ao rosto nas composições1×.

A primária inicial e as duas mãos elevadas ficam parcialmente atrás da silhueta, como previsto. **Esta guia não prova mangas/palmas reais conectadas.** O fechamento da distante em0,16/0,18 e a ativação0,20 só estão representados pelo rig; a referência antiga não pode ser usada como aceite anatômico. O primeiro contato near é≈fase0,323, enquanto o contato corporal a autorar em0,35 será apenas mais um extremo: um desenho único não resolve automaticamente o passo/interpolação entre eles.

Há uma falha de apresentação preservada: o recorte3× da captura01 inclui alguns pixels da legenda inferior. Os painéis1×, fontes e tempos são válidos. A coordenação pediu não repetir180quadros só por essa borda; o harness atual foi corrigido para uma bancada futura, e os arquivos capturados antigos estão em `source_snapshot/`. Não houve segunda captura. As pranchas novas recortam somente o campo nativo, sem interpolação ou reposicionamento de arte.

## Verificação

17verificações headless e198da captura, zero falhas/avisos Godot,180quadros focados e8stills. As17fontes medidas coincidem antes/depois e com os snapshots integrais; somente os dois arquivos próprios do harness têm uma correção de recorte posterior declarada. Main, MiningStroke, perfil03, bitmap, manifesto normal, catálogo de dash e `project.godot` foram preservados. `audit.py` verifica os snapshots congelados, o filme, a cadência e as pranchas. Não atribuir a esta guia estabilidade de toda a árvore ou aceite de mineração, outras direções, mãos, ação completa ou produção.
