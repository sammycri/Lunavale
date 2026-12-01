# BL-011.05 · integração da família de mineração

O pedido expande o pilotoE aprovado para oito vistas próprias e quatro tiers, conservando corpo/ferramenta separados. Esta frente implementa runtime/schema/testes; coordenação monta equipamento/perfil e decide publicação, design assina corpos/palmas, QA verifica composição e provas reais. Nenhum Godot, geração de arte ou exportação foi executado por esta frente.

## Schema acordado

`profile.json` contém `schema_version:1`, `family_id`, `review_status:pending|approved`, `directions`, `equipment`, `source_hashes` e `source_pixel_hashes`. `directions` possui exatamente `right,down_right,down,down_left,left,up_left,up,up_right`; cada entrada contém `duration_seconds`, `contact_seconds` e `clip`. O clip usa o schema já comprovado no pilotoE: cinco frames, canvas64×64, pivô(32,60), registro(0,0), `scale_height=56`, camadas próprias/path+rect+depth, sockets, transformação rígida da ferramenta, contato canônico e `rigid_trajectory:""`.

`equipment` possui exatamente `starter,copper,iron,lunar`, que correspondem a `Game.equipment`0..3. Cada tier contém `view_id`→metadata Semantic. IDs são prefixados pela direção, por exemplo `right_canonical_east`/`up_north_long`, permitindo dataset próprio por clip e reuso literal das mesmas PNGs. As projeções permitidas são `canonical_east,north_long,north_middle,north_short`, com tamanhos e anchors das quatro fontes curtas já aprovadas. Cada view tem `review_status`, dataset igual ao clip de sua direção e geometria/partições iguais entre os quatro tiers. Todos os views/fontes, inclusive os não usados numa determinada pose, são validados; todas as referências de cada clip precisam existir nos quatro tiers.

Os arquivos das ferramentas podem ser compartilhados entre direções; seus metadados permanecem por clip. O E da família pode copiar os dados/fontes/starts do piloto e apenas renomear view_ids, sem alterar seu perfil original. O builder da coordenação lê `body/<direction>/clip.json`; esta frente não escreve esses dados autorais.

`tool.visible` é booleano fixo por pose. Se falso, `tool.visibility_reason:"authored_occluded"` é obrigatório. Fontes, anchors e partições continuam sendo validados/carregados. Erros numéricos de pegas invisíveis são diagnósticos, não uma restrição aplicada pelo compositor; oculsão autoral não pode servir como ajuste dinâmico por alvo/mundo. `secondary_active=false` também mantém o erro secundário bruto como diagnóstico, sem declarar pega quebrada.

## Relógio e referência

Todas as vistas duram475ms. E/N/O usam100/40/40/220/75ms e contato140ms; S usa150/40/40/170/75ms e contato190ms. A coordenação declarou **NE/NW seguindo a cadência lateral e SE/SW seguindo a sul**. Isso é uma adaptação de Lunavale: a leitura local de Stardew documenta quatro cardinais, não quatro diagonais.

O helper mantém a correção de fronteira≤1ns nos respectivos starts e475ms. A fase usa tempo bruto; não passa por `Actions.body_phase`. Evento continua único, consumido antes do callback, pela célula inteira congeladaAPI3; render/tool tip não autorizam dano. Amostras um microssegundo antes não são antecipadas, deltas grandes cruzam contato uma vez e endpoint preserva bloqueios de ataque maiores que o resíduo mínimo.

## Captura imutável e gates

`scripts/review/mining_family.gd` valida a família inteira8×4, índices/SHA de PNGs, bounds, metadata e cinco preparações do SemanticRenderer para cada direção/tier. `configure_family(raw,resolver,require_approved)` conserva uma cópia privada validada e referências de texturas uma vez; não rehasheia todas as imagens a cada golpe. `capture(intent)` extrai clip, views/tier, relógio e fontes próprios por ação. Valores retornados por snapshots são cópias profundas; reload, troca de slot/tier/perfil não alteram o gesto ativo. Contexto/origem/direção/tier/escala incompatíveis falham sem fallback visual.

