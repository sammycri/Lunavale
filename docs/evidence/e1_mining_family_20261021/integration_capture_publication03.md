# BL-011.05 — leitura da captura e contrato de publicação03

21/10/2026. Esta frente revisou por leitura a alteração de gravação feita pela coordenação em `tests/test_mining_family_flow.gd`, SHA256 `e40f5bd24f212080872b246cc945b92142c601ce0236a133d5644677e0a21e8a`. Não executei Godot, não alterei o harness em execução e não publiquei a família. A leitura de código não substitui a auditoria dos PNGs ou o julgamento artístico.

## Fila de PNGs: propriedade, ordem e encerramento

Não encontrei corrida concreta no caminho normal lido. Renderização, InputEvents, atualização do Main, captura dos valores de gameplay e `get_image()` continuam no thread principal. Cada chamada de `_frame` cria seu próprio `Image`, `path`, `result` e `row`. O SHA256 de `image.get_data()` e o formato nativo são registrados **antes** de enviar a tarefa. Não há normalização de alpha, alteração de pixels, crop ou redimensionamento nessa passagem.

A lambda de `WorkerThreadPool.add_task` acessa somente seu Image/caminho/Dictionary de resultado e o relógio monotônico: executa `save_png`, grava seu Error e seu tempo de codificação/escrita. Não acessa Main, câmera, SceneTree, frames, recursos de gameplay ou viewport. O produtor não reusa nem modifica a imagem entregue. Os resultados também são distintos por tarefa; o thread principal só lê suas entradas depois de `wait_for_task_completion`.

`png_tasks` pertence ao thread principal. Ao atingir oito entradas, o produtor retira e aguarda a tarefa mais antiga; portanto há no máximo oito readbacks pendentes de join, sem acumular as aproximadamente25mil imagens em RAM. A conclusão em disco pode ocorrer fora de ordem, mas cada caminho usa o índice da simulação já capturado, `frame_%05d.png`. A inclusão de rows em `frames` e o incremento de `sequence` continuam no thread principal em ordem. A espera por worker não chama `driver.step`, não avança a simulação e não muda a taxa30/60/144.

Ao terminar a matriz, o `while not png_tasks.is_empty()` aguarda **todas** as tarefas antes dos hashes finais, construção do relatório, liberação do driver, `Shutdown.shutdown` e `quit`. O join constitui a fronteira de leitura do Dictionary compartilhado. `_finish_png` registra falha quando o resultado de escrita não éOK — inclusive quando falta o campo de retorno — e mantém o tempo por row. O gate exige `failures` vazio depois desse drain, fontes estáveis e auditoria dos arquivos. Uma interrupção forçada antes desse fluxo não representa evidência completa; não deve ser promovida com base em arquivos parciais.

Limite diagnóstico conhecido e aceito pela coordenação: `case.passed` é calculado no fim do caso antes de até sete gravações suas terminarem. Uma falha tardia pode deixá-lo true. O gate global continua recusando o lote, pois `failures` é compartilhado no relatório e preenchido após os joins, e o código de saída usa a lista final. Assim, aprovação nunca deve usar apenas `case.passed`; exige o resultado global e a existência/integridade de cada PNG. Não alterei esse comportamento durante a captura.

## O que os comparativos realmente comprovam

Os pilotos `forest_pilot04_cached_ground` e `forest_pilot05_parallel_png` têm352 rows cada, sem falhas e com fontes estáveis. Conferi seus relatórios e arquivos somente com Python/Pillow: todos os campos relevantes de simulação/pose/HP/energia/câmera examinados são iguais, mas somente213/352 PNGs são iguais em bytes e em RGBA do viewport inteiro;139 diferem. Esses relatórios históricos ainda não possuem os digests pré-encoder da instrumentação atual. Não se pode declarar352 comparações de readback a partir deles.

`capture_encoding_equivalence.json`, SHA256 `d827ea568fe718bf2f2e8e099ffb6c6614205bce1743a75bc6f2a9dad5d7c258`, registra a separação: os352 recortes fixos112×112 de ator/recurso são RGBA idênticos, enquanto as139 diferenças do viewport ficam na área do toast, bounds(210,388)–(750,451). `Interface._process(delta)` reduz `toast_timer` pelo walltime e esconde o texto quando termina; Main usa relógio simulado neste harness, mas essa interface mantém seu processamento normal. Nenhum screenshot foi reescrito para eliminar a diferença. Os relatórios fonte têm SHA256 `c8d329a714e5d6465b8d6dee4b81801ad6923e70c1481cd9c4d6ac49cb3ba2d1` e `04d61236303e7016ecb87e27b635b699aae9cdc5781eea53435925a8a371b445`, respectivamente.

