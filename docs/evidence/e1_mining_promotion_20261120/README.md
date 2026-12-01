# Regressão para publicar a mineração revisada

A candidata de publicação parte do [pacote selado](../e1_pipeline_release_handoff_20261120/README.md), com família V4 completa e os quatro níveis de picareta. O Main selado repetiu os 32 golpes em reservas 1×1, os 32 ciclos em 2×2 e os 948 golpes de aproximação a 30, 60 e 144 Hz. A [prova do seletor V4](README_publication_v4.md) manteve os casos de recusa do ponteiro, a leitura dos perfis V1 e V3 e os dois ramos de ação nas oito vistas e nos quatro níveis.

O ensaio de regressão encontrou um Save5 experimental válido com cobre 2×1 e 1×2 que conservava a colisão e perdia a ação da picareta. A prova A/B/C usou os mesmos bytes de save. Depois da correção, cada golpe retirou 1 HP, consumiu 4 de energia e marcou o centro da célula. O botão Continuar recuperou o mesmo HP e a mesma reserva. Uma forma sem superfície assinada conserva um marcador no tamanho da reserva. A falta de um atlas assinado continua recusando a ação. [Save5 retangular](../e1_pipeline_release_handoff_20261120/save5_legacy_rectangles01/README.md) · [Reteste focal](mining_save_compat_focal_receipt01.json)

A revisão `13b15d8` reaplicou o patch de compatibilidade sobre o Main selado e conferiu os 117 arquivos de base e entrega. O reteste reproduziu integralmente os 948 golpes em cobre 2×2 a 30, 60 e 144 Hz, os 32 casos 1×1 e os 32 ciclos 2×2. A remoção de um atlas assinado também recusou um golpe antes possível contra uma jazida de cobre 2×2, que manteve 2 HP sem gastar energia nem criar marca. [Recibo completo](mining_save_compat_full_receipt01.json) · [Reprodutor](replay_mining_after_save_compat01.py)

A revisão `76e1cd94` foi remontada com os quatro patches declarados e verificada em outra cópia privada. Os 32 casos 1×1 e os 32 ciclos 2×2 a 60 Hz permaneceram idênticos. A recusa com atlas ausente manteve os 2 HP da jazida, sem gasto de energia nem marca de impacto. [Recibo da revisão](promotion_focal_76e1_receipt01.json) · [Reprodutor](replay_promotion_mining_focal01.py)

A preparação do lote também preserva a seleção do tile se a posição usada pela arte se deslocar, resolve o cobre antigo de uma célula pela grade e mantém o kit de desenho usado pela revisão corporal V1/V3 até o fim do gesto. As diferenças estão encadeadas por hash no [plano da regressão](broad_regression_sources01.json). A revisão foi instalada no jogo normal em 20/11/2026.

A bateria mantém os testes históricos disponíveis. Os sucessores dos índices 14 e 15 preservam as provas de seleção, dano, custo e gesto. O primeiro usa a reserva 2×2 centralizada e confere a marca contra o aço na célula. O segundo conserva o leitor V3 em memória nos casos de geometrias sintéticas com âncoras próprias. O índice 27 repete a precisão dos apoios do rig V3 fixando seu perfil assinado. O índice 29 valida o seletor V4 e mantém as verificações de V1 e V3. O índice 44 repete a prova do kit histórico nas quatro artes e nos 12 pisos com o leitor de face V3 em memória. [Índices 14 e 15](targeted14_15_receipt01.json) · [Precisão V3](precision_legacy_binding_receipt01.json) · [Índice 29](README_publication_v4.md) · [Índice 44](targeted44_receipt01.json)

A revisão atual repetiu os 948 golpes e conservou os registros anteriores. Nas duas reservas do Save5, o teste reproduziu a marca na célula, o dano e a retomada. O percurso conjunto passou 249 verificações de entrada e ação, 40 de toque e 16 do aviso nas duas resoluções. A revisão corporal antiga também passou seus 216 casos e manteve a pedra na mesma camada durante a troca de seleção. [Matriz de 948](copper_948_76e1_receipt01.json) · [Save5 isolado](save5_76e1_receipt01.json) · [Percurso conjunto](integrated_76e1_receipt01.json) · [Avisos](notice_76e1_receipt01.json) · [Revisão corporal](review76_flow01/README.md)

A campanha isolada na revisão atual completou os 18 capítulos, os 12 pisos da mina e o primeiro combate no Abismo. O menu Continuar recuperou a campanha concluída e a missão secundária de Rony. [Recibo da campanha](campaign_76e1_receipt01.json)

## Montagem e teste na cópia privada

O [preparador](stage_broad_regression01.py) verifica o Main selado e cada patch antes de ligar as 84 suítes à revisão. Os arquivos de entrada antigos são conferidos pelo próprio runner das suítes. A cópia privada usa a configuração atual do projeto normal, incluindo a separação da pasta de evidências do importador do Godot.

```powershell
python docs/evidence/e1_mining_promotion_20261120/stage_broad_regression01.py --sealed test-results/e1_pipeline_sealed_clean02 --mirror test-results/e1_mining_broad84_lab01
Push-Location test-results/e1_mining_broad84_lab01
$previousAppData = $env:APPDATA
try {
    $env:APPDATA = Join-Path (Get-Location) 'test-results/user-data-isolated'
    New-Item -ItemType Directory -Path $env:APPDATA -Force | Out-Null
    ./tools/test.ps1 -GodotPath $godot -EvidenceRoot res://test-results/mining84
} finally {
    $env:APPDATA = $previousAppData
    Pop-Location
}
```

A simulação da promoção local conferiu 105 destinos do checkout original e encontrou zero divergências. O seletor é gravado ao final da troca, após os arquivos que ele referencia. A prova do loader após a troca usa um slot separado e verifica os seis atlas assinados. [Simulação e procedimento](README_local_promotion01.md)

As 84 suítes da bateria canônica passaram. A chamada seguinte tratava a pasta de saída do teste de combate como arquivo. A correção se limitou a esse caminho. As 59 verificações de combate passaram na retomada, com o mesmo Main e o mesmo teste da bateria; o erro inicial e a recuperação estão arquivados. A instalação passou pelo preflight padrão e carregou os seis atlas na cena normal. [Regressão](canonical84_76e1_receipt01.json) · [Publicação local](local_publication_receipt01.json)

O playtest humano de descoberta e retorno à superfície foi transferido para a E7 em BL-009.03 e BL-009. A E1 está encerrada.