`publication_gate`/`configure_family(...,true)` exigem aprovação declarada de família, oito clips e todos os views nos quatro tiers, além da completude. Isso é gate estrutural; não transforma um booleano em aceite artístico. A publicação real/atômica pertence à coordenação depois da QA independente.

O Main oferece `configure_mining_family_review`, `clear_mining_family_review`, `mining_family_review_snapshot`, `mining_family_production_snapshot` e captura ativa `active_mining_family`. O review explícito tem prioridade sobre produção. ReviewE/stroke explícito também sobrepõe produção sem apagá-la; o conflito entre múltiplos reviews explícitos é recusado. Limpar review deixa o gesto atual intacto e o próximo usa a família normal aprovada ou fallback conforme o catálogo real.

O loader de produção/pointer foi criado pela coordenação em `scripts/mining_family_catalog.gd` e `assets/art/action_v6/mining_publication.json`; o pointer permanece desabilitado. Main inicializa o loader de forma normal, conserva status/motivo e falha fechado ao iniciar mineração se uma publicação selecionada estiver corrompida. Nenhum enable foi realizado por esta frente. `ActionDefinitions`/fallback420/210 e o helper/perfilE congelados permanecem intactos.

## Provas e captura

`tests/test_mining_family.gd` usa fixture sintética explícita: idle repetido/ferramenta starter compartilhada nos tiers. Verifica estrutura8×4, fronteiras por timestamp literal/índice inteiro sobre taxa, janela1ns, snapshots, tier/contexto/escala, completude, declaração de publicação e21 perfis inválidos. A coordenação executou **PASS4607/0** em `run_logs/logic01.txt`. A cópia sintética local com declarações `approved` testa o gate estrutural e não aprova/publica arte. A regressãoE com hooks passou2839/0 pela coordenação; esse resultado precede o último init do catálogo normal e deve ser reconferido no freeze atual. A tentativa de `--check-only --script scripts/main.gd` falhou por autoloadGame ausente nesse método direto; o log foi preservado, e a coordenação usa a cena via SceneTree para verificar Main no contexto correto.

`tests/mining_family_review_source.gd` é higiene independente para captura artística: perfil real explícito, recusa synthetic/idle e exige cinco regiões nativas64×64 e cinco hashes dos bytesRGBA distintos por clip. Atlas são aceitos; tipos/bounds são conferidos antes do recorte. O Main continua conferindo todos os hashes globais. Isso não substitui julgamento de identidade/palmas/peso/fluidez.

`tests/render_mining_family_static.gd`/`mining_family_static_gallery.gd` geram uma folha por direção/tier: cinco poses em56px/referência sem redimensionar e47px/redução47/56. SemanticRenderer literal, ferramenta separada, pés de apresentação fixos e margem alta, sem fit de alvo. Reporta bounds, visibilidade/depth, pegas/inatividade e fontes. Há filtros `--directions`/`--tiers`; cada lote declara seu escopo e não equivale ao aceite dos ausentes.

`tests/test_mining_family_flow.gd` é o consumidor real do Main. Plano completo: **216 casos executáveis/72 planos contrafactuaisN/A**. São32 combinações×3 taxas×vazio/minério, mais24 casosE/O com offset inicial literal−4px para o outro lado da linha de profundidade. N/NE/NW e S/SE/SW têm relação de alvo imposta pela aproximação natural; não se move herói/alvo para inventar o outro plano. Cada caso usa dois gestos, HP20 declarado antes da aproximação e força capturada1+tier, evitando quebra nos tiers altos. Offsets.25/.47/.75 são componentes fracionárias de pixel adicionadas ao centro do spawn, não frações de tile32px.

Entradas são InputEvents normais. A caminhada para só quando o primeiro passo físico difere do deslocamento esperado; nunca consulta preview para escolher origem. Não escreve posição/facing depois do spawn declarado. Oráculo independente por índice/rate cobre as fronteiras; a execução lógica também testa checkpoints literais um microssegundo antes/exatos nas oito vistas. Guardas significativas cobrem pausa, cancelamento, troca de perfil/slot/tier, uso repetido, chunk500ms, ocupante atual da célula e célula desocupada sem autoaim. O clear-review consulta o estado real do catálogo para esperar família normal475 ou fallback420; não mascara publicação com flag de teste.

