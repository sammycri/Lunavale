# Família de mineração — BL-011.05

**Estado corrente,22/10/2026:** BL-011.05 foi reaberto focalmente pelo contatoK2 lateral nas novas fontes centradas. A publicação04 abaixo continua sendo o ponteiro normal histórico; os novos minerais/corpos permanecem opt-in e sua expansão/publicação foi suspensa. A revisão ampliada distingue pedra1×1E adjacente de Wcomgap e inclui lacunasE/W nos três materiais novos. [Backlog atual](../../21_backlog_producao.md) e [evidências posteriores](../e1_tile_alignment_20261022/README.md) prevalecem para os próximos gates. Os aceites e arquivos desta página permanecem preservados com o escopo original.

**BL-011.05 concluído: família completa aprovada e ativa no jogo normal, com regressão final aceita.** A decisão independente cobre oito vistas e quatro tiers. E1 continua aberta; esta entrega não conclui as outras ferramentas, as paradas, o cenário ou a revisão mineral. O [backlog único](../../21_backlog_producao.md) contém as prioridades e dependências do trabalho futuro.

## Resultado e fontes próprias

São oito corpos direcionais próprios, cinco poses por vista, compartilhados entre equipamentos inicial/cobre/ferro/lunar. Corpo, mãos e picareta curta são camadas separadas; nenhuma arma foi pintada no corpo. As sete vistas novas não são espelhamentos do leste. A [base leste aprovada](../e1_mining_east_pilot_20261021/README.md) permanece literal. As quatro projeções curtas somam 16 fontes nos quatro materiais; só 960 pixels de metal foram recoloridos nas 12 variantes, preservando alfa, madeira, contorno e pegas.

A [referência medida na instalação autorizada 1.6.15](../e1_stardew_mining_motion_20261021/reference_motion.md) fornece cinco poses/475 ms: 100/40/40/220/75 ms em E/N/O, efeito 140 ms; 150/40/40/170/75 ms em S, efeito 190 ms. NE/NO usam 140 ms e SE/SO 190 ms por adaptação própria; a referência tem quatro cardeais. Sprites e código de Stardew não foram incorporados. A ferramenta resolve a célula inteira congelada, com um evento, e pode ser usada no vazio. Bitmap/ator/alvo não são esticados ou reposicionados para conseguir um acerto.

## Aceite e matriz completa

- [QA final independente](qa_family_final04.md) e [decisão JSON congelada](qa_family_final04.json): aprovação visual da família após leitura das sequências e fronteiras.
- [Parecer artístico das diagonais corrigidas](design_capture04_final_review.md): 56 pranchas/1.456 estados RGBA únicos lidos, representando 48 casos/5.504 quadros/576 pares adjacentes.
- [Matriz executada](qa_matrix_execution04.json) e [agregação verificada](complete_family04_verified.json): 288 células planejadas, 216 casos reais e 72 combinações de plano não alcançáveis naturalmente nas arenas testadas, registradas como N/A; 24.768 PNG originais selecionados, 432 ciclos/tokens, 240 hits de minério e 192 ciclos no vazio sem hit.
- [Gates04](gates04_pre_capture.json): 256.634 checks de precisão/256.632 preparações em 47/56 px e origens fracionárias; 86.629 checks no Main/216 casos/24.848 registros de estado e fronteira, sem falhas. Inclui pausa, cancelamento, troca de slot/tier/perfil, célula desocupada/substituída e um update de 500 ms.
- [Composição04](qa_static04.md): 32 combinações/320 amostras no renderer real, mãos/corpo/rosto/apoio conferidos. Partições novas: 9.941 pixels opacos, 0 perda/overlap/acréscimo/recolor. Os 32 índices RGBA foram decodificados independentemente.

A matriz seleciona **168 casos/19.264 PNG capturados03 e reaproveitados por dependências idênticas**, mais **48 casos/5.504 PNG recapturados04**. As seis vistas anteriores têm clips/equipamentos/fontes/caminho de renderização exatos; não são chamadas de recapturas04. A [prova independente](qa_carry_forward04_dependencies.json), o [basis de 67 arquivos](carry_forward03_basis.json), os 24 PNGs estáticos idênticos e o [plano de agregação](complete_family04_plan.json) tornam o reuso explícito.

As auditorias leem cada PNG contra o hash da Image anterior ao encoder, ligam cada row à timeline do Main, recalculam cada crop do original e conferem pranchas/índices/ocorrências/fronteiras. Pranchas usam um recorte fixo por caso e deduplicação só de RGBA exatamente iguais; todos os quadros/tempos permanecem no manifesto. Somente gravação PNG é paralela, limitada a oito imagens e aguardada antes do relatório. Não houve interpolação ou ajuste do relógio para acelerar captura.

## Correções e tentativas preservadas

As primeiras composições retiveram metal sobre rosto/cabelo e pegas fracionárias acima de 2 px. Correções de projeção e palmas reais resolveram isso sem ampliar tolerância ou alterar corpo. A [leitura03](qa_capture03_30_60.md) encontrou ainda SE/SW: K2 ficava no ar e K3 tocava depois do efeito. Esse lote não foi publicado.