A prova principal da gravação atual é diferente: comparar **cada PNG decodificado com o digest da sua própria Image pré-encoder**, usando o formato registrado (RGB8=4/RGBA8=5). A auditoria independente `qa_manifest_audit_68d31dc675a1.json`, SHA256 `d6dc6b4dcc2f91d2031e544e9cfca04ce4c1a717efdd916f14b339b12d94404d`, já registra3240/3240 desses digests conferidos, formato5, zero falhas,72 casos/1532 crops únicos/864 pares adjacentes no lote30Hz. O manifesto auditado é `capture_review03_30/manifest.json`, SHA256 `68d31dc675a18525edf8e4ad807e6804edbe0ae320032aa17fb240bb975281d7`. Essa leitura do registro não afirma que esta frente repetiu a auditoria integral dos3240 PNGs, nem conclui os lotes60/144 ainda em curso.

## Leitura dos nove testes antigos adaptados

Esta é a revisão por leitura dos ajustes que esta própria frente implementou; não é uma segunda revisão independente da autoria. O parecer independente de QA em `qa_regression_clock.md` tem escopo explicitamente limitado ao helper e trecho visual-space. A execução dos nove casos/suítes e da regressão66 continua com a coordenação.

`normal_mining_test_contract.gd`, SHA256 `fe4f1b22e55b2e12b332765ccd624208218718e9d4ccfae00922da0f86d78aff`, calcula esperado somente pelo booleano público de publicação e heading: normal habilitada475ms/140ms, ou190ms para S/SE/SO; fallback420/210. Não chama o seletor de frames ou relógio de produção para obter esperado. As funções produtivas são o **observado** comparado a essas constantes. Um pointer habilitado inválido não é reclassificado como fallback: a captura esperada falta e a asserção falha.

| Teste antigo | Ajuste e invariantes conservados |
| --- | --- |
| `test_mining_east_pilot_flow.gd` | Clear-review espera a publicação normal realmente selecionada ou fallback. O piloto explícito continua475/140, com pausa sem avanço, recusa `action_busy`, captura imutável após troca de slot/tier, um dano/custo e cancelamento por região. |
| `test_mining_natural_approach.gd` | Verifica relógio literal por captura e espera500ms nos golpes sucessivos. Mantém célula=feetCell+SIGN,192 centrais/192 tangentes/4 deltas, vazio com0HP/0custo, minério com um dano/custo4, HP persistente, sem recompensa parcial, origem/facing intactos e correção apenas por tecla cardinal humana simulada. Depleção ainda libera a célula para caminhar. |
| `test_pointer_work_input.gd` | Verifica relógio da captura real e termina a recuperação de touch/emulação em500ms. Mantém uma sequência por clique, célula/pointer congelados, HP3→2/custo4 uma vez, nenhuma reorientação por MouseMotion, recusa de célula vazia/parede/removida/movida e ausência de novo gesto por emulação tardia. Solo e domínios espada/rede/vara continuam separados. |
| `test_work_contact_flow.gd` | Recuperações completas passaram a500ms ou230+300ms. Mantém8 headings/30–144Hz,1×1/2×2, tier0/força congelados após troca, HP2→1/custo4 sem prêmio parcial, sem snap/rotação, vazio/parede/deslocamento/região recusados, substituto atual da célula atingido uma vez, ocupação ambígua recusada e reordenação sem alterar o dono único. |
| `test_tools_input_flow.gd` | Confere normal S475/190 ou fallback e completa recuperação antes do próximo golpe. E explica e não minera, primeiro golpe mantém tier0 após troca e causa só um dano, próximo golpe usa upgrade, recompensa de cobre só na quebra e alvo ausente não cobra. Cultivo/seed/água não foram retimados. |
| `test_native_resource_flow.gd` | Confere relógio normal nas oito vistas e usa500ms para golpes sucessivos gerados. Mantém célula/dono/LOS exatos, nenhum dano antes de100ms, HP4→3/custo único, feedback mineral, HP persistente e origem física conservada; recuperação exige timer encerrado. |
| `test_tile_tool_flow.gd` | Confere captura literal e conclui o ciclo antes de afirmar recuperação. Mantém um dono por tile, recurso2×2 abordável por suas quatro células, HP3→2/custo4 uma vez e nenhuma autorização por face antiga. Vazio, fora, parede, canto diagonal, ID duplicado e alvo movido continuam sem efeito/cobrança. |
| `test_integration.gd` | Troca apenas os dois updates de mineração430→500ms e acrescenta conferência literal em contatos alcançáveis. Mantém acesso progressivo às salas da mina, quebra abrindo navegação, parede recusando dano/custo e contato/troca de mapa sem callback tardio. Este teste já usa fixtures geométricos explícitos; não passou a ser alegação de campanha humana. |
| `test_visual_space_flow.gd` | Usa último tick inteiro estritamente antes de contato literal−1µs, depois dois ticks para atravessar o evento. Mantém HP/loot/custo intactos antes, dano/custo4 uma vez depois, prêmio só na quebra, ausência de repetição e término até500ms.183ms deixa de ser chamado de windup para contato140ms. |

