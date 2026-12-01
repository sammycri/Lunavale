# Movimento nativo de Lunavale — revisão 3

Os sprites deste diretório substituem, para o protagonista, Rony e Clóvis, os antigos
atlas de ilustração que repetiam a mesma passada e usavam uma pose de contato
como idle. A identidade de cada personagem foi mantida.

## Arte importada

| Personagem | Idle neutro | Caminhada | Dash |
|---|---:|---:|---:|
| Protagonista | 8 direções × 1 quadro | 8 × 8 | 8 × 8 |
| Rony | 8 × 1 | 8 × 8 | Não participa de esquivas |
| Clóvis | 8 × 1 | 6 direções × 6 quadros + 2 laterais × 8 | Não participa de esquivas |

São 268 entradas de quadros nativos de locomoção no catálogo. Os PNGs usam
seus canvases originais, incluindo a margem adicional dos clipes V3, e a mesma
escala corporal de referência de 56 px. Os demais 22 moradores continuam no
catálogo anterior; esse lote não deve ser apresentado
como uma conversão de todos os NPCs para oito direções.

**Revisão de Clóvis:** a inspeção temporal identificou que o template humano
estreitou seu torso frontal/costas. Seis direções foram substituídas por uma
marcha mecânica V3, com referência neutra fornecida nos dois extremos. A prova
frontal foi aprovada antes do lote. Frente, costas e sudoeste mantêm o volume;
as diagonais da direita foram aprovadas com variação moderada nos braços. A
última correção de noroeste também foi aprovada em filme: a carcaça permanece
reconhecível nas duas passadas e no retorno ao idle. O torso tem pequena variação
pelos braços, mas não repete o estreitamento para metade da largura do template.
Os PNGs recusados permanecem preservados, sem uso no catálogo.

## Fontes e operações

- `hero_reference64.png`: pose frontal neutra já existente, primeiro quadro de
  `../npcs/hero_directions_v2.png`; extração mecânica e importação nearest em
  canvas 64 × 64, sem redesenhar pixels. Corpo 56 px, apoio (32, 60).
- `rony_neutral_source.png`: nova pose frontal neutra, ImageGen integrado, a partir
  da referência `../npcs/rony_directions_v2.png`. Pés próximos e ambos no chão,
  braços relaxados, mãos vazias, transparência real. O original integral fica
  preservado. `rony_reference64.png` é sua importação mecânica em 64 × 64.
- `clovis_reference64.png`: importação mecânica da pose neutra original gerada
  por ImageGen em `../npcs/clovis_neutral_reference_v3.png`. A fonte integral e
  o prompt permanecem no diretório `npcs`, produzidos pelo agente de cenário.
- PixelLab especializado gerou as oito orientações a partir de cada referência;
  a caminhada de herói/Rony e as laterais de Clóvis usam o template temporal
  `walking-8-frames`; o impulso usa `running-8-frames`. As outras seis direções
  de Clóvis usam V3 com articulações mecânicas e carcaça rígida. Nenhuma
  assinatura ou crédito monetário foi comprado.
- Cada PNG de animação é copiado intacto. Não há recorte dinâmico, mudança de
  largura/altura por pose, espelhamento para inventar diagonais ou aproximação
  de caminhada por oscilação de um único desenho.

## Revisão de movimento

A primeira prova foi o ciclo leste do protagonista. A revisão GPU identificou
passagem nos quadros 0/4 e contato alternado nos quadros 2/6. Também identificou
deriva de 2 px na altura da sola ao terminar o ciclo. A correção fica somente em
`registration_offset`, mantendo canvas, escala e pivô fixos: o desenho inteiro
é registrado ao mesmo plano de apoio, com a cabeça oscilando naturalmente.

Idle e caminhada usam esse registro; o dash usa um único ajuste de registro
para o clipe inteiro, alinhando o contato final ao idle e preservando as
diferenças de altura do trecho aéreo da corrida.
Os pontos de mão comuns são apenas sockets provisórios (`hand_authored=false`),
não uma animação de arma escondida no corpo. A ação de ferramentas recebe uma
faixa própria de sockets e os itens são desenhados pelo equipamento separado.

## Reprodução e rastreabilidade

`prepare_references.py` documenta a importação das referências.
`import_frames.py` copia os PNGs originais listados nos recibos do serviço e
atualiza o catálogo, preservando o manifesto de fontes `clip_sources.json`.
Nos ciclos V3 com o mesmo idle de início e fim, a última pose serve de alvo de
fechamento e não é repetida na reprodução; isso evita dois ticks consecutivos
de repouso na emenda do ciclo. O PNG original continua preservado.
`*_registration.json`
lista todos os ajustes de registro aplicados pelo renderer. `review.html` é
uma bancada local de fase, direção e estado para inspecionar os quadros.

IDs do serviço:

- Protagonista: `51ec39a9-5a3a-4f37-b30e-6d8c43e55e34`
- Rony: `a252a70b-74bd-4800-a268-7bb7dcaf5143`
- Clóvis: `e2000486-f26e-4acf-b3be-5a776e5b6fee`
- Walk protagonista: `a2966909-0608-4228-aa88-5b1d4079372b`
- Dash protagonista: `525ded69-f828-48f9-8e4e-74c6d52aabb9`
- Walk Rony: `4163fa4a-2b85-4cb5-850d-a659c1d6341f`
- Walk Clóvis: `7bbb37da-f5d1-491d-bbb2-655f24acc393`
- Correção de volume Clóvis: `432c4194-c269-401e-b6d7-105b6f797518`
- Correção rígida de noroeste Clóvis: `72b93744-4d99-4774-981e-67a7080d7b21`

`audit_imports.py` verifica transparência útil, ausência de cortes nas bordas,
canvas/pivô fixos, registro do apoio e retorno do dash ao mesmo chão. Esse
relatório geométrico complementa, sem substituir, a inspeção de movimento GPU.

A revisão também aprovou o ciclo real de Rony (apoios opostos e passagem) e o
dash do protagonista (extensão, recolhimento no ar e aterrissagem). Os clipes
de ação do protagonista pertencem à sobreposição `actions.json`; o carregador
faz merge por personagem, estado e direção, preservando a base de locomoção.

## Prompt integral da nova referência de Rony

> Use case: identity-preserve. Create ONE single game sprite of Rony, exactly
> the same original frog knight character in reference, in a CORRECT NEUTRAL
> IDLE standing pose facing straight SOUTH toward viewer, both feet planted
> NEXT TO EACH OTHER beneath hips, left/right feet same height, knees not raised
> and legs not spread apart. Arms loosely at sides. Preserve green skin, large
> golden orange eyes, cream mouth, dark blue tunic with gold trim, red neck scarf,
> small silver shoulder plates, brown belt. No weapon in either hand. Full body,
> exact bilateral frontal camera, low top-down RPG view, clean readable authentic
> pixel art with constrained palette and 64x64 sprite-style pixels, outline dark
> green/brown. Transparent background with real alpha, no ground shadow, no
> gradient, no scenery, no sheet, no text. Character centered and whole feet
> visible; use generous transparent margin. This will be the fixed source frame
> for skeletal animation: anatomy and stance must be neutral, calm, feet close
> together.
