# QA independente — família de mineração8×4

21/10/2026. Plano de revisão de BL-011.05, subordinado ao [backlog único](../../21_backlog_producao.md). **Não é aceite, staging ou publicação.** O pilotoE é a base congelada; sete vistas novas e quatro tiers precisam completar a família antes da publicação atômica. Este QA só lê código/arte/evidência e escreve pareceres/utilitários analíticos nesta pasta; somente a coordenação executaGodot. Números não automatizam aprovação artística.

## Matriz e política de tempo

| Vista / stringruntime | Cinco durações,ms | Inícios,ms | Efeito único | Origem da decisão |
| --- | --- | --- | --- | --- |
|E / `right`|100/40/40/220/75|0/100/140/180/400|140ms|Referência cardinal+piloto próprio|
|NE / `up_right`|100/40/40/220/75|0/100/140/180/400|140ms|Adaptação deLunavale declarada pela coordenação|
|N / `up`|100/40/40/220/75|0/100/140/180/400|140ms|Referência cardinal|
|NO / `up_left`|100/40/40/220/75|0/100/140/180/400|140ms|Adaptação deLunavale declarada pela coordenação|
|O / `left`|100/40/40/220/75|0/100/140/180/400|140ms|Referência cardinal; corpo próprio, sem espelharE|
|SO / `down_left`|150/40/40/170/75|0/150/190/230/400|190ms|Adaptação deLunavale declarada pela coordenação|
|S / `down`|150/40/40/170/75|0/150/190/230/400|190ms|Referência cardinal|
|SE / `down_right`|150/40/40/170/75|0/150/190/230/400|190ms|Adaptação deLunavale declarada pela coordenação|

Todas somam475ms. A [pesquisa primária](../e1_stardew_mining_motion_20261021/reference_motion.md) mede quatro cardeais; não atribuir as quatro diagonais a observação extraída. Preservar1ns como limite de limpeza de ruído, sem antecipar amostras1µs antes das fronteiras. Oráculos usam índice inteiro/taxa ou tempos literais, nunca o próprio seletor/fase de produção. Conferir todas as fronteiras por direção, inclusive150/190/230 deS/SE/SO e100/140/180 das demais,400 e475 para todas. Pausa congela; cancelamento/mapa/título/morte encerram sem evento atrasado.

`qa_matrix.json`, gerado por `qa_build_matrix.ps1`, expõe8vistas×4tiers×3taxas×3contextos (vazio; minério/plano anterior-ou-igual; minério/plano posterior),288 células de planejamento. Na hipótese explícita de pedra1×1 no centro da célula vizinha,216 são executáveis e72 têm N/A geométrico previsto. Todos os estados começam planejados/N/A proposto, **nunca aprovados pelo gerador**. Os consumidores finais devem registrar a geometria/ramo observado e justificar qualquer N/A; coordenadas iniciais são fixtures declaradas, não calculadas pela ponta.

N/NE/NO alcançam naturalmente alvo de plano anterior ao herói;S/SE/SO, posterior;E/O permitem ambos com offsets iniciais declarados. Não mover herói/alvo depois da aproximação para fabricar a outra relação. **Plano e branch são diferentes:** `split` também exige base corporal e equipamento frontal; uma pose com ferramenta inteiramente atrás pode ser `nosplit` mesmo com alvo posterior. Registrar `target_sort_y`, posição real, comandos atrás/frente e o resultado deMain; não aprovar cobertura pelo nome da arena. Buscar ambos os ramos onde forem reais, comE/O como testemunhas adequadas, sem imporNsplit impossível.

## Quatro tiers reais confirmados

| Índice / idtécnico | Progressão atual em `Game.upgrade` |
| --- | --- |
|0 / `starter`|Estado inicial|
|1 / `copper`|5cobres+4madeiras+100ouros|
|2 / `iron`|6ferros+6madeiras+200ouros|
|3 / `lunar`|8cristais+2engrenagens+300ouros|

`SemanticMotion.TIERS` e `EquipmentVisuals.TIERS` coincidem; save valida0…3 e a lojaBento usa esses custos. Não existe tier`steel`. O upgrade atual é conjunto de espada/picareta/proteção. Para mineração, força é capturada com equipamento/habilidade; trocar tier/slot no preparo não muda a ação ativa. Mesmos corpos e tempos entre materiais; só a arte/metadados do equipamento variam. Escolher HP de arena alto e declarado exante (por exemplo20) para dois gestos de tieralto sem apagar o minério antes da revisão de oclusão. Não reduzir força para preservar a testemunha; dano/custo precisam corresponder à captura real. Teste de quebra/recompensa é separado, sem alegar futuros drops no chão.

