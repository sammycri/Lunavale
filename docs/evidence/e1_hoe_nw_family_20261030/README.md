# Enxada NW: quatro materiais candidatos

Starter/cobre/ferro/lunar usam exatamente o ciclo NW01 aceito pela coordenação e revisão independente. Onze poses420ms, contatoK6 aos210ms, mesmos atlases corporais, pivô, registro, sockets e transformações. Somente66 pixels de metal mudam em cada variante, seguindo as três rampas canônicas já usadas nas famílias anteriores.

- [Perfil candidato](../../../assets/art/action_v6/hoe_northwest_pose01/family_nw01/profile_pending01.json), [auditoria de materiais](../../../assets/art/action_v6/hoe_northwest_pose01/family_nw01/materials_audit01.json), [fontes congeladas](../../../assets/art/action_v6/hoe_northwest_pose01/family_nw01/source_freeze.json).
- [Harness Main/input](../../../tests/test_hoe_northwest_current.gd), [derivação literal do NE aceito](../../../assets/art/action_v6/hoe_northwest_pose01/family_nw01/harness_derivation01.json), [preparação](prepare_family01.py).
- [Cobre](../../../assets/art/action_v6/hoe_northwest_pose01/materials_nw01/copper.png), [ferro](../../../assets/art/action_v6/hoe_northwest_pose01/materials_nw01/iron.png), [lunar](../../../assets/art/action_v6/hoe_northwest_pose01/materials_nw01/lunar.png). Decisões e recibos nativos ficam junto às imagens.

Três operações Workbench gratuitas de mapa exato de cores, zero geraçãoIA/US$0. Alpha, contorno, plano da lâmina, pescoço, cabo, pegas e working polygon ficam byte/RGBA iguais ao starter exceto a cor do metal. Corpo e rig não foram redesenhados. O catálogo normal, Main, renderer, Save5 e famílias anteriores não foram alterados. O autor não executou Godot ou janela.

O harness deriva do NE aprovado com mudanças somente de direção/vetor, caminhos próprios, ID de vista e legendas. A comparação recursiva exata de save JSON e os sete guardas continuam literais. Arena válida define alvo20,21; spawn22,23 e marcha real até21,22, seguida de um passo NW que define facing. Não há ajuste de posição/facing após a aproximação. Condições vazia/incompatível usam a mesma lógica com alvo20,15. Só existe inserção do perfil em memória e preview explícito; não é publicação.

## Execução pela coordenação

Importar os três PNGs de `materials_nw01`. Usar diretórios novos e executar sequencialmente:

```text
--headless --path <original> --script res://tests/test_hoe_northwest_current.gd -- --evidence-root=res://test-results/e1_hoe_nw_family_20261030/headless01/native
```

36casos lógicos:4materiais×3rates30/60/144×3condições válido/vazio/incompatível, dois ciclos cada, mais sete guardas. Para GPU, remover `--headless` e usar:

```text
--capture --conditions=valid --capture-rates=30,60,144 --evidence-root=res://test-results/e1_hoe_nw_family_20261030/gpu01_valid12/native
```

São12casos GPU. Capturas por atualização, reais47px, viewport960×540 original; tempos são passos simulados, sem afirmação de reprodução em tempo real. Validar visualmente os quatro materiais, pegas e arco, contato/puxada, recuperação e retorno ao idle, além dos logs. Aprovação do ciclo fonte não é aprovação automática da família no Main. Publicar somente depois da família8×4 inteira validada.
