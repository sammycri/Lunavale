# Ritmo e lacunas: A/B → C1 → C2 hipotética → D2

**Estudo documental, sem nova arte, perfil físico, curva, CoreAPI ou GPU.** As quatro imagens A/B/C1/D2 e seus holds no Main foram aceitos apenas como insumos estáticos. O screen geométrico da coordenação reprovou a janela direta C1→D2:99/108 contatos pretendidos, com9 misses na aproximação natural lane−2,5 nos quatro materiais. Logo, não recomendo adotá-la nem preencher um ciclo a partir dela.

A investigação atual de QA acrescenta a hipótese **C2: tip(16,−12)/75°**, entre C1 e D2. Ela ainda não tem corpo desenhado nem aceite anatômico. Os valores abaixo são uma proposta de ritmo para estudar, condicionada ao resultado físico da coordenação.

## Cinco chaves, duas mãos somente quando a pega existir

| Chave | Fase proposta | Tempo em0,42s | Leitura corporal e ferramenta |
|---|---:|---:|---|
|A literal|0|0ms|Apoio/identidade de idle original; ferramenta carregada, P29,46. Uma mão.|
|B bruta|0,20|84ms|Carga com metal alto e coluna/joelhos atuados; P41,23 real, rotação−20°. Secundária livre/inativa.|
|C1 aceita|0,40|168ms|Mãos abaixo da mandíbula; começo ativo **proposto**, tip19,1395;−16,1928,75°. Duas palmas reais.|
|C2 somente hipótese|0,50|210ms|Baixar a cabeça ao alcance próximo antes de completar a extensão. Tip16,−12,75°; P26,259;41,996 /S33,987;39,925 nativos. Corpo ainda inexistente.|
|D2 aceita|0,70|294ms|Extensão final com coluna/joelhos deD e mãos baixas. Tip25,−12,75°, mesmas pegas da PNG original.|
|Retirada → A|0,70..1|294..420ms|Reverter o prefixo realmente percorrido após hold/primeiro contato, com dano desligado. Não significa que A/D2 sozinhas cubram esse retorno.|

Isso reserva168ms para o preparo,126ms para C1→C2→D2 e126ms para retirada/assentamento. Em comparação aos84ms de início ativo da hipótese anterior, o preparo ganha84ms. A resposta visual começa logo emA→B, sem esperar o dano para mostrar a intenção. C1 em168ms continua mais cedo que uma marca fixa de impacto em210ms; os contatos reais deverão vir da interseção, não da marca de uma keypose.

Risco de ritmo:126ms para recolher toda a ferramenta do extremo por B atéA pode ser curto. Uma alternativa **a comparar depois da geometria**, mantendo0,42s, é D2 em0,65(273ms), deixando147ms para retirada; isso acelera a extensão ativa e não resolve anatomia automaticamente. Não proponho aumentar duração, congelar o relógio ou esconder frames para fazer a pega passar. Primeiro é necessário ver a intenção nas poucas chaves, inclusive no vazio.

## Por que C2 precisa de corpo próprio

C1 tem groundQ≈(19,1395;−4,1928), C2 seria(16;0) e D2(25;0). Todos cabem no raio25 e os segmentos retos ficam nessa região convexa, mas **esse fato não prova contato nos quatro materiais**. A reprovação99/108 demonstra precisamente essa diferença. A coordenada16 é uma hipótese da matriz física, não autoaim ou deslocamento do ator.

De C1 para C2, a palma primária iria≈3,74px nativos para a esquerda e5px para baixo; a secundária acompanha a mesma translação rígida. Depois C2→D2 as duas iriam≈10,72px para a direita, mantendo75°. Isso exige uma atuação de fundo de golpe/pressão e extensão, não dois braços colados ao bitmap deC1. Os centros visuais de manga/dobra emC1 são aproximadamente próximo(29;33)→(27;38,5), distante(36;33)→(40,5;36,5); emD2, próximo≈(31;34)→(29;43) e distante≈(37;33)→(46;33). São volumes raster compactos, não landmarks ósseos certificados.

A posição C2 fica abaixo da mandíbula e não exige a secundária no ombro do antigo C0/50°. Ainda assim, o cotovelo próximo precisa descer/abrir com o peso enquanto a palma recua; o distante aproxima o antebraço da frente da cintura. A ligação só será aceita vendo uma pose própria. A trajetória C1→C2 muda de direção ao passar a C2→D2: há uma quina geométrica perceptível, sobretudo no vazio. O corpo precisará ler esse ponto como fundo de golpe e mudança de pressão; suavizar o caminho depois mudaria a geometria e exigiria nova conferência, não um filtro no renderer.

## Lacuna principal do preparo: mão livre não é socket interpolado

Os holds A/B não certificam uma palma secundária: `secondary_hand=P` foi apenas um placeholder inerte autorizado pelo schema. Não se pode interpolar esse P atéS e chamar isso de aproximação da mão livre. B também não prova onde a palma livre está escondida. A nova atuação precisará desenhar sua saída coerente de trás do corpo e a aproximação ao cabo.

Um ensaio **puramente numérico, não uma curva adotada**, interpolando ponta/ângulo entre B eC1, mostra o problema: em fase0,25, o grip secundário teórico estaria≈(34,639;22,966), na região da cabeça; em0,30≈(32,871;28,024); em0,35≈(33,778;31,612), perto do ombro. Portanto, não prender essa mão à madeira durante todo o preparo. A primária pode conduzir o arco enquanto a distante permanece livre; a aproximação precisa de desenho próprio e só terminar na pegada real deC1.

Hipótese de leitura para uma futura bancada pequena: uma pose de preparo tardio em torno de0,30 pode mostrar a palma livre à direita/abaixo do rosto, aproximando-se do cabo, enquanto a primária já desceu. Outra amostra de aproximação pode ser necessária antes de0,40 para impedir aparecimento súbito da mão ao ativar `secondary_active`. Não fixo sua coordenada nem prometo que uma imagem baste. O cuff distante curto deC1 deve ficar mais claro nessa ligação sem inflar a mão ou redesenhar a face.

## Onde o binder entra, depois do gesto e da geometria

As fases0/0,25/0,5/0,75 do fixture dos holds são seletores de imagens, **não** os tempos propostos acima. Seus `rigid_trajectory` vazios não podem virar um ciclo de mineração só trocando o rótulo. Um perfil futuro precisa de revisão própria, domínio e trajetória aprovados; MiningPose exige que a revisão declarada pelo corpo coincida com a capturada pelo stroke, que os anchors/canvas/densidade correspondam e que o ator permaneça na origem.

MiningPose pode fornecer o transform rígido contínuo da ferramenta. Ele **não** interpola ou inventa palmas reais, nem deforma o PNG para alcançá-las. As células corporais futuras terão que manter2px em seus intervalos/raster reais, incluindo o primeiro contato de cada material/lane/taxa e a retirada limitada pelo primeiro contato. C1 não será emprestada a um contato anterior a ela; C2 não substituirá uma fase que não tenha arte válida. O retorno usa o visual_time real e o prefixo percorrido, sem aplicar dano na recuperação.

Recomendação de ordem: concluir a investigação geométrica C1→C2→D2; revisar uma C2 corporal e a aproximação livre da secundária em poucas chaves, caso autorizadas; só depois combinar cronograma/perfil e medir intervalos. Não preencher39 células de novo antes de essas partes convencerem. Nenhuma dessas próximas autorias está executada por este documento.
