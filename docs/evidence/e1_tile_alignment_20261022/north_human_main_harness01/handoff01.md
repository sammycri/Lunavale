# Revisão jogável isolada do piloto norte

Implementação preparada, sem executar Godot, importação ou janela por este agente. O leitor compartilhado foi usado pela bancada do root; isso não certifica o adaptador de Main. Não houve alteração de Main, catálogo, ponteiro, arte, ferramentas de lançamento ou backlog.

## Arquivos e APIs

- `tests/north_human_review_source.gd`: `read(path, expected_sha)` lê a fixture JSON literal; `validate_fixture(dictionary)` atende tanto a bancada quanto o adaptador. Retorna `valid`, `reason_code`, `fixture`, `clip`, `equipment` plano por `view_id`, `equipment_by_key`, `samples`, `textures`, `source_hashes` e `idle_path`. Válido significa composição/fontes, sem aceite artístico.
- `tests/fixtures/north_human_playtest_main.gd`: subclass de Main, instalado por `configure_north_review(raw)`. Substitui exclusivamente a apresentação da ação capturada `hero/pickaxe/up/tier0`; conserva intenção, célula, alcance, custos, relógio e efeitos do Main. Outras vistas e tiers chamam os métodos originais. Resolve suas próprias texturas também na partição de profundidade do alvo.
- `tests/playtest_north_human_main.gd`: launcher explícito; recusa ausência de gate, fonte alterada e renderer headless. Não fornece fixture nem gate por padrão.

O leitor aceita a fixture root `fixture_pending01.json`, SHA `8cd00919eb4ecde850a3d6587af11ca6d65dc33735cfef9c1e7cbeadb2d67df2`: cinco poses, equipamento plano de cinco projeções starter, sete PNGs próprios, 475 ms, contato 140 ms. Registra a origem não observada das guias das mãos; não transforma guia oculta em palma observada e não exige visão através do corpo. `secondary_active:false` permanece uma limitação explícita desta fixture.

## Gate independente e CLI futura

Ainda é necessário o parecer independente sobre K4, ciclo completo e fixture. O launcher exige um JSON real contendo:

```json
{
  "fixture_sha256": "SHA exato da fixture selecionada",
  "approved_for_isolated_Main_playtest": true,
  "evidence_refs": [
    {"path": "assets/art/action_v6/mining_north_human_pilot02/fixture_pending01.json", "sha256": "SHA exato da fixture selecionada"}
  ]
}
```

O gate pode incluir outros campos e suas evidências reais. Todas as referências precisam existir dentro do projeto e coincidir com seus hashes. A fixture precisa constar diretamente nessa lista. Os indicadores artísticos da própria fixture não são alterados pelo launcher; a autorização limitada vem do parecer independente. Um gate de diagnóstico estático ou uma autorização antiga da família não equivale a esse aceite de Main.

Argumentos após o separador `--` do Godot, com `--script res://tests/playtest_north_human_main.gd`:

```text
--review-fixture=res://assets/art/action_v6/mining_north_human_pilot02/fixture_pending01.json
--review-fixture-sha=8cd00919eb4ecde850a3d6587af11ca6d65dc33735cfef9c1e7cbeadb2d67df2
--review-qa=res://CAMINHO_DO_PARECER_REAL.json
--review-qa-sha=SHA_DO_PARECER_REAL
```

Os dois últimos valores são marcadores documentais; não há gate fabricado nem comando liberado nesta entrega. São aceitos exatamente esses quatro argumentos, sem duplicatas. Qualquer revisão posterior da fixture exige hash e parecer correspondentes.

## Progresso e encerramento

O launcher cria `user://playtests/north_human_<pid>_<usec>/`, configura `Game.save_override` antes de construir Main e deixa o título normal, a campanha e os controles livres. Preferências usam o mesmo diretório separado pelo mecanismo existente do Main. Não força arena, spawn, materiais, energia ou tier. Como o slot é novo, a sessão começa pela história normal.

O botão `Sair` e o fechamento da janela passam pelo teardown compartilhado. A sessão cancela a ação, libera entradas e áudio, verifica as fontes congeladas, libera Main e só então restaura o override anterior. Mantém progresso e `review_session.json` no slot exclusivo. Não apaga arquivos. O registro de início de golpes não representa ciclos completos aprovados.

## Verificações limitadas para o root, após o gate

1. Parse do launcher e adaptador; recusa sem gate ou com hash divergente antes de criar Main.
2. Iniciar história normal e confirmar save/preferências exclusivamente no novo slot.
3. Usar picareta inicial para norte no vazio e em minério: poses próprias, relógio 475/140, alvo/custo/efeito normais e ordenação correta. Avaliar K4 e passagem para idle no jogo real.
4. Usar outras direções e outros tiers sem apresentar a candidata ou clonar equipamento. Troca durante ação respeita tier/direção capturados.
5. Pausar/cancelar, abrir menus e atravessar mapas sem contaminação da apresentação ou do slot.
6. Sair pelo título e fechar janela em sessões separadas; inspecionar teardown, fontes estáveis e recibo. Nenhum desses testes libera publicação ou família 8×4.

O leitor compartilhado está congelado em `f811a7635c29f2b0f23910e6ec0a4dc197ee822b68cabd9d131241e1af507f66`. Os recibos estáticos anteriores foram preservados. O root detectou `CompileError: Game` no primeiro check do launcher, apesar de exit 0; esse check não passou. O launcher corrigido usa `main: Variant` e carrega a subclass por `load(...)` somente após obter o autoload Game no `_start`, verificando `can_instantiate()` antes de criar o slot. Não pré-carrega Main durante o parse do script de SceneTree. Main ainda depende de novo parse e execução pelo root.
