# Cobre 2×2 — protocolo curto de revisão artística independente

29/10/2026. **Aguardando a fonte nova. Nenhum aceite antecipado.** Este protocolo prepara a leitura; não é parecer sobre PNG ainda não recebido nem aprovação do piso. O revisor não produz/edita sprites, não executa motor/GPU e não altera metadados de arte.

Referências próprias já examinadas em tamanho nativo: `assets/art/tile_resources_v1/small_family02/copper/take01/source.png`, `small_family02/family_native02.png` e `large_family01/stone_2x2/take02/source.png`. A família pequena apresenta host rochoso com planos superiores claros, frente mais escura e cobre quente em inclusões locais; a pedra grande é referência de escala/apoio e volume, não matriz para simples recoloração.

## Recebimento e leitura

1. Registrar os caminhos exatos do novo PNG, NPZ, receita/recibo, variante e prancha de contexto; fixar SHA256. Não reconstruir expectativa a partir de um arquivo posterior diferente.
2. Abrir o **PNG real em 1×**, antes de ampliar. Ler silhueta, unidade da massa, material e perspectiva sem depender de zoom ou da cor da legenda.
3. Examinar ampliação **nearest**, literal e rotulada, para verificar clusters, contornos, veios e possíveis artefatos. Ampliação não substitui a leitura1×; se houver prancha, conferir que seus recortes preservam os pixels das fontes.
4. Comparar lado a lado com o cobre pequeno, a pedra grande e o mesmo chão/perfil de câmera usado no contexto fornecido. Não confundir composição estática de autor com captura do Main.

## Critérios artísticos

| Aspecto | Leitura necessária | Motivos concretos de retenção |
| --- | --- | --- |
| Massa e silhueta | Uma formação grande, irregular e sustentada; planos próprios de2×2, densidade compatível com a família | Pequena ampliada, rochas/ícones colados sem unidade, medalhão/circuito fechado, cubo/totem ou massa simétrica genérica |
| Cobre e veios | Inclusões/veios quentes que pertencem aos planos do host, legíveis em1× e distintos da pedra comum | Faixa de cobre líquido, glow gratuito, rachaduras decorativas desconectadas, borda laranja contínua ou leitura de outro material |
| Perspectiva e luz | Topo e paredes reconhecíveis no topdown oblíquo aprovado; luz e espessura de contorno coerentes | Câmera lateral/isométrica divergente, facetas sem volume, highlights por todos os lados, face invertida ou base sem peso |
| Apoio e composição | Base pousada no chão, sem flutuar; conteúdo alinhado à reserva2×2 e ao registro comum | Sombra usada para fingir contato, pés visuais fora da reserva, massa cortada ou deslocada entre células sem justificativa do tamanho |
| Pixel art | Clusters deliberados e continuidade de resolução/paleta com os pequenos | Reescala borrada, ruído/dithering espalhado, pixels órfãos evidentes, contorno automático grosso ou gradientes que destoam |

A validação numérica de alpha/reserva/âncoras ajuda a localizar problemas, mas **não decide sozinha** se a formação parece natural, pesada ou coerente com o jogo. Apoio visual e perspectiva precisam ser descritos em palavras a partir do PNG observado.

## Resultado e fronteira de aceite

O parecer deve nomear os arquivos realmente abertos e separar observações visuais de auditoria de bytes/camadas. Possíveis resultados: retida com defeitos localizados; favorável como fonte/insumo para piloto; ou inconclusiva por faltar fonte/contexto. Não aprovar uma candidata por contagem de checks.

Mesmo um parecer favorável desta etapa **não aprova** geometria runtime, altura física, trajetória/picareta, mãos, faísca, oclusão, input, save, piso, distribuição, catálogo completo ou publicação. Esses gates exigem integração própria e, quando cabível, captura real. Não deslocar ator/minério ou alterar arte aceita para satisfazer uma conta. Todo feedback deve preservar fontes rejeitadas e propor um sibling revisável, não reescrever o histórico.
