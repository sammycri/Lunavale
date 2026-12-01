# ContactFXWitness — parecer independente em Main

**Favorável ao protótipo de ponto de efeito nestas quatro poses starter.** As capturas não mostram uma faísca deslocada para uma região separada da picareta/pedra. O caso `S_border` é um toque rasante de canto, visualmente mais fraco que os três casos de sobreposição; aceito essa apresentação local, sem promovê-la a contato de área ou a uma faixa contínua válida. Não há aprovação de publicação normal, R8 completo, ciclo S5 ou quatro tiers.

Abri os **12 PNGs originais** `gpu03/native/fx_00.png` a `fx_11.png`, em tamanho integral. Também abri os 12 recortes de contexto em nearest3× e os 12 detalhes de ponta em nearest8×, extraídos dos mesmos originais, sem retoque. `crop_recipes01.json` registra as caixas fixas e o cálculo usando a câmera declarada por cada captura. Os PNGs inteiros foram decodificados e conferidos por hash de bytes e RGBA. Não executei Godot nem alterei fontes, arte, catálogo ou backlog.

## Leitura visual

| Caso | Antes / no contato / um tick depois | Parecer local |
|---|---|---|
| `S_border` | Preparação alta; ponta termina no canto superior direito da silhueta rochosa; pequenas hastes claras do efeito ficam junto dessa junção. O quadro seguinte conserva o ponto, sem teleporte para o meio da face. | Toque rasante reconhecível. A ampliação revela uma junção diagonal estreita, não uma sobreposição profunda. Não vejo um vão amplo sendo encoberto pela faísca. |
| `S_near` | Ponta entra de modo mais claro no contorno superior direito; o efeito acompanha essa junção e permanece nela no quadro seguinte. | Sobreposição e origem visual coerentes; contato mais convincente que a tangência. |
| `E_center` | Preparação para leste; ponta desce à lateral esquerda/baixa da pedra; efeito discreto surge junto ao metal, em vez da face superior distante. | Ponto coerente na amostra, sem separação perceptível entre efeito, metal e host. |
| `E_near` | Mais próximo da pedra; cabeçote sobreposto ao host; efeito permanece próximo à extremidade de contato. | Coerente, sem alongar a ferramenta ou mover a pedra/personagem. |

O amarelo do efeito é pequeno e discreto; ele não constitui uma grande explosão que esconda a geometria. As hastes normais são desenhadas com deslocamentos de 2–4 px a partir da origem do mark, portanto não existe a promessa de um pixel luminoso exatamente no centro matemático. O retângulo fino é a mira normal e as barras rosadas pertencem a inimigos; não são testemunhos de contato. A legenda diagnóstica sobreposta à missão continua um problema de apresentação da revisão, fora da região de impacto, sem aceite dessa interface como produto.

Estes são três quadros vizinhos por caso, em passos de 1/60 s. `S_border` e `S_near` usam somente o K2 estático manual03; os quadros anteriores usam a preparação anterior. **Não são um filme do ciclo S5 nem uma validação de suas emendas.**

## Geometria e preservação das autoridades

Os pontos efetivamente registrados são `S_border (976,362)`, `S_near (977.5,366.5)`, `E_center (938.5,389.5)` e `E_near (942.5,389.5)`. No primeiro, os pixels metal `[976,361]` e pedra `[975,362]` têm somente o vértice fechado `[976,362]` em comum; contagens `overlap=0, edge=0, vertex=1`, `positive_area=false`. Os outros três selecionam o centro de um mesmo quadrado raster ocupado por metal e pedra. A prova anterior de zero área na borda permanece intacta; o novo protótipo aplica uma decisão explícita sobre pixels unitários **fechados**, sem alegar que o diagnóstico antigo já aprovava esse caso.