`--capture` recusa fixture e headless, conserva PNG original do viewport inteiro a cada quadro, timeline por quadro, callbacks/token versus hit, HP/custo, body destinations, pegas, visibilidade, câmera/canvas/screen_feet e `command_bounds_screen` projetados dos comandos reais. Não há tracking/crop dinâmico/recenter/retime/dedup no consumidor. A coordenação pode gerar pranchas a partir de crop fixo por caso, mantendo os originais e manifesto de todos os índices/tempos; bounds permitem provar que o crop fixo não cortou comandos. Walltime de escritaPNG não é taxa da simulação.

Filtros explícitos `--directions`, `--tiers`, `--rates`, `--conditions=empty,ore,ore_minus4` permitem execução em lotes. Cada report inclui os filtros, todos os casos/quadros/eventos/N_A, bodyRGBA, status do pointer e hashes antes/depois. Nenhum lote parcial habilita produção.

## Freeze atual para a coordenação

- Main `85fd5ae5e7494ec457c2f3ae213b0651317dbb3db3b25021f21b955775a75528`.
- Helper família `f3c5759b216057068771dec8725af4d6eae3508ec8a386a3fb9f324ee7df1f94`.
- Main harness `622abaa38a0dd72d9153c573fab2a21f6b218b2565481337c38c7b821bcab5fc`.
- Galeria `e839a17e48e7c6bce8e540bc0e3096d81011d049e692717e6a99ccce9d266e27`; driver `d4974f7096c1efd408bd8174d47d444e06b86530d9c6e625b0651add8bb051a2`.
- Higiene real atual `26b56ba250f3637cc1f9ba766909ec66d250c0472eac1dc9b45f99baa95fcc0c` (freeze inicial anterior `e30b364552ec99a43724d76fca89ae00b9dd45eb74f35ddd738dc577aca964df`).
- E helper `796a7b67cb63835ae1be19b205e7230068416814452e9fd1778cc836aaa04ea9`; E perfil `038a9b77fafbef092a4f8e62c73a0ca4d97efdf2f26141ff12ada9de4f075f96`.
- Configuração do usuário preservada `5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06`.

A coordenação executou o smoke com o Main/harness atuais: **PASS2835 verificações,8 casos,784 registros de quadros,0 falhas**, sem issues, em `run_logs/flow_smoke01.txt`. Filtro: direita/sul, starter/lunar,60Hz, vazio/minério; o modo lógico também executa as guardas/contextos e os limites literais das oito vistas. Isso é prova sintética de runtime, não execução/aprovação de fontes novas ou da matriz completa216. As galerias receberam check-only pela coordenação.

Depois desse smoke, QA apontou que `Image.load` no loader real poderia repetir o warning já corrigido no pilotoE para PNGs recém chegadas. Após confirmar motor livre com a coordenação, somente o loader foi ajustado para `FileAccess.file_exists`, `FileAccess.get_file_as_bytes` e `Image.load_png_from_buffer`; hashRGBA, retângulos e guardas permanecem iguais. Main/harness não foram alterados. O novo freeze do loader está listado acima e ainda deve acompanhar as provas com fontes reais.

Esta documentação não declara aceites de fontes/ciclos, ativação ou conclusão deBL-011.05/E1.

## Correção posterior: integridade de texturas importadas

QA identificou a dependência de PNG bruto no helper anterior em `qa_imported_reader_risk01.md`. O contrato agora exige dois índices com **exatamente os mesmos caminhos efetivamente referenciados**: `source_hashes` guarda SHA256 dos bytes PNG; `source_pixel_hashes` guarda SHA256 do buffer RGBA8 canônico da textura nativa. A montagem real tem32 fontes; o fixture lógico tem9 fontes compartilhadas. Entradas ausentes, extras, trocadas ou malformadas em qualquer índice recusam a família completa.

