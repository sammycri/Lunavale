# Auditoria nativa dos upgrades a norte e nordeste

Cobre, ferro e lunar passaram pela cadeia privada all01/follow01 com um Main e um mundo retidos por material. A auditoria cobre duas reservas por direção, quatro preparações e quatro impactos por material, sempre com entrada real e upgrade obtido pela chamada regular do jogo. O motor foi executado sem janela. A prova resolve as texturas a partir dos comandos da composição e mede os pixels assinados da ferramenta e do minério. A leitura gráfica em movimento continua dependente da captura em janela.

| Material | Checagens | Ações | Quadros resolvidos | Golpes livres | Impactos |
|---|---:|---:|---:|---:|---:|
| Cobre | 946 | 8 | 40 | 4 | 4 |
| Ferro | 947 | 8 | 40 | 4 | 4 |
| Lunar | 948 | 8 | 40 | 4 | 4 |
| Total | 2.841 | 24 | 120 | 12 | 12 |

| Direção | Reserva | Minério | Célula admitida | Testemunha no cobre |
|---|---|---:|---|---|
| Nordeste | 1×1 | 8 | (35, 13) | (1127.5, 436.5) |
| Norte | 1×1 | 3 | (31, 5) | (1007.5, 178.5) |
| Nordeste | 2×2 | 7 | (17, 4) | (558.5, 145.5) |
| Norte | 2×2 | 1 | (29, 12) | (945.5, 403.5) |

Cada golpe admitido reduziu HP de 2 a 0, debitou 4 de energia e concedeu uma unidade de cobre e 8 XP, com um único efeito na área de contato. Os golpes livres preservaram o minério, a energia, a mochila e o XP. O dano registrado foi 2 no cobre, 3 no ferro e 4 no lunar. A escolha das reservas preserva a sequência porque cada minério atingido se esgota no primeiro golpe aprimorado. Para capturar o impacto, leia a testemunha do evento gerado no contato, antes de consultar novamente a pedra no mundo.

Nordeste usa `ne_tier_readback()` para acompanhar as cinco chaves. Para inspeção de quadro ao norte, K0 livre usa `north_windup_pose()`, K1 a K3 usam `north_tier_pose()` e K0 admitido/K4 vêm da família ativa. `_published_contact_pose()` no controlador norte fixa K2 para sua prova de contato.

## Reprodução

No PowerShell da pasta original, execute com o Godot de console e um destino novo em `test-results`.

```powershell
$godot = 'C:\Users\Sammy\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'
$proof = 'docs/evidence/e1_mining_joint_scene_20261112/all01/follow01/ne_n_tiers_audit01'
python -B "$proof/run_ne_n_tiers_audit01.py" --godot $godot --output test-results/e1_joint_follow_ne_n_tiers_repro
```

O gerador exige os hashes dos controladores privados já preparados para o follow01. O manifesto `sources01.json` identifica o Main normal, o projeto, o controlador e o teste. As três execuções bem-sucedidas estão no arquivo integral `native_ne_n_tiers_audit01.zip`, SHA-256 `55d25dfc27f32da1206e439de5199907b5b1a5df1eaeca7fea220bd319974901`. O relatório consolidado `native_ne_n_tiers_audit01.json` inclui as cinco chaves por ação. O executor recusou a tentativa anterior antes de abrir o motor porque havia uma captura em janela em andamento.
