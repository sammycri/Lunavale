# Bateria integral da espada no jogo normal

O [worker](run_sword84_candidate01.py) lê a ordem, os modos de execução e os 31 nomes protegidos do relatório nativo arquivado na [ativação do toque](../e1_touch_emulation_order_20261112/local_touch_release01.json). São 24 nomes tocados pelas suítes selecionadas e sete relatórios históricos que devem permanecer intactos. Os 84 identificadores e a ordem do predecessor são preservados.

O [manifesto de consumidores](../e1_campaign_sword_input_20261112/sword_normal_consumers03.json) fornece três sucessores comportamentais nas posições 65–67, três sucessores da fixture da rede nas posições 52, 58 e 68 e quatro matrizes com o pin de Main atualizado nas posições 80–83. A fixture só muda o hash do Main. Os novos leitores de matriz só mudam a referência ao manifesto de hashes. Os manifestos 81 e 83 mantêm o hash do toque aprovado.

## Conferência sem motor

```powershell
python -B docs/evidence/e1_sword_full_gate/run_sword84_candidate01.py --verify-staged
```

A conferência lê as fontes na pasta original. Aceita o par histórico sem seletor de espada ou a combinação temporária exata. Verifica os hashes do Main, do toque, do seletor, do perfil de oito vistas e quatro tiers, das 380 texturas e das fontes de proveniência. Os 7.513 hashes arquivados no predecessor são conferidos, com atualizações explícitas de Main e do encaminhador padrão. O comando funciona com os `.gd.txt` e confirma a igualdade de bytes de qualquer cópia materializada.

## Bateria nativa sob o envelope reversível

Materialize em `tests/` os dez arquivos e a fixture pelo [manifesto de consumidores](../e1_campaign_sword_input_20261112/sword_normal_consumers03.json). No [envelope reversível da cena](../e1_sword_local_rehearsal_20261112/rehearse_scene_sword01.py), instale temporariamente o Main `a40672cf…` e o seletor `065ed2aa…`, com o toque publicado `4b791647…`. Execute o preflight dentro do envelope e use um diretório de evidências inédito para a bateria.

```powershell
python -B docs/evidence/e1_sword_full_gate/run_sword84_candidate01.py --preflight-only
python -B docs/evidence/e1_sword_full_gate/run_sword84_candidate01.py --godot $godot --output res://test-results/e1_sword84_native01
```

O worker usa o executor histórico de relatórios fixos e reutiliza as verificações nativas da rede, do toque e da rega. A campanha precisa iniciar na cena normal com os seis seletores esperados, restaurar a sessão isolada e completar os 18 capítulos, os 12 pisos da história, a missão de Rony e o primeiro piso do Abismo. O relatório final exige 84 suítes aprovadas, arquivos protegidos estáveis e restauração dos 31 alvos. Cada suíte deixa seu log e recibo em arquivo separado. O envelope cuida da restauração dos seletores do jogo.

O [ensaio focal](focal_consumers01_02.json) preserva a primeira rodada com três falhas no hash antigo do Main e a rodada corrigida com as cinco suítes da rede aprovadas. A [prova nativa de toque](../e1_sword_local_rehearsal_20261112/sword_touch_native01.json) passou também na janela. O modo `--full` do [ensaio reversível](../e1_sword_local_rehearsal_20261112/rehearse_scene_sword01.py) verifica os 84 resultados com os seletores em seus caminhos normais e restaura o Main e o seletor de espada. A ativação exige esse recibo restaurado, a prova de toque, o reteste focal e o preflight após a instalação.

A [ativação local](local_sword_release01.json) passou as 84 suítes e preservou os 31 relatórios. Após a instalação, o comando padrão verificou o plano de 84, a importação passou e a cena normal completou sete cenários, com 308 verificações e dez imagens. A execução integral foi feita no mesmo projeto e com os mesmos seletores durante o ensaio reversível. O comando padrão pós-instalação passou pelo preflight. [Relatórios e capturas](sword_release_native01.zip)