## Gates artísticos em ordem

1. **Fonte e skeleton antes do gasto:** inspecionar o idle próprio daquela orientação em1× e ampliado isoladamente;18labels/first-frame coerentes; hash congelado; cinco poses com atuação de cabeça/ombros/quadril/joelhos e apoio. Juntas escondidas são estimadas, não certificadas pelo alpha. Não espelharE para simular corpo novo. Ledger corporal novo≤42incluídas/US$0, sem fallback; QA não reserva/consome saldo e não autoriza retry automático.
2. **Raw antes de máscara:** cinco originais limpos, sem ferramenta/efeito/texto embutidos, identidade/câmera/densidade64×64/pivô32,60/registro0,0 preservadas. Carga alta, avanço, contato, assentamento e recuperação legíveis. Palmas reais e mangas conectadas; oclusão anatômica pode ser válida, sem exigir duas palmas pintadas em todas as poses. Reprovar membro nascendo da mão oposta, terceiro punho, escala por chave ou silhueta de pernas congelada com só ferramenta girando.
3. **Palmas/partição:** medir nos pixels reais, sem copiar sockets do guia. Cada opaco original aparece em uma só camada; zero perda/overlap/pixelnovo/recolor. Máscaras não inventam palmas ocultas nem recortam braços inteiros só para passar a ferramenta por cima. Registro/escala/corpo não se ajustam ao minério.
4. **Equipamento/composição8×4 em56e47px:** ferramenta curta rígida, shaft acaba perto da mão, materiais legíveis sem mudar madeira/contorno/alfa/anchors. A distância entre pegas é própria de cada projeção, **não8px universal**:E8;Nlong√53≈7,280;Nmiddle√45≈6,708;Nshort5. Confirmar anchors/metadados literais da fonte escolhida por pose, sem esticar cabo ou relaxar tolerância2px. Identidade de frente/costas e assimetria da bolsa continuam coerentes. Cabeçote não desaparece por corte de canvas; oclusão prevista atrás do corpo é permitida, sem prometer que toda ferramenta fique visível emN.
5. **Main/input/tempo e sequência:** pelo menos dois ciclos completos com idle antes/entre/depois, vazio e aproximação natural ao minério,30/60/144 atualizações e tiers0…3. Efeito pela célula inteira capturada, LOS/revalidação/token único, energia só em contato elegível; vazio faz gesto completo sem custo/recompensa. Conferir pegas/face/cabeçote/apoio/retorno e quadro curto de impacto em1×, com todas as poses e timestamps, sem retime/tracking para ocultar defeitos. Pranchas completas não equivalem a afirmarMP4 assistido; sensação humana em tempo real é evidência separada.
6. **Regressão/publicação:** captura imutável por ação, fonte inválida recusada com motivo, sem fallback silencioso para um rig diferente selecionado. Preservar oE aceito e o jogo normal enquanto a família está pendente. Validar completude das8direções×4tiers e mudança atômica; nenhuma publicação parcial porque uma direção passou. A configuração pessoal e fontes before/after são protegidas. Backlog e outros cartões só mudam pela coordenação.

## Saídas e limites do QA

Cada parecer identifica fontes/hashes, inspeção visual efetiva, defeitos concretos, decisão e limites. Aceite de raw não herda o da montagem; montagem estática não aceita ciclo; contagem/tolerância numérica não aceita anatomia. Condição retida pode pedir correção específica ou novo gate, sem gastar geração por iniciativa do QA. O corpoE não é reaberto sem defeito concreto. Vistas novas, tiers, ambiente global, combate, drops/E2 e plataformas físicas não herdam aceites uns dos outros.

Para a matriz extensa, a coordenação pode deduplicar crops **byteexatos** com SHA e manifest que liguem todos os índices/tempos/casos originais, preservando PNGs de viewport completos e pares adjacentes/transições. Uma leitura visual do crop único pode ser reaproveitada nos frames idênticos, mas não equivale a dizer que milhares de quadros foram vistos individualmente ou um vídeo reproduzido. Registrar todos os únicos efetivamente inspecionados; partículas/textos podem gerar variantes extras que precisam ser incluídas ou claramente fora do recorte de aceite. Crop deve ser fixo por caso, sem tracking/resize/retime ou seleção só das poses convenientes. Holds repetidos são esperados em cinco chaves; a sequência e a duração devem continuar demonstráveis independentemente da deduplicação.