A canonicalização duplica `Texture2D.get_image()`, descomprime se necessário, converte paraRGBA8 e zera somenteR/G/B dos pixels cujo alpha é exatamente zero antes de hashear `get_data()`. Alpha, cores opacas e cores com alpha parcial permanecem exatos. A regra acomoda RGB invisível alterado por `fix_alpha_border`, sem editar PNG, imagem importada ou paleta visível. A coordenação gera o índice pelo mesmo contrato sobre os pixels das fontes; o helper confere o resultado contra as texturas efetivamente carregadas.

PNG disponível continua exigindo seu SHA bruto em ambos os modos. Se estiver ausente, desenvolvimento recusa antes de consultar o resolver; somente a feature real `OS.has_feature("template")` permite validar o recurso importado sem bytes PNG. Esse ramo exige referência segura, SHA de proveniência bem formado, Texture2D válida e correspondência canônica dos pixels. Bounds de todas as regiões, metadata e todas as preparações8×4 continuam obrigatórios antes de instalar o token. Cada fonte distinta é resolvida/hasheada uma vez na configuração; capturas preservam os dois índices sem ler/rehashear imagens a cada golpe. Nenhum perfil ou argumento de linha de comando sobrepõe a feature em produção.

`tests/test_mining_family_source_integrity.gd` verifica imports nativos, textura nativa mantida no cache de ResourceLoader sob caminho sem PNG, recusa de desenvolvimento, comparação RGBA8 literal independente com alpha0/parcial/opaco, ausência de mutação, resolução única por fonte e recusa atômica por índice incompleto/corrompido. O parâmetro `template_mode=true` é fornecido somente à função isolada `source_check` para testar o ramo; o relatório conserva a feature real e identifica isso como **simulação no editor, sem PCK/remapeamento, executável template, exportação ou certificação de plataforma**. O fixture geral agora preenche os dois índices e mantém todas as provas anteriores de relógio/captura; cópias locais com status aprovado continuam sendo provas estruturais sintéticas, não aceites artísticos.

Freeze dessa correção:

- Helper `3f4135d5468b29dc4bd977f80ffe91afb715e8ab91a83f60e2e17549ee60997a`.
- Fixture `5e4da1a2707dad801c72db8af04261ee27db784b408c43edfc366d03ffe788ce`.
- Teste lógico `171a1005327a5ef60b8555697cfca33b7903dd345abfb611c68ce2da087801b0`.
- Integridade nativa/simulação `0640447800b77ad71accd8ee174930be730fbf7b1209a42b6a65bd3d6ad13b92`.

Main, projeto do usuário, fontes, helperE, relógio, tolerância, Renderer e geometria não foram alterados nessa correção. O PASS4607 anterior permanece histórico; não é apresentado como execução deste novo freeze.

A coordenação executou o freeze corrigido no motor nativo: **PASS4646/0** em `run_logs/test_mining_family_02.txt` e **PASS50/0** em `run_logs/test_mining_family_source_integrity_02.txt`. A primeira suíte conserva as4607 verificações anteriores e acrescenta39 verificações dos índices/snapshots; a segunda cobre o ramo importado simulado e buffers literais. Esses resultados não afirmam execução de PCK/template/exportação, nem aprovam arte ou publicação.

## Arena neutra e assentamento de câmera

QA identificou que a região `stone` desenha uma placa fixa em(846,640), independente das listas da arena, podendo atravessar corpo/ferramenta no piloto de captura anterior. A evidência antiga foi preservada e não deve provar pegas/contato quando contaminada pela placa. O harness agora declara `arena_region:"forest"`, limpa os mesmos objetos e mantém exatamente a célula, spawn, offsets e aproximação reais anteriores. Não há alteração de Main, assets, raster ou geometria.