Li o helper, a subclasse e ambos os testes. As máscaras usam PNGs CPU, regiões/paleta de metal fixas por fonte/vista e as transformações dos comandos efetivos. Não há dilatação, tolerância de distância, extensão do cabo, retarget do ator ou busca de pixel próximo para preencher um vão. São verificadas as nove relações locais de quadrados: coincidência, quatro vizinhos de aresta e quatro de canto. A preferência é sobreposição, aresta, vértice; a proximidade ao landmark apenas desempata candidatos já existentes.

A autoridade de bytes é responsabilidade do chamador: a classe verifica hashes reais dos PNGs fixados antes da consulta, enquanto o helper valida identidade/metadados e recebe `Image` CPU. O helper não transforma um hash textual em prova criptográfica de conteúdo por si só. A pose S03 é preparada novamente no instante real do hit; E resolve a família oficial naquele instante. Não se usa a última imagem desenhada como autoridade.

`resolve_resource_hit` calcula apenas outro `impact_point`, chama `super` **uma vez**, com o mesmo recurso, força e custo, e retorna seu resultado. O Game continua resolvendo HP/custo; R8 continua resolvendo a célula inteira sem consultar ocupante/pixels. Se o witness recusa a apresentação, a subclasse envia `INF`, não cancela a ação. O método normal só cria o mark para ponto finito. Isso impede usar alpha como autorização de hit no código inspecionado.

Os quatro casos reais tiveram HP **2→1**, energia **100→96**, um mark por golpe, mesma posição/tier, sem recompensa ou depleção e retorno pelo relógio normal. Headless03 e GPU03 coincidem literalmente nos quatro contexts. Os oito teardowns liberaram seus recursos, e ambos restauraram o override de progresso temporário exclusivo. Não foi executado um caso Main forçando `PresentationRefused`: o ramo de recusa está coberto estruturalmente e pelo helper sintético, sem alegação de nova prova Main desse ramo.

## Auditoria e histórico preservado

Auditoria independente: **452 verificações, zero falhas, 150 arquivos fixados**. Headless03: 222/0; GPU03: 286/0, 12 capturas com foco válido; pure01: 38/0. As 114 fontes dos dois runs03 são iguais antes/depois e ao disco. Os registros e consoles03 passam a política estrita, sem warnings ou erros.

O teste puro realmente executado contém overlap/edge/vertex/gap de um pixel, translação/cache, fonte/hash/variante/rotação/escala/origem fracionária/destino/região/tipo/política de sombra inválidos, sombra explicitamente excluída, mão posterior opaca, cabeçote transparente e imutabilidade. É cobertura sintética desse helper, sem generalização para toda arte/oclusão do mundo.

As tentativas antigas continuam preservadas: headless01 falhou por seleção de ferramenta ausente; headless02 obteve 222 checks sem falhas internas, mas **permanece reprovado** pelo warning de `Image.load`. A única alteração class01→03 troca esse loader por bytes PNG CPU, sem filtrar logs ou ler textura GPU. O pure01 foi anterior a essa troca: seu pin histórico da classe é o antigo, e os demais pins continuam literais. Minha primeira comparação indevidamente exigiu que esse pin histórico já fosse igual ao sucessor; os arquivos `*_attempt01` preservam a falha, e o sucessor aceita somente essa diferença declarada e conferida. Não se afirma igualdade atual de todos os pins históricos do pure01.

## Limites e próximo uso

Este resolver lê arquivos PNG de origem no ambiente DEV. **Não foi validado em PCK, exportação, Web ou dispositivo móvel.** Cache evita repetir rasterizações locais, mas estes runs não são benchmark de desempenho. Sombras só seguem a definição do PNG autoral; a visibilidade cobre camadas posteriores do próprio ator, não NPCs, mundo ou oclusão arbitrária.

Pode seguir a integração experimental do **ciclo S starter completo**, mantendo a separação entre gesto livre, R8 e apresentação. Será necessário revisar novamente os impactos reais desse ciclo e as frações/negações pertinentes; os quatro pontos aqui não aprovam automaticamente uma faixa contínua, outras sete vistas, tiers ou publicação. E1 continua em execução.
