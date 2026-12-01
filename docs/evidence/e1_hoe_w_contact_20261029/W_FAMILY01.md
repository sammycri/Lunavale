# Enxada W×4: fonte congelada para validar no Main

O ciclo corporal02 passou pela revisão independente de11 poses e pelos testes de composição47 da coordenação. Este novo candidato compartilha exatamente esse corpo, tempos, pegas e geometria entre starter/cobre/ferro/lunar. A publicação normal segue bloqueada pela família8×4 completa.

- [Perfil candidato W×4](../../../assets/art/action_v6/hoe_west_pose01/family_w01/profile_pending01.json).
- [Auditoria dos materiais](../../../assets/art/action_v6/hoe_west_pose01/family_w01/materials_audit01.json).
- [Freeze de fontes](../../../assets/art/action_v6/hoe_west_pose01/family_w01/source_freeze.json).
- [Harness Main/input W](../../../tests/test_hoe_west_current.gd), derivado do mecanismo E/S/N existente, que permanece inalterado.
- [Receita de preparação e derivação](prepare_w_family01.py).

Os novos materiais são saídas nativas do Workbench em [materials_w01](../../../assets/art/action_v6/hoe_west_pose01/materials_w01). Cada tier muda exatamente112 pixels metálicos pelos três tons canônicos próprios de Lunavale já usados em E/S/N. Alpha, madeira, contorno, cabo curto, pegas e cabeça geométrica permanecem idênticos ao starter04. Não houve IA generativa: três operações nativas gratuitas concluídas e uma tentativa de cobre que falhou buscando a fonte e foi repetida com argumentos idênticos. Custo reportadoUS$0.

## Escopo do harness

36 casos: W×4tiers×30/60/144 atualizações×solo válido/vazio/incompatível; dois ciclos por caso. Usa Main e título/prólogo/InputEvents reais em progresso privado; as arenas têm cenário inicial explícito e a aproximação seguinte ocorre por movimento. Mantém420ms, contato210ms, token único por golpe, custo3 somente no primeiro efeito de solo e ledger independente de energia/regeneração.

Inclui os guardas existentes de tier/slot/direção congelados durante ação, pausa, ausência de energia, solo previamente preparado, fronteiras literais209999/210000/419999/420000µs e cancelamento pelo menu. Adiciona save/load normal em diretório privado após um efeito lunar real, verificando solo, inventário, energia, tier, região e posição. Não abre nem escreve o save pessoal.

As fontes terminam emK10, idle próprio com ferramenta escondida; os11 quadros são preparados em cada tier. O teste não publica catálogos e restaura o manifest de ações em memória. Capturas são viewports originais960×540 por atualização selecionada, sem edição de pixels, redimensionamento ou ajuste posterior ao alvo. Captura é amostragem por simulação, não comprovação autônoma de fluidez em tempo real.

## Execução pela coordenação

Importar somente os três novos PNGs `materials_w01/copper.png`, `iron.png`, `lunar.png`. Os atlases/cabo starter já foram importados na rodada do ciclo02.

```text
--headless --path <pasta original do projeto> --script res://tests/test_hoe_west_current.gd -- --evidence-root=res://test-results/e1_hoe_w_family_20261029/headless01/native
```

GPU: retirar `--headless`, acrescentar `--capture --capture-rates=30,60,144` e usar outro diretório novo. O padrão captura apenas60, embora teste os três ritmos; o argumento explícito produz capturas em todos os ritmos. Subconjuntos opcionais `--tiers=0` e `--conditions=valid` servem apenas para diagnóstico e não equivalem à matriz completa.

Resultados esperados: `logic_result.json` ou `capture_result.json`,36 casos,7 guardas, sem falhas; revisão visual dos três materiais no contexto real, especialmente descida, contato e recolhimento. Estes resultados ainda não foram executados pelo agente autor.

## Guardas de alterações concorrentes

O freeze deste candidato não fixa o catálogo/pointer normal de locomoção. Guarda fontes W, três atlases, quatro ferramentas e os perfis E/S/N candidatos. O harness registra o manifest normal de ações `action_v5/manifest.json`, Main/Game/world, controles/compositor e `project.godot` durante a execução. Não há pin antigo de `actor_motion_catalog`, `motion_v5` ou publicação de paradas a remover.

Nenhum arquivo normal, renderer, perfil E/S/N, família mineral ou backlog foi editado. Nenhuma instância Godot/janela foi executada por este agente. Aprovação do Main/input W×4 e eventual registro no backlog pertencem à coordenação.
