# Regressões focadas — ferramentas e publicação do dash,21/10/2026

Verificações da coordenação sobre o comportamento livre e publicação normal do dash: Motion958,TouchInput83,AppLifecycle18,Inventory32,Homestead43,NetContact792,DashPublication171. Logs finais em `final_logs/`, hashes e rodapés em `final_logs.json`; não substituem a rodada integrada de48 suítes, preservada separadamente.

Tentativas anteriores preservadas:

- `attempt01_homestead_recovery/`: teste antigo tentava regar após0,30s; semeadura agora tem recuperação0,32s. Somente a espera de teste mudou para0,36s; a recuperação real não foi encurtada.
- `attempt02_publication_path_assertion/`: assertion exigia mesmo caminho no neutro final. A regra correta compara os pixels visíveis e o registro; cópia/atlas pode ter outro caminho.
- `attempt03_publication_image_loader/`: assertions passavam, mas `Image.load_from_file` gerava aviso de export. Correção usa o recurso importado e sua região; tentativa com aviso não é aceite limpo.
- `attempt04_source_changed_during_logic.log`:358 verificações, uma falha exclusiva de estabilidade de fontes porque o QA alterou o próprio harness durante a execução paralela. Não conta como rodada aceita. A rodada independente de358 e os testes gráficos aceitos estão em `../e1_free_tool_20261021/`; a regressão integrada congela as fontes finais.

Não há exportação, teste em dispositivos, descoberta humana, aceite de todas as animações ou drops físicos neste dossiê. A arte legada que aparece no fluxo livre mantém seus cartões de revisão.
