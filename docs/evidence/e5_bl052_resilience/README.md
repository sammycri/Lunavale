# BL-052 · Resistência e recuperação

Validação de 24/11/2026 com Godot 4.7.2 em Windows e diretórios de progresso temporários. As suítes cobrem persistência no modelo de jogo e, para combate, derrota e trânsito de moradores, a cena com eventos de entrada.

| Verificação | Resultado observado |
| --- | --- |
| [Jornada e recuperação](../../../tests/test_e5_resilience.gd) | 147 verificações sem falhas. 60 viradas de dia, 13 horas simuladas, quatro estações e retorno à primavera do segundo ano. A mochila contém os 42 tipos de item. As recargas preservaram pilhas, atalho, baú, equipamento, fabricação, decoração, aspersor, composto, ninho, recibo de exposição e a identidade dos 12 pisos visitados do Abismo. |
| [Gravação durante combate](../../../tests/test_e5_combat_checkpoint.gd) | A reprodução original gravou enquanto o golpe esperava pelo contato e usou 143,27 ms naquele quadro. Depois da correção, a gravação aguardou durante ameaça próxima, golpe e pausa. O quadro de golpe usou 1,48 ms. Retomar produziu um único saque, recuperado depois de reabrir o progresso. |
| [Especificação Save 5](../../../tests/test_save_v5.gd) | 180 verificações sem falhas, incluindo migrações de amostras Save 1 a 3 e recusa de versões futuras. |
| [Compatibilidade histórica](../../../tests/test_save_v5_compatibility.gd) | 131 verificações sem falhas, com arquivo Save 4 autêntico e valores esperados preservados desde antes da mudança de formato. |
| [Expedição e recuperação](../../../tests/test_abyss_save5_flow.gd) | 48 verificações sem falhas. Minério parcialmente quebrado, baixas, saques, mudança de piso, recuperação e reinício deliberado da expedição. |
| [Saque e derrota na cena](../../../tests/test_e2_ground_loot.gd) | Aprovado. Picareta e espada, saque parcial, derrota e retorno, isolamento entre pisos, falha de escrita e recompensa reservada após a virada do dia. |
| [Moradores em trânsito](../../../tests/test_e3_exteriors.gd) | Aprovado com `--e3-preview --resident-simulation`, em 3.544 quadros simulados e 2.438 eventos de entrada. Trânsito fora da região, chegada, pausa e recarga com a rota em andamento. |

Na recuperação, a abertura ignorou um temporário incompleto e recuperou o backup quando o arquivo principal continha um aspersor sobre cultivo. O teste também obstruiu a criação do temporário, a publicação do principal e a etapa intermediária da cópia de segurança. O jogo informou as falhas, preservou as versões confirmadas por SHA-256 e voltou a gravar após remover a obstrução de teste. Na reprodução com a cópia direta, a obstrução da etapa intermediária passou despercebida e o principal foi substituído. O estágio separado impede esse comportamento.

O reteste ampliado mediu o contato de vitória sobre o guardião da Aurora antes e depois da correção. O quadro passou de 189,54 ms com gravação para 4,50 ms com o checkpoint pendente até terminar o gesto. Reabrir o progresso recuperou a vitória e seu recibo. O mesmo teste confirmou que o aviso da armadilha adia o automático mesmo sem inimigos e que o checkpoint de saída consome o automático vencido, mantendo a versão pré-transição no backup. A interrupção do aplicativo e a gravação manual mantêm o checkpoint explícito. [Regressão estendida](../../../tests/test_e5_combat_checkpoint.gd)

A leitura do temporário confere os mesmos bytes da cópia que já passou pela validação de esquema. No ensaio isolado de um estado com 12 pisos do Abismo, os quatro saves com o progresso prévio completo passaram de 156–172 ms para 93–99 ms. Nos retestes da cena e da jornada, um quadro seguro com I/O usou 180 ms e o fim de dia chegou a 274 ms. São medições pontuais sem renderização no Windows. O orçamento de carregamento e gravação permanece acompanhado em BL-051. Os casos de interrupção usam obstruções controladas em arquivos de teste.

## Reproduzir com dados temporários

```powershell
$godot = 'C:\caminho\para\Godot_v4.7.2-stable_win64_console.exe'
$env:APPDATA = Join-Path $env:TEMP ('lunavale-e5-resilience-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path $env:APPDATA > $null
$env:LUNAVALE_E5_RESILIENCE_APPDATA = $env:APPDATA
& $godot --headless --path . --script res://tests/test_e5_resilience.gd
& $godot --headless --path . --script res://tests/test_e5_combat_checkpoint.gd -- --e3-preview
```
