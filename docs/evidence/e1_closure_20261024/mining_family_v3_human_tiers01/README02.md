# Revisão humana dos quatro tiers

Na pasta do projeto, depois da validação da fonte pela equipe:

```powershell
./tools/review-mining-tiers-v3.ps1
```

Escolha Nova história. F1 seleciona inicial, F2 cobre, F3 ferro e F4 lunar para o próximo gesto. O gesto em andamento mantém a captura original. A campanha e suas preferências usam um slot exclusivo; o save normal permanece fora desta sessão. A troca é equipamento real apenas nessa campanha de revisão, com força normal correspondente; não certifica arte/publicação.

A janela usa o Main e os controles normais. Não há arena fabricada, teleporte ou recursos concedidos. O novo launcher herda inicialização, validação full32, observação e encerramento; adiciona seleção por borda de tecla com bloqueios de modal/título/foco/fechamento e propriedade do slot. O pai e os scripts Main/WorkIntent não mudaram.

GODOT_BIN ou -GodotPath permitem indicar o executável; o resolvedor também procura PATH e o portátil usual. Um perfil alternativo exige -Profile e -ProfileSha juntos. A validação do gate full32 continua no leitor herdado.

Somente inspeção de fonte e parse AST PowerShell (zero erros) foram realizados pelo autor. Parse Godot, teste gráfico/F1-F4 e teardown desta nova entrada cabem à root. A proposta01 foi descartada antes de executar, conforme source_handoff02; não representa a entrega.
