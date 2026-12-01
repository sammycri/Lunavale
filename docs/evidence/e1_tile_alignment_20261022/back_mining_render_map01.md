# Mineração de costas — mapa técnico N / NE / NW

22/10/2026. Leitura estática após o novo feedback do usuário. **A promoção NW está retida.** O plano anterior e a prévia multifonte permanecem históricos; não autorizam perfil aprovado, troca do pointer ou encerramento de BL-011.05. Nenhum runtime, perfil, PNG, ferramenta ou relógio foi alterado nesta leitura.

A descoberta concreta é que N não desenha ferramenta nas três últimas poses: `tool.visible=false` em K2/K3/K4, com motivo `authored_occluded`. O renderer suprime todos os comandos de equipamento nesse caso. Isso difere de uma ferramenta desenhada atrás do corpo e depois coberta por pixels opacos. NE e NW têm ferramenta ativa nas cinco poses, mas seus segmentos ficam integralmente atrás da camada principal do corpo. Essas são propriedades do código/dados; sem leitura visual do contexto do usuário não explicam, sozinhas, toda a aparência ruim ou um defeito de animação.

| Fonte / linha | Papel no caminho real |
| --- | --- |
| [Main:150](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/main.gd:150>) | Carrega a família normal indicada pelo pointer durante `_ready`. O pointer ainda usa ee1. |
| [Main:906](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/main.gd:906>) | Captura a intenção de trabalho a partir dos pés, direção e célula, antes da apresentação. |
| [Main:1163](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/main.gd:1163>) | Inicia a ação; revisão explícita tem prioridade sobre produção. A captura congela a família e o tier. |
| [Main:1230](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/main.gd:1230>) | Copia `intent.heading` para `tool_action_facing`. |
| [Main:315](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/main.gd:315>) | `motion_snapshot` usa essa direção comprometida e a fase bruta da família ativa. |
| [Main:2146](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/main.gd:2146>) | Quantiza o vetor para uma das oito direções. N=`up`, NE=`up_right`, NW=`up_left`. |
| [Main:2156](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/main.gd:2156>) | Resolve a pose na ordem família capturada → piloto leste → estudo visual → Semantic normal. |
| [MiningFamily:59](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/review/mining_family.gd:59>) | Copia clip, views e texturas da direção para a captura imutável. |
| [MiningFamily:109](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/review/mining_family.gd:109>) | Revalida pés/direção/tier/região, decodifica o quadro e prepara o rig. |
| [SemanticMotion:65](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/semantic_motion.gd:65>) | Lê o quadro literal, layers, sockets, `tool.visible`, giro e profundidade. Não decide uma nova oclusão pelo alvo. |
| [SemanticRenderer:11](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/semantic_renderer.gd:11>) | Usa o mesmo canvas, pivô e registro para corpo e ferramenta. Tamanho do corpo é arredondado uma vez; não há ajuste por alvo. |
| [SemanticRenderer:64](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/semantic_renderer.gd:64>) | A tolerância de pega de 2 px só é exigida quando a ferramenta está visível; secundária só quando ativa. Passar a validação não certifica mão ou lâmina oculta. |
| [SemanticRenderer:68](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/semantic_renderer.gd:68>) | Só emite comandos de ferramenta quando `tool.visible=true`. |
| [SemanticRenderer:80](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/semantic_renderer.gd:80>) | Segmenta a própria PNG, sem sobreposição ou perda de área, sob um único transform rígido. |
| [SemanticRenderer:74](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/semantic_renderer.gd:74>) | Ordena as camadas locais por profundidade crescente. |
| [Main:2176](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/main.gd:2176>) | Considera a partição do mundo somente para o alvo comprometido, ainda existente, com mesmo ID/posição e sort ao sul dos pés. |
| [SemanticRenderer:119](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/semantic_renderer.gd:119>) | A partição exige também equipamento de profundidade positiva e base do corpo. Não cria uma ferramenta frontal onde o rig não a declara. |
| [Main:2441](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/main.gd:2441>) | Constrói os passes do herói e eventual foreground; `sort_y`, `sort_phase` e índice estável determinam a ordem. |
| [Main:2486](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/main.gd:2486>) | Desenha os comandos behind quando há partição; caso contrário desenha a pose sem divisão. |
| [Main:2200](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/main.gd:2200>) | Falha de uma pose semântica selecionada gera diagnóstico/marcador; não recupera silenciosamente o rig antigo. |

