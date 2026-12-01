# Regressão da rede com a vara ativa

O ensaio usa o Main proposto de SHA `514a4e2232c2d0bc92e024335f5ca946041a9351a65412033be43b7255e1befa`. Os seletores normais da vara e da rede precisam estar ativos. A rede usa o perfil combinado assinado e 88 PNGs. A preparação cria somente testes sucessores, fixtures e quatro novas listas de hashes. As suítes antigas, o Main e os ponteiros ficam a cargo da coordenação da transação.

A bateria mantém as 84 posições. Cinco testes de comportamento têm sucessores e quatro testes normais de semente e regador recebem apenas a atualização do hash do Main. O runner preserva as 27 saídas antigas e arquiva as quatro novas, restaurando presença e bytes anteriores. O sucessor do teste de movimento anterior ao RunStop também foi preparado para quem o executa diretamente.

| Posição | Suíte | Verificação acrescentada |
| --- | --- | --- |
| 52 | Movimento RunStop | Captura no aro nas oito vistas, oito erros pelo antigo cone e dois controles em que as diagonais traseiras ainda tocam o aro. |
| 58 | Toque | Pressão, preparação antes do contato, captura quando o inseto chega ao aro e erro sem custo no antigo alvo sul. |
| 65 | Integração do Main | Captura leste na posição corrente, erro no antigo alvo leste e preservação dos casos atrás e fora de alcance. |
| 67 | Teclado das ferramentas | Captura sul em órbita, bloqueio de recompensa duplicada e erro sem custo no antigo alvo. |
| 68 | Contato | 42 casos a 30, 60 e 144 Hz. Inclui alcance antigo, abertura, linha de visão, pausa, título, mapa, inventário, energia, coleção e XP. |

Os fixtures leem a abertura no perfil assinado e usam geometria do Godot para medir a interseção. O deslocamento inicial põe o inseto em movimento rumo ao aro na atualização de contato. O Main aplica sua órbita e escolhe o alvo. O teste verifica o evento e o custo. As duas antigas posições diagonais que já passam pelo aro continuam sendo positivos. O teste desloca a fase das mesmas órbitas para obter um erro em cada uma delas.

```powershell
python -B docs/evidence/e1_net_normal_support_20261112/run_legacy84_net_candidate01.py --preflight-only
python -B docs/evidence/e1_net_normal_support_20261112/run_legacy84_net_candidate01.py --preflight-only --prepare-tests
python -B docs/evidence/e1_net_normal_support_20261112/run_legacy84_net_candidate01.py --only-net --godot '<Godot console>' --output res://test-results/e1_net_active_changed5_01
python -B docs/evidence/e1_net_normal_support_20261112/run_legacy84_net_candidate01.py --godot '<Godot console>' --output res://test-results/e1_net_active_legacy84_01
```

O preflight passou sobre o Main da vara ativo e sem ponteiro de rede. Rode a preparação de testes entre execuções, pois a bateria protege todos os scripts. A validação nativa permanece pendente até a ativação de ensaio.

