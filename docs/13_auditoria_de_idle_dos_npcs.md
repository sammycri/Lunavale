# Auditoria das poses de repouso dos NPCs

Foram renderizados e examinados visualmente os **552 quadros existentes** dos 23 NPCs além de Rony: quatro direções, seis poses por direção. `tests/render_npc_idle_review.gd` desenha os recortes reais pelo renderizador da Godot, com escala fixa e eixos de referência; as 23 pranchas estão em `test-results/npc-idle-audit/`. Célia e Bento usam as folhas v3 atualmente registradas; os demais usam v2. Não houve geração, pintura, espelhamento ou edição de pixels nesta auditoria.

O catálogo agora expõe `idle_frames` com **índices absolutos** e `idle_index(id, direction)`. A pose parada não depende do tempo de caminhada. Isso permite avaliar e trocar cada direção individualmente, mantendo a escala de corpo definida por `source_height`.

## Resultado observado

| NPCs | Frente / costas / esquerda / direita | Constatação |
|---|---|---|
| Célia, Bento, Iara, Nilo, Dora, Amélia, Lia, Téo, Otávio, Mara, Rui, Nara, Gaspar, Sora, Ema, Davi, Joana, Flora, Caio, Sol, Baltazar | 5 / 11 / 17 / 23 | A sexta coluna já contém a melhor pose de repouso disponível. Essas poses foram verificadas, não substituídas por outras. |
| Inês | 5 / 11 / 17 / 23 | Sexta coluna tem o passo mais curto, mas o apoio dos pés ainda é assimétrico. Não existe uma pose tão neutra quanto a dos outros 21. `idle_quality = short_step_pose`. |
| Clóvis | **4 / 10 / 13 / 19** | As 24 imagens são passadas; não há repouso verdadeiro. Foram selecionadas as aproximações com menor abertura/avanço e braços menos projetados. A troca melhora a escolha, mas permanece uma passada congelada. `idle_quality = closest_existing_walk_pose`. |

Somente os quatro índices de Clóvis mudaram efetivamente de pose. A afirmação de que todos os 23 idles foram corrigidos seria incorreta. A ausência de repouso desenhado para Clóvis, e a pose curta de Inês, precisam de novas poses dedicadas em uma futura produção de arte.

## Alinhamento e lacunas

Os pivôs atuais já acompanham o eixo corporal nas pranchas vistas. Não foi encontrada uma translação evidente que justificasse mover o sprite inteiro. Em particular, Mara muda de altura/volume entre os próprios desenhos. Alterar o pivô para fixar o topo faria os pés flutuarem; redimensionar cada quadro faria o corpo pulsar. Ambos foram evitados. Os valores de escala e pivô existentes foram preservados.

Esses **23 NPCs continuam com quatro direções desenhadas**. Esta auditoria não cria diagonais e não declara oito direções. A revisão do protagonista e de Rony usa um catálogo próprio e não está coberta por este documento.

`tests/test_npc_idle_catalog.gd` verifica pertença à direção, seleção estável em repouso, escala fixa e metadados honestos. Ele valida o contrato de renderização, não transforma uma passagem artística ruim em uma pose aprovada.

## Atualização após a auditoria histórica

Os resultados acima descrevem as 23 folhas legadas examinadas naquele momento. Clóvis passou depois a usar o catálogo moderno com **oito direções de idle dedicadas**, derivadas de uma nova referência neutra que preserva sua identidade; os quatro índices antigos são apenas o fallback histórico. A continuidade e o volume corporal da caminhada moderna ainda estão em revisão artística. Os **outros 22 NPCs** continuam com quatro direções desenhadas; a limitação da pose de Inês permanece registrada. Protagonista, Rony e Clóvis têm implementação moderna separada, sem transformar por espelhamento as folhas antigas em falsas diagonais.