Após terminar a caminhada e soltar as teclas, o driver avança0,6s com os ticks normais da taxa do caso para assentar a câmera; confirma que pés e facing não mudaram. Não escreve posição do herói ou câmera. `arena_region` e `camera_settle_seconds` ficam no report/casos antes de `idle_before`. Freeze do harness neutro: `8a29deed0afcbd9e5855f14623252092f53ae0bd8d5dbf90a4ccfaa1d2b3c22b`, aguardando a coordenação executar a nova matriz. As timelines anteriores não foram substituídas.

## Consumidores de revisão da família

`tools/review-mining-family.ps1` exige `-FamilyProfile res://...` real explícito e oferece três consumidores: sessão interativa padrão, `-StaticGallery` e `-Capture`. Os filtros `-Directions`, `-Tiers`, `-Rates` e `-Conditions` passam para o harness; cada execução continua validando a família completa. O launcher gera uma pasta de evidência nova por padrão e recusa pasta não vazia para captura/galeria, preservando originais anteriores. Não modifica o pointer normal e não executa exportação.

`tests/playtest_mining_family.gd` reutiliza a arena e aproximação do flow, incluindo a região neutra e o assentamento de câmera. A partir daí o loop normal e as entradas humanas controlam a exploração, sem reposicionar herói, alvo ou câmera. Faixa persistente informa oito direções/progresso separado e controles: WASD/Shift,4/Espaço, Esc,F1–F4 para material do próximo gesto eF5 para repor pedraHP20/energia quando o ator está afastado da célula. Fonte/perfil sintéticos são recusados. A sessão grava hashes, contexto, trocas de material e gestos iniciados num slot separado; não certifica ciclos terminados ou aceite artístico. O console/relatório conserva identificadores técnicos, sem exibi-los na faixa ao jogador.

O assembler `assemble_capture.py` lê somente timeline com `capture:true`, conserva todos os índices/tempos/caminhos/SHA256 dos PNGs originais e cria um crop fixo por caso. Começa em `floor(first_screen_feet)-[56,88]` com112×112 e, se necessário, amplia **uma única caixa para o caso inteiro**, pela união dos bounds reais de todos os comandos com margem de1px. Não acompanha ator, recentra, redimensiona ou retima. Deduplica crops somente depois de comparar SHA256RGBA e bytes completos; pranchas1× têm8 colunas e até8 linhas, com legendas fora dos pixels. O manifesto mantém todos os originais/repetições e pares adjacentes explícitos das fronteiras nominais e transições reais, mesmo quando os crops são iguais. Perfil sintético, sequência faltante, amostragem não uniforme, bounds de ação ausentes e caminhos fora do projeto são recusados. MP4 opcional usa sequência original/taxa original e é apenas conveniência com perdas; PNGs/RGBA continuam autoridade.

Exemplo, após a coordenação liberar captura real e escolher pasta nova:

```powershell
./tools/review-mining-family.ps1 -FamilyProfile res://assets/art/action_v6/mining_family01/PROFILE_ESCOLHIDO.json -Capture -EvidenceRoot res://test-results/FAMILY_CAPTURE_NOVO
python docs/evidence/e1_mining_family_20261021/assemble_capture.py --report res://test-results/FAMILY_CAPTURE_NOVO/timeline.json --output docs/evidence/e1_mining_family_20261021/FAMILY_BOARDS_NOVO
```

Freeze dos consumidores: playtest `cc324c177b7eac7a93d82904df11c5a4b6cc912d0d780103b786526be1879bb5`; launcher `749e0b60f6fddd75bb5fdd9dac69e7093eb10516afc6053e644f6fb2f0622379`; assembler `1a97e38e5062c6b66cca1b787aaef855572b2563c1b4492e37b48c5b9281ab44`. Parser PowerShell, ajudaCLI Python e `git diff --check` passaram. Um fixture Python separado, com retângulos coloridos, verificou88 quadros/6crops únicos, expansão fixa da caixa,10 fronteiras nominais adjacentes e três recusas (escape de caminho, amostragem irregular e bounds ausentes). Isso é teste do assembler, não captura de jogo, execução de motor ou evidência artística. O playtest ainda aguarda check-only/execução da coordenação.
