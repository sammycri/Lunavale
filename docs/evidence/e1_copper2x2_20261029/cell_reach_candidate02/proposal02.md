# BL-007.08 — uma candidata de alcance por célula: R8

**Proposta para experimento isolado, sem aceite, motor ou alteração normal.** Preserva picaretada livre e hit na célula inteira. É revisão explícita do alcance anunciado no item3; não equivale a corrigir a arte.

## Regra única

Sejam P os pés, B o retângulo18×10 centrado emP e T o retângulo32×32 da célula escolhida. A célula é elegível quando continua dentro do domínio de seleção vizinho permitido e **distância(B,T) ≤8px**. Oito pixels são¼tile, uma folga corporal simples: não se calcula distância até minério, face, centro da pedra, ponta ou alpha. Para calcular, gx=max(T.esquerda−B.direita,B.esquerda−T.direita,0), gy analogamente; aceitar gx²+gy²≤64. A regra é idêntica nas oito direções e para vazio/pedra1×1/footprints grandes. Em2×2, qualquer célula elegível endereça o mesmoID/HP; não se exige alcançar as quatro de uma posição.

O gesto sempre começa. Preview e efeito usam a mesma decisão congelada; célula inelegível aparece contornada/apagada antes do golpe e não causaHP/custo/recompensa. Célula elegível vazia também permite gesto e continua vazia. Os testes normais de ferramenta/tipo/LOS/transação permanecem. **Apontamento fora de alcance conserva a indicação inelegível, sem trocar silenciosamente para um vizinho.** Todos os pixels de um clique na mesma célula dão a mesma elegibilidade. Não há nearestentity ou ajuste do corpo/bitmap.

## Resultado calculado nos seis registros reais

| Caso | Distância B→célula | R8 proposto |
|---|---:|---|
| south_right_center | 8.862px | Fora de alcance |
| south_right_first_collision | 1.396px | Elegível |
| southeast_corner_center | 9.949px | Fora de alcance |
| southeast_corner_first_collision | 0.224px | Elegível |
| east_bottom_center | 5.168px | Elegível |
| east_bottom_first_collision | 1.435px | Elegível |

Isso exclui S/SE nos centros distantes e mantém os quatro casos próximos/leste. As execuções históricas tinhamHP2→1 nos seis; **nenhuma execução nova ocorreu**. E permanece elegível porque a regra mede apoio→célula, não a faísca superior deslocada.

## Colisão, limite real e UX

World usa subpasso máximo4px. Antes de bloquear um movimento contra reserva retangular, existe uma célula do bloqueador a no máximo4√2≈5,657px do suporte; R8 deixa2,343px de margem. Assim, aproximar até a base torna ao menos uma célula minerável sem acertar quina/pixel. A faixa útil além do corpo é8px; no cardinal, os pés podem estar até13px da bordaN/S ou17pxE/W. A diagonal tem um arco contínuo de raio8 junto ao canto do suporte, sem ilha de um pixel. O preço é aproximar mais:8px equivalem a~0,071s andando, cerca de4ticks60Hz. A indicação antecipada é obrigatória, especialmente no toque. O valor8 ainda exige teste de conforto, não foi calibrado como ótimo.

**Não confundir alcance com seleção automática do bloqueador.** Contraexemplo atual: pedra1×1 em[32,32,32,32], pés[58,26], rumoSE. Corpo está1px da pedra, mas Grid.cell_at(P)+[1,1] aponta[2,1], vazio; a pedra está[1,1]. R8 permite apontar a célula inteira da pedra ou virar para ela. Não pode garantir que toda raspagem diagonal autoescolha o obstáculo sem uma decisão adicional de seleção. Ocultar isso ou procurar o recurso mais próximo seria incorreto. É limitação factual do Grid atual, anterior à candidata.

## Experimento e dependência

A coordenação pode ensaiar R8 em revisão isolada: os mesmos seis extremos, ambos os lados da fronteira e troca vazio/1×1/2×2 na mesma célula; registrar preview/efeito, corpo imóvel, hit inteiro e token único. Incluir o contraexemplo diagonal, sem alegar autoacerto. Recusar caso a faixa exija alinhamento desconfortável ou o indicador contradiga a ação. Não ampliar lote antes desses resultados.

As capturas próximas S/SE ainda têm vão visível: **R8 não conserta essa arte** e não pode ganhar aceite escondendo posições. O piloto corporal completo e as superfícies frontais continuam necessários. A referência local já documentada separa gesto de lookup por célula/footprint e não exige contato de ponta; ela não determina este8px nem prova nossa animação. Nenhuma DLL/arte foi relida ou copiada nesta proposta.

### Ensaio noMain sem falsificar ointent

Usar **subclasse de revisão**, sem copiarMain ou mudarWorkIntent/staticvalidate. Três overrides bastam para a picareta: (1) `begin_tool_action` calcula/fixa um sidecarR8 antes de chamar `super`, vinculado ao intent nativo exato/sequence/origin/region e ao ponteiro solicitado; (2) `mining_preview` devolve vazio se o sidecar nega alcance/ponteiro, caso contrário chama `super` intacto; esse mesmo método já atende preview e contato normal; (3) `mining_target_cell_snapshot` mostra a célula realmente solicitada, com contorno cinza/vermelho apagado fora do alcance e ouro quandoR8 permite, inclusive vazia. Um rótulo de revisão junto ao ator mostra “Fora do alcance — aproxime-se” se o ponteiro estiver fora da tela. O sidecar ativo permanece congelado; sem ação ativa, calcula-se preview novo. Cancelamento/novo sequence não reutilizam decisão antiga.

Nenhumoverride de `resolve_tool_contact`,revalidate, dano, relógio, custo ou recompensa. O super pode produzir seu intent canônico de gesto quando rejeita um ponteiro distante; esse fallback **não pode virar alvo anunciado ou efeito**: sidecar exige célula solicitada==intent.cell antes de permitir contato. Testar clique distante com pedra válida no vizinho de fallback: gesto toca o vazio, semHP/FX/custo/recompensa. Registrar o intent nativo e o sidecar distintos, sem trocarcell depois da captura nem declarar o fallback aceito. Isso é experimento de guarda/UI; publicar posteriormente exige integrar o contrato emWorkIntent com versão própria, não eternizar esta adaptação.
