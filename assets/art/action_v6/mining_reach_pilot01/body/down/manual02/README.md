# Sul — inclinação manual02, quadro de contato em revisão

Fonte manual própria, renderizada no PixelLab Workbench `a338403b-94ac-449f-bd7a-1c2035b714df`. Zero gerações de IA e US$0. Não é animação, rig ou anatomia aprovada. Nenhum Main, catálogo, fonte publicada ou posição do ator/minério foi alterado; não executei Godot nem janela.

Manual01 foi retida pela coordenação por cintura ausente, tronco vertical e braços em alça. Este sucessor comprime a frente do peito, desenha pelve/coxas ligando o apoio e baixa ombros/cotovelos com a inclinação. A bolsa fica atrás do corpo, quatro pixels acima do desenho anterior, liberando parte do pé traseiro. Os pontos de mãos e a ferramenta não foram deslocados em relação a manual01.

Os arquivos revisáveis estão em `render01/`: `composite.png`, `body_base_from_npz.png`, `hands_front.png` e `equipped_review.png`. O NPZ composto mantém as camadas editáveis. O PNG de corpo é uma exportação dos bytes RGBA nativos `body_base.layers.npz/body[0]`, sem alteração de pixels: o download direto da mesma vista em PNG expirou. Os recibos preservam a falha; a recomposição corpo+palmas foi comparada ao composto do Workbench.

Canvas64×96, pivô32,60, registro zero. As palmas reais28,64 e33,70 mantêm o vetor5,6; ambos os pixels são `#fdb77dff`, copiados da própria fonte. A cabeça conserva os430 pixels literais, deslocados como parte da inclinação; toda a paleta corporal já existe na fonte. As78 amostras antigas das botas ficam nas mesmas coordenadas no underlay, mas **somente19 continuam visíveis no composto**. Não se afirma estabilidade visual dos pés a partir do underlay. O antigo vão de16 amostras x28..35/y59..60 agora tem tecido/pelve opacos; preenchimento numérico não prova anatomia.

`rig_still_pending01.json` descreve um ensaio explícito com `authored_contact_pose.gd`, corpo/palmas separados e ferramenta inicial própria rígida. O contato nativo medido é33.2311437435,88.5282517749. A namespace do equipamento é de revisão; seus pixels, recorte, pegas e segmentos continuam os publicados. O contexto equipado do Workbench usa rotação nativa; não substitui o raster47/56 ou uma captura do Godot.

A coordenação ainda precisa julgar inclinação, cintura, pernas e volume, depois compor o still no renderer real. A dobra é forte e exigirá antecipação, acomodação e recolhimento autorados para um ciclo fluido; não substituir somente K2 no ciclo antigo e chamar a animação de pronta. Outros ângulos, tiers, contato na mina e o domínio contínuo de alcance permanecem abertos.

`source_handoff01.json` fixa os arquivos; `technical_measurement01.json` detalha os limites. Manual01, suas falhas de API/exportação e os dois ensaios de IA anteriores ficam preservados.
