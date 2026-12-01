# Relocação de arquivo após o handoff

Depois do fechamento da autoria e da publicação da roupa pela coordenação, o importador da Godot avisou sobre o `project.godot` arquivado diretamente em `source_snapshot/`. A descoberta do projeto ocorre antes da consideração de um `.gdignore` no mesmo nível.

O payload completo foi movido para `source_snapshot/payload/`; `source_snapshot/.gdignore` fica no pai e impede a travessia desse arquivo. Os diretórios irmãos `candidates/` e seus PNGs publicados permanecem importáveis. Não foi colocado `.gdignore` na raiz de `clothing_family01/`.

As cópias dos 20 originais mantêm os bytes e SHA históricos. `source_freeze.json` mudou somente o prefixo dos caminhos de armazenamento; os campos de origem, hash e escopo histórico são idênticos. O catálogo arquivado continua sendo o de antes da publicação da roupa. Não se substituiu a evidência pela versão atual.

`before.json` guarda os hashes anteriores e a relação de todos os 20 arquivos do payload. `verification.json` compara os destinos novos e 34 arquivos protegidos no workspace, incluindo as fontes normais atuais, os dez PNGs candidatos, o clip e o projeto local. As cópias literais de `source_freeze.json`, `index.json` e do helper anterior ficam neste diretório com sufixo `.before.txt`.

O índice do handoff anterior tinha SHA `d533138fc7912bb0a53fbd0ff18a3107aec5cf1c62317ce2e662c3b862144db1`. O índice atual foi atualizado para os novos caminhos e para este registro posterior. Isso é organização do arquivo, não novo aceite, baseline ou recaptura. `freeze_index.py` recebeu somente o destino `source_snapshot/payload/` e a criação do ignore no pai; ele não foi reexecutado após a publicação, pois isso recriaria snapshots de fontes atuais.

O observador da captura Main usa outro arquivo em `docs/evidence/`; seus caminhos e provas permanecem intactos. Nenhum PNG, clip, catálogo, rig ou runtime foi alterado nesta relocação. Não houve Godot, GPU, testes integrais ou exportação.
