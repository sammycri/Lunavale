# Atuação primeiro: quatro keyposes E propostas

**Somente proposta, sem desenho, GPU ou mudança de h3/runtime.** As39 células h3 e seus filmes continuam retidos. O próximo trabalho deve provar quatro silhuetas com apoio e peso, depois confrontá-las com a ferramenta rígida; não repetir um corpo quase imóvel preenchido por dezenas de sockets corretos.

## Base e apoio

Partir do **idle E realmente usado no jogo**, `assets/art/motion_v3/hero/idle/right/00.png`, canvas64/pivô32,60/registro0/escala47÷56. O primeiro e o último corpo recompõem esse idle exatamente. Conservar os pontos de contato das solas no mundo, não as pernas E11 inteiras. Joelhos, quadril, tecido, peito, pescoço e cabeça podem ser redesenhados anatomicamente; a cabeça mantém volume, rosto, cabelo e identidade, sem virar uma imagem menor ou deslocar o ator inteiro.

Há um detalhe concreto: o catálogo idle contém `hand=[41,42]`, mas `hand_authored=false` e esse pixel é transparente. **Não usar esse hint como palma.** A pele da mão visível está em29,46 (RGBA250,200,145,255), medida na fonte. A nova preparação deve partir dessa mão real. A mão distante fica livre e coerente com o corpo; o S rígido calculado para A não é uma pegada ativa nem uma mão a ser teleportada.

## As quatro imagens a avaliar

Os pontos abaixo são nativos de desenho; ponta/alcance são lógicos relativos aos pés. As posições de ombro são marcos propostos para uma atuação desenhada, não transforms automáticos de corpo. Mesma PNG40×56 e mesmos grips14,32/14,24/aresta24,9.

| Keypose | Corpo e intenção em1× | Ponta / rotação | Palmas derivadas P / S | Margens geométricas |
|---|---|---|---|---|
|A — entrada/repouso carregado|Silhueta, botas e cabeça do idle exato. Braço visível parte da palma29,46; segunda mão livre. Ferramenta inclinada atrás do lado esquerdo, sem atravessar o chão.|−16,466;−27,515 / −65°|29;46 / S inativa|Comprimento restante do braço próximo1,87n em repouso; todo bitmap rígido fica≥3,13px acima dos pés.|
|B — antecipação carregada|Joelhos flexionam2–3n, quadril baixa≈2n; peito recua1–2n e cabeça acompanha o pescoço com volume intacto. Ombros sobem ao erguer a carga; o metal aparece acima da cabeça, não ao lado do ombro. Cotovelos formam volume visível e a segunda mão já alcança o cabo por gesto próprio.|8;−52 / −20°|40,001;23,076 /37,265;15,558|Ombros35,28/34,27; reservas de extensão8,85n/3,45n. Dobras≈51°/101°. Bitmap todo≥13,64px acima do chão. Exigir≥3px reais entre metal e silhueta da cabeça.|
|C — primeiro impacto próximo|Quadril continua apoiado; peito avança≈3n, cabeça segue a flexão e os joelhos absorvem o golpe. Braços dobram à frente/atravessando a parte baixa do peito, **abaixo da mandíbula**, com cotovelo e cuff legíveis. Esta é a pose difícil a resolver, não um aceite por comprimentos.|16;−15 /100°|30,150;28,286 /38,028;29,675|Ombros36,31/33,34; dobras≈46°/51°, compactas mas possíveis. Reservas9,42n/8,72n. Ponta no raio16,28; bitmap≥14,17px acima do chão.|
|D — continuação no vazio/extração|No vazio, a carga avança e o peito inclina≈12–18° a partir do quadril, sem deslizar as botas. Palmas avançam; a retirada descarrega esse esforço e recompõe A. Com toque próximo, **não chegar artificialmente a D**: a reação para no trecho realmente alcançado e retorna dele.|25;−12 /100°|40,873;31,860 /48,752;33,249|Ombros33,31/37,32; dobras≈59°/101°. Reservas7,95n/3,53n. Raio25 exato, sem aumentar alcance; bitmap≥11,17px acima do chão.|

