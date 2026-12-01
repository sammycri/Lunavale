# Enxada SW: quatro materiais candidatos

Starter/cobre/ferro/lunar usam exatamente o ciclo SW01 aceito. Onze poses420ms, contatoK6 aos210ms, rosto/roupa/bolsa/alça/apoio, atlas corporais, sockets, pivô/registro e transformações permanecem literais. Apenas113 pixels de metal mudam em cada variante, pelas três rampas canônicas já usadas nas famílias anteriores.

- [Perfil candidato](../../../assets/art/action_v6/hoe_southwest_pose01/family_sw01/profile_pending01.json), [auditoria de materiais](../../../assets/art/action_v6/hoe_southwest_pose01/family_sw01/materials_audit01.json), [fontes congeladas](../../../assets/art/action_v6/hoe_southwest_pose01/family_sw01/source_freeze.json).
- [Harness Main/input](../../../tests/test_hoe_southwest_current.gd), [derivação do SE aceito](../../../assets/art/action_v6/hoe_southwest_pose01/family_sw01/harness_derivation01.json), [preparação](prepare_family01.py).
- [Cobre](../../../assets/art/action_v6/hoe_southwest_pose01/materials_sw01/copper.png), [ferro](../../../assets/art/action_v6/hoe_southwest_pose01/materials_sw01/iron.png), [lunar](../../../assets/art/action_v6/hoe_southwest_pose01/materials_sw01/lunar.png), decisões e recibos junto às imagens.

Três mapas exatos de cor Workbench gratuitos, zero geraçãoIA/US$0. Alpha, contorno, lâmina achatada, tang, cabo, pegas e working polygon são iguais ao starter; nenhuma mudança fora da cor do metal. Corpo/rig não foram redesenhados. Nenhum Godot/janela executado pelo autor, sem alteração de Main, normais, Save5, backlog ou fontes anteriores aceitas.

O harness copia o SE aprovado com mudanças explícitas somente de direção/vetor, perfil/caminhos próprios, ID de vista e legendas. Ledger independente de energia, comparador recursivo exato de JSON salvo e sete guardas permanecem iguais. Arena válida define alvo20,21; spawn22,19 e marcha real até21,20, seguida de um passo SW que define facing. Condições vazia/incompatível usam a mesma fórmula com alvo20,15. Não há ajuste de posição/facing depois do spawn. Sete direções não produzidas e tier4 continuam ausentes, sem espelhamento. Perfil instalado só em memória com preview explícito, restaurando o manifesto normal ao final.

## Execução pela coordenação

Importar os três PNGs novos de `materials_sw01`. Usar diretórios novos e executar sequencialmente:

```text
--headless --path <original> --script res://tests/test_hoe_southwest_current.gd -- --evidence-root=res://test-results/e1_hoe_sw_family_20261030/headless01/native
```

36casos lógicos:4materiais×3rates30/60/144×3condições válido/vazio/incompatível, dois ciclos cada e sete guardas. GPU: remover `--headless` e usar:

```text
--capture --conditions=valid --capture-rates=30,60,144 --evidence-root=res://test-results/e1_hoe_sw_family_20261030/gpu01_valid12/native
```

12casos GPU, capturas por atualização selecionada,47px reais e viewport960×540 original. Tempos são passos simulados, sem afirmação de reprodução em tempo real. Revisar quatro materiais, duas pegas/arco, lâmina/puxada no chão, roupa/bolsa/alça e recuperação8→9→10/idle. Aceite do ciclo fonte não aprova automaticamente Main/material. Mesmo sendo a última vista, estes arquivos não montam release nem publicam:32candidatos dependem deste QA e depois do gate conjunto no leitor normal, com regressões exigidas pela coordenação.
