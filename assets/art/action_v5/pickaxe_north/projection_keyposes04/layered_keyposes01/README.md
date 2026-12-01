# Três keyposes N autoradas — candidatas estáticas

Foram autoradas **somente A_load, B_bridge_inert e C_drive**, por Workbench exato gratuito. Cada pose tem core, braço esquerdo completo, braço direito completo, braços reunidos e composição corporal; são exportações das mesmas três poses, não quinze poses. A ferramenta continua em fonte literal separada.

As fontes selecionadas estão em `A_load/revision01`, `B_bridge_inert/revision01` e `C_drive/revision01`. A revisão01 corrige apenas a ligação das botas na fileira55; versões iniciais permanecem intactas. `selected_sources.json` identifica os três IDs finais.

![Estáticas com as ferramentas literais](static_evidence02/ABC_tools_native_1x.png)

[Composição nativa4×](static_evidence02/ABC_tools_native_4x.png), [densidade47/56 CPU1×](static_evidence02/ABC_tools_CPU47_1x.png), [CPU47 ampliado4×](static_evidence02/ABC_tools_CPU47_4x.png), [braços/core isolados1×](static_evidence02/parts_native_1x.png) e [partes4×](static_evidence02/parts_native_4x.png).

Essas pranchas são **inspeção CPU de fontes estáticas**, sem Main, GPU, binder, curva, custo de ação ou contato. A ferramenta recebe somente um transform rígido por pose; os PNGs originais não foram alterados. As pranchas CPU47 usam densidade47/56 com canvas corporal54×54 arredondado, não certificam o raster Godot. Não há transição ou ciclo aprovado.

## Atuação e identidade

O core foi redesenhado em cada pose: calça, dobra de joelho, cano de bota, pelve, camisa, ombros, gola, cinto, alça e bolsa. Só as solas y56..57 ficam protegidas. Os clusters literais segmentados de coroa, tufos, mecha e orelhas foram reaproveitados na posição conectada ao pescoço; o corpo por baixo atua de fato, em vez de apenas baixar a cabeça sobre torso imóvel. A antiga restrição de copiar y44..63 inteira não foi usada.

Minha leitura é favorável como **insumo de revisão estática**: A abre o ombro e sustenta carga alta legível; B chega com o segundo braço sem a massa truncada do teste gerado; C comprime joelhos/pelve e inclina o peito. A silhueta das pernas é mais agachada e os contornos do torso são novos; proporção, volume e esforço ainda precisam do parecer da coordenação. A/B são próximos entre si, portanto não prometo antecipação temporal a partir dessas imagens.

## Palmas e oclusão real

Cada braço é uma camada íntegra com ombro/manga, cotovelo, cuff, antebraço e palma. Arquivos `left_arm_frame.png` e `right_arm_frame.png` mostram a fonte completa, mesmo onde ela fica escondida pelo core. Todos os pontos abaixo contêm pele real no braço individual:

| Pose | Direita primária nativa | Esquerda nativa | Oclusão na composição corporal |
|---|---|---|---|
| A | (46,25), distância0,469px do guia | (20,32), **mão livre**, distância0 | Ambas expostas; esquerda não vinculada à haste. |
| B | (38,27), distância0 | (40,21), distância0,439 | Esquerda coberta pelo core; direita emerge ao lado da nuca. |
| C | (33,42), distância0,399 | (36,38), distância0,383 | Ambas cobertas pelo torso; os antebraços completos continuam nas fontes separadas. |

São medidas de fonte, **não tolerâncias aprovadas em Main**. Não abrimos janela em torso/cabelo, nem trouxemos pele para cima das costas. O metal é legível na carga; em B cruza a faixa da cabeça e em C emerge à direita. A oclusão natural de C e seu impacto encoberto continuam risco do gesto, não defeito encerrado por estes arquivos. Não há minério nesta inspeção nem prova de impacto visível.

`segmentation_masks.json` registra a máscara final de cada exportação a partir do alpha real, por intervalos de cada linha. A base não é o idle apagado: foi desenhada em camadas vazias e permanece opaca sob os membros ocultos. Os NPZ mantêm as mesmas camadas integrais. A avaliação de anatomia e palmas não depende de só olhar sockets.

## Correções e provas preservadas

O pacote inicial de15vistas foi recusado antes de qualquer ID pelo limite do serviço (máximo8). O mesmo conteúdo foi dividido em três pedidos de5vistas, sem novas poses. Os recibos e a recusa estão preservados.

O serviço exportou por vista uma folha320×64 com a única célula64×64 na origem e256px transparentes à direita (`columns=5`). Todos os originais `.png` e NPZ estão intactos. Os arquivos `*_frame.png` são cortes **iguais(0,0,64,64)** da célula declarada, sem bbox, deslocamento, reescala ou pixels pintados. As auditorias confirmam alpha zero em toda a margem removida. `audit_attempt01_sheet_padding_failure.json` registra a tentativa inicial do harness que presumiu tamanho64direto.

Na primeira autoria, polígonos de bota terminados no canto y55 preencheram só até y54 e deixaram y55 vazio: solas separadas em componentes13/12px. O achado está em `boot_join_finding.json`, e `static_evidence01`/fontes iniciais o preservam. A revisão01 acrescenta **somente a fileira literal55** das botas. Não mudou braços, grips, cabeça, torso ou ferramentas; isso não estende a área protegida obrigatória além de y56..57. Os três corpos finais têm um único componente4adj.

`source_audit_revision01.json`: **99 verificações de fonte, zero falhas** — canvas, paleta literal, alpha binário, recomposição de braços/core/NPZ, solas, clusters de cabeça, palmas reais, conectividade e diferença restrita à fileira55. O número não aprova anatomia, peso ou movimento.

## Proveniência e limite de escopo

| Pose | Primeiro ID preservado | Selecionado revisão01 |
|---|---|---|
| A | afe530cb-6af0-4f44-ba53-16c3aa77f2ee | 9aa6b457-4ae0-4ce2-9663-4472eac5c5ce |
| B | 0cf4dff8-2ab8-4f2c-a1f3-b14348bfc5f9 | 7031e701-b712-4501-bc87-0d5f4ca4a27d |
| C | 8979d184-64ed-4ef4-9383-c4fe37fd0d15 | cfaa5f32-eafe-4808-9826-8ceee0184011 |

Receitas locais, recibos, receitas do servidor, originais PNG/NPZ, downloads e hashes estão em cada pasta. Python apenas empacotou comandos autorais explícitos, recuperou bytes, extraiu a célula declarada e fez auditoria/evidência; **nenhum raster de jogo foi pintado por Python**. Gerações/jobs de IA:0; incluídas0; US$0. A consulta de saldo inicial falhou por conexão do banco, preservada em `balance_before_error.json`; a leitura posterior confirmou841, mesma última leitura antes desta autoria gratuita.

**B usa a vista média somente como ponte inerte. Sua passagem para a curta canônica não foi resolvida nem publicada.** Nenhuma quarta ponte, API, trajetória, ciclo, direção/tier extra, runtime normal ou `project.godot` foi alterado. Os testes e as aprovações físicas N03 não foram transferidos para estes corpos. Entrega encerrada para revisão antes de Main/GPU ou nova autoria.
