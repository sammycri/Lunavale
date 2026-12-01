# BL-007.04 — revisão independente do render pilot04

21/10/2026. **Favorável à coerência temporal da guia no escopo restrito; não é aceite da animação de mineração.** Examinei os PNGs renderizados em1×, stills e a sequência cronológica dos seis casos, incluindo a prancha nativa própria `pilot04_60hz_temporal_1x.png`. Conferi também duração/PTS do filme e as amostras reais do renderer. Não executei Godot nem criei outra tomada.

## Leitura do movimento

- **Longe/alvo movido:** a ferramenta avança até o contato efetivo, mantém a pose atingida e retorna pelo prefixo percorrido. O alvo deslocado5pixels recebe o toque posterior≈0,176100s, sem parar antes na previsão0,1344s. O retorno permanece sobre o caminho já percorrido, sem perseguir o alvo.
- **Obstrução parcial:** a guia continua até o ponto global visível≈0,158919s e então mantém/retorna dessa pose. A parede desta calibração é geometria de teste, sem arte de obstáculo; sua LOS tem evidência headless separada. Esta imagem não demonstra atravessar uma parede visível.
- **Fora do alcance/alvo removido:** a ponta percorre o trajeto sem produzir impacto e volta; no caso removido não há congelamento na antiga previsão, `tic` de impacto ou minério fantasma. A leitura em1× acompanha o valor confirmado ausente, não o dicionário opcional de previsão preservado no report.
- **Aproximação natural — limite explícito:** o contato ocorre no primeiro nó ativo0,1344s. O prefixo percorrido é zero; por isso a guia permanece na mesma pose desde o preparo até desaparecer no idle, inclusive na suposta extração. É coerente com a resposta implementada, mas **não demonstra um golpe próximo ou retirada artisticamente legíveis**. O preparo e a resposta corporal futuros precisam cobrir esse caso; não se deve declarar que a prancha validou movimento que ela não mostra.

O corpo cinza é somente referência de escala e a ferramenta é uma guia sobreposta depois do mundo. Nenhuma avaliação de braços, duas mãos, anatomia, profundidade/oclusão, outras sete vistas, tiers ou arte final foi herdada daqui. A ponta/cabo visíveis são úteis para validar o transform desta hipótese; não aprovam a família de animações.

## Rastro temporal e fontes

`gpu_result.json` histórico tem1124 checks/zero falhas,324PNGs e248amostras de desenho; o headless tem170. Essas contagens não fundamentam o parecer visual sozinhas. A auditoria independente `review.py` confirmou que todas as248amostras respeitam o relógio de hold/retorno com contato confirmado, e o maior erro de arredondamento da ponta é0,650750pixel, abaixo do limite bidimensional de arredondar uma origem. Os sete stills são byte a byte os PNGs de origem indicados no manifest.

O MP4 contém325quadros:324imagens e repetição final explícita. Os timestamps VFR acompanham o `sequence.ffconcat` com erro máximo≈0,000556s; último PTS10,843s e último tempo do concat10,843333s. Não há pressuposto de25fps que descarte imagens. As durações/recortes entre fixtures são explícitos; o filme não é uma sessão de jogo contínua. Fonte do filme SHA256 `b5bcc610949e9e2e8ffca1d248fc64c2b09efef6c5957bd2a1dab96cc424135d`.

As17fontes acompanhadas coincidem com seus snapshots e com os arquivos atuais no momento da revisão; não é auditoria de toda a árvore. Filmes/PNGs de pilot01/02 não aprovados e pilot03 com critérios de cadência inválidos permanecem históricos separados. O aceite desta guia se refere somente ao pilot04 e à aproximação LOS explícita≤0,25pixel já revisada em outro dossiê. BL-007.04 e a produção artística continuam sujeitos aos gates restantes.

## Auditoria auxiliar e sequência de parada

O mesmo script verifica as25fontes e emendas da sequência E/0, com parecer próprio em `assets/art/motion_v5/stop_east/pose0/sequence_01/independent_temporal_review.md`. A primeira auditoria auxiliar escolheu um recorte vazio da galeria de parada; seu script/JSON foram preservados como `*_attempt01_invalid_empty_crop.*` e **não provam as emendas**. A auditoria corrigida usa o ator realmente em(250,350), exige576/613pixels ocupados no recorte e só então mede os pares. `audit.json` é a versão corrigida.

Nenhuma arte, fonte normal, teste, runner, perfil ou modificação local de `project.godot` foi alterada por esta revisão. A prancha é apenas recorte/composição dos pixels capturados, sem escala ou retoque.
