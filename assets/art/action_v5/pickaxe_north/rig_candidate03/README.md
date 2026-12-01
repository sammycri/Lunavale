# Picareta norte03 — giro curto e uma pose0,45

Entregue como **proposta de trajetória e pose estática restrita**, aguardando revisão independente. O cabeçote emerge à direita do ombro no Main1× e ficou distinguível em comparação com a N0,45 anterior. A projeção continua estreita; isso não aprova gesto, ciclo ou anatomia. Nenhum catálogo normal foi publicado.

![Campo real capturado, sem guias](../evidence/rig_candidate03/contact_clean_1x.png)

## Contrato preservado

O estudo usa a ferramenta N original, sem pintar, alongar, girar o bitmap E ou mover os pés. Densidade47/56, corpo64×64, pivô(32,60), registro nativo explícito(0,2), inclinação de tronco já desenhada de5px lógicos para a direita. A nova fonte copia o core anterior literalmente. Só as duas mangas, punhos e palmas traseiras foram redesenhados para os novos grips.

A trajetória proposta tem0,42s, janela ativa0,20..0,50 e as **mesmas pontas N02**. Apenas os ângulos mudaram por decisão autoral comum a todos os alvos:

| Fase | Ponta relativa aos pés | Giro |
| --- | --- | --- |
| 0 | (2,−26) | −15° |
| 0,08 | (10,−35) | 20° |
| 0,16 | (9,−40,5) | 20° |
| 0,20 | (0,−37) | 5° |
| 0,35 | (0,−28,5) | 5° |
| 0,50 | (0,−20) | −5° |

Preparação e retirada são inertes. A retirada usa `MiningStroke.visual_time` para reverter o prefixo realmente atingido até a chave0, inclusive preparação; nenhum waypoint alternativo foi introduzido. Raios4/5, mais inclinação, autoaim e escolha de ângulo pelo alvo não foram usados.

## Viabilidade numérica do prefixo e retorno

`trajectory_audit.json` contém10.001 amostras com ramos fixos de cotovelo esquerdo+/direito− e as cadeias de comprimento originais. Nenhuma amostra excede os comprimentos nominais. As menores margens até extensão total são **1,2683px nativos à esquerda** e **0,9543px à direita**. São folgas restritas, e os ombros ainda são uma hipótese de rig: não certificam a anatomia desenhada nem a suavidade de um ciclo.

`preflight_result.json` registra7.377 verificações do `MiningStroke` compartilhado: captura, fases, ponta rígida, extração, intervalos ativos e retorno em421 instantes para sete presets de interrupção. Esses presets são relógios de estudo, não impactos reais. A primeira tentativa preservada em `preflight_attempt01_boundary_guard.json` marcou duas falsas regressões na passagem binária de0,209→0,210s; somente a guarda do teste foi corrigida para comparar retirada quando **ambos** os instantes pertencem à retirada. Não houve mudança de runtime, timing, tolerância física ou pixels para passar o teste.

`shaft_audit.json` transforma os quatro cantos dos56pixels reais de madeira em5.001 amostras do prefixo. O ponto mais baixo chega a **0,331px lógicos acima dos pés**, fase0,50. Isso pode tocar o piso visualmente com arredondamento e posições fracionárias. A limitação fica aberta; não se encurtou a ferramenta nem se afastou o personagem para escondê-la.

## A única pose autorada

A fase0,45 é representativa próxima, não uma semente de primeiro impacto exato. O `MiningStroke.sample` real dá ponta(0,−22,833332), giro−1,666667° e grips nativos:

| Empunhadura | Coordenadas nativas |
| --- | --- |
| Primária | (33,319508;41,760590) |
| Secundária | (36,201900;37,675026) |

Drawing ID **`6c67046e-d4e1-4b02-afdf-9a893b47b629`**. Pedido, receita, fontes, recibo e exports originais estão preservados. As cinco vistas do serviço são cinco **exports da mesma pose**, não cinco quadros de animação. O job foi recuperado pelo mesmo ID, sem reenvio. Workbench gratuito: **0 gerações incluídas / US$0**. Saldo compartilhado antes/depois847→847. A diferença anterior de848 para847 ocorreu antes desta solicitação e não foi atribuída a este trabalho.

`body_audit.json`:18 verificações passam. O core exportado tem RGBA idêntico ao core antigo (inclusive alpha); o original local preserva SHA256 `3b5f0aa2bd849e99a911cd8ebe1630b25528b02f9c335e95475253a3c5a93428`. A parte inferior44..63, cabelo e torso não mudam. As duas palmas contêm volumes de pele reais, com pele nos pontos floor/round de cada grip. Ambas ficam atrás de pixels opacos do core; nenhuma pele foi colocada sobre costas/cabelo e nenhuma transparência foi aberta no corpo. Partes e camadasNPZ coincidem com os exports. Todos os tons visíveis pertencem à referência N original; essa condição não substitui avaliação artística.

## Captura real e parecer

O fixture existe apenas no processo de bancada e usa `Main.draw_semantic_action`/`SemanticRenderer` compartilhados com registro(0,2) aplicado uma vez. Ferramenta inteira−30 → braços/palmas−20 → core0. No exemplo com cobre ao norte, o recurso é desenhado antes do ator inteiro, conforme sua fila; a posição é um preset estático, sem resolver contato ou alegar acerto. Nenhum input pessoal/save foi acessado.

`evidence/rig_candidate03/result.json` guarda31 hashes antes/depois idênticos e snapshots dos mesmos bytes. A fonte do usuário `project.godot` permanece `5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06`. Erros de raster observados: primária0,2614px, secundária0,2512px, ponta dinâmica0,5213px. A diferença14,5506px para o M25 canônico é intencional: a pose0,45 está mais perto que o máximo. O erro dinâmico é medido separadamente, sem reposicionar o contato.

`evidence/rig_candidate03/audit.json`:35 verificações de captura/snapshots passam. No recorte limpo real aparecem14pixels metálicos no Main e14 no contexto; a pose sem ferramenta tem0. O corte anterior contém5. O cabeçote desta pose lê como uma lâmina prateada lateral, melhor separada do ombro, com uma ponta descendente. Ainda não se vê o cabo inteiro ou as palmas, corretamente ocultos pela profundidade. **O contador não aprova reconhecimento nem gesto**; o parecer favorável é limitado a insumo estático para revisão independente. Não há filme novo nem promessa de leitura temporal.

![Recorte exato ampliado4×](../evidence/rig_candidate03/new_main_4x.png)

## Gate pendente e limites

- A matriz N02 de caminhada natural não certifica este giro: trocar o ângulo modifica a geometria rígida de contato. A coordenação pediu uma nova matriz independente nos quatro perfis, em nova saída; esta entrega não a executou nem a presume aprovada.
- Falta revisão independente desta pose, do cabo perto do piso e da leitura temporal. As margens de braço são pequenas, e a cadeia nominal não valida ombros/anatomia por si só.
- Não há corpo/ciclo novo além da única revisão autorizada de braços0,45. Não há início/fim, marcha, integração normal, exportação, nova geração incluída/paga ou validação de outras direções.
- N02, N0,45 bloqueada, estudos03/04, ferramenta e runtime originais ficam preservados. A nova proposta não revoga as falhas anteriores.

Próxima ação pertence à coordenação após os pareceres; nenhuma revisão de arte/ciclo está implicitamente autorizada por estes checks.