## Dados que efetivamente controlam as costas

O normal usa [perfil ee1](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/assets/art/action_v6/mining_ew_contact01/integration01/profile_approved01.json>), SHA `ee1f568d33f54f604706c5166a4db2dd8d72247128293ba2239be197ef598867`. A revisão usa [pending 6f953](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/assets/art/action_v6/mining_nw_contact01/integration01/profile_pending01.json>), SHA `6f953cdabc391405d3570c3866f8e145038761a5b7bff860a54aadb6a2bb47a6`. N e NE são literais entre esses perfis; NW2/3 mudam somente no pending. Portanto o gesto observado no jogo normal não pode ser presumido igual ao NW da revisão.

| Direção | Camadas / equipamento | Visibilidade e pegas |
| --- | --- | --- |
| N (`up`) | Atlases `mining_family01/body/up/layers/{body_base,hands_front}.png`; views `up_north_long` em K0/1 e `up_north_short` em K2/3/4. | K0/1 visíveis. K2/3/4 desativam a ferramenta. Secundária inativa em todos os quadros. Os motivos estão no [ee1:7948](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/assets/art/action_v6/mining_ew_contact01/integration01/profile_approved01.json:7948>), 8014 e 8080; no pending, 7964/8030/8096. |
| NE (`up_right`) | Atlases próprios `body/up_right/layers/`; `canonical_east` em K0/1 e `north_short` em K2/3/4. | Ferramenta visível em todos; secundária ativa apenas em K0/1. Giro K2=35°, K3/4=40°. |
| NW (`up_left`) normal | Atlases próprios `body/up_left/layers/`; `canonical_east` em K0/1, `north_middle` em K2/3 e `north_short` em K4. | Ferramenta visível em todos; secundária ativa apenas em K1. Primária K2=(23,26), giro−45°; K3=(22,30), giro−50°. |
| NW pending | K2 usa o crop literal antigo K3; K3 usa as duas partições novas em `mining_nw_contact01/body/up_left/settle03/partitions01/`. | Primária K2=(22,30), K3=(22,32), giro−50°. A secundária continua inativa. Isso não corrige automaticamente N, NE ou a leitura geral da postura. |

Nos três rumos, `tool.depth=-10`. Cada view divide o equipamento em dois retângulos com offsets de profundidade 0 e −20: comandos efetivos −10/−30. A base corporal usa 0 e as mãos frontais 20. Logo toda ferramenta visível fica atrás da base corporal; nenhuma dessas views oferece o segmento positivo exigido por `world_partition`. Essa ordem é igual nos quatro tiers; os materiais têm PNGs próprios, mantendo a mesma geometria. As projeções fixas são declaradas em [MiningFamily:13](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/scripts/review/mining_family.gd:13>).

Há três mecanismos distintos: supressão por `visible=false`; cobertura local pelo corpo devido às camadas; ordem do mineral no mundo. O fade de casas/árvores em `Main.update_occlusion` é outro mecanismo e não explica a ausência de comandos de ferramenta em N2/3/4. O evento de mineração continua no relógio lógico de 475/140 ms, independentemente da supressão visual; nenhum desenho foi usado aqui como prova de contato.

## Próxima decisão, sem alteração nesta entrega

Root deve vincular o feedback ao perfil/launcher realmente usado. O [launcher de revisão:3](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/tools/review-mining-family.ps1:3>) exige `FamilyProfile` explícito; uma sessão normal carrega o pointer em `_ready`. Arte e QA devem confrontar os corpos completos N/NE/NW, percurso da cabeça da picareta, punhos, apoio e recuperação, incluindo as partes que os pareceres antigos declaravam invisíveis. O QA numérico atual registra flags em [family flow:368](<C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/tests/test_mining_family_flow.gd:368>), mas não transforma invisibilidade em aprovação artística.

Não ligar flags ou mudar profundidades como correção automática: isso pode expor uma projeção inadequada, atravessar o corpo ou soltar uma pega. Não mover ator/alvo, retimar contato ou redimensionar a arte para aparentar encontro. Os controles grandes recém-concluídos são baselines de 6f953, não uma resposta suficiente ao novo feedback. Nenhuma conclusão visual, correção ou aceite retroativo é emitido por este mapa.
