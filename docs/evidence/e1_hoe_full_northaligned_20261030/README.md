# Enxada completa03: norte alinhado ao leitor normal

Perfil03 mantém a normalização64 das cinco vistas e muda **somente o pivô/registro do clip norte** para(32,60)/(0,2). Seus layers, source rects, sockets, ferramenta, contato nativo, fases e relógios são literais do02; as outras sete vistas e todo equipamento permanecem iguais.52PNGs e32bindings preservados. Nenhum engine foi executado pelo autor, nem arte/Core/normais modificados por ele.

- [Perfil03](../../../assets/art/action_v6/hoe_family02/full_review03/profile_prepared03.json), [freeze03](../../../assets/art/action_v6/hoe_family02/full_review03/source_freeze03.json), [harness03](../../../tests/test_hoe_family_integrated03.gd).
- [Builder](prepare_north_aligned_family03.py), [recibo](preparation_receipt03.json).

Esta representação depende do CoreRenderercdcefc73… aplicado pela coordenação: uma única expressão de origem corporal agora usa a mesma ordem do Main normal — pé menos pivô escalado mais registro escalado, depois round. O builder verificou exatamente essa troca contra os snapshots antes/depois. A transformação do equipamento e o evento não foram reescritos. Perfil e freeze02/01 permanecem preservados; nenhuma revisão histórica é invalidada por comparar seu snapshot antigo ao Core atual.

Foram revisados os pré-requisitos que a coordenação já executou, sem duplicar scans: probeGPU05 com18pares iguaisRGBA e sem perda de foco, e scanN15keys×4materiais×96X×108Y=622080preparações, sem falhas, erro máximo primário1.414214 e secundário ativo1.450389, ambos abaixo de2. Isso cobre o protótipo de âncora/ordem e pegas; **não substitui os novos gates de toda a família no controlador**.

O harness03 muda só os três caminhos de perfil/freeze/self em relação ao02. Todos os oráculos de fase/chave, energia, input, save, guardas e cobertura de PNG permanecem literais. O freeze03 tem90entradas, incluindo o novo Core, provas/snapshots e toda a origem02. O manifesto normal segue3d60269f…, sem ativação.

## Root pode executar após revisão dos dados03

Não há PNG novo para importar. Compilar script03 e executar candidato em memória, previewfalse, diretórios novos:

```text
--headless --path <original> --script res://tests/test_hoe_family_integrated03.gd -- --mode=candidate --evidence-root=res://test-results/e1_hoe_full_northaligned_20261030/headless01/native
```

Padrão288casos lógicos. GPU32valid60Hz:

```text
--mode=candidate --capture --conditions=valid --rates=60 --capture-rates=60 --evidence-root=res://test-results/e1_hoe_full_northaligned_20261030/gpu01_valid32/native
```

Produção só depois da revisão coordenada e ativação exata do perfil: esse modo não injeta e recusa manifesto diferente. Publicação continua bloqueada até família completa, novo raster/loopsGPU, produção e regressões obrigatórias. Este handoff aprova apenas a preparação rastreável para a próxima execução da coordenação.
