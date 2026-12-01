# Piloto leste de mineração — BL-011.05

21/10/2026. Evidências e decisões do piloto; prioridades e dependências permanecem no [backlog único](../../21_backlog_producao.md). **Piloto leste aprovado no recorte de poses, composição e cadência amostrada, com regressão final limpa.** A família normal aguarda as outras sete vistas e tiers.

Cinco corpos próprios, mãos vazias e picareta curta separada. Fonte e câmera de Lunavale preservadas. [Pesquisa da instalação autorizada](../e1_stardew_mining_motion_20261021/reference_motion.md): sequência/cadência nominal de475ms, efeito no começo da terceira pose aos140ms. Pixels/código extraídos de Stardew não integram as artes ou o runtime.

## Arte e montagem

- [Raw01 reprovado](qa_raw01_visual.md): ferramenta embutida e antecipação insuficiente; originais/pedido/recibo preservados.
- [Raw02 liberado para montar](qa_raw02_visual.md): cinco corpos com carga alta, participação do tronco/pernas e recuperação.
- [Palmas reais](palm_observations.json) e [partição exata](../../../assets/art/action_v6/mining_east_pilot01/layers01/downloads_and_partition.json):4466pixels opacos =3893corpo+573mãos, sem perda/sobreposição/recolor. E4 usa uma mão; a faixa creme distante é roupa.
- [Galeria real](static02/static_native_and_47.png) e [QA estático](qa_static02_composite.md): compositor em56 e47px, picareta rígida/curta, metadados próprios; nenhum deslocamento por alvo. Máximo erro primário1,0762px/secundário ativo1,014px nesses dez exemplos, abaixo do limite2px.
- [Perfil opt-in](../../../assets/art/action_v6/mining_east_pilot01/profile.json), [gerador de metadados](../../../assets/art/action_v6/mining_east_pilot01/build_profile.py), [ledger](../../../assets/art/action_v6/mining_east_pilot01/ledger.json):6gerações incluídas/US$0; duas edições Workbench gratuitas para camadas. Geração encerrada neste lote.

## Verificação funcional e temporal

Importação limpa, [291checks de dados](logic02/report.json), [1921checks/264amostras de fronteiras independentes](boundaries01/report.json) e [Main final com fontes reais](flow_real02/report.json):2839checks/13casos/0falhas. O caminho normal continua420/210ms; a captura por ação do piloto mantém perfil, ferramenta, intenção e tier. A interação continua API3 pela célula inteira, também com gesto no vazio.

[Capture01](capture_review01/timeline.json):4229checks/9casos/1032quadros/18eventos únicos/0falhas técnicas. [Manifest e pranchas](capture_review01/manifest.json) mostram todos os quadros, em ordem e num recorte fixo por caso; originais960×540 permanecem em `test-results/mining-east-pilot-20261021/capture01`. As duas relações reais de profundidade foram observadas,226quadros ativos em cada branch. Frações.25/.47/.75 são offsets fracionários em pixels no spawn;−4px cobre a outra relação, sem mover o personagem depois da aproximação.

O [QA de30/60Hz](qa_capture01_30_60.md) identificou atraso de um update nos limites100/400ms. O [reparo e sua prova](qa_clock_fix_read_review.md) normalizam somente diferenças de até1ns nas seis fronteiras do piloto. A nova prova usa tempos esperados independentes, incluindo1µs antes dos limites, contato140 e liberação475ms; um bloqueio maior de ataque permanece preservado. Full01 foi interrompido deliberadamente, com log parcial preservado; não é regressão completa aprovada.

[Capture02 final](capture_review02/timeline.json):4907checks/9casos/1032quadros/18eventos/0falhas. [Comparação literal](capture_review02/capture01_comparison.json):24quadros corrigidos em30/60;1008quadros iguais, incluindo todos633 de144Hz. O [QA final30/60](qa_capture02_limited.md) encerrou a ressalva100/400 e aceitou poses/pegas/oclusão/apoio/retorno nas condições capturadas. A [rechecagem144](qa_capture02_144.md) confirmou os633pares de PNGs, índices, tempos e estados; herda o [exame integral anterior](qa_capture01_144.md). Ferramenta e corpos ficaram byte-idênticos durante os testes. [Prévia ampliada4×](capture_review02/preview_60hz_crop4x.mp4), [vídeo completo60Hz](capture_review02/ore_60hz.mp4), [vazio60Hz](capture_review02/empty_60hz.mp4), [pranchas completas](capture_review02/manifest.json). A prévia só recorta e amplia pixels por vizinho mais próximo; taxa, ordem e quantidade dos quadros são as originais.

O [plano de integração](integration_plan.md) conserva os freezes históricos e o contexto das correções de parser/loader. Os relatórios são evidências, sem substituir o backlog. **[Full02](full02_gate.json) passou as61suítes e importação, sem erros/avisos.** Foram conferidas353fontes da base anterior:351preservadas e duas alterações intencionais, `scripts/main.gd` e `tools/test.ps1`. O `project.godot` pessoal permanece byte-idêntico e fora do commit. A campanha automática concluiu18/18missões em1035ações sem injetar progresso; testes de ferramentas, rede e acesso à dungeon passaram. Isso não equivale a teste humano de descoberta da mina ou aceite artístico do restante do jogo. Os [logs completos](run_logs/full02.txt), [importação](run_logs/import_final.txt) e logs das61suítes estão preservados.

O exame visual atual leu sequências completas de quadros/timestamps; não afirma que uma reprodução de vídeo foi assistida. As versõesMP4 dos nove casos são conveniência de reprodução, com a taxa de simulação declarada. A cadência de cinco holds é marcada como a referência; percepção de fluidez continua sujeita a playtest humano. A revisão do cenário/minério, outras sete vistas, tiers finais e publicação atômica da família continuam nos cartões dependentes.

## Reproduzir o piloto

Na pasta do projeto, com a Godot instalada:

```powershell
./tools/review-mining-east.ps1 -PilotProfile res://assets/art/action_v6/mining_east_pilot01/profile.json
```

Abre arena de revisão com pedra e progresso separado, instruções permanentes e picareta inicial. Pressione4 para selecionar picareta, olhe à direita e useEspaço; a ação também funciona no vazio. Outras direções conservam o gesto atual. Fechar a janela encerra esse slot; não é um teste de descoberta da dungeon.

Adicionar `-Capture -EvidenceRoot res://test-results/mining-east-pilot-20261021/capture02` reproduz os nove casos automáticos; use outro diretório para preservar os originais desta execução. `assemble_capture.py --take 02` gera pranchas sem omitir/retemporizar quadros, e `encode_capture.py --take 02` monta os vídeos comFFmpeg. As pranchas copiam pixels do viewport, sem escrever nas artes; MP4 é uma conveniência com compressão, não autoridade de comparação pixel a pixel.