Os dois retornos Pixen para novo seguimento abriram os braços e foram rejeitados antes da montagem. A solução aceita usa a antiga K3 literal como impacto K2 e um [assentamento próprio determinístico](qa_exact_settle01_body.md) para K3: cabeça/tronco/braços cedem 1–2 px, com junções anatômicas autoradas e botas literais. 0/1/4 foram preservadas. Patches/receitas/originais permitem conferir cada mudança. K2 agora alcança a pedra junto do efeito e K3 assenta o golpe, sem retimar 190 ms.

A primeira recaptura04 perdeu foco e foi rejeitada por 1.992 falhas, sem ser aproveitada na matriz. O retry válido usa a flag oficial `--always-on-top`, preservando o mesmo guard/código/pixels/ritmo: 35.679 checks/48 casos/5.504 PNG/0 falhas. Seus arquivos vêm exclusivamente de `test-results/mining-family-20261021/capture04_diagonals_retry01`. As tentativas e o [histórico anterior à ativação](README_history_pre_publication.md) conservam os estados anteriores; não são gates atuais.

## Publicação e regressão

Candidato revisado: `assets/art/action_v6/mining_family01/profile_pending04.json`, SHA256 `f4c43043b473227fa3836b96bb88d5ef1d10e819b7298b4654bac6baeae15978`.

Perfil normal: `assets/art/action_v6/mining_family01/profile_approved04.json`, SHA256 `ee822a15d54cf01e30424a75c871c98a262233eed058a566d5e9289af9732b55`. A [promoção](profile04_status_promotion.json) altera somente 73 valores `review_status`, mantendo todos os demais bytes. O [preflight sem gravar o catálogo](run_logs/approved04_preflight.txt) passou 89 checks; o perfil pending foi recusado como esperado.

O [ponteiro único](../../../assets/art/action_v6/mining_publication.json) foi substituído atomicamente após os aceites; valida a família inteira antes de fornecer qualquer vista/tier. A [seleção normal](run_logs/actual_publication04.txt) passou 87 checks, enabled=true. Hash/fontes/perfil inválidos falham explicitamente, sem mistura de direções ou retorno silencioso ao gesto antigo. O [recibo de ativação](publication04_receipt.json) registra a transição. Actions 420/210 permanece como contrato histórico de fallback; mineração normal selecionada usa 475/140|190.

A [regressão pré-publicação](full_prepublication01_gate.json) passou 66 suítes e importação. A [regressão final com catálogo ativo](full_publication04_retry01_gate.json) também passou as 66 suítes e importação, sem falhas ou avisos e com 239 fontes estáveis durante a execução. A primeira tentativa normal parou numa espera antiga de 460 ms no teste de feedback; o [registro da falha](full_publication04_failed_attempt/index.json) foi preservado. O teste agora usa o contrato literal independente e os ticks ativos, mantendo pausa, feedback vivo, transição e transação única. Só dois testes mudaram entre as tentativas; arte e runtime permaneceram congelados. A [comparação com a base Full14](source_baseline_publication04.json) registra 341 de 353 fontes intactas e 12 alterações intencionais de Main, runner e testes. O [parecer independente da seleção normal](qa_normal_publication04.md) conferiu os logs, hashes e estados. Os recibos de promoção e ativação conservam seus estados históricos; o [registro posterior de conclusão](publication04_completion.json) encerra o cartão.

## Recuperação, custos e uso

O [ledger dos corpos](../../../assets/art/action_v6/mining_family01/body/ledger.json) registra 23 gerações incluídas/US$0 dentro do teto 42: 21 originais e 2 Pixen rejeitadas. Não houve retry automático pago. Ferramentas/partições/assentamentos usam edições exatas gratuitas; fontes e recibos antigos são preservados.

Os PNGs integrais ficam localmente em `test-results/mining-family-20261021`; pranchas nativas e documentos ficam neste dossiê. [Arquivos comprimidos sem perdas](complete_family04_archives.json) preservam manifestos e timelines pelos SHA originais. Reconstituir esses JSONs do gzip não muda a arte ou a publicação. A [prévia em MP4](family04_preview.mp4) usa oito recortes reais fixos 2× nearest, 45 quadros/30 Hz/1,5 s; H264 pode alterar cores e essa derivação não é prova de pixels ou cronologia.

Para repetir a revisão interativa com progresso separado:

```powershell
./tools/review-mining-family.ps1 -FamilyProfile res://assets/art/action_v6/mining_family01/profile_approved04.json
```

F1–F4 selecionam material do próximo gesto; F5 repõe a pedra/energia quando afastado. A captura técnica corrigida foi executada com Godot 4.7.2:

```powershell
& $godot --always-on-top --disable-vsync --max-fps 0 --path . --script tests/test_mining_family_flow.gd -- --capture --family-profile=res://assets/art/action_v6/mining_family01/profile_pending04.json --directions=down_right,down_left --evidence-root=res://test-results/uma_pasta_nova
```

Limites: N mantém ferramenta oculta em K2/K3/K4 e palmas invisíveis não foram certificadas; SW tem uma mão pequena parcialmente oculta pela bota. A revisão foi de quadros/timestamps, sem afirmar playback humano, 144 FPS ou certificação de PCK/dispositivos. Contorno da seleção sobre ator e apresentação mineral permanecem em BL-011.04/BL-012.03. A descoberta humana da dungeon continua sem prova. E1 aberta/E2 não iniciada; nenhuma exportação.

Checkpoint de entrada `290120644c115ed42b678b81cb897324cb3c5603`. Configuração pessoal `project.godot` preservada: SHA256 `5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06`.
