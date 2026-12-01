# Enxada SE: quatro materiais candidatos

Starter/cobre/ferro/lunar usam o mesmo ciclo SE02 aceito pela coordenação. As onze poses420ms, contatoK6 aos210ms, cabeça/apoio, atlases corporais, sockets, pivô/registro e transformações são idênticos. Apenas102 pixels de metal mudam em cada variante, segundo as três rampas canônicas já usadas no jogo.

- [Perfil candidato](../../../assets/art/action_v6/hoe_southeast_pose01/family_se01/profile_pending01.json), [auditoria de materiais](../../../assets/art/action_v6/hoe_southeast_pose01/family_se01/materials_audit01.json), [fontes congeladas](../../../assets/art/action_v6/hoe_southeast_pose01/family_se01/source_freeze.json).
- [Harness Main/input](../../../tests/test_hoe_southeast_current.gd), [derivação do NW aceito](../../../assets/art/action_v6/hoe_southeast_pose01/family_se01/harness_derivation01.json), [preparação](prepare_family01.py).
- [Cobre](../../../assets/art/action_v6/hoe_southeast_pose01/materials_se01/copper.png), [ferro](../../../assets/art/action_v6/hoe_southeast_pose01/materials_se01/iron.png), [lunar](../../../assets/art/action_v6/hoe_southeast_pose01/materials_se01/lunar.png). Decisões e recibos nativos ficam junto às imagens.

Três mapas de cores Workbench gratuitos, zero geraçãoIA/US$0. Alpha, contorno, plano da lâmina, tang, cabo, duas pegas e working polygon são idênticos ao starter, exceto a cor do metal. Corpo/rig não foram redesenhados. Nenhum Godot/janela executado pelo autor; não foram alterados Main, catálogos normais, Save5, backlog ou fontes anteriores.

O harness deriva do NW aprovado com alterações explícitas somente em direção/vetor, perfil/caminhos próprios, ID de vista e legendas. Mantém comparação exata recursiva de JSON salvo, ledger independente de energia e sete guardas. Arena válida define alvo20,21; spawn18,19 e marcha real até19,20, seguida de um passo SE para facing. Condições vazia/incompatível usam a mesma fórmula com alvo20,15. Depois do spawn não há ajuste de posição ou facing. Perfil existe só na memória de SemanticMotion em preview explícito; sete direções ausentes e tier4 continuam recusados, sem fallback espelhado.

## Execução pela coordenação

Importar os três PNGs novos de `materials_se01`. Usar diretórios novos e executar sequencialmente:

```text
--headless --path <original> --script res://tests/test_hoe_southeast_current.gd -- --evidence-root=res://test-results/e1_hoe_se_family_20261030/headless01/native
```

36casos lógicos:4materiais×3rates30/60/144×3condições válido/vazio/incompatível, dois ciclos cada e sete guardas. GPU: remover `--headless` e usar:

```text
--capture --conditions=valid --capture-rates=30,60,144 --evidence-root=res://test-results/e1_hoe_se_family_20261030/gpu01_valid12/native
```

12casos GPU com captura de cada atualização selecionada,47px reais e viewport960×540 original. Os tempos são passos simulados, não reprodução em tempo real. Revisar quatro materiais, pegas/arco, lâmina no chão e puxada, recuperação8→9→10/idle, além dos testes. O aceite do ciclo fonte não aprova automaticamente o Main/material. Última vista SW só após este gate; nenhuma publicação antes da família8×4 inteira validada.