C exige revisão especialmente franca: a palma primária fica atrás do ombro emX. Deve ler como empunhadura atravessando o peito com mangas/cotovelos conectados e mandíbula livre, sem esconder um braço errado atrás da cabeça. Se parecer um nó de braços ou puxada, **reter essa keypose e revisar a atuação/rotação antes de preencher qualquer intervalo**. As duas soluções de cotovelo por comprimento estão em `measurements.json`; nenhuma foi automaticamente escolhida como anatomia válida.

Os marcos corporais para testar contraste são: emB quadril≈(31,45)/peito≈(30,33), emC quadril≈(32,45)/peito≈(35,33), emD quadril≈(32,45)/peito≈(36,34). O pescoço e a cabeça são redesenhados para seguir a coluna; não deslocar o bitmap inteiro. Esses marcos são uma intenção para o artista e devem ceder a uma anatomia mais convincente, preservando pivô/pés/escala. A prioridade é que o jogador enxergue carregar→golpear→descarregar em1×.

## Altura e tempo a estudar depois das silhuetas

O h3 antigo prepara na ponta12,−33; essa altura deixa a ferramenta na região do ombro. B propõe8,−52, **19px mais alta**, com margem de ponta e braços medida antes de desenhar. A PNG rígida não é alongada ou escalada. A fonte pode continuar ocluindo partes do cabo por regiões autorais, nunca apagar metal para esconder cruzamento.

Hipótese de guia posterior, mantendo inicialmente a duração total0,42s: A0; B≈0,28 (0,118s); primeiro nó ativo≈0,34 com ponta16,−27/75°; C≈0,46 (0,193s); D/extremo ativo≈0,62 (0,260s). Isso reserva cerca de quatro quadros de30fps para antecipação e0,16s para a retirada. Os valores são **subordinados às keyposes aprovadas**, não um perfil novo a instalar agora. O primeiro nó ativo proposto tem raio21,93<25; C e D também respeitam o alcance. A preparação alta é inerte e não se confunde com plano de chão.

Não prometer o contato emC ou numa fase universal: o minério atual pode tocar antes. A futura guia precisa conferir as primeiras interseções naturais, duas palmas reais e leitura da pose no primeiro toque, hold e retirada pelo prefixo percorrido; dano permanece desligado na recuperação. Se a descida precisa mais tempo do que cabe em0,42s, avaliar0,48–0,54s como mudança explícita de contrato com a coordenação, em vez de esconder a lentidão num relógio alternativo.

## Gate antes de outro ciclo

1. Autorizar, desenhar e revisar **somente as quatro keyposes**, com corpo e ferramenta separados. A→B e C→A precisam contraste de peso, identidade e solas estáveis, mesmo numa pequena prancha temporal; sem interpolação falsa.
2. Validar rig rígido e oclusão nas poses aceitas: palmas reais, cotovelos/mangas ligados, metal legível, cabo fora da cabeça/chão; procurar uma margem visual de2px sob a mandíbula e pelo menos3px entre cabeça e metal emB. Mão legitimamente traseira pode ser ocluída por uma cabeça inteira, mas não sumir sem braço.
3. Só então fechar curva/tempos e primeiro contato perto/longe. Alvo de encaixe≤1,5px nas keyposes e≤1,75px com margem contínua nos intervalos futuros; o limite absoluto do renderer continua2px. Esses são objetivos, ainda sem certificado ou contagem de células autorizada.
4. Revisar o gesto por input real antes de lotear outras vistas, tiers ou centenas de poses. Os 39 corpos antigos não fornecem aceite automático para as novas silhuetas/curva.0 novas gerações incluídas/pagas neste documento.