`ActionDefinitions` e seus testes unitários continuam420/210 para o fallback da picareta. Não alterei as revisões explícitas antigas de stroke/pose. `test_free_tool_flow.gd` não precisou mudar: mutações adversariais ocorrem aos50ms, antes de qualquer contato novo, e o encerramento já espera580ms; HP/custo/refusal e transações atômicas permanecem conferidos. Nenhuma asserção de recusa, custo ou HP foi removida para acomodar a família.

## Contrato necessário antes da publicação

O perfil atual examinado é `profile_pending03.json`, SHA256 `79b98bfcae707c4211e68afaaeea52abbe9c9dd5e62e1b7aec8bf965af0724e9`, `family_id:"BL01105_mining_family01"`. Continua **pending**. Ele contém oito clips,16 metadados de view por tier (64 no total),32 PNGs e32 hashes canônicos. O pointer continua desabilitado, SHA256 `f24557a146bd76b160f540887ae7549d814f24a64888580af3fcb2cfb4d41471`.

O aceite real deve preceder a declaração de status: todas as oito vistas/quatro tiers, cinco poses→idle, uso vazio e minério, taxas30/60/144, ramos reais de profundidade e limitações de visibilidade precisam da evidência e assinatura de design/QA. O relatório completo exige216 casos executáveis, com72 planos contrafactuaisN/A explicitados; não se força N/S ao outro lado da pedra para inventar cobertura. Capturas devem passar o gate global após drain, preservar todos os originais/timestamps e passar a conferência PNG/pré-encoder. A matriz lógica real e a grade nativa de precisão são complementos, não aceite de arte. Revisões ocultas/inativas continuam limites declarados, não palmas ou contato metálico supostamente vistos.

A promoção deve criar um perfil final separado, preservando pending03/evidências anteriores. O gate de código exige `review_status:"approved"` na família, nos oito clips e em **todos64 metadados de view**, inclusive views não usados numa pose. Esses73 status só registram um aceite que já ocorreu. Fontes, regiões, sockets, transformações, cadência, tier geometry e os dois índices de32 entradas precisam continuar correspondendo ao candidato revisado. Alteração adicional de arte/geometria/cadência exige revisão correspondente, não mera troca de status.

`source_hashes` continua a proveniência dos bytes PNG; `source_pixel_hashes` continua RGBA8 com somenteRGB de alpha zero normalizado. Desenvolvimento exige PNG bruto/SHA além da textura nativa; sem PNG só o template real pode seguir pelo ramo importado validado. Os testes de cache são simulação identificada, não certificação de PCK/exportação. Todos os recursos/regiões/metadata e preparações da família completa devem validar antes de instalar qualquer direção/tier.

O pointer final seleciona **uma família completa**, sem mistura por vista/tier:

```json
{
  "schema_version": 1,
  "enabled": true,
  "family_id": "BL01105_mining_family01",
  "profile_path": "res://assets/art/action_v6/mining_family01/ARQUIVO_FINAL_APROVADO.json",
  "profile_sha256": "SHA256_DOS_BYTES_EXATOS_DO_PERFIL_FINAL"
}
```

O caminho final precisa existir dentro de `res://assets/art/action_v6/`, terminar em.json, sem traversal; o SHA64hex deve corresponder aos bytes finais e o family_id interno deve coincidir. O leitor `scripts/mining_family_catalog.gd`, SHA256 `335222681a9e914211cc54e7f995f95016a81033274bd930ec53d97cb07798c6`, chama `configure_family(...,true)` e falha fechado em qualquer fonte/índice/clip/tier/status inválido. O estado disabled válido mantém **todos** os três campos de referência vazios; não se prepara pointer parcialmente preenchido/desabilitado.

Main inicializa o catálogo na construção normal; não há hot reload de pointer no meio do gesto. Um review explícito E/stroke/família sobrepõe a família normal carregada sem apagá-la, e clear-review só afeta o próximo gesto. Capturas ativas preservam sua identidade/valores/texturas. Pointer selecionado corrompido bloqueia nova mineração com motivo, sem fallback para outra animação. A publicação deve substituir a referência inteira somente depois dos gates, seguida de startup normal, teste de catálogo/factory e regressão66 com a publicação real. Não usar flag de teste para simular ativação.

Esta nota não habilita o pointer, não marca BL-011.05/E1 concluída e não afirma jogo completo, usabilidade humana, exportação ou suporte final certificado em plataformas. Aguardo os lotes finais e o resultado full66 da coordenação.
